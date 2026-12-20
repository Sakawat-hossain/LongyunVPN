import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/common/theme.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/models/models.dart';
import 'package:longyunvpn/providers/app.dart';
import 'package:longyunvpn/providers/auth.dart';
import 'package:longyunvpn/providers/database.dart';
import 'package:longyunvpn/state.dart';
import 'package:longyunvpn/views/in_app_browser.dart';
import 'package:longyunvpn/widgets/donut_chart.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef _AdapterHandler =
    Future<ResponseBody> Function(RequestOptions options);

class _FakeAdapter implements HttpClientAdapter {
  _AdapterHandler handler;

  _FakeAdapter(this.handler);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => handler(options);

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonBody(Object body, {int statusCode = 200}) =>
    ResponseBody.fromString(
      json.encode(body),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

Future<void> _resetStorage({
  Map<String, String> secure = const {},
  Map<String, Object> prefs = const {},
}) async {
  FlutterSecureStorage.setMockInitialValues(Map<String, String>.from(secure));
  SharedPreferences.setMockInitialValues(Map<String, Object>.from(prefs));
  await preferences.sharedPreferencesCompleter.future;
  preferences.sharedPreferencesCompleter = Completer<SharedPreferences?>()
    ..complete(await SharedPreferences.getInstance());
}

Future<AuthState> _waitResolved(ProviderContainer container) async {
  final current = container.read(authProvider);
  if (current.status != AuthStatus.unknown) return current;
  final completer = Completer<AuthState>();
  final sub = container.listen<AuthState>(authProvider, (_, next) {
    if (next.status != AuthStatus.unknown && !completer.isCompleted) {
      completer.complete(next);
    }
  });
  try {
    return await completer.future.timeout(const Duration(seconds: 5));
  } finally {
    sub.close();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late HttpClientAdapter originalAdapter;

  setUp(() {
    originalAdapter = xboardApi.httpClientAdapterForTesting;
    xboardApi.onUnauthorized = null;
    xboardApi.setToken(null);
    globalState.isAttach = false;
  });

  tearDown(() {
    xboardApi.httpClientAdapterForTesting = originalAdapter;
    xboardApi.onUnauthorized = null;
    xboardApi.setToken(null);
  });

  group('H-34 redactSensitiveLog', () {
    test('redacts headers, bearer tokens, query params, /s/ paths, JSON secrets, and PEM keys', () {
      const input =
          'Authorization: Bearer eyJhbGciOiJIUzI1NiJ9.abc.def '
          'url=https://panel.example.com/api/v1/client/subscribe?token=secret123&flag=clash '
          'short=https://panel.example.com/s/AbCdEf123456 '
          'payload={"password":"mypassword","auth_data":"Bearer xyz"} '
          '-----BEGIN PRIVATE KEY-----\nMIIEvQIBADAN\n-----END PRIVATE KEY-----';

      final safe = redactSensitiveLog(input);
      expect(safe, isNot(contains('eyJhbGciOiJIUzI1NiJ9')));
      expect(safe, isNot(contains('secret123')));
      expect(safe, isNot(contains('AbCdEf123456')));
      expect(safe, isNot(contains('mypassword')));
      expect(safe, isNot(contains('Bearer xyz')));
      expect(safe, isNot(contains('MIIEvQIBADAN')));
      expect(safe, contains('[REDACTED]'));
      expect(safe, contains('[REDACTED PRIVATE KEY]'));
      expect(safe, contains('flag=clash'));
    });
  });

  group('C-19 Secure storage snapshots & WebDAV password', () {
    test('stores snapshots in secure storage and migrates legacy SharedPreferences', () async {
      final user = XboardUserInfo(
        email: 'legacy@example.com',
        balance: 50,
        transferEnable: 1000,
        planId: 1,
      );
      final sub = XboardSubscribeInfo(
        subscribeUrl: 'https://panel.example.com/s/tok123456',
        u: 1,
        d: 2,
        transferEnable: 1000,
      );

      await _resetStorage(
        prefs: {
          'xboardUserSnapshot': json.encode(user.toJson()),
          'xboardSubscribeSnapshot': json.encode(sub.toJson()),
        },
      );

      final loadedUser = await preferences.getXboardUserSnapshot();
      final loadedSub = await preferences.getXboardSubscribeSnapshot();
      expect(loadedUser?.email, 'legacy@example.com');
      expect(loadedSub?.subscribeUrl, 'https://panel.example.com/s/tok123456');

      final sp = await SharedPreferences.getInstance();
      expect(sp.getString('xboardUserSnapshot'), isNull);
      expect(sp.getString('xboardSubscribeSnapshot'), isNull);

      await preferences.clearXboardSessionSnapshots();
      expect(await preferences.getXboardUserSnapshot(), isNull);
      expect(await preferences.getXboardSubscribeSnapshot(), isNull);
    });

    test('saveConfig strips DAVProps.password from plaintext SharedPreferences', () async {
      await _resetStorage();
      const config = Config(
        themeProps: ThemeProps(),
        davProps: DAVProps(
          uri: 'https://dav.example.com',
          user: 'alice',
          password: 'super-secret-dav-password',
        ),
      );

      await preferences.saveConfig(config);

      final sp = await SharedPreferences.getInstance();
      final rawJson = sp.getString(configKey) ?? '';
      expect(rawJson, isNot(contains('super-secret-dav-password')));
      expect(await preferences.getDavPassword(), 'super-secret-dav-password');

      final loadedMap = await preferences.getConfigMap();
      final loadedConfig = Config.fromJson(loadedMap!);
      expect(loadedConfig.davProps?.password, 'super-secret-dav-password');
    });

    test('getConfigMap migrates legacy plaintext DAV password into secure storage', () async {
      await _resetStorage(
        prefs: {
          configKey: json.encode(
            const Config(
              themeProps: ThemeProps(),
              davProps: DAVProps(
                uri: 'https://dav.example.com',
                user: 'bob',
                password: 'legacy-dav-password',
              ),
            ).toJson(),
          ),
        },
      );

      final map = await preferences.getConfigMap();
      expect(Config.fromJson(map!).davProps?.password, 'legacy-dav-password');
      expect(await preferences.getDavPassword(), 'legacy-dav-password');

      final sp = await SharedPreferences.getInstance();
      expect(sp.getString(configKey), isNot(contains('legacy-dav-password')));
    });
  });

  group('H-36 & M-41 XboardApi failover, unauthorized hook, and safe JSON', () {
    test('login fails over on pre-transmission connectionError', () async {
      final api = XboardApi(
        baseUrls: [
          'https://primary.example.com/api/v1',
          'https://backup.example.com/api/v1',
        ],
      );
      final hosts = <String>[];
      api.httpClientAdapterForTesting = _FakeAdapter((options) async {
        hosts.add(options.uri.host);
        if (options.uri.host == 'primary.example.com') {
          throw DioException.connectionError(
            requestOptions: options,
            reason: 'unreachable',
          );
        }
        return _jsonBody({
          'data': {'auth_data': 'Bearer ok-token'},
        });
      });

      final token = await api.login('u@example.com', 'pass1234');
      expect(token, 'Bearer ok-token');
      expect(hosts, ['primary.example.com', 'backup.example.com']);
    });

    test('login does not fail over on receiveTimeout and marks ambiguous write', () async {
      final api = XboardApi(
        baseUrls: [
          'https://primary.example.com/api/v1',
          'https://backup.example.com/api/v1',
        ],
      );
      final hosts = <String>[];
      api.httpClientAdapterForTesting = _FakeAdapter((options) async {
        hosts.add(options.uri.host);
        throw DioException.receiveTimeout(
          timeout: const Duration(seconds: 15),
          requestOptions: options,
        );
      });

      await expectLater(
        api.login('u@example.com', 'pass1234'),
        throwsA(
          isA<XboardApiException>().having(
            (e) => e.isAmbiguousWrite,
            'isAmbiguousWrite',
            isTrue,
          ),
        ),
      );
      expect(hosts, ['primary.example.com']);
    });

    test('triggers onUnauthorized on 401 for authenticated non-auth endpoint only', () async {
      final api = XboardApi(baseUrls: ['https://panel.example.com/api/v1']);
      var calls = 0;
      api.onUnauthorized = () async {
        calls++;
      };
      api.setToken('Bearer live-token');
      api.httpClientAdapterForTesting = _FakeAdapter((options) async {
        return _jsonBody({'message': 'Unauthorized'}, statusCode: 401);
      });

      await expectLater(
        api.login('u@example.com', 'bad'),
        throwsA(isA<XboardApiException>()),
      );
      await Future<void>.delayed(Duration.zero);
      expect(calls, 0);

      await expectLater(
        api.getUserInfo(),
        throwsA(isA<XboardApiException>()),
      );
      await Future<void>.delayed(Duration.zero);
      expect(calls, 1);
    });

    test('safe JSON parsing rejects malformed map responses with XboardApiException and tolerates malformed lists', () async {
      final api = XboardApi(baseUrls: ['https://panel.example.com/api/v1']);
      api.httpClientAdapterForTesting = _FakeAdapter((options) async {
        if (options.path.contains('/user/info')) {
          return _jsonBody({'data': 'not-a-map'});
        }
        return _jsonBody({'data': 'not-a-list'});
      });

      await expectLater(
        api.getUserInfo(),
        throwsA(isA<XboardApiException>()),
      );
      expect(await api.getOrders(), isEmpty);
      expect(await api.getNotices(), isEmpty);
    });
  });

  group('H-37 & C-16 AuthNotifier atomic login, remember flag, refresh bool, and logout teardown', () {
    test('login rolls back token and does not persist when getUserInfo fails', () async {
      await _resetStorage();
      xboardApi.httpClientAdapterForTesting = _FakeAdapter((options) async {
        if (options.path.contains('/passport/auth/login')) {
          return _jsonBody({
            'data': {'auth_data': 'Bearer temp-token'},
          });
        }
        return _jsonBody({'message': 'Server Error'}, statusCode: 500);
      });

      final container = ProviderContainer();
      addTearDown(container.dispose);
      await _waitResolved(container);

      final ok = await container
          .read(authProvider.notifier)
          .login('a@b.com', 'secret123', remember: true);

      expect(ok, isFalse);
      expect(await preferences.getXboardToken(), isNull);
      expect(container.read(authProvider).status, AuthStatus.loggedOut);
    });

    test('remember=false prevents refresh from writing snapshots to disk and logout clears runtime providers', () async {
      await _resetStorage();
      final expiry =
          DateTime.now().add(const Duration(days: 30)).millisecondsSinceEpoch ~/
          1000;
      xboardApi.httpClientAdapterForTesting = _FakeAdapter((options) async {
        if (options.path.contains('/passport/auth/login')) {
          return _jsonBody({
            'data': {'auth_data': 'Bearer session-token'},
          });
        }
        if (options.path.contains('/user/info')) {
          return _jsonBody({
            'data': {
              'email': 'temp@example.com',
              'balance': 0,
              'transfer_enable': 1000,
              'plan_id': 1,
              'expired_at': expiry,
            },
          });
        }
        if (options.path.contains('/user/getSubscribe')) {
          return _jsonBody({
            'data': {
              'subscribe_url': 'https://panel.example.com/s/abcdef1234',
              'u': 0,
              'd': 0,
              'transfer_enable': 1000,
              'expired_at': expiry,
            },
          });
        }
        return _jsonBody({'data': const []});
      });

      final container = ProviderContainer(
        overrides: [
          profilesStreamProvider.overrideWith(
            (_) => Stream.value(const <Profile>[]),
          ),
        ],
      );
      addTearDown(container.dispose);
      await _waitResolved(container);

      final loggedIn = await container
          .read(authProvider.notifier)
          .login('temp@example.com', 'secret123', remember: false);
      expect(loggedIn, isTrue);

      final refreshed = await container.read(authProvider.notifier).refresh();
      expect(refreshed, isTrue);
      expect(await preferences.getXboardToken(), isNull);
      expect(await preferences.getXboardUserSnapshot(), isNull);
      expect(await preferences.getXboardSubscribeSnapshot(), isNull);

      container.read(groupsProvider.notifier).value = [
        const Group(type: GroupType.Selector, name: 'Proxy', all: []),
      ];
      container.read(delayDataSourceProvider.notifier).value = {
        'url': {'node': 123},
      };
      container
          .read(currentPageLabelProvider.notifier)
          .toPage(PageLabel.settings);

      await container.read(authProvider.notifier).logout();
      expect(container.read(authProvider).status, AuthStatus.loggedOut);
      expect(container.read(groupsProvider), isEmpty);
      expect(container.read(delayDataSourceProvider), isEmpty);
      expect(container.read(currentPageLabelProvider), PageLabel.dashboard);
    });
  });

  group('H-39 InAppBrowser payment scheme allowlist & mirror return URLs', () {
    test('allows known payment schemes and blocks dangerous schemes', () {
      for (final s in ['alipays', 'alipay', 'weixin', 'stripe', 'paypal']) {
        expect(isAllowedExternalPaymentScheme(s), isTrue, reason: s);
      }
      for (final s in ['file', 'javascript', 'data', 'blob', 'content', 'tel', 'mailto']) {
        expect(isAllowedExternalPaymentScheme(s), isFalse, reason: s);
      }
    });

    test('isPanelReturnUri matches primary and mirror hosts', () {
      expect(
        isPanelReturnUri(
          Uri.parse('https://mirror.example.com/#/order?trade_no=123'),
          baseUrls: [
            'https://primary.example.com/api/v1',
            'https://mirror.example.com/api/v1',
          ],
          panelUrl: 'https://primary.example.com',
        ),
        isTrue,
      );
      expect(
        isPanelReturnUri(
          Uri.parse('https://evil.example.com/#/order?trade_no=123'),
          baseUrls: ['https://primary.example.com/api/v1'],
          panelUrl: 'https://primary.example.com',
        ),
        isFalse,
      );
    });
  });

  group('M-42 Seen notices persistence', () {
    test('marks notices seen and filters unread count', () async {
      await _resetStorage();
      await preferences.markNoticesSeen([1, 2, 3]);
      final seen = await preferences.getSeenNoticeIds();
      expect(seen, {1, 2, 3});
      await preferences.clearSeenNoticeIds();
      expect(await preferences.getSeenNoticeIds(), isEmpty);
    });
  });

  group('L-04 Edge-case formatting & DonutChartPainter safety', () {
    test('getTimeText clamps null and negative durations to 00:00:00', () {
      expect(utils.getTimeText(null), '00:00:00');
      expect(utils.getTimeText(0), '00:00:00');
      expect(utils.getTimeText(-5000), '00:00:00');
    });

    test('traffic and shortTraffic safely handle NaN, Infinity, and negative values', () {
      for (final bad in <num>[double.nan, double.infinity, -100, 0]) {
        expect(bad.traffic.value, '0');
        expect(bad.traffic.unit, 'B');
        expect(bad.shortTraffic.value, '0');
        expect(bad.shortTraffic.unit, ' B');
      }
    });

    testWidgets('DonutChartPainter does not throw or NaN on tiny sizes', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              globalState.theme = CommonTheme.of(context, 1.0);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      final recorder = PictureRecorder();
      final canvas = Canvas(recorder);
      const data = [
        DonutChartData(value: 10, color: Color(0xFFFF0000)),
        DonutChartData(value: 20, color: Color(0xFF00FF00)),
      ];
      final painter = DonutChartPainter(data, data, 1.0);
      expect(() => painter.paint(canvas, const Size(4, 4)), returnsNormally);
      expect(() => painter.paint(canvas, const Size(12, 12)), returnsNormally);
      recorder.endRecording().dispose();
    });
  });
}
