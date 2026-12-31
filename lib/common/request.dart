import 'dart:async';
import 'dart:io';
import 'dart:typed_data' show BytesBuilder;

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/models/models.dart';
import 'package:longyunvpn/providers/providers.dart';
import 'package:longyunvpn/state.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';

class Request {
  late final Dio dio;
  late final Dio _clashDio;

  /// Same settings as [_clashDio] but never routed through the local proxy.
  /// Used as a fallback when that proxy refuses, stalls, or fails to relay.
  late final Dio _directDio;
  String? userAgent;
  String? _cachedGithubEtag;
  Map<String, dynamic>? _cachedGithubRelease;

  // Dio defaults every timeout to null, which means "wait forever".
  // Keep _clashDio short so a stalled or broken proxy fails over quickly to
  // _directDio instead of leaving the user on a spinner for a full minute.
  static const _connectTimeout = Duration(seconds: 15);
  static const _receiveTimeout = Duration(seconds: 60);
  static const _sendTimeout = Duration(seconds: 30);
  static const _clashConnectTimeout = Duration(seconds: 10);
  static const _clashReceiveTimeout = Duration(seconds: 10);
  static const _clashSendTimeout = Duration(seconds: 10);

  Request() {
    dio = Dio(
      BaseOptions(
        headers: {'User-Agent': browserUa},
        connectTimeout: _connectTimeout,
        receiveTimeout: _receiveTimeout,
        sendTimeout: _sendTimeout,
      ),
    );
    // downloadFile passes its own longer per-request timeouts, which override
    // these, so large installer downloads are unaffected.
    _clashDio = Dio(
      BaseOptions(
        connectTimeout: _clashConnectTimeout,
        receiveTimeout: _clashReceiveTimeout,
        sendTimeout: _clashSendTimeout,
      ),
    );
    _clashDio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final client = HttpClient();
        client.findProxy = (Uri uri) {
          client.userAgent = globalState.ua;
          return LongyunHttpOverrides.handleFindProxy(uri);
        };
        return client;
      },
    );
    _directDio = Dio(
      BaseOptions(
        connectTimeout: _connectTimeout,
        receiveTimeout: _receiveTimeout,
        sendTimeout: _sendTimeout,
      ),
    );
    _directDio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final client = HttpClient();
        client.findProxy = (_) {
          client.userAgent = globalState.ua;
          return 'DIRECT';
        };
        return client;
      },
    );
  }

  /// A short, readable cause for a network failure.
  ///
  /// DioExceptionType.unknown is a wrapper, not a diagnosis: the actual reason
  /// — a TLS handshake that failed, a name that did not resolve, a socket the
  /// machine refused — sits in [error]. Reporting only "Unknown network error"
  /// discarded it, which left the person looking at a dialog naming no cause
  /// and nothing to act on. A Windows machine that cannot add a profile on a
  /// network where every other device can is exactly the case that hid: the
  /// answer was in the exception the whole time.
  ///
  /// Kept short, and appended to the localized message rather than replacing
  /// it, so the dialog stays readable. The detail is OS text and stays in
  /// English — untranslated but specific beats translated and useless.
  static String describeNetworkError(Object? error) {
    if (error is HandshakeException) {
      final detail = error.osError?.message ?? error.message;
      return detail.isEmpty ? 'TLS handshake failed' : 'TLS: $detail';
    }
    if (error is SocketException) {
      final host = error.address?.host;
      final detail = error.osError?.message ?? error.message;
      final where = host == null || host.isEmpty ? '' : ' ($host)';
      return detail.isEmpty ? 'no connection$where' : '$detail$where';
    }
    if (error is HttpException) {
      // The one a customer actually sees when the other end hangs up
      // mid-response. dart:io's wording ("Connection closed before full header
      // was received") is accurate but means nothing to anyone outside it.
      if (error.message.contains('closed before full header')) {
        return 'the server closed the connection before answering';
      }
      return error.message;
    }
    if (error is FormatException) {
      return 'malformed response';
    }
    if (error == null) {
      return 'no further detail';
    }
    final text = error.toString();
    return text.length > 160 ? '${text.substring(0, 160)}…' : text;
  }

  /// Whether a failed subscription download should be tried again without the
  /// proxy.
  ///
  /// Only ever when the request went through our own core. Then any failure on
  /// the way - refused, reset, hung up before answering, timed out - is worth
  /// a direct attempt, because from here there is no telling "the server is
  /// unreachable" from "our core cannot carry this": the core sits in between.
  /// If the direct attempt fails too, that failure is what gets reported, so a
  /// device that is genuinely offline still says so.
  ///
  /// This used to accept only a refused socket on localhost - the core not yet
  /// listening. A core that *is* listening but has no working node accepts the
  /// connection and then closes it before sending a header, which surfaces as
  /// an HttpException, not a SocketException. That case was never retried, and
  /// it is the one that stops a customer adding a new subscription while the
  /// old one's nodes are dead - the one Clash Verge never hits, since it fetches
  /// subscriptions directly by default.
  ///
  /// An answer from the server (badResponse) is never retried: it said no, and
  /// asking again by another route would not change that.
  @visibleForTesting
  static bool shouldRetryDirect(DioException e, {required bool wasProxied}) {
    if (!wasProxied || e.error is TlsException) return false;
    return switch (e.type) {
      DioExceptionType.connectionError ||
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.unknown => true,
      // The response arrived and could not be parsed in time: the network did
      // its job, so another route would not help.
      DioExceptionType.transformTimeout ||
      DioExceptionType.badResponse ||
      DioExceptionType.badCertificate ||
      DioExceptionType.cancel => false,
    };
  }

  /// Exposed so a test can assert these clients are actually bounded; an
  /// unbounded one is invisible until a request stalls in front of a user.
  @visibleForTesting
  BaseOptions get clashDioOptions => _clashDio.options;

  @visibleForTesting
  BaseOptions get dioOptions => dio.options;

  bool _isProxiedUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return false;
    try {
      return LongyunHttpOverrides.handleFindProxy(uri) != 'DIRECT';
    } catch (_) {
      return false;
    }
  }

  Future<Response<T>> _getWithDirectFallback<T>(
    String url, {
    required ResponseType responseType,
    String? etag,
  }) async {
    final options = Options(
      responseType: responseType,
      headers: etag == null ? null : {'If-None-Match': etag},
      validateStatus: etag == null
          ? null
          : (code) => code == 200 || code == 304,
      followRedirects:
          !isPlayStoreDistribution &&
          Uri.tryParse(url)?.host != japanSubscriptionHost,
    );
    final wasProxied = _isProxiedUrl(url);
    try {
      return await _clashDio.get<T>(url, options: options);
    } catch (error) {
      if (error is DioException &&
          shouldRetryDirect(error, wasProxied: wasProxied)) {
        commonPrint.log(
          'request failed through the local proxy (${error.type.name}), retrying direct',
          logLevel: LogLevel.warning,
        );
        return _directDio.get<T>(url, options: options);
      }
      rethrow;
    }
  }

  static const maxProfileBytes = 4 * 1024 * 1024;

  static final _companyProfile = RegExp(
    r'^https://sub01\.longyunvpn\.com(?::443)?/baidu/[a-zA-Z0-9_-]{16,128}(?:\?[^#\s]*)?$',
  );

  // Only retry a failed download, never a denied request, invalid file,
  // cancellation or certificate error. The profile's stored URL stays intact.
  static bool _canRetryProfile(Object error) {
    if (error is DioException) {
      if (error.error is TlsException ||
          error.type == DioExceptionType.cancel ||
          error.type == DioExceptionType.badCertificate) {
        return false;
      }
      if (error.response != null) {
        return const {502, 503, 504}.contains(error.response!.statusCode);
      }
      return switch (error.type) {
        DioExceptionType.connectionError ||
        DioExceptionType.connectionTimeout ||
        DioExceptionType.receiveTimeout ||
        DioExceptionType.sendTimeout => true,
        DioExceptionType.unknown =>
          error.error is SocketException ||
              error.error is HttpException ||
              error.error is TimeoutException,
        _ => false,
      };
    }
    return error is SocketException ||
        error is HttpException ||
        error is TimeoutException;
  }

  @visibleForTesting
  static Future<T> withProfileFallback<T>(
    String url,
    Future<T> Function(String) fetch, {
    bool enabled = enableJapanBackup,
  }) async {
    try {
      return await fetch(url);
    } catch (error) {
      if (!enabled ||
          !_companyProfile.hasMatch(url) ||
          !_canRetryProfile(error)) {
        rethrow;
      }
      final mirror = Uri.parse(url).replace(host: japanSubscriptionHost);
      return fetch(mirror.toString());
    }
  }

  static Future<Uint8List> readProfileBytes(Stream<Uint8List> chunks) async {
    final data = BytesBuilder(copy: false);
    await for (final chunk in chunks.timeout(_receiveTimeout)) {
      if (chunk.length > maxProfileBytes - data.length) {
        throw const FormatException('Subscription exceeds 4 MiB.');
      }
      data.add(chunk);
    }
    return data.takeBytes();
  }

  Future<Response<Uint8List>> getFileResponseForUrl(
    String url, {
    String? etag,
  }) async {
    Future<Response<Uint8List>> download(String target) async {
      final response = await _getWithDirectFallback<ResponseBody>(
        target,
        responseType: ResponseType.stream,
        etag: etag,
      );
      final bytes = await readProfileBytes(response.data!.stream);
      return Response<Uint8List>(
        requestOptions: response.requestOptions,
        statusCode: response.statusCode,
        headers: response.headers,
        data: bytes,
      );
    }

    try {
      return await withProfileFallback(url, download);
    } on FormatException {
      rethrow;
    } catch (e) {
      commonPrint.log('Subscription request failed (${e.runtimeType})');
      if (e is DioException) {
        if (e.type == DioExceptionType.unknown) {
          throw '${currentAppLocalizations.unknownNetworkError}\n'
              '${describeNetworkError(e.error)}';
        } else if (e.type == DioExceptionType.badResponse) {
          throw currentAppLocalizations.networkException;
        } else if (e.type == DioExceptionType.connectionError) {
          // Used to fall through to `throw e`, which put the raw DioException
          // text - "The connection errored: ... This indicates an error which
          // most likely cannot be solved by the library" - in front of a
          // customer. Say what failed, keep the detail for a screenshot.
          throw '${currentAppLocalizations.subscriptionDownloadFailed}\n'
              '${describeNetworkError(e.error)}';
        } else if (e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout ||
            e.type == DioExceptionType.sendTimeout) {
          // Reachable only now that timeouts are set; rethrowing the raw
          // DioException here would put a stack-trace-ish string in front of
          // the user instead of something they can act on.
          throw currentAppLocalizations.timeout;
        }
        rethrow;
      }
      // Not a DioException at all — describe whatever it is rather than
      // reporting the same bare "unknown" for every possible cause.
      throw '${currentAppLocalizations.unknownNetworkError}\n'
          '${describeNetworkError(e)}';
    }
  }

  Future<Response<String>> getTextResponseForUrl(String url) async {
    return _getWithDirectFallback<String>(
      url,
      responseType: ResponseType.plain,
    );
  }

  /// Downloads [url] to [savePath] (used for the in-app installer update).
  ///
  /// Returns true on success. Never throws: large GitHub release downloads can
  /// stall (especially on restricted networks), so this retries a few times
  /// (falling back to [_directDio] if the local proxy fails), cleans up
  /// partial files, and reports failure via the bool.
  Future<bool> downloadFile(
    String url,
    String savePath, {
    void Function(int received, int total)? onProgress,
    CancelToken? cancelToken,
    int retries = 3,
  }) async {
    Future<void> deletePartial() async {
      try {
        final file = File(savePath);
        if (await file.exists()) await file.delete();
      } catch (_) {}
    }

    final downloadOptions = Options(
      headers: {'User-Agent': browserUa},
      followRedirects: true,
      sendTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(minutes: 15),
    );

    for (var attempt = 1; attempt <= retries; attempt++) {
      if (cancelToken?.isCancelled == true) return false;
      final wasProxied = _isProxiedUrl(url);
      try {
        await dio.download(
          url,
          savePath,
          onReceiveProgress: onProgress,
          cancelToken: cancelToken,
          deleteOnError: true,
          options: downloadOptions,
        );
        return true;
      } catch (e) {
        final cancelled =
            e is DioException && e.type == DioExceptionType.cancel;
        if (!cancelled &&
            e is DioException &&
            shouldRetryDirect(e, wasProxied: wasProxied)) {
          await deletePartial();
          commonPrint.log(
            'downloadFile failed through proxy (${e.type.name}), retrying direct',
            logLevel: LogLevel.warning,
          );
          try {
            await _directDio.download(
              url,
              savePath,
              onReceiveProgress: onProgress,
              cancelToken: cancelToken,
              deleteOnError: true,
              options: downloadOptions,
            );
            return true;
          } catch (directError) {
            final directCancelled =
                directError is DioException &&
                directError.type == DioExceptionType.cancel;
            commonPrint.log(
              directCancelled
                  ? 'downloadFile cancelled'
                  : 'downloadFile direct fallback $attempt/$retries failed (${directError.runtimeType})',
              logLevel: LogLevel.warning,
            );
            await deletePartial();
            if (directCancelled) return false;
          }
        } else {
          commonPrint.log(
            cancelled
                ? 'downloadFile cancelled'
                : 'downloadFile attempt $attempt/$retries failed (${e.runtimeType})',
            logLevel: LogLevel.warning,
          );
          await deletePartial();
          if (cancelled) return false;
        }
        if (attempt < retries) {
          if (cancelToken?.isCancelled == true) return false;
          if (cancelToken != null) {
            await Future.any<void>([
              Future<void>.delayed(const Duration(seconds: 2)),
              cancelToken.whenCancel.then((_) {}, onError: (_) {}),
            ]);
            if (cancelToken.isCancelled) return false;
          } else {
            await Future.delayed(const Duration(seconds: 2));
          }
        }
      }
    }
    return false;
  }

  Future<MemoryImage?> getImage(String url) async {
    if (url.isEmpty) return null;
    final response = await dio.get<Uint8List>(
      url,
      options: Options(responseType: ResponseType.bytes),
    );
    final data = response.data;
    if (data == null) return null;
    return MemoryImage(data);
  }

  String? _activeSubscribeToken() {
    try {
      final ref = globalState.rootRef;
      final subToken = ref.read(authProvider).subscribeInfo?.effectiveToken;
      if (subToken != null && subToken.isNotEmpty) return subToken;
      final profileUrl = ref.read(currentProfileProvider)?.url;
      if (profileUrl != null && profileUrl.isNotEmpty) {
        return XboardSubscribeInfo.extractToken(profileUrl);
      }
    } catch (_) {
      // Tests or pre-init states may not have container ready.
    }
    return null;
  }

  /// Fetches plain-text content from [url] (e.g. release `SHA256SUMS`), falling
  /// back from the configured proxy client to [_directDio] on proxy failure.
  Future<String?> fetchTextUrl(String url) async {
    final options = Options(
      responseType: ResponseType.plain,
      sendTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      validateStatus: (status) => status == 200,
    );
    final wasProxied = _isProxiedUrl(url);
    try {
      final response = await dio.get<String>(url, options: options);
      return response.data;
    } catch (e) {
      if (e is DioException && shouldRetryDirect(e, wasProxied: wasProxied)) {
        try {
          final response = await _directDio.get<String>(url, options: options);
          return response.data;
        } catch (directError) {
          commonPrint.log(
            'fetchTextUrl direct fallback failed: $directError',
            logLevel: LogLevel.warning,
          );
          return null;
        }
      }
      commonPrint.log('fetchTextUrl failed: $e', logLevel: LogLevel.warning);
      return null;
    }
  }

  bool _isGithubRateLimited(Response<dynamic> response) {
    final status = response.statusCode;
    if (status == 429) return true;
    if (status != 403) return false;
    if (response.headers.value('x-ratelimit-remaining') == '0') return true;
    if (response.headers.value('retry-after') != null) return true;
    final bodyText = response.data?.toString().toLowerCase() ?? '';
    return bodyText.contains('rate limit');
  }

  @visibleForTesting
  static Map<String, dynamic>? buildXboardUpdatePayload(
    XboardAppVersion appVersion, {
    required String currentVersion,
    bool? isWindows,
    bool? isMacOS,
    bool? isAndroid,
    bool? isLinux,
  }) {
    final platformInfo = appVersion.forCurrentPlatform(
      isWindows: isWindows,
      isMacOS: isMacOS,
      isAndroid: isAndroid,
      isLinux: isLinux,
    );
    if (platformInfo == null) return null;
    final cleanRemote = platformInfo.version.trim().replaceFirst(
      RegExp(r'^[vV]'),
      '',
    );
    if (cleanRemote.isEmpty) return null;
    try {
      if (utils.compareVersions(cleanRemote, currentVersion) <= 0) {
        return null;
      }
    } on FormatException {
      return null;
    }
    return <String, dynamic>{
      'tag_name': 'v$cleanRemote',
      'body': '',
      if (platformInfo.downloadUrl != null)
        'html_url': platformInfo.downloadUrl,
      // Intentionally omit executable assets when digest is unavailable so the
      // updater opens the download link safely instead of launching unhashed binaries.
      'assets': const <Map<String, dynamic>>[],
    };
  }

  /// Fetches the newest release, or null when this build is already it.
  ///
  /// Throws when the check could not be *made*. Falls back across proxy vs
  /// direct routes and Xboard's `/client/app/getVersion` when GitHub is
  /// rate-limited or blocked on the current exit IP.
  Future<Map<String, dynamic>?> checkForUpdate() async {
    if (!usesDesktopUpdater) return null;
    const githubUrl =
        'https://api.github.com/repos/$repository/releases/latest';
    final githubOptions = Options(
      responseType: ResponseType.json,
      sendTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        if (_cachedGithubEtag != null && _cachedGithubRelease != null)
          'If-None-Match': _cachedGithubEtag!,
      },
      validateStatus: (_) => true,
    );

    Future<Response<dynamic>> fetchGithub(Dio client) =>
        client.get(githubUrl, options: githubOptions);

    Response<dynamic>? response;
    String? githubFailure;
    final wasProxied = _isProxiedUrl(githubUrl);

    try {
      response = await fetchGithub(dio);
      if (_isGithubRateLimited(response) && wasProxied) {
        commonPrint.log(
          'checkForUpdate hit GitHub rate limit via proxy, retrying direct',
          logLevel: LogLevel.warning,
        );
        try {
          response = await fetchGithub(_directDio);
        } catch (_) {}
      }
    } catch (e) {
      if (e is DioException && shouldRetryDirect(e, wasProxied: wasProxied)) {
        commonPrint.log(
          'checkForUpdate failed through proxy (${e.type.name}), retrying direct',
          logLevel: LogLevel.warning,
        );
        try {
          response = await fetchGithub(_directDio);
        } catch (directError) {
          githubFailure = describeNetworkError(
            directError is DioException
                ? directError.error ?? directError
                : directError,
          );
        }
      } else {
        githubFailure = describeNetworkError(
          e is DioException ? e.error ?? e : e,
        );
      }
    }

    if (response != null) {
      final status = response.statusCode;
      Map<String, dynamic>? releaseData;
      if (status == 304 && _cachedGithubRelease != null) {
        releaseData = _cachedGithubRelease;
      } else if (status == 200) {
        final data = response.data;
        if (data is! Map<String, dynamic>) {
          githubFailure = 'GitHub returned an unexpected response';
        } else {
          final remoteVersion = data['tag_name'];
          if (remoteVersion is! String || remoteVersion.isEmpty) {
            githubFailure = 'The latest release has no version tag';
          } else {
            final etag = response.headers.value('etag');
            if (etag != null && etag.isNotEmpty) {
              _cachedGithubEtag = etag;
              _cachedGithubRelease = data;
            }
            releaseData = data;
          }
        }
      } else {
        final isRateLimited = _isGithubRateLimited(response);
        githubFailure = isRateLimited
            ? 'GitHub rate limit reached for this IP address. Try again later, '
                  'or disconnect the VPN and retry.'
            : 'GitHub returned HTTP $status';
      }

      if (releaseData != null) {
        final remoteVersion = releaseData['tag_name'];
        if (remoteVersion is String && remoteVersion.isNotEmpty) {
          final version = globalState.packageInfo.version;
          try {
            final hasUpdate = utils.compareVersions(remoteVersion, version) > 0;
            return hasUpdate ? releaseData : null;
          } on FormatException {
            githubFailure = 'Invalid release version tag: $remoteVersion';
          }
        } else {
          githubFailure = 'The latest release has no version tag';
        }
      }
    }

    final token = _activeSubscribeToken();
    if (token != null && token.isNotEmpty) {
      try {
        final appVersion = await xboardApi.getAppVersion(subscribeToken: token);
        if (appVersion != null && appVersion.forCurrentPlatform() != null) {
          final currentVersion = globalState.packageInfo.version;
          final xboardPayload = buildXboardUpdatePayload(
            appVersion,
            currentVersion: currentVersion,
          );
          if (xboardPayload != null) {
            return xboardPayload;
          }
        }
      } catch (e) {
        commonPrint.log(
          'checkForUpdate Xboard fallback failed: $e',
          logLevel: LogLevel.info,
        );
      }
    }

    final reason = githubFailure ?? 'Unable to check for updates';
    commonPrint.log('checkForUpdate: $reason', logLevel: LogLevel.warning);
    throw reason;
  }

  final Map<String, IpInfo Function(Map<String, dynamic>)> _ipInfoSources = {
    'https://ipwho.is': IpInfo.fromIpWhoIsJson,
    if (!system.isAndroid) ...{
      'https://api.myip.com': IpInfo.fromMyIpJson,
      'https://ipapi.co/json': IpInfo.fromIpApiCoJson,
      'https://ident.me/json': IpInfo.fromIdentMeJson,
      'https://api.ip.sb/geoip': IpInfo.fromIpSbJson,
      'https://ipinfo.io/json': IpInfo.fromIpInfoIoJson,
    },
  };

  Future<Result<IpInfo?>> checkIp({CancelToken? cancelToken}) async {
    if (system.isAndroid && !await preferences.hasCurrentVpnNotice()) {
      return Result.success(null);
    }
    var failureCount = 0;
    final token = cancelToken ?? CancelToken();
    final futures = _ipInfoSources.entries.map((source) async {
      final Completer<Result<IpInfo?>> completer = Completer();
      void handleFailRes() {
        if (!completer.isCompleted && failureCount == _ipInfoSources.length) {
          completer.complete(Result.success(null));
        }
      }

      final future = dio
          .get<Map<String, dynamic>>(
            source.key,
            cancelToken: token,
            options: Options(responseType: ResponseType.json),
          )
          .timeout(const Duration(seconds: 10));
      future
          .then((res) {
            if (res.statusCode == HttpStatus.ok && res.data != null) {
              completer.complete(Result.success(source.value(res.data!)));
              return;
            }
            commonPrint.log('checkIp data empty', logLevel: LogLevel.info);
            failureCount++;
            handleFailRes();
          })
          .catchError((e) {
            failureCount++;
            if (e is DioException && e.type == DioExceptionType.cancel) {
              completer.complete(Result.error('cancelled'));
              return;
            }
            commonPrint.log('checkIp error $e', logLevel: LogLevel.warning);
            handleFailRes();
          });
      return completer.future;
    });
    final res = await Future.any(futures);
    token.cancel();
    return res;
  }

  /// The privileged helper authenticates callers over a DACL-protected Named
  /// Pipe (`\\.\pipe\LongyunVPNHelper`) using the core SHA256 baked into both
  /// binaries (`CORE_SHA256` / `TOKEN`). Debug builds skip token/path checks so
  /// `flutter run` against a dev helper keeps working.
  Future<bool> pingHelper() async {
    if (kDebugMode) return true;
    try {
      final resp = await HelperPipeClient.call(
        action: 'ping',
        token: globalState.coreSHA256,
      );
      return resp != null && resp.ok && resp.data.trim() == 'ok';
    } catch (_) {
      return false;
    }
  }

  Future<HelperPipeResponse?> startCoreByHelperResult(String arg) async {
    try {
      return await HelperPipeClient.call(
        action: 'start',
        token: globalState.coreSHA256,
        arg: arg,
      );
    } catch (_) {
      return null;
    }
  }

  Future<bool> startCoreByHelper(String arg) async {
    final resp = await startCoreByHelperResult(arg);
    return resp != null && resp.ok && resp.data.isEmpty;
  }

  Future<bool> stopCoreByHelper() async {
    try {
      final resp = await HelperPipeClient.call(
        action: 'stop',
        token: globalState.coreSHA256,
      );
      return resp != null && resp.ok && resp.data.isEmpty;
    } catch (_) {
      return false;
    }
  }
}

final request = Request();
