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
import 'package:longyunvpn/views/dashboard/subscription_status.dart';
import 'package:longyunvpn/views/premium.dart';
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

Future<void> _initMockStorage({
  String? token,
  String? pendingTradeNo,
}) async {
  FlutterSecureStorage.setMockInitialValues({'xboardToken': ?token});
  SharedPreferences.setMockInitialValues({
    'xboardPendingTradeNo': ?pendingTradeNo,
  });
  await preferences.sharedPreferencesCompleter.future;
  preferences.sharedPreferencesCompleter = Completer<SharedPreferences?>()
    ..complete(await SharedPreferences.getInstance());
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('v1.5.7 panel contract regression tests', () {
    test('1. Status 4 maps to credited rather than activated', () {
      expect(PremiumNotifier.resultForStatus(4), PendingOrderResult.credited);
      expect(PremiumNotifier.resultForStatus(3), PendingOrderResult.activated);
      expect(PremiumNotifier.resultForStatus(0), PendingOrderResult.unpaid);
      expect(PremiumNotifier.resultForStatus(-1), PendingOrderResult.unknown);
    });

    test(
      '2. Exhausted dated plan is not active for VPN while preserving paid membership',
      () {
        final futureExpiry =
            DateTime.now()
                .add(const Duration(days: 30))
                .millisecondsSinceEpoch ~/
            1000;
        final state = AuthState(
          status: AuthStatus.loggedIn,
          userInfo: XboardUserInfo(
            email: 'test@example.test',
            balance: 0,
            transferEnable: 100,
            planId: 1,
            expiredAt: futureExpiry,
          ),
          subscribeInfo: XboardSubscribeInfo(
            subscribeUrl: 'https://example.invalid/s/demo',
            transferEnable: 100,
            u: 60,
            d: 40,
          ),
        );
        expect(state.hasPaidPlan, isTrue);
        expect(state.isTrafficExhausted, isTrue);
        expect(state.hasActiveSubscription, isFalse);
      },
    );

    test(
      '3. Explicit null account device_limit preserves unlimited and survives cache round-trip',
      () {
        final sub = XboardSubscribeInfo.fromJson({
          'subscribe_url': 'https://example.invalid/s/demo',
          'device_limit': null,
          'plan': {'device_limit': 2},
        });
        expect(sub.hasAccountDeviceLimit, isTrue);
        expect(sub.effectiveDeviceLimit, isNull);

        final cached = XboardSubscribeInfo.fromJson(sub.toJson());
        expect(cached.hasAccountDeviceLimit, isTrue);
        expect(cached.effectiveDeviceLimit, isNull);

        final omitted = XboardSubscribeInfo.fromJson({
          'subscribe_url': 'https://example.invalid/s/demo',
          'plan': {'device_limit': 2},
        });
        expect(omitted.hasAccountDeviceLimit, isFalse);
        expect(omitted.effectiveDeviceLimit, 2);

        final omittedCached = XboardSubscribeInfo.fromJson(omitted.toJson());
        expect(omittedCached.effectiveDeviceLimit, 2);
      },
    );

    test(
      '4. String decimal traffic rates, string fee fields, and mixed numbers parse cleanly',
      () {
        final log = XboardTrafficLog.fromJson({
          'server_rate': '1.00',
          'u': '10',
          'd': '15',
          'record_at': '1800000000',
        });
        expect(log.serverRate, 1.0);
        expect(log.u, 10);
        expect(log.d, 15);
        expect(log.totalBytes, 25);
        expect(log.recordAt, 1800000000);

        final method = XboardPaymentMethod.fromJson({
          'id': '3',
          'name': 'Alipay',
          'handling_fee_fixed': '100',
          'handling_fee_percent': '2.50',
        });
        expect(method.id, 3);
        expect(method.handlingFeeFixed, 100);
        expect(method.handlingFeePercent, 2.5);
      },
    );

    test(
      '5. Checkout only treats explicit (type: -1, data: true) as paid; invalid payloads stay unknown',
      () async {
        final api = XboardApi(
          baseUrls: ['https://example.invalid/api/v1'],
          proxyResolver: (_) => 'DIRECT',
        );

        api.httpClientAdapterForTesting = _FakeAdapter(
          (request) => _jsonReply({'type': 1, 'data': null}),
        );
        final invalidRedirect = await api.checkoutOrder(
          tradeNo: 'demo',
          method: 1,
        );
        expect(invalidRedirect.isPaid, isFalse);
        expect(invalidRedirect.isUrl, isFalse);
        expect(invalidRedirect.isQr, isFalse);
        expect(invalidRedirect.isUnknown, isTrue);

        api.httpClientAdapterForTesting = _FakeAdapter(
          (request) => _jsonReply({'type': -1, 'data': false}),
        );
        final falseBalance = await api.checkoutOrder(
          tradeNo: 'demo',
          method: 1,
        );
        expect(falseBalance.isPaid, isFalse);
        expect(falseBalance.isUnknown, isTrue);

        api.httpClientAdapterForTesting = _FakeAdapter(
          (request) => _jsonReply({'type': -1, 'data': true}),
        );
        final trueBalance = await api.checkoutOrder(tradeNo: 'demo', method: 1);
        expect(trueBalance.isPaid, isTrue);
        expect(trueBalance.isUnknown, isFalse);
      },
    );

    test(
      '6. Side-effecting actions (including GET resetSecurity & invite/save) never auto-retry on timeout; reads still fail over',
      () async {
        Future<void> verifySingleAttemptWrite(
          Future<Object?> Function(XboardApi api) call,
          String expectedMethod,
        ) async {
          final api = XboardApi(
            baseUrls: [
              'https://mirror1.invalid/api/v1',
              'https://mirror2.invalid/api/v1',
            ],
            proxyResolver: (_) => 'PROXY localhost:1',
          );
          final requests = <String>[];
          api.httpClientAdapterForTesting = _FakeAdapter((request) {
            requests.add(request.method);
            throw DioException(
              requestOptions: request,
              type: DioExceptionType.receiveTimeout,
            );
          });
          api.proxyHttpClientAdapterForTesting = _FakeAdapter((request) {
            requests.add('PROXY:${request.method}');
            return _jsonReply({'data': true});
          });

          await expectLater(
            () => call(api),
            throwsA(
              isA<XboardApiException>().having(
                (e) => e.isAmbiguousWrite,
                'isAmbiguousWrite',
                isTrue,
              ),
            ),
          );
          expect(requests, [expectedMethod]);
        }

        await verifySingleAttemptWrite(
          (api) => api.transferCommission(100),
          'POST',
        );
        await verifySingleAttemptWrite(
          (api) => api.resetSubscribeUrl(),
          'GET',
        );
        await verifySingleAttemptWrite(
          (api) => api.createInviteCode(),
          'GET',
        );

        // Safe reads still fail over across mirrors and proxy.
        final readApi = XboardApi(
          baseUrls: [
            'https://mirror1.invalid/api/v1',
            'https://mirror2.invalid/api/v1',
          ],
          proxyResolver: (_) => 'PROXY localhost:1',
        );
        final readAttempts = <String>[];
        readApi.httpClientAdapterForTesting = _FakeAdapter((request) {
          readAttempts.add(request.uri.toString());
          throw DioException.connectionError(
            requestOptions: request,
            reason: 'Blocked',
          );
        });
        readApi.proxyHttpClientAdapterForTesting = _FakeAdapter((request) {
          readAttempts.add('PROXY:${request.uri}');
          return _jsonReply({'data': <dynamic>[]});
        });

        final orders = await readApi.getOrders();
        expect(orders, isEmpty);
        expect(readAttempts.length, 3);
      },
    );

    test(
      '7. Checkout error after order save preserves pendingTradeNo and recovers across restart',
      () async {
        await _initMockStorage();
        final original = xboardApi.httpClientAdapterForTesting;
        addTearDown(() => xboardApi.httpClientAdapterForTesting = original);

        final container = ProviderContainer();
        addTearDown(container.dispose);

        final seen = <String>[];
        xboardApi.httpClientAdapterForTesting = _FakeAdapter((request) {
          seen.add(request.path);
          if (request.path.endsWith('/save')) {
            return _jsonReply({'data': 'demo-order'});
          }
          return _jsonReply({'message': 'test checkout unavailable'}, 503);
        });

        await expectLater(
          container
              .read(premiumProvider.notifier)
              .purchase(planId: 1, period: 'month_price', methodId: 1),
          throwsA(isA<XboardApiException>()),
        );
        expect(seen.length, 2);
        expect(container.read(premiumProvider).pendingTradeNo, 'demo-order');
        await Future<void>.delayed(Duration.zero);
        expect(await preferences.getXboardPendingTradeNo(), 'demo-order');

        // Simulate app restart with persisted pendingTradeNo recovered before
        // order list finishes (or if order fetch fails temporarily).
        final restarted = ProviderContainer();
        addTearDown(restarted.dispose);
        xboardApi.httpClientAdapterForTesting = _FakeAdapter((request) {
          return _jsonReply({'message': 'temporary fetch error'}, 500);
        });
        await restarted.read(premiumProvider.notifier).loadOrders();
        expect(restarted.read(premiumProvider).pendingTradeNo, 'demo-order');
      },
    );
  });

  group('v1.5.7 additional source finding regression tests', () {
    test(
      'reset schedule prefers nextResetAt and formats reset_day as days remaining',
      () {
        final now = DateTime.utc(2026, 12, 18, 0, 0);
        final withNextReset = XboardSubscribeInfo(
          subscribeUrl: 'https://example.invalid/s/demo',
          resetDay: 10,
          nextResetAt:
              now.add(const Duration(hours: 50)).millisecondsSinceEpoch ~/ 1000,
        );
        final scheduleFromNext = resolveResetSchedule(withNextReset, now: now);
        expect(scheduleFromNext.kind, ResetScheduleKind.inDays);
        expect(scheduleFromNext.days, 3);

        final withRemainingDays = XboardSubscribeInfo(
          subscribeUrl: 'https://example.invalid/s/demo',
          resetDay: 3,
        );
        final scheduleFromResetDay = resolveResetSchedule(
          withRemainingDays,
          now: now,
        );
        expect(scheduleFromResetDay.kind, ResetScheduleKind.inDays);
        expect(scheduleFromResetDay.days, 3);

        final todaySchedule = resolveResetSchedule(
          XboardSubscribeInfo(
            subscribeUrl: 'https://example.invalid/s/demo',
            resetDay: 0,
          ),
          now: now,
        );
        expect(todaySchedule.kind, ResetScheduleKind.today);

        final noSchedule = resolveResetSchedule(
          XboardSubscribeInfo(subscribeUrl: 'https://example.invalid/s/demo'),
          now: now,
        );
        expect(noSchedule.kind, ResetScheduleKind.none);
      },
    );

    test(
      'traffic aggregation groups by Asia/Shanghai day without re-multiplying server_rate',
      () {
        // 2026-12-17 16:30:00 UTC is 2026-12-18 00:30:00 UTC+8.
        final recordAtShanghaiMidnightPlus =
            DateTime.utc(2026, 12, 17, 16, 30).millisecondsSinceEpoch ~/ 1000;
        final points = aggregateDailyTraffic([
          XboardTrafficLog(
            u: 100,
            d: 200,
            recordAt: recordAtShanghaiMidnightPlus,
            serverRate: 2.0,
          ),
          XboardTrafficLog(
            u: 300,
            d: 400,
            recordAt: recordAtShanghaiMidnightPlus,
            serverRate: 0.5,
          ),
        ]);
        expect(points.length, 1);
        expect(points.first.dateKey, '2026-12-18');
        expect(points.first.label, '12-18');
        expect(points.first.totalBytes, 1000);
      },
    );

    test(
      'dashboard notices and traffic loading are isolated on partial failure',
      () async {
        final noticesOnly = await loadDashboardExtrasSafely(
          fetchNotices: () async => const [
            XboardNotice(id: 1, title: 'Notice', content: 'Body'),
          ],
          fetchTrafficLogs: () async => throw StateError('bad traffic row'),
        );
        expect(noticesOnly.notices?.length, 1);
        expect(noticesOnly.trafficLogs, isNull);

        final trafficOnly = await loadDashboardExtrasSafely(
          fetchNotices: () async => throw StateError('notices unavailable'),
          fetchTrafficLogs: () async => const [
            XboardTrafficLog(u: 10, d: 20, recordAt: 1800000000),
          ],
        );
        expect(trafficOnly.notices, isNull);
        expect(trafficOnly.trafficLogs?.length, 1);
      },
    );

    test(
      'hidden current plans stay visible when renewable or resettable',
      () {
        final plans = [
          XboardPlan(
            id: 1,
            name: 'Legacy Renewable',
            tags: const [],
            features: const [],
            periodPrices: const {'month_price': 1000},
            sell: false,
            renew: true,
          ),
          XboardPlan(
            id: 2,
            name: 'Legacy ResetOnly',
            tags: const [],
            features: const [],
            periodPrices: const {'month_price': 1000},
            sell: false,
            renew: false,
            resetPrice: 500,
          ),
          XboardPlan(
            id: 3,
            name: 'Legacy Dead',
            tags: const [],
            features: const [],
            periodPrices: const {'month_price': 1000},
            sell: false,
            renew: false,
            resetPrice: null,
          ),
        ];

        expect(
          filterDisplayPlans(plans, currentPlanId: 1).map((p) => p.id),
          [1],
        );
        expect(
          filterDisplayPlans(plans, currentPlanId: 2).map((p) => p.id),
          [2],
        );
        expect(
          filterDisplayPlans(plans, currentPlanId: 3),
          isEmpty,
        );
      },
    );

    test(
      'settled order sets accessSyncFailed on sync failure and retryAccessSync creates no new order',
      () async {
        await _initMockStorage(
          token: 'saved-token',
          pendingTradeNo: 'order-3',
        );
        final original = xboardApi.httpClientAdapterForTesting;
        addTearDown(() => xboardApi.httpClientAdapterForTesting = original);

        final hitPaths = <String>[];
        xboardApi.httpClientAdapterForTesting = _FakeAdapter((request) {
          hitPaths.add(request.path);
          if (request.path.endsWith('/user/order/check')) {
            return _jsonReply({'data': 3});
          }
          // Fail account refresh (non-auth 503) -> auth remains offline/unconfirmed.
          return _jsonReply({'message': 'panel busy'}, 503);
        });

        final container = ProviderContainer();
        addTearDown(container.dispose);

        await container.read(premiumProvider.notifier).restorePendingOrder();
        expect(container.read(premiumProvider).pendingTradeNo, 'order-3');

        final result = await container
            .read(premiumProvider.notifier)
            .verifyPendingOrder();
        expect(result, PendingOrderResult.activated);
        expect(container.read(premiumProvider).accessSyncFailed, isTrue);
        expect(container.read(premiumProvider).pendingTradeNo, 'order-3');

        hitPaths.clear();
        final retryOk = await container
            .read(premiumProvider.notifier)
            .retryAccessSync();
        expect(retryOk, isFalse);
        expect(
          hitPaths.any((p) => p.contains('/order/save') || p.contains('/checkout')),
          isFalse,
        );
      },
    );
  });
}
