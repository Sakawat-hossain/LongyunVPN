import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:longyunvpn/common/constant.dart';
import 'package:longyunvpn/common/request.dart';
import 'package:longyunvpn/common/xboard.dart';

const original =
    'https://sub01.longyunvpn.com/baidu/0123456789abcdef0123456789abcdef?flag=clashmeta&filter=a%2Bb';
const backup =
    'https://sub02.solionvpn.com/baidu/0123456789abcdef0123456789abcdef?flag=clashmeta&filter=a%2Bb';

class _Routes implements HttpClientAdapter {
  final List<RequestOptions> calls = [];
  final DioExceptionType? primaryError;
  final int primaryStatus;
  final bool html;
  int mirrorStatus;
  _Routes({
    this.primaryError,
    this.primaryStatus = 200,
    this.html = false,
    this.mirrorStatus = 200,
  });

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? body,
    Future<void>? cancelFuture,
  ) async {
    calls.add(options);
    final primary = options.uri.host == 'admin.jsssbd.com';
    if (primary && primaryError != null) {
      throw DioException(requestOptions: options, type: primaryError!);
    }
    if (primary && html) {
      return ResponseBody.fromString(
        '<!doctype html><html>Access denied</html>',
        primaryStatus,
        headers: {
          'content-type': ['text/html; charset=utf-8'],
        },
      );
    }
    return ResponseBody.fromString(
      '{"data":{"auth_data":"Bearer demo","email":"demo@example.invalid"}}',
      primary ? primaryStatus : mirrorStatus,
      headers: {
        'content-type': ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('default API keeps primary first, optional gateway only once', () {
    final urls = XboardApi().baseUrls;
    expect(urls.first, xboardBaseUrl);
    expect(
      urls.where((url) => url == japanApiUrl).length,
      enableJapanBackup ? 1 : 0,
    );
    expect(XboardApi(baseUrls: ['https://local.invalid/api/v1']).baseUrls, [
      'https://local.invalid/api/v1',
    ]);
  });

  test(
    'sign-in falls back on connection failure, authenticated read follows it',
    () async {
      final routes = _Routes(primaryError: DioExceptionType.connectionTimeout);
      final api = XboardApi()..httpClientAdapterForTesting = routes;
      if (!enableJapanBackup) {
        await expectLater(
          api.login('demo', 'example'),
          throwsA(isA<XboardApiException>()),
        );
        expect(routes.calls, hasLength(1));
        return;
      }
      await api.login('demo', 'example');
      expect((await api.getUserInfo()).email, 'demo@example.invalid');
      expect(routes.calls.map((r) => r.uri.toString()), [
        '$xboardBaseUrl/passport/auth/login',
        '$japanApiUrl/passport/auth/login',
        '$japanApiUrl/user/info',
      ]);
      expect(routes.calls.last.headers['Authorization'], 'Bearer demo');
      expect(routes.calls.last.followRedirects, isFalse);
    },
  );

  for (final status in [502, 503, 504]) {
    test('an account GET retries the other gateway once on $status', () async {
      final routes = _Routes(primaryStatus: status);
      final api = XboardApi(baseUrls: [xboardBaseUrl, japanApiUrl])
        ..httpClientAdapterForTesting = routes
        ..setToken('Bearer demo');
      expect((await api.getUserInfo()).email, 'demo@example.invalid');
      expect(routes.calls.map((r) => r.uri.toString()), [
        '$xboardBaseUrl/user/info',
        '$japanApiUrl/user/info',
      ]);
      expect(api.activeBaseUrl, japanApiUrl);
      expect(routes.calls.last.headers['Authorization'], 'Bearer demo');
    });
  }

  test('both gateways down do not trigger a second proxy pass', () async {
    final routes = _Routes(primaryStatus: 502, mirrorStatus: 504);
    final api =
        XboardApi(
            baseUrls: [xboardBaseUrl, japanApiUrl],
            proxyResolver: (_) => 'PROXY localhost:7890',
          )
          ..httpClientAdapterForTesting = routes
          ..proxyHttpClientAdapterForTesting = routes;
    await expectLater(api.getSubscribe(), throwsA(isA<XboardApiException>()));
    expect(routes.calls, hasLength(2));
  });

  for (final html in [true, false]) {
    test('403 logout depends on an API rejection (html=$html)', () async {
      final routes = _Routes(primaryStatus: 403, html: html);
      var notifications = 0;
      final api = XboardApi()
        ..setToken('Bearer demo')
        ..httpClientAdapterForTesting = routes
        ..onUnauthorized = () async {
          notifications++;
        };
      await expectLater(
        api.getUserInfo(),
        throwsA(
          isA<XboardApiException>()
              .having((e) => e.statusCode, 'status', 403)
              .having((e) => e.isAuthFailure, 'auth failure', !html),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(notifications, html ? 0 : 1);
      expect(routes.calls, hasLength(1));
    });
  }

  test('a TLS handshake failure is never retried directly', () {
    final error = DioException(
      requestOptions: RequestOptions(path: original),
      error: const HandshakeException(),
    );
    expect(Request.shouldRetryDirect(error, wasProxied: true), isFalse);
  });

  for (final failure in [
    _Routes(primaryStatus: 503),
    _Routes(primaryStatus: 403),
    _Routes(primaryStatus: 429),
    _Routes(primaryError: DioExceptionType.sendTimeout),
    _Routes(primaryError: DioExceptionType.receiveTimeout),
    _Routes(primaryError: DioExceptionType.badCertificate),
  ]) {
    test(
      'do not repeat login on ${failure.primaryError ?? failure.primaryStatus}',
      () async {
        final api = XboardApi()..httpClientAdapterForTesting = failure;
        await expectLater(
          api.login('demo', 'example'),
          throwsA(isA<XboardApiException>()),
        );
        expect(failure.calls, hasLength(1));
      },
    );
  }

  test('first successful download needs no fallback', () async {
    final calls = <String>[];
    final result = await Request.withProfileFallback(original, (url) async {
      calls.add(url);
      return 'profile';
    });
    expect(result, 'profile');
    expect(calls, [original]);
  });

  test(
    'reset keeps the path and query exactly, disabled build stops',
    () async {
      final calls = <String>[];
      final result = Request.withProfileFallback(original, (url) async {
        calls.add(url);
        if (url == original) throw const SocketException('reset by peer');
        return 'working';
      });
      if (enableJapanBackup) {
        expect(await result, 'working');
        expect(calls, [original, backup]);
      } else {
        await expectLater(result, throwsA(isA<SocketException>()));
        expect(calls, [original]);
      }
    },
  );

  test('interrupted stream is discarded before the backup starts', () async {
    Stream<Uint8List> stream(String url) async* {
      if (url == original) {
        yield Uint8List.fromList([1, 2]);
        throw const HttpException('Connection closed');
      }
      yield Uint8List.fromList([3, 4]);
    }

    final result = await Request.withProfileFallback(
      original,
      (url) => Request.readProfileBytes(stream(url)),
      enabled: true,
    );
    expect(result, [3, 4]);
  });

  test('at most one mirror download, including on a second timeout', () async {
    final calls = <String>[];
    await expectLater(
      Request.withProfileFallback(original, (url) async {
        calls.add(url);
        throw TimeoutException('stalled');
      }, enabled: true),
      throwsA(isA<TimeoutException>()),
    );
    expect(calls, [original, backup]);
  });

  test(
    'never substitute hosts for foreign, modified or non-TLS URLs',
    () async {
      for (final url in [
        original.replaceFirst('https:', 'http:'),
        original.replaceFirst('.com/', '.com.example.org/'),
        original.replaceFirst('.com/', '.com:8443/'),
        original.replaceFirst('//', '//user@'),
        original.replaceFirst('baidu/', 'other/'),
        original.replaceFirst('baidu/', 'baidu/../'),
        original.replaceFirst('baidu/', 'baidu/%2F'),
        '$original#fragment',
        backup,
      ]) {
        final calls = <String>[];
        await expectLater(
          Request.withProfileFallback(url, (target) async {
            calls.add(target);
            throw const SocketException('no connection');
          }, enabled: true),
          throwsA(isA<SocketException>()),
        );
        expect(calls, [url]);
      }
    },
  );

  test(
    'no second attempt on rejection, invalid content, cancellation or TLS errors',
    () async {
      final opts = RequestOptions(path: original);
      for (final error in [
        const FormatException('too large'),
        const HandshakeException('invalid certificate'),
        DioException(requestOptions: opts, type: DioExceptionType.cancel),
        DioException(
          requestOptions: opts,
          type: DioExceptionType.badCertificate,
        ),
        DioException(requestOptions: opts, error: const HandshakeException()),
        DioException(
          requestOptions: opts,
          type: DioExceptionType.cancel,
          response: Response(requestOptions: opts, statusCode: 503),
        ),
        for (final status in [401, 403, 404, 429])
          DioException.badResponse(
            statusCode: status,
            requestOptions: opts,
            response: Response(requestOptions: opts, statusCode: status),
          ),
      ]) {
        var attempts = 0;
        await expectLater(
          Request.withProfileFallback(original, (url) async {
            attempts++;
            throw error;
          }, enabled: true),
          throwsA(same(error)),
        );
        expect(attempts, 1);
      }
    },
  );
}
