import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:longyunvpn/common/preferences.dart';
import 'package:longyunvpn/common/xboard.dart';
import 'package:longyunvpn/providers/auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef _AdapterHandler =
    Future<ResponseBody> Function(RequestOptions options);

class _FakeHttpClientAdapter implements HttpClientAdapter {
  _AdapterHandler handler;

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

Future<AuthState> _waitForResolvedAuth(
  ProviderContainer container, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  final current = container.read(authProvider);
  if (current.status != AuthStatus.unknown) return current;
  final completer = Completer<AuthState>();
  final sub = container.listen<AuthState>(authProvider, (_, next) {
    if (next.status != AuthStatus.unknown && !completer.isCompleted) {
      completer.complete(next);
    }
  });
  try {
    return await completer.future.timeout(timeout);
  } finally {
    sub.close();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late HttpClientAdapter originalAdapter;

  final cachedUser = XboardUserInfo(
    email: 'cached@example.com',
    balance: 100,
    transferEnable: 10240,
    expiredAt:
        DateTime.now().add(const Duration(days: 30)).millisecondsSinceEpoch ~/
        1000,
    planId: 2,
  );
  final cachedSubscribe = XboardSubscribeInfo(
    subscribeUrl: 'https://sub.example.com/cached-token',
    u: 10,
    d: 20,
    transferEnable: 10240,
    expiredAt: cachedUser.expiredAt,
    deviceLimit: 3,
  );

  setUp(() {
    originalAdapter = xboardApi.httpClientAdapterForTesting;
  });

  tearDown(() {
    xboardApi.httpClientAdapterForTesting = originalAdapter;
    xboardApi.setToken(null);
  });

  Future<void> initStorage({
    String? token,
    XboardUserInfo? userSnapshot,
    XboardSubscribeInfo? subscribeSnapshot,
  }) async {
    FlutterSecureStorage.setMockInitialValues({'xboardToken': ?token});
    SharedPreferences.setMockInitialValues({
      if (userSnapshot != null)
        'xboardUserSnapshot': json.encode(userSnapshot.toJson()),
      if (subscribeSnapshot != null)
        'xboardSubscribeSnapshot': json.encode(subscribeSnapshot.toJson()),
    });
    await preferences.sharedPreferencesCompleter.future;
    preferences.sharedPreferencesCompleter = Completer<SharedPreferences?>()
      ..complete(await SharedPreferences.getInstance());
  }

  group('AuthNotifier offline fallback and snapshot handling (1A.7)', () {
    test(
      'enters offline loggedIn state with cached snapshots on network failure',
      () async {
        await initStorage(
          token: 'saved-jwt',
          userSnapshot: cachedUser,
          subscribeSnapshot: cachedSubscribe,
        );
        xboardApi.httpClientAdapterForTesting = _FakeHttpClientAdapter((
          options,
        ) async {
          throw DioException.connectionError(
            requestOptions: options,
            reason: 'No internet connectivity',
          );
        });

        final container = ProviderContainer();
        addTearDown(container.dispose);

        container.read(authProvider);
        final resolved = await _waitForResolvedAuth(container);

        expect(resolved.status, AuthStatus.loggedIn);
        expect(resolved.isOffline, isTrue);
        expect(resolved.email, 'cached@example.com');
        expect(resolved.userInfo?.planId, 2);
        expect(
          resolved.subscribeInfo?.subscribeUrl,
          'https://sub.example.com/cached-token',
        );
        expect(resolved.error, isNotNull);
        expect(await preferences.getXboardToken(), 'saved-jwt');
        expect(await preferences.getXboardUserSnapshot(), isNotNull);
      },
    );

    test(
      'clears token and snapshots when restore receives 401 auth failure',
      () async {
        await initStorage(
          token: 'revoked-jwt',
          userSnapshot: cachedUser,
          subscribeSnapshot: cachedSubscribe,
        );
        xboardApi.httpClientAdapterForTesting = _FakeHttpClientAdapter((
          options,
        ) async {
          return _jsonResponse({'message': 'Unauthorized'}, statusCode: 401);
        });

        final container = ProviderContainer();
        addTearDown(container.dispose);

        container.read(authProvider);
        final resolved = await _waitForResolvedAuth(container);

        expect(resolved.status, AuthStatus.loggedOut);
        expect(await preferences.getXboardToken(), isNull);
        expect(await preferences.getXboardUserSnapshot(), isNull);
        expect(await preferences.getXboardSubscribeSnapshot(), isNull);
      },
    );

    test(
      'clears offline flag and updates snapshots when refresh succeeds later',
      () async {
        await initStorage(
          token: 'saved-jwt',
          userSnapshot: cachedUser,
          subscribeSnapshot: cachedSubscribe,
        );
        var online = false;
        xboardApi.httpClientAdapterForTesting = _FakeHttpClientAdapter((
          options,
        ) async {
          if (!online) {
            throw DioException.connectionError(
              requestOptions: options,
              reason: 'Offline',
            );
          }
          if (options.path.contains('/user/info')) {
            return _jsonResponse({
              'data': {
                'email': 'fresh@example.com',
                'balance': 250,
                'transfer_enable': 20480,
                'expired_at': cachedUser.expiredAt,
                'plan_id': 5,
              },
            });
          }
          return _jsonResponse({
            'data': {
              'subscribe_url': 'https://sub.example.com/fresh-token',
              'u': 50,
              'd': 60,
              'transfer_enable': 20480,
              'expired_at': cachedUser.expiredAt,
            },
          });
        });

        final container = ProviderContainer();
        addTearDown(container.dispose);

        container.read(authProvider);
        final offlineState = await _waitForResolvedAuth(container);
        expect(offlineState.isOffline, isTrue);

        online = true;
        await container.read(authProvider.notifier).refresh();
        final onlineState = container.read(authProvider);

        expect(onlineState.status, AuthStatus.loggedIn);
        expect(onlineState.isOffline, isFalse);
        expect(onlineState.error, isNull);
        expect(onlineState.email, 'fresh@example.com');
        expect(
          (await preferences.getXboardUserSnapshot())?.email,
          'fresh@example.com',
        );
        expect(
          (await preferences.getXboardSubscribeSnapshot())?.subscribeUrl,
          'https://sub.example.com/fresh-token',
        );
      },
    );

    test(
      'logs out and clears snapshots when mid-session refresh receives 401',
      () async {
        await initStorage(
          token: 'valid-then-revoked',
          userSnapshot: cachedUser,
          subscribeSnapshot: cachedSubscribe,
        );
        var failWith401 = false;
        xboardApi.httpClientAdapterForTesting = _FakeHttpClientAdapter((
          options,
        ) async {
          if (failWith401) {
            return _jsonResponse({'message': 'Token expired'}, statusCode: 401);
          }
          if (options.path.contains('/user/info')) {
            return _jsonResponse({'data': cachedUser.toJson()});
          }
          return _jsonResponse({'data': cachedSubscribe.toJson()});
        });

        final container = ProviderContainer();
        addTearDown(container.dispose);

        container.read(authProvider);
        final loggedIn = await _waitForResolvedAuth(container);
        expect(loggedIn.status, AuthStatus.loggedIn);

        failWith401 = true;
        await container.read(authProvider.notifier).refresh();
        final afterRefresh = container.read(authProvider);

        expect(afterRefresh.status, AuthStatus.loggedOut);
        expect(await preferences.getXboardToken(), isNull);
        expect(await preferences.getXboardUserSnapshot(), isNull);
        expect(await preferences.getXboardSubscribeSnapshot(), isNull);
      },
    );
  });
}
