import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'action.dart';
import 'app.dart';
import 'auth.dart';

class PremiumState {
  final List<XboardPlan> plans;
  final bool isLoading;
  final String? error;

  /// The order currently awaiting payment, if any.
  final String? pendingTradeNo;
  final bool isPurchasing;

  /// The account's order history, newest first.
  final List<XboardOrder> orders;
  final bool ordersLoading;

  /// True while refreshing account & importing subscription after a paid order.
  final bool isSyncingAccess;

  /// True when payment settled (status 3) but refreshing account or importing
  /// the subscription profile failed, allowing the user to retry sync.
  final bool accessSyncFailed;

  const PremiumState({
    this.plans = const [],
    this.isLoading = false,
    this.error,
    this.pendingTradeNo,
    this.isPurchasing = false,
    this.orders = const [],
    this.ordersLoading = false,
    this.isSyncingAccess = false,
    this.accessSyncFailed = false,
  });

  XboardOrder? get pendingOrder {
    final tradeNo = pendingTradeNo;
    if (tradeNo == null) return null;
    for (final order in orders) {
      if (order.tradeNo == tradeNo) return order;
    }
    return null;
  }

  PremiumState copyWith({
    List<XboardPlan>? plans,
    bool? isLoading,
    String? error,
    // Passing `clearPendingTradeNo: true` resets the pending order (the
    // `??` fallback below can't distinguish "leave unchanged" from "clear").
    String? pendingTradeNo,
    bool clearPendingTradeNo = false,
    bool? isPurchasing,
    List<XboardOrder>? orders,
    bool? ordersLoading,
    bool? isSyncingAccess,
    bool? accessSyncFailed,
  }) {
    return PremiumState(
      plans: plans ?? this.plans,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      pendingTradeNo: clearPendingTradeNo
          ? null
          : (pendingTradeNo ?? this.pendingTradeNo),
      isPurchasing: isPurchasing ?? this.isPurchasing,
      orders: orders ?? this.orders,
      ordersLoading: ordersLoading ?? this.ordersLoading,
      isSyncingAccess: isSyncingAccess ?? this.isSyncingAccess,
      accessSyncFailed: accessSyncFailed ?? this.accessSyncFailed,
    );
  }
}

class PremiumNotifier extends Notifier<PremiumState> {
  bool _verifyingPending = false;
  int _historyRevision = 0;

  void _beginCheckout({String? tradeNo}) {
    if (state.isPurchasing || state.isSyncingAccess || _verifyingPending) {
      throw StateError('A payment operation is already in progress.');
    }
    _historyRevision++;
    state = state.copyWith(
      ordersLoading: false,
      isPurchasing: true,
      accessSyncFailed: false,
      pendingTradeNo: tradeNo,
      error: null,
    );
  }

  // Invalidation can rebuild the same notifier with a fresh, mounted ref.
  // Outstanding requests still belong to the previous account.
  int _sessionEpoch = 0;
  bool _isCurrent(int session) => session == _sessionEpoch && ref.mounted;

  void _requireCurrentSession(int session) {
    if (!_isCurrent(session)) throw StateError('The account session has ended.');
  }

  @override
  PremiumState build() {
    ref.onDispose(() {
      _sessionEpoch++;
      _verifyingPending = false;
    });
    return const PremiumState();
  }

  void _persistPendingTradeNo(String? tradeNo) {
    preferences.setXboardPendingTradeNo(tradeNo).catchError((Object _) {});
  }

  Future<void> restorePendingOrder() async {
    final session = _sessionEpoch;
    if (state.pendingTradeNo != null) return;
    try {
      final saved = await preferences.getXboardPendingTradeNo();
      if (_isCurrent(session) && saved != null && saved.isNotEmpty &&
          state.pendingTradeNo == null && !state.isPurchasing) {
        state = state.copyWith(pendingTradeNo: saved);
      }
    } catch (_) {}
  }

  Future<void> loadPlans() async {
    final session = _sessionEpoch;
    state = state.copyWith(isLoading: true, error: null);
    try {
      final currentPlanId = ref.read(authProvider).userInfo?.planId;
      final plans = await xboardApi.getPlans(currentPlanId: currentPlanId);
      if (!_isCurrent(session)) return;
      state = state.copyWith(plans: plans, isLoading: false);
    } catch (e) {
      if (!_isCurrent(session)) return;
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Loads the order history. Never fatal: the plans on this page are what the
  /// user came for, and a history that failed to load must not take them with
  /// it — the section just stays empty.
  Future<void> loadOrders({bool reconcileCompleted = true}) async {
    final session = _sessionEpoch;
    final revision = ++_historyRevision;
    await restorePendingOrder();
    if (!_isCurrent(session) || revision != _historyRevision) return;
    final prevPending = state.pendingTradeNo;
    state = state.copyWith(ordersLoading: true);
    try {
      final orders = await xboardApi.getOrders();
      if (!_isCurrent(session) || revision != _historyRevision) return;
      if (state.isPurchasing || state.isSyncingAccess ||
          prevPending != state.pendingTradeNo) {
        state = state.copyWith(ordersLoading: false);
        return;
      }
      final completedPrevPending =
          reconcileCompleted &&
          prevPending != null &&
          orders.any((o) => o.tradeNo == prevPending && o.status == 3);
      if (completedPrevPending && !state.isSyncingAccess) {
        state = state.copyWith(
          orders: orders,
          ordersLoading: false,
          pendingTradeNo: prevPending,
        );
        await refreshStatus(expectAccess: true);
        return;
      }
      final selected =
          orders.where((o) => o.tradeNo == prevPending).firstOrNull;
      // A recent order may be missing from a delayed or paginated history.
      // Keep tracking it until we get a definitive status for that trade.
      final retain = prevPending != null &&
          (selected == null || !const {2, 3, 4}.contains(selected.status));
      final next = retain
          ? prevPending
          : orders.where((o) => o.status == 0).firstOrNull?.tradeNo ??
              orders.where((o) => o.status == 1).firstOrNull?.tradeNo;
      state = state.copyWith(
        orders: orders,
        ordersLoading: false,
        pendingTradeNo: next,
        clearPendingTradeNo: next == null,
      );
      _persistPendingTradeNo(next);
    } catch (e) {
      if (!_isCurrent(session) || revision != _historyRevision) return;
      commonPrint.log(
        'order history failed to load: $e',
        logLevel: LogLevel.warning,
      );
      state = state.copyWith(ordersLoading: false);
    }
  }

  /// Cancels an unpaid order, then re-reads the list so the row reflects it.
  Future<void> cancelOrder(String tradeNo) async {
    final session = _sessionEpoch;
    await xboardApi.cancelOrder(tradeNo);
    if (!_isCurrent(session)) return;
    if (state.pendingTradeNo == tradeNo) {
      state = state.copyWith(
        clearPendingTradeNo: true,
        accessSyncFailed: false,
      );
      _persistPendingTradeNo(null);
    }
    await loadOrders();
  }

  Future<List<XboardPaymentMethod>> loadPaymentMethods() {
    return xboardApi.getPaymentMethods();
  }

  /// Creates the order and checks it out against [methodId].
  Future<XboardCheckoutResult> purchase({
    required int planId,
    required String period,
    required int methodId,
    String? couponCode,
  }) async {
    final session = _sessionEpoch;
    _beginCheckout();
    try {
      final tradeNo = await xboardApi.saveOrder(
        planId: planId,
        period: period,
        couponCode: couponCode,
      );
      _requireCurrentSession(session);
      state = state.copyWith(pendingTradeNo: tradeNo);
      _persistPendingTradeNo(tradeNo);
      final checkout = await xboardApi.checkoutOrder(
        tradeNo: tradeNo,
        method: methodId,
      );
      _requireCurrentSession(session);
      state = state.copyWith(isPurchasing: false, pendingTradeNo: tradeNo);
      return checkout;
    } catch (e) {
      if (_isCurrent(session)) {
        state = state.copyWith(isPurchasing: false, error: e.toString());
      }
      rethrow;
    }
  }

  /// Checks out an order that already exists, for someone resuming a payment
  /// they abandoned. No plan or period: the order fixed those when it was made.
  Future<XboardCheckoutResult> checkoutExisting({
    required String tradeNo,
    required int methodId,
  }) async {
    final session = _sessionEpoch;
    _beginCheckout(tradeNo: tradeNo);
    _persistPendingTradeNo(tradeNo);
    try {
      final checkout = await xboardApi.checkoutOrder(
        tradeNo: tradeNo,
        method: methodId,
      );
      _requireCurrentSession(session);
      state = state.copyWith(isPurchasing: false, pendingTradeNo: tradeNo);
      return checkout;
    } catch (e) {
      if (_isCurrent(session)) {
        state = state.copyWith(isPurchasing: false, error: e.toString());
      }
      rethrow;
    }
  }

  /// What came back when the pending order was checked against the panel.
  ///
  /// "I've paid" used to run [refreshStatus] alone, which answers for the
  /// account rather than for the order: anyone who already held an active plan
  /// was told their new purchase had gone through, the pending banner was
  /// cleared and they were sent to the dashboard — with the order still
  /// unpaid and no way back to it. The order has to be asked about directly.
  Future<PendingOrderResult> verifyPendingOrder() async {
    if (_verifyingPending || state.isPurchasing || state.isSyncingAccess) {
      return PendingOrderResult.processing;
    }
    final session = _sessionEpoch;
    _verifyingPending = true;
    try {
      final tradeNo = state.pendingTradeNo;
      if (tradeNo == null) {
        // Nothing outstanding: the account is the only thing worth re-reading.
        return await refreshStatus()
            ? PendingOrderResult.activated
            : PendingOrderResult.noSubscription;
      }
      final result = resultForStatus(await xboardApi.getOrderStatus(tradeNo));
      if (!_isCurrent(session) || tradeNo != state.pendingTradeNo) {
        return PendingOrderResult.unknown;
      }
      switch (result) {
        case PendingOrderResult.activated:
          // Newly completed order: refresh account and import updated profile.
          await refreshStatus(expectAccess: true);
        case PendingOrderResult.credited:
          // Status 4 is an older order absorbed as credit into an upgrade, not
          // a newly settled purchase. Clear the pending marker and refresh list.
          state = state.copyWith(
            clearPendingTradeNo: true,
            accessSyncFailed: false,
          );
          _persistPendingTradeNo(null);
          await loadOrders();
        case PendingOrderResult.cancelled:
          state = state.copyWith(
            clearPendingTradeNo: true,
            accessSyncFailed: false,
          );
          _persistPendingTradeNo(null);
          await loadOrders();
        case PendingOrderResult.processing:
        case PendingOrderResult.unpaid:
        case PendingOrderResult.unknown:
        case PendingOrderResult.noSubscription:
          break;
      }
      return _isCurrent(session) ? result : PendingOrderResult.unknown;
    } finally {
      if (_isCurrent(session)) _verifyingPending = false;
    }
  }

  /// Maps a panel order status onto what the user should be told.
  ///
  /// 0 pending · 1 processing · 2 cancelled · 3 completed · 4 applied as
  /// credit (absorbed into an upgrade), and -1 when the panel could not be read.
  static PendingOrderResult resultForStatus(int status) {
    return switch (status) {
      3 => PendingOrderResult.activated,
      4 => PendingOrderResult.credited,
      1 => PendingOrderResult.processing,
      2 => PendingOrderResult.cancelled,
      0 => PendingOrderResult.unpaid,
      // -1 and anything unknown must stay distinct from both unpaid and paid.
      _ => PendingOrderResult.unknown,
    };
  }

  /// Retries refreshing account & adopting the subscription profile without
  /// creating a new order.
  Future<bool> retryAccessSync() => refreshStatus(expectAccess: true);

  /// Re-checks subscription status after payment settles. When the account is
  /// usable and profile import succeeds, clears the pending banner and routes
  /// Home. Returns true when access is verified and profile import succeeded.
  Future<bool> refreshStatus({bool expectAccess = false}) async {
    final session = _sessionEpoch;
    if (state.isSyncingAccess || state.isPurchasing) return false;
    final tradeNo = state.pendingTradeNo;
    state = state.copyWith(isSyncingAccess: true, accessSyncFailed: false);
    bool imported = false;
    try {
      final refreshed = await ref.read(authProvider.notifier).refresh();
      if (!_isCurrent(session) || tradeNo != state.pendingTradeNo) return false;
      final auth = ref.read(authProvider);
      final url = auth.subscribeInfo?.subscribeUrl.trim() ?? '';
      if (!refreshed || auth.isOffline || !auth.hasActiveSubscription ||
          url.isEmpty) {
        return false;
      }
      imported = await ref
          .read(profilesActionProvider.notifier)
          .adoptAccountProfile(url);
    } catch (_) {
      commonPrint.log('Account profile synchronization failed');
    } finally {
      if (_isCurrent(session) && (!imported || tradeNo != state.pendingTradeNo)) {
        state = state.copyWith(
          isSyncingAccess: false,
          accessSyncFailed: tradeNo == state.pendingTradeNo &&
              (expectAccess || tradeNo != null),
        );
      }
    }
    if (!_isCurrent(session) || !imported || tradeNo != state.pendingTradeNo) {
      return false;
    }
    // addProfileFormURL jumps to the Profiles tab; land Home to connect once
    // verified and imported.
    ref.read(currentPageLabelProvider.notifier).toPage(PageLabel.dashboard);
    state = state.copyWith(
      clearPendingTradeNo: true,
      isSyncingAccess: false,
      accessSyncFailed: false,
    );
    _persistPendingTradeNo(null);
    await loadOrders(reconcileCompleted: false);
    return true;
  }
}

final premiumProvider = NotifierProvider<PremiumNotifier, PremiumState>(
  PremiumNotifier.new,
);

/// Outcome of checking the outstanding order against the panel.
enum PendingOrderResult {
  activated,
  processing,
  unpaid,
  cancelled,
  credited,
  unknown,
  noSubscription,
}
