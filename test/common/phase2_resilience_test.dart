import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:longyunvpn/common/preferences.dart';
import 'package:longyunvpn/common/request.dart';
import 'package:longyunvpn/common/xboard.dart';
import 'package:longyunvpn/core/controller.dart';
import 'package:longyunvpn/core/interface.dart';
import 'package:longyunvpn/models/clash_config.dart';
import 'package:longyunvpn/models/core.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

typedef _AdapterHandler =
    Future<ResponseBody> Function(RequestOptions options);

class _FakeHttpClientAdapter implements HttpClientAdapter {
  final _AdapterHandler handler;

  _FakeHttpClientAdapter(this.handler);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => handler(options);

  @override
  void close({bool force = false}) {}
}

class _MockCoreInterface extends Mock implements CoreHandlerInterface {}

ResponseBody _jsonResponse(
  Map<String, dynamic> body, {
  int statusCode = 200,
}) {
  return ResponseBody.fromString(
    json.encode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    registerFallbackValue(
      const UpdateGeoDataParams(geoType: 'GEOIP', geoName: 'GEOIP.dat'),
    );
  });

  group('XboardApi mirror & proxy failover', () {
    test('falls over across mirrors on transport error and remembers working mirror', () async {
      final api = XboardApi(
        baseUrls: [
          'https://primary.example.com/api/v1',
          'https://mirror.example.com/api/v1',
        ],
      );
      final attemptedUris = <String>[];

      api.httpClientAdapterForTesting = _FakeHttpClientAdapter((options) async {
        final full = options.uri.toString();
        attemptedUris.add(full);
        if (options.uri.host == 'primary.example.com') {
          throw DioException(
            requestOptions: options,
            type: DioExceptionType.connectionError,
            error: const SocketException('Connection timed out'),
          );
        }
        return _jsonResponse({
          'data': {
            'is_email_verify': 0,
            'is_invite_force': 0,
            'email_whitelist_suffix': 0,
            'is_captcha': 0,
          },
        });
      });

      await api.getCommConfig();
      expect(api.activeBaseUrl, 'https://mirror.example.com/api/v1');
      expect(attemptedUris, [
        'https://primary.example.com/api/v1/guest/comm/config',
        'https://mirror.example.com/api/v1/guest/comm/config',
      ]);

      attemptedUris.clear();
      await api.getCommConfig();
      expect(attemptedUris, [
        'https://mirror.example.com/api/v1/guest/comm/config',
      ]);
    });

    test('does not fail over on HTTP 4xx server response', () async {
      final api = XboardApi(
        baseUrls: [
          'https://primary.example.com/api/v1',
          'https://mirror.example.com/api/v1',
        ],
      );
      final hosts = <String>[];

      api.httpClientAdapterForTesting = _FakeHttpClientAdapter((options) async {
        hosts.add(options.uri.host);
        return _jsonResponse({'message': 'Invalid token'}, statusCode: 403);
      });

      await expectLater(
        api.getUserInfo(),
        throwsA(
          isA<XboardApiException>().having((e) => e.statusCode, 'status', 403),
        ),
      );
      expect(hosts, ['primary.example.com']);
    });

    test('retries via proxy adapter when direct fails and proxy is active', () async {
      final api = XboardApi(
        baseUrls: ['https://primary.example.com/api/v1'],
        proxyResolver: (_) => 'PROXY localhost:7890',
      );
      var directCalls = 0;
      var proxyCalls = 0;

      api.httpClientAdapterForTesting = _FakeHttpClientAdapter((options) async {
        directCalls++;
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionTimeout,
        );
      });
      api.proxyHttpClientAdapterForTesting = _FakeHttpClientAdapter((
        options,
      ) async {
        proxyCalls++;
        return _jsonResponse({
          'data': {
            'is_email_verify': 1,
            'is_invite_force': 0,
            'email_whitelist_suffix': ['gmail.com'],
            'is_captcha': 0,
          },
        });
      });

      final cfg = await api.getCommConfig();
      expect(cfg.isEmailVerify, isTrue);
      expect(directCalls, 1);
      expect(proxyCalls, 1);
    });
  });

  group('Xboard update payload & subscribe token extraction', () {
    test('extractToken reads both query and path subscribe formats', () {
      expect(
        XboardSubscribeInfo.extractToken(
          'https://panel.example.com/api/v1/client/subscribe?token=abc123',
        ),
        'abc123',
      );
      expect(
        XboardSubscribeInfo.extractToken('https://panel.example.com/s/xyz789'),
        'xyz789',
      );
    });

    test('buildXboardUpdatePayload returns update map only when newer', () {
      const appVersion = XboardAppVersion(
        windowsVersion: '1.6.0',
        windowsDownloadUrl: 'https://panel.example.com/dl/win.exe',
        androidVersion: '1.5.4',
        androidDownloadUrl: 'https://panel.example.com/dl/app.apk',
      );

      final newer = Request.buildXboardUpdatePayload(
        appVersion,
        currentVersion: '1.5.4',
        isWindows: true,
        isMacOS: false,
        isAndroid: false,
      );
      expect(newer?['tag_name'], 'v1.6.0');
      expect(newer?['html_url'], 'https://panel.example.com/dl/win.exe');
      expect(newer?['assets'], isEmpty);

      final same = Request.buildXboardUpdatePayload(
        appVersion,
        currentVersion: '1.5.4',
        isWindows: false,
        isMacOS: false,
        isAndroid: true,
      );
      expect(same, isNull);
    });

    test('clashDio uses short failover timeout <= 10s', () {
      expect(
        request.clashDioOptions.receiveTimeout,
        lessThanOrEqualTo(const Duration(seconds: 10)),
      );
    });
  });

  group('CoreController Geo versioning & weekly Wi-Fi ETag refresh', () {
    test('initGeo stamps bundled files and refreshes when app version & bytes change', () async {
      final tempDir = await Directory.systemTemp.createTemp('longyun_geo_');
      addTearDown(() => tempDir.delete(recursive: true));

      var assetRevision = 1;
      var loaderCalls = 0;

      Future<ByteData> loadMockAsset(String key) async {
        loaderCalls++;
        final payload = utf8.encode('$key-rev-$assetRevision');
        return ByteData.sublistView(Uint8List.fromList(payload));
      }

      await CoreController.initGeo(
        homePathOverride: tempDir.path,
        loadAsset: loadMockAsset,
        bundledVersion: '1.5.4',
      );
      expect(loaderCalls, 4);
      expect(
        await File(p.join(tempDir.path, 'GEOIP.dat')).readAsString(),
        'assets/data/GEOIP.dat-rev-1',
      );

      // Same bundledVersion hits manifest fast path with zero asset loads.
      loaderCalls = 0;
      await CoreController.initGeo(
        homePathOverride: tempDir.path,
        loadAsset: loadMockAsset,
        bundledVersion: '1.5.4',
      );
      expect(loaderCalls, 0);

      // Bumped app version with updated asset bytes overwrites stale Geo data.
      assetRevision = 2;
      await CoreController.initGeo(
        homePathOverride: tempDir.path,
        loadAsset: loadMockAsset,
        bundledVersion: '1.5.5',
      );
      expect(loaderCalls, 4);
      expect(
        await File(p.join(tempDir.path, 'GEOIP.dat')).readAsString(),
        'assets/data/GEOIP.dat-rev-2',
      );
    });

    test('maybeAutoUpdateGeoData respects cellular guard, interval, and HTTP 304 ETag', () async {
      SharedPreferences.setMockInitialValues({});
      final tempDir = await Directory.systemTemp.createTemp('longyun_geo_auto_');
      addTearDown(() => tempDir.delete(recursive: true));

      final mock = _MockCoreInterface();
      when(() => mock.completer).thenReturn(Completer()..complete(true));
      when(() => mock.updateGeoData(any())).thenAnswer((_) async => '');
      final controller = CoreController.test(mock);

      final startMs = DateTime.utc(2026, 6, 1).millisecondsSinceEpoch;
      const geoUrl = GeoXUrl();

      // Cellular-only connection never triggers Geo auto-update.
      await controller.maybeAutoUpdateGeoData(
        geoXUrl: geoUrl,
        homePathOverride: tempDir.path,
        now: () => DateTime.fromMillisecondsSinceEpoch(startMs, isUtc: true),
        checkConnectivity: () async => [ConnectivityResult.mobile],
      );
      verifyNever(() => mock.updateGeoData(any()));

      // Wi-Fi connection updates only items whose ETag changed (skip 304).
      await controller.maybeAutoUpdateGeoData(
        geoXUrl: geoUrl,
        homePathOverride: tempDir.path,
        now: () => DateTime.fromMillisecondsSinceEpoch(startMs, isUtc: true),
        checkConnectivity: () async => [ConnectivityResult.wifi],
        checkRemoteEtag: (url, currentEtag) async {
          if (url == geoUrl.geoip) {
            return (shouldDownload: true, etag: '"geoip-v2"');
          }
          return (shouldDownload: false, etag: currentEtag);
        },
      );
      verify(
        () => mock.updateGeoData(
          const UpdateGeoDataParams(geoType: 'GEOIP', geoName: 'GEOIP.dat'),
        ),
      ).called(1);
      verifyNoMoreInteractions(mock);
      expect(await preferences.getLastGeoAutoUpdateMs(), startMs);

      final manifest = json.decode(
        await File(p.join(tempDir.path, 'geo_manifest.json')).readAsString(),
      ) as Map<String, dynamic>;
      expect((manifest['GEOIP.dat'] as Map)['etag'], '"geoip-v2"');

      // Re-running before 7 days elapses does nothing.
      await controller.maybeAutoUpdateGeoData(
        geoXUrl: geoUrl,
        homePathOverride: tempDir.path,
        now: () => DateTime.fromMillisecondsSinceEpoch(
          startMs + const Duration(days: 3).inMilliseconds,
          isUtc: true,
        ),
        checkConnectivity: () async => [ConnectivityResult.wifi],
      );
      verifyNoMoreInteractions(mock);
    });
  });
}
