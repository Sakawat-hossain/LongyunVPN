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
import 'package:longyunvpn/providers/premium.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAdapter implements HttpClientAdapter {
  final FutureOr<ResponseBody> Function(RequestOptions) reply;
  _FakeAdapter(this.reply);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? bytes,
    Future<void>? cancel,
  ) async => await reply(options);

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonReply(Object body, [int status = 200]) =>
    ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

Future<void> _initMockStorage({String? token, String? pendingTradeNo}) async {
  FlutterSecureStorage.setMockInitialValues({'xboardToken': ?token});
  SharedPreferences.setMockInitialValues({
    'xboardPendingTradeNo': ?pendingTradeNo,
  });
  await preferences.sharedPreferencesCompleter.future;
  preferences.sharedPreferencesCompleter = Completer<SharedPreferences?>()
    ..complete(await SharedPreferences.getInstance());
}

class _ActiveAccount extends AuthNotifier {
  @override
  AuthState build() => AuthState(
    status: AuthStatus.loggedIn,
    userInfo: XboardUserInfo(
      email: 'qa@example.invalid',
      balance: 0,
      transferEnable: 100,
      planId: 1,
    ),
    subscribeInfo: XboardSubscribeInfo(subscribeUrl: '', transferEnable: 100),
  );
  @override
  Future<bool> refresh() async => true;
}

class _SignedOut extends AuthNotifier {
  @override
  AuthState build() => const AuthState(status: AuthStatus.loggedOut);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'a completed order with a missing profile link remains retryable',
    () async {
      await _initMockStorage(pendingTradeNo: 'paid');
      final c = ProviderContainer(
        overrides: [authProvider.overrideWith(_ActiveAccount.new)],
      );
      addTearDown(c.dispose);
      xboardApi.httpClientAdapterForTesting = _FakeAdapter(
        (request) =>
            _jsonReply({'data': request.path.endsWith('/check') ? 3 : []}),
      );
      final orders = c.read(premiumProvider.notifier);
      await orders.restorePendingOrder();
      expect(await orders.verifyPendingOrder(), PendingOrderResult.activated);
      final state = c.read(premiumProvider);
      expect(state.isSyncingAccess, isFalse);
      expect(state.accessSyncFailed, isTrue);
      expect(state.pendingTradeNo, 'paid');
    },
  );

  test(
    'an order still processing wins over an unrelated unpaid order',
    () async {
      await _initMockStorage(pendingTradeNo: 'selected');
      final c = ProviderContainer();
      addTearDown(c.dispose);
      xboardApi.httpClientAdapterForTesting = _FakeAdapter(
        (_) => _jsonReply({
          'data': [
            {'trade_no': 'different', 'status': 0},
            {'trade_no': 'selected', 'status': 1},
          ],
        }),
      );
      await c.read(premiumProvider.notifier).loadOrders();
      expect(c.read(premiumProvider).pendingTradeNo, 'selected');
    },
  );

  test(
    'a delayed order list cannot erase the order being checked out',
    () async {
      await _initMockStorage();
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final history = Completer<ResponseBody>();
      final requested = Completer<void>();
      xboardApi.httpClientAdapterForTesting = _FakeAdapter((req) {
        if (req.path.endsWith('/fetch')) {
          requested.complete();
          return history.future;
        }
        return _jsonReply({'message': 'checkout unavailable'}, 400);
      });
      final orders = c.read(premiumProvider.notifier);
      final pending = orders.loadOrders();
      await requested.future;
      await expectLater(
        orders.checkoutExisting(tradeNo: 'new', methodId: 1),
        throwsA(isA<XboardApiException>()),
      );
      history.complete(_jsonReply({'data': []}));
      await pending;
      expect(c.read(premiumProvider).ordersLoading, isFalse);
      expect(c.read(premiumProvider).pendingTradeNo, 'new');
      expect(await preferences.getXboardPendingTradeNo(), 'new');
    },
  );

  test('a late registration cannot sign back in after logout', () async {
    await _initMockStorage();
    final c = ProviderContainer(
      overrides: [authProvider.overrideWith(_SignedOut.new)],
    );
    addTearDown(c.dispose);
    final registration = Completer<ResponseBody>();
    final requested = Completer<void>();
    final seen = <String>[];
    xboardApi.httpClientAdapterForTesting = _FakeAdapter((req) {
      seen.add(req.path);
      if (req.path.endsWith('/register')) {
        requested.complete();
        return registration.future;
      }
      return _jsonReply({'message': 'unexpected login'}, 400);
    });
    final auth = c.read(authProvider.notifier);
    final pending = auth.register('qa@example.invalid', 'fake');
    await requested.future;
    await auth.logout();
    registration.complete(_jsonReply({'data': true}));
    expect(await pending, isFalse);
    expect(seen, hasLength(1));
    expect(c.read(authProvider).status, AuthStatus.loggedOut);
  });

  test(
    'checkout cannot be submitted twice while an order is being saved',
    () async {
      await _initMockStorage();
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final saving = Completer<ResponseBody>();
      final requested = Completer<void>();
      var calls = 0;
      xboardApi.httpClientAdapterForTesting = _FakeAdapter((req) {
        calls++;
        if (calls == 1) {
          requested.complete();
          return saving.future;
        }
        return _jsonReply({'message': 'duplicate'}, 400);
      });
      final orders = c.read(premiumProvider.notifier);
      Future<XboardCheckoutResult> submit() =>
          orders.purchase(planId: 1, period: 'month_price', methodId: 1);
      final first = submit();
      await requested.future;
      await expectLater(submit(), throwsA(anything));
      saving.complete(_jsonReply({'message': 'cancelled'}, 400));
      await expectLater(first, throwsA(isA<XboardApiException>()));
      expect(calls, 1);
      expect(c.read(premiumProvider).isPurchasing, isFalse);
    },
  );
  test(
    'a login response received after logout cannot restore the account token',
    () async {
      await _initMockStorage();
      final c = ProviderContainer(
        overrides: [authProvider.overrideWith(_SignedOut.new)],
      );
      addTearDown(c.dispose);
      final requested = Completer<void>();
      final reply = Completer<ResponseBody>();
      final calls = <String>[];
      var retainedHeader = false;
      xboardApi.httpClientAdapterForTesting = _FakeAdapter((req) {
        calls.add(req.path);
        if (req.path.endsWith('/login')) {
          requested.complete();
          return reply.future;
        }
        retainedHeader = req.headers.containsKey('Authorization');
        return _jsonReply({'data': []});
      });
      final auth = c.read(authProvider.notifier);
      final login = auth.login('qa@example.invalid', 'fake');
      await requested.future;
      await auth.logout();
      reply.complete(
        _jsonReply({
          'data': {'auth_data': 'mock-session'},
        }),
      );
      expect(await login, isFalse);
      await xboardApi.getOrders();
      expect(retainedHeader, isFalse);
      expect(calls, hasLength(2));
      expect(c.read(authProvider).status, AuthStatus.loggedOut);
      expect(await preferences.getXboardToken(), isNull);
    },
  );

  test(
    'a late save after logout cannot start checkout or recreate the payment marker',
    () async {
      await _initMockStorage();
      final c = ProviderContainer(
        overrides: [authProvider.overrideWith(_SignedOut.new)],
      );
      addTearDown(c.dispose);
      final requested = Completer<void>();
      final reply = Completer<ResponseBody>();
      var calls = 0;
      xboardApi.httpClientAdapterForTesting = _FakeAdapter((req) {
        calls++;
        if (calls == 1) {
          requested.complete();
          return reply.future;
        }
        return _jsonReply({'message': 'unexpected checkout'}, 400);
      });
      final pending = c
          .read(premiumProvider.notifier)
          .purchase(planId: 1, period: 'month_price', methodId: 1);
      await requested.future;
      await c.read(authProvider.notifier).logout();
      reply.complete(_jsonReply({'data': 'late-order'}));
      await expectLater(pending, throwsA(isA<StateError>()));
      expect(calls, 1);
      expect(c.read(premiumProvider).pendingTradeNo, isNull);
      expect(await preferences.getXboardPendingTradeNo(), isNull);
    },
  );
}
