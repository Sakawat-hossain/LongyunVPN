import 'dart:async';

import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/l10n/l10n.dart';
import 'package:longyunvpn/providers/providers.dart';
import 'package:longyunvpn/state.dart';
import 'package:longyunvpn/widgets/qr_code_view.dart';
import 'package:longyunvpn/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:longyunvpn/views/dashboard/subscription_status.dart';
import 'package:longyunvpn/views/in_app_browser.dart';

/// Filters the catalog for PremiumView: sellable plans, plus the user's current
/// plan whenever it still allows renewal or traffic reset (even if `sell` is
/// disabled for new purchases).
List<XboardPlan> filterDisplayPlans(
  List<XboardPlan> plans, {
  int? currentPlanId,
}) {
  return plans
      .where(
        (p) =>
            (p.sell && p.periodPrices.isNotEmpty) ||
            (p.id == currentPlanId &&
                ((p.renew && p.periodPrices.isNotEmpty) ||
                    (p.resetPrice ?? 0) > 0)),
      )
      .toList();
}

class PremiumView extends ConsumerStatefulWidget {
  const PremiumView({super.key});

  @override
  ConsumerState<PremiumView> createState() => _PremiumViewState();
}

class _PremiumViewState extends ConsumerState<PremiumView> {
  // planId -> selected period key
  final Map<int, String> _selectedPeriod = {};
  bool _actionInProgress = false;

  /// Which half of the page is showing. Orders used to sit under the plans, at
  /// the bottom of a long scroll with nothing above it to say so — findable
  /// only by someone who already knew to look.
  _PremiumTab _tab = _PremiumTab.plans;

  @override
  void initState() {
    super.initState();
    Future(() {
      if (!mounted) return;
      if (!isPlayStoreDistribution) {
        ref.read(premiumProvider.notifier).loadPlans();
      }
      ref.read(premiumProvider.notifier).loadOrders();
    });
  }

  String _formatPrice(int cents) {
    final yuan = cents / 100;
    final text = yuan == yuan.roundToDouble()
        ? yuan.toStringAsFixed(0)
        : yuan.toStringAsFixed(2);
    return '¥$text';
  }

  Future<void> _onBuy(XboardPlan plan, String period) async {
    if (_actionInProgress || ref.read(premiumProvider).isPurchasing) return;
    _actionInProgress = true;
    try {
      final l = context.appLocalizations;
      final authBefore = ref.read(authProvider);
      final isPlanSwitch =
          period != xboardResetPeriod &&
          authBefore.hasPaidPlan &&
          authBefore.userInfo?.planId != null &&
          authBefore.userInfo?.planId != plan.id;
      if (isPlanSwitch) {
        final confirmed = await globalState.showMessage(
          title: l.renewUpgrade,
          message: TextSpan(text: l.planSwitchConfirm),
        );
        if (confirmed != true || !mounted) return;
      }

      final methods = await _safe(
        () => ref.read(premiumProvider.notifier).loadPaymentMethods(),
      );
      if (methods == null || !mounted) return;
      if (methods.isEmpty) {
        globalState.showNotifier(l.noPaymentMethods);
        return;
      }

      final result = await showModalBottomSheet<_CheckoutResult>(
        context: context,
        isScrollControlled: true,
        builder: (_) => _CheckoutSheet(
          methods: methods,
          planId: plan.id,
          period: period,
          orderAmountCents: period == xboardResetPeriod
              ? plan.resetPrice
              : plan.periodPrices[period],
          formatPrice: _formatPrice,
        ),
      );
      if (result == null || !mounted) return;

      final checkout = await _safe(
        () => ref
            .read(premiumProvider.notifier)
            .purchase(
              planId: plan.id,
              period: period,
              methodId: result.method.id,
              couponCode: result.coupon,
            ),
      );
      if (!mounted) return;
      // _safe returns null on error; distinguish from a legitimately-null URL by
      // checking the notifier's error.
      final premiumState = ref.read(premiumProvider);
      final error = premiumState.error;
      if (error != null || checkout == null) {
        if (premiumState.pendingTradeNo != null) {
          unawaited(ref.read(premiumProvider.notifier).loadOrders());
        }
        return;
      }

      await _handleCheckoutFlow(checkout);
    } finally {
      _actionInProgress = false;
    }
  }

  Future<void> _handleCheckoutFlow(XboardCheckoutResult checkout) async {
    final l = context.appLocalizations;
    if (checkout.isPaid) {
      await _onRefresh();
      return;
    }

    final before = ref.read(authProvider).subscribeInfo;
    final beforeExpiry = before?.expiredAt;
    final beforePlan = ref.read(authProvider).userInfo?.planId;
    final beforeUsed = (before?.u ?? 0) + (before?.d ?? 0);
    final beforeTransfer = before?.transferEnable;

    if (checkout.isQr) {
      await _showQrPayloadDialog(
        checkout.payload!,
        tradeNo: ref.read(premiumProvider).pendingTradeNo,
      );
    } else if (checkout.isUrl) {
      await openInApp(
        context,
        url: checkout.payload!,
        title: l.premium,
        autoCloseOnReturnUrl: true,
      );
    } else {
      await _onRefresh();
      return;
    }
    if (!mounted) return;

    final pendingTradeNo = ref.read(premiumProvider).pendingTradeNo;
    var orderSettled = false;
    if (pendingTradeNo != null) {
      try {
        final status = await xboardApi.getOrderStatus(pendingTradeNo);
        orderSettled =
            PremiumNotifier.resultForStatus(status) ==
            PendingOrderResult.activated;
      } catch (_) {}
    }
    if (!mounted) return;

    await ref.read(authProvider.notifier).refresh();
    if (!mounted) return;
    final auth = ref.read(authProvider);
    final afterUsed = (auth.subscribeInfo?.u ?? 0) + (auth.subscribeInfo?.d ?? 0);
    final changed =
        orderSettled ||
        auth.subscribeInfo?.expiredAt != beforeExpiry ||
        auth.userInfo?.planId != beforePlan ||
        afterUsed < beforeUsed ||
        auth.subscribeInfo?.transferEnable != beforeTransfer;
    if (changed) {
      await _onRefresh();
    } else {
      await ref.read(premiumProvider.notifier).loadOrders();
      if (!mounted) return;
      globalState.showNotifier(l.completePaymentInBrowser);
    }
  }

  Future<void> _showQrPayloadDialog(
    String payload, {
    String? tradeNo,
  }) async {
    await globalState.showCommonDialog(
      child: _QrPaymentDialog(
        payload: payload,
        tradeNo: tradeNo,
      ),
    );
  }

  Future<void> _onRefresh() async {
    final l = context.appLocalizations;
    final result = await _safe(
      () => ref.read(premiumProvider.notifier).verifyPendingOrder(),
    );
    if (!mounted || result == null) return;
    if (result == PendingOrderResult.activated &&
        ref.read(premiumProvider).accessSyncFailed) {
      globalState.showNotifier(l.accessSyncFailedHint);
      return;
    }
    // Say what is actually true of the order. Reporting success because the
    // account happens to hold a plan is how an unpaid order used to look paid.
    globalState.showNotifier(switch (result) {
      PendingOrderResult.activated => l.subscriptionActiveImported,
      PendingOrderResult.processing => l.orderProcessingHint,
      PendingOrderResult.unpaid => l.orderNotPaidYet,
      PendingOrderResult.cancelled => l.orderWasCancelled,
      PendingOrderResult.credited => l.orderCreditedHint,
      PendingOrderResult.unknown => l.orderStatusUnknownHint,
      PendingOrderResult.noSubscription => l.noActiveSubscriptionYet,
    });
  }

  Future<void> _onRetrySync() async {
    final l = context.appLocalizations;
    final ok = await _safe(
      () => ref.read(premiumProvider.notifier).retryAccessSync(),
    );
    if (!mounted || ok == null) return;
    globalState.showNotifier(
      ok ? l.subscriptionActiveImported : l.accessSyncFailedHint,
    );
  }

  /// Runs an async panel call, surfacing any error as a notifier without
  /// throwing. Returns the result, or null on failure.
  Future<T?> _safe<T>(Future<T> Function() run) async {
    try {
      return await run();
    } catch (e) {
      if (mounted) globalState.showNotifier(e.toString());
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(premiumProvider);
    final auth = ref.watch(authProvider);
    final l = context.appLocalizations;

    if (isPlayStoreDistribution) {
      return CommonScaffold(
        title: l.subscriptionStatusTitle,
        actions: [
          IconButton(
            tooltip: l.refresh,
            onPressed: state.isPurchasing ? null : _onRefresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
        body: _buildPlayStoreCompanionBody(context, state, auth),
      );
    }

    return CommonScaffold(
      title: l.premium,
      actions: [
        IconButton(
          tooltip: l.refresh,
          onPressed: state.isPurchasing ? null : _onRefresh,
          icon: const Icon(Icons.refresh),
        ),
      ],
      body: _buildBody(state, auth),
    );
  }

  Widget _buildPlayStoreCompanionBody(
    BuildContext context,
    PremiumState state,
    AuthState auth,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l = context.appLocalizations;
    final isLight = theme.brightness == Brightness.light;
    final cardBg = isLight ? Colors.white : colors.surfaceContainerLow;
    final cardBorder = colors.outlineVariant.withValues(
      alpha: isLight ? 0.55 : 0.35,
    );

    return ListView(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        36 + MobileFloatingNavScope.insetOf(context),
      ),
      children: [
        _StatusBanner(auth: auth),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: colors.primary.withValues(
                        alpha: isLight ? 0.12 : 0.22,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.info_outline_rounded,
                      size: 18,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l.subscriptionStatusTitle,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                l.playStorePlanManagementHint,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton.tonalIcon(
                  onPressed: state.isPurchasing ? null : _onRefresh,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: Text(l.refresh),
                ),
              ),
            ],
          ),
        ),
        if (state.orders.isNotEmpty) ...[
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              l.orderHistory,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
          for (final order in state.orders) ...[
            _OrderTile(
              order: order,
              formatPrice: _formatPrice,
              showActions: false,
              onPay: _onPayOrder,
              onCancel: _onCancelOrder,
            ),
            const SizedBox(height: 8),
          ],
        ],
      ],
    );
  }

  Widget _buildBody(PremiumState state, AuthState auth) {
    if (state.isLoading && state.plans.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.plans.isEmpty) {
      return _ErrorRetry(
        message: state.error ?? context.appLocalizations.noPlansAvailable,
        onRetry: () => ref.read(premiumProvider.notifier).loadPlans(),
      );
    }
    // The user's current plan id — its card gets the "Reset traffic" period chip
    // independently of whether renewal is enabled. Paid-but-exhausted users
    // keep their plan id here so they can reset traffic or upgrade.
    final activePlanId = auth.hasPaidPlan ? auth.userInfo?.planId : null;

    // Plans buyable as new/renewal, plus the user's current plan if it allows
    // renewal or offers a traffic reset even when closed to new sales.
    final sellablePlans = filterDisplayPlans(
      state.plans,
      currentPlanId: activePlanId,
    );
    final pendingOrder = state.pendingOrder;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The account's own state belongs above the split: it is true of both
        // halves, and an unpaid order is worth seeing whichever tab is open.
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            children: [
              _StatusBanner(auth: auth),
              if (state.pendingTradeNo != null) ...[
                const SizedBox(height: 12),
                _PendingBanner(
                  tradeNo: state.pendingTradeNo!,
                  pendingOrder: pendingOrder,
                  busy: state.isPurchasing,
                  isSyncingAccess: state.isSyncingAccess,
                  accessSyncFailed: state.accessSyncFailed,
                  onResumePayment: () => _onPayTradeNo(
                    state.pendingTradeNo!,
                    orderAmountCents: pendingOrder?.totalAmount,
                  ),
                  onCancel: () => _onCancelTradeNo(state.pendingTradeNo!),
                  onRefresh: _onRefresh,
                  onRetrySync: _onRetrySync,
                ),
              ],
              const SizedBox(height: 14),
              _PremiumSegmentBar(
                selected: _tab,
                onChanged: (next) => setState(() => _tab = next),
              ),
              const SizedBox(height: 4),
            ],
          ),
        ),
        Expanded(
          // The list slides under a soft edge instead of stopping at a hard
          // line beneath the switch. dstIn keeps the page's own background
          // showing through, so this fades whatever is behind it rather than
          // painting a band of one colour over it.
          child: ShaderMask(
            shaderCallback: (rect) => const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, Colors.black],
              stops: [0, 0.035],
            ).createShader(rect),
            blendMode: BlendMode.dstIn,
            child: switch (_tab) {
              _PremiumTab.plans => _buildPlans(
                state,
                sellablePlans,
                activePlanId,
              ),
              _PremiumTab.orders => _buildOrders(state),
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPlans(
    PremiumState state,
    List<XboardPlan> sellablePlans,
    int? activePlanId,
  ) {
    return ListView(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        36 + MobileFloatingNavScope.insetOf(context),
      ),
      children: [
        for (final plan in sellablePlans) ...[
          () {
            final isCurrent = plan.id == activePlanId;
            final canRenewPeriods = !isCurrent || plan.renew;
            final defaultPeriod = canRenewPeriods && plan.periodPrices.isNotEmpty
                ? plan.periodPrices.keys.first
                : ((plan.resetPrice ?? 0) > 0
                      ? xboardResetPeriod
                      : (plan.periodPrices.isNotEmpty
                            ? plan.periodPrices.keys.first
                            : xboardResetPeriod));
            final selectedPeriod = _selectedPeriod[plan.id] ?? defaultPeriod;
            return _PlanCard(
              plan: plan,
              selectedPeriod: selectedPeriod,
              formatPrice: _formatPrice,
              busy: state.isPurchasing,
              isCurrent: isCurrent,
              resetPriceCents: isCurrent ? plan.resetPrice : null,
              onPeriodChange: (period) =>
                  setState(() => _selectedPeriod[plan.id] = period),
              onBuy: () => _onBuy(plan, selectedPeriod),
              onResetTraffic:
                  isCurrent && (plan.resetPrice ?? 0) > 0
                  ? () => _onBuy(plan, xboardResetPeriod)
                  : null,
            );
          }(),
          const SizedBox(height: 16),
        ],
      ],
    );
  }

  Widget _buildOrders(PremiumState state) {
    if (state.ordersLoading && state.orders.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.orders.isEmpty) {
      // Now that the list has a tab of its own, an empty state is the honest
      // answer. It could stay hidden while it was an unlabelled section at the
      // bottom of the plans; a tab that opens onto nothing cannot.
      return _EmptyOrders(
        onRefresh: () =>
            _safe(() => ref.read(premiumProvider.notifier).loadOrders()),
      );
    }
    return RefreshIndicator(
      onRefresh: () => ref.read(premiumProvider.notifier).loadOrders(),
      child: ListView.separated(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          32 + MobileFloatingNavScope.insetOf(context),
        ),
        itemCount: state.orders.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (_, index) => _OrderTile(
          order: state.orders[index],
          formatPrice: _formatPrice,
          onPay: _onPayOrder,
          onCancel: _onCancelOrder,
        ),
      ),
    );
  }

  /// Reopens checkout for an order that was created but never paid.
  ///
  /// Backing out of the payment page used to strand the order: the banner was
  /// the only route to it, and once that was gone there was no way to pay it
  /// from inside the app at all.
  Future<void> _onPayOrder(XboardOrder order) => _onPayTradeNo(
    order.tradeNo,
    orderAmountCents: order.totalAmount,
  );

  Future<void> _onPayTradeNo(String tradeNo, {int? orderAmountCents}) async {
    if (_actionInProgress || ref.read(premiumProvider).isPurchasing) return;
    _actionInProgress = true;
    try {
      final l = context.appLocalizations;
      final methods = await _safe(
        () => ref.read(premiumProvider.notifier).loadPaymentMethods(),
      );
      if (methods == null || !mounted) return;
      if (methods.isEmpty) {
        globalState.showNotifier(l.noPaymentMethods);
        return;
      }
      final result = await showModalBottomSheet<_CheckoutResult>(
        context: context,
        isScrollControlled: true,
        builder: (_) => _CheckoutSheet(
          methods: methods,
          showCoupon: false,
          orderAmountCents: orderAmountCents,
          formatPrice: _formatPrice,
        ),
      );
      if (result == null || !mounted) return;

      final checkout = await _safe(
        () => ref
            .read(premiumProvider.notifier)
            .checkoutExisting(tradeNo: tradeNo, methodId: result.method.id),
      );
      if (!mounted || checkout == null) return;
      await _handleCheckoutFlow(checkout);
    } finally {
      _actionInProgress = false;
    }
  }

  Future<void> _onCancelOrder(XboardOrder order) =>
      _onCancelTradeNo(order.tradeNo);

  Future<void> _onCancelTradeNo(String tradeNo) async {
    if (_actionInProgress || ref.read(premiumProvider).isPurchasing) return;
    _actionInProgress = true;
    try {
      final l = context.appLocalizations;
      final confirmed = await globalState.showMessage(
        title: l.cancelOrder,
        message: TextSpan(text: tradeNo),
      );
      if (confirmed != true || !mounted) return;
      // _safe reports failure as null, which a void result cannot express, so the
      // call returns a value of its own.
      final done = await _safe(() async {
        await ref.read(premiumProvider.notifier).cancelOrder(tradeNo);
        return true;
      });
      if (!mounted || done != true) return;
      globalState.showNotifier(l.orderCancelled_success);
    } finally {
      _actionInProgress = false;
    }
  }
}

/// Shown when the Orders tab has nothing in it.
class _EmptyOrders extends StatelessWidget {
  final VoidCallback onRefresh;

  const _EmptyOrders({required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 44,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 12),
          Text(
            l.noOrders,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh),
            label: Text(l.refresh),
          ),
        ],
      ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  final XboardOrder order;
  final String Function(int cents) formatPrice;
  final bool showActions;
  final Future<void> Function(XboardOrder order) onPay;
  final Future<void> Function(XboardOrder order) onCancel;

  const _OrderTile({
    required this.order,
    required this.formatPrice,
    this.showActions = true,
    required this.onPay,
    required this.onCancel,
  });

  /// Panel status codes: 0 pending, 1 processing, 2 cancelled, 3 completed,
  /// 4 discounted (absorbed into an upgrade).
  (String, Color) _status(BuildContext context) {
    final l = context.appLocalizations;
    final scheme = Theme.of(context).colorScheme;
    return switch (order.status) {
      0 => (l.orderPending, const Color(0xFFFB8C00)),
      1 => (l.orderProcessing, scheme.primary),
      2 => (l.orderCancelled, scheme.outline),
      3 => (l.orderCompleted, const Color(0xFF43A047)),
      4 => (l.orderCredited, scheme.tertiary),
      _ => ('', scheme.outline),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (statusText, statusColor) = _status(context);
    final periodLabel = xboardPeriods[order.period];
    final created = order.createdAt;
    return CommonCard(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    order.planName ?? order.tradeNo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    color: statusColor.withValues(alpha: 0.14),
                  ),
                  child: Text(
                    statusText,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                if (periodLabel != null) ...[
                  Text(
                    periodLabel,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                if (created != null)
                  Text(
                    DateFormat('yyyy-MM-dd HH:mm').format(
                      DateTime.fromMillisecondsSinceEpoch(created * 1000),
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                const Spacer(),
                Text(
                  formatPrice(order.totalAmount),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            if (showActions && order.isPayable) ...[
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => onCancel(order),
                    child: Text(context.appLocalizations.cancelOrder),
                  ),
                  const SizedBox(width: 8),
                  // The way back into a payment that was abandoned.
                  FilledButton.tonal(
                    onPressed: () => onPay(order),
                    child: Text(context.appLocalizations.payNow),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  final AuthState auth;

  const _StatusBanner({required this.auth});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isLight = theme.brightness == Brightness.light;
    final active = auth.hasActiveSubscription;
    final paidPlan = auth.hasPaidPlan;
    final exhausted = auth.isTrafficExhausted;
    final expiredAt = auth.subscribeInfo?.expiredAt ?? auth.userInfo?.expiredAt;
    final l = context.appLocalizations;
    final planName = auth.subscribeInfo?.plan?['name']?.toString();
    final String title;
    final String subtitle;
    final bool healthy = paidPlan && active;
    if (exhausted) {
      title = l.statusTrafficExhausted;
      final resetText = resolveResetSchedule(auth.subscribeInfo).format(l);
      subtitle = resetText != null
          ? '${l.trafficExhaustedBannerHint} ($resetText)'
          : l.trafficExhaustedBannerHint;
    } else if (healthy) {
      title = (planName != null && planName.isNotEmpty)
          ? '${l.statusActive} · $planName'
          : l.subscriptionActive;
      if (expiredAt == null) {
        subtitle = l.lifetimePlan;
      } else {
        final date = DateTime.fromMillisecondsSinceEpoch(expiredAt * 1000);
        final daysLeft =
            ((expiredAt * 1000 - DateTime.now().millisecondsSinceEpoch) /
                    86400000)
                .ceil();
        subtitle = daysLeft > 0
            ? '${l.expiresDate(DateFormat.yMMMd().format(date))} · ${l.nDaysLeft(daysLeft)}'
            : l.expiresDate(DateFormat.yMMMd().format(date));
      }
    } else {
      title = auth.isExpired ? l.statusExpired : l.noSubscription;
      subtitle = isPlayStoreDistribution
          ? l.playStorePlanManagementHint
          : l.noActivePlanChoose;
    }
    final statusColor = healthy ? const Color(0xFF16A34A) : colors.error;
    final cardBg = isLight ? Colors.white : colors.surfaceContainerLow;
    final borderColor = healthy
        ? statusColor.withValues(alpha: isLight ? 0.35 : 0.45)
        : colors.error.withValues(alpha: isLight ? 0.35 : 0.45);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: isLight ? 0.12 : 0.22),
              shape: BoxShape.circle,
            ),
            child: Icon(
              healthy ? Icons.verified_user_rounded : Icons.info_outline_rounded,
              size: 19,
              color: statusColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PremiumSegmentBar extends StatelessWidget {
  final _PremiumTab selected;
  final ValueChanged<_PremiumTab> onChanged;

  const _PremiumSegmentBar({
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l = context.appLocalizations;
    final isLight = theme.brightness == Brightness.light;
    final barBg = isLight ? Colors.white : colors.surfaceContainerLow;
    final borderColor = colors.outlineVariant.withValues(
      alpha: isLight ? 0.55 : 0.35,
    );

    Widget buildTab(_PremiumTab tab, IconData icon, String label) {
      final isSelected = selected == tab;
      final fg = isSelected ? Colors.white : colors.onSurfaceVariant;
      return Expanded(
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => onChanged(tab),
            borderRadius: BorderRadius.circular(22),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
              decoration: BoxDecoration(
                color: isSelected ? colors.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 17, color: fg),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: fg,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: barBg,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          buildTab(
            _PremiumTab.plans,
            Icons.workspace_premium_outlined,
            l.premium,
          ),
          buildTab(
            _PremiumTab.orders,
            Icons.receipt_long_outlined,
            l.orderHistory,
          ),
        ],
      ),
    );
  }
}

class _PendingBanner extends StatelessWidget {
  final String tradeNo;
  final XboardOrder? pendingOrder;
  final bool busy;
  final bool isSyncingAccess;
  final bool accessSyncFailed;
  final VoidCallback onResumePayment;
  final VoidCallback onCancel;
  final VoidCallback onRefresh;
  final VoidCallback onRetrySync;

  const _PendingBanner({
    required this.tradeNo,
    required this.pendingOrder,
    required this.busy,
    required this.isSyncingAccess,
    required this.accessSyncFailed,
    required this.onResumePayment,
    required this.onCancel,
    required this.onRefresh,
    required this.onRetrySync,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.appLocalizations;
    final isProcessing = pendingOrder?.status == 1;
    final headline = isSyncingAccess
        ? l.paymentReceivedUpdatingAccess
        : (accessSyncFailed
              ? l.accessSyncFailedHint
              : (isProcessing
                    ? l.orderProcessingHint
                    : l.waitingForPayment));
    return Card(
      color: theme.colorScheme.secondaryContainer,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (isSyncingAccess) ...[
                  const SizedBox.square(
                    dimension: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Text(
                    headline,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSecondaryContainer,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.end,
              children: [
                if (accessSyncFailed)
                  FilledButton.tonal(
                    onPressed: busy || isSyncingAccess ? null : onRetrySync,
                    child: Text(l.retrySync),
                  )
                else if (isProcessing)
                  FilledButton.tonal(
                    onPressed: busy || isSyncingAccess ? null : onRefresh,
                    child: Text(l.ivePaid),
                  )
                else if (!isSyncingAccess) ...[
                  TextButton(
                    onPressed: busy ? null : onCancel,
                    child: Text(l.cancelOrder),
                  ),
                  OutlinedButton(
                    onPressed: busy ? null : onResumePayment,
                    child: Text(l.resumePayment),
                  ),
                  FilledButton.tonal(
                    onPressed: busy ? null : onRefresh,
                    child: Text(l.ivePaid),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

String _periodLabel(BuildContext context, String key) {
  final l = context.appLocalizations;
  switch (key) {
    case 'month_price':
      return l.periodMonthly;
    case 'quarter_price':
      return l.periodQuarterly;
    case 'half_year_price':
      return l.periodHalfYearly;
    case 'year_price':
      return l.periodYearly;
    case 'two_year_price':
      return l.periodTwoYears;
    case 'three_year_price':
      return l.periodThreeYears;
    case 'onetime_price':
      return l.periodOneTime;
    default:
      return xboardPeriods[key] ?? key;
  }
}

class _PlanCard extends StatelessWidget {
  final XboardPlan plan;
  final String selectedPeriod;
  final String Function(int cents) formatPrice;
  final bool busy;

  /// Whether this is the user's currently-subscribed plan (marks it and turns
  /// "Buy" into "Renew").
  final bool isCurrent;

  /// Reset price (cents) — non-null only for the user's current plan, which
  /// adds a "Reset traffic" option to the period chips (matching the panel).
  final int? resetPriceCents;
  final ValueChanged<String> onPeriodChange;
  final VoidCallback onBuy;
  final VoidCallback? onResetTraffic;

  const _PlanCard({
    required this.plan,
    required this.selectedPeriod,
    required this.formatPrice,
    required this.busy,
    required this.isCurrent,
    required this.resetPriceCents,
    required this.onPeriodChange,
    required this.onBuy,
    this.onResetTraffic,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isLight = theme.brightness == Brightness.light;
    final isReset = selectedPeriod == xboardResetPeriod;
    final canRenew = !isCurrent || plan.renew;
    final price = isReset ? resetPriceCents : plan.periodPrices[selectedPeriod];
    final buyDisabled = busy || price == null || (!isReset && !canRenew);
    final cardBg = isLight ? Colors.white : colors.surfaceContainerLow;
    final borderColor = isCurrent
        ? colors.primary.withValues(alpha: 0.60)
        : colors.outlineVariant.withValues(alpha: isLight ? 0.55 : 0.35);

    return Card(
      elevation: 0,
      color: cardBg,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: borderColor,
          width: isCurrent ? 1.5 : 1.0,
        ),
      ),
      child: Container(
        decoration: isCurrent
            ? BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    colors.primary.withValues(alpha: isLight ? 0.08 : 0.14),
                    colors.primary.withValues(alpha: 0.0),
                  ],
                ),
              )
            : null,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    plan.name,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (isCurrent)
                  Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: Chip(
                      label: Text(context.appLocalizations.currentPlan),
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      backgroundColor: colors.primary,
                      side: BorderSide.none,
                      labelStyle: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                for (final tag in plan.tags)
                  Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: Chip(
                      label: Text(tag),
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
              ],
            ),
            () {
              final l = context.appLocalizations;
              final specs = <String>[
                if (plan.transferEnable != null)
                  plan.transferEnable! > 0
                      ? '${plan.transferEnable!.toStringAsFixed(0)} GB'
                      : l.unlimited,
                if (plan.speedLimit != null && plan.speedLimit! > 0)
                  '${plan.speedLimit!.toStringAsFixed(0)} Mbps',
              ];
              if (specs.isEmpty) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  specs.join(' · '),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            }(),
            if (plan.features.isNotEmpty) ...[
              const SizedBox(height: 12),
              for (final f in plan.features)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        f.support
                            ? Icons.check_circle_rounded
                            : Icons.cancel_rounded,
                        size: 18,
                        color: f.support
                            ? const Color(0xFF16A34A)
                            : colors.outline,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          f.feature,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final options = <({
                  String key,
                  String title,
                  String priceLabel,
                  bool selected,
                  bool isResetOption,
                })>[
                  if (canRenew)
                    for (final entry in plan.periodPrices.entries)
                      (
                        key: entry.key,
                        title: _periodLabel(context, entry.key),
                        priceLabel: formatPrice(entry.value),
                        selected: entry.key == selectedPeriod,
                        isResetOption: false,
                      ),
                  if (resetPriceCents != null && resetPriceCents! > 0)
                    (
                      key: xboardResetPeriod,
                      title: context.appLocalizations.resetTraffic,
                      priceLabel: formatPrice(resetPriceCents!),
                      selected: isReset,
                      isResetOption: true,
                    ),
                ];
                if (options.isEmpty) return const SizedBox.shrink();
                const spacing = 10.0;
                final columns = options.length == 1
                    ? 1
                    : (constraints.maxWidth >= 520 ? 3 : 2);
                final tileWidth =
                    (constraints.maxWidth - spacing * (columns - 1)) / columns;
                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    for (final option in options)
                      SizedBox(
                        width: tileWidth,
                        child: _PeriodOptionCard(
                          title: option.title,
                          priceLabel: option.priceLabel,
                          selected: option.selected,
                          enabled: !busy,
                          onTap: () => onPeriodChange(option.key),
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: buyDisabled ? null : onBuy,
                child: Text(
                  price == null
                      ? context.appLocalizations.buy
                      : '${isReset ? context.appLocalizations.resetTraffic : (isCurrent ? context.appLocalizations.renew : context.appLocalizations.buy)} · ${formatPrice(price)}',
                ),
              ),
            ),
            if (onResetTraffic != null && !isReset && resetPriceCents != null) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: busy ? null : onResetTraffic,
                  icon: const Icon(Icons.restart_alt, size: 18),
                  label: Text(
                    '${context.appLocalizations.resetTraffic} · ${formatPrice(resetPriceCents!)}',
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CheckoutResult {
  final XboardPaymentMethod method;
  final String? coupon;

  const _CheckoutResult({required this.method, this.coupon});
}

class _QrPaymentDialog extends StatefulWidget {
  final String payload;
  final String? tradeNo;

  const _QrPaymentDialog({required this.payload, this.tradeNo});

  @override
  State<_QrPaymentDialog> createState() => _QrPaymentDialogState();
}

class _QrPaymentDialogState extends State<_QrPaymentDialog> {
  static const _maxPollDuration = Duration(minutes: 15);
  Timer? _pollTimer;
  DateTime? _pollStartedAt;
  bool _checking = false;
  bool _pollTimedOut = false;

  @override
  void initState() {
    super.initState();
    final tradeNo = widget.tradeNo;
    if (tradeNo != null && tradeNo.isNotEmpty) {
      _pollStartedAt = DateTime.now();
      _pollTimer = Timer.periodic(const Duration(seconds: 3), (_) async {
        if (!mounted || _checking) return;
        if (_pollStartedAt != null &&
            DateTime.now().difference(_pollStartedAt!) >= _maxPollDuration) {
          _pollTimer?.cancel();
          _pollTimer = null;
          setState(() => _pollTimedOut = true);
          return;
        }
        _checking = true;
        try {
          final status = await xboardApi.getOrderStatus(tradeNo);
          if (!mounted) return;
          if (PremiumNotifier.resultForStatus(status) ==
              PendingOrderResult.activated) {
            _pollTimer?.cancel();
            Navigator.of(context, rootNavigator: true).pop(true);
          }
        } catch (_) {
        } finally {
          _checking = false;
        }
      });
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    final uri = Uri.tryParse(widget.payload);
    final scheme = uri?.scheme.toLowerCase() ?? '';
    final canLaunchExternal =
        uri != null &&
        (scheme == 'http' ||
            scheme == 'https' ||
            isAllowedExternalPaymentScheme(scheme));
    return CommonDialog(
      title: l.checkout,
      actions: [
        if (canLaunchExternal)
          TextButton(
            onPressed: () {
              launchExternalPaymentUri(uri, allowHttp: true);
            },
            child: Text(l.continueToPayment),
          ),
        FilledButton(
          onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
          child: Text(l.ivePaid),
        ),
      ],
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.scanWithPaymentApp,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            QrCodeView(data: widget.payload),
            const SizedBox(height: 12),
            if (widget.tradeNo != null && !_pollTimedOut)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox.square(
                    dimension: 12,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l.waitingForPayment,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(
                widget.payload,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: widget.payload));
                  globalState.showNotifier(l.copySuccess);
                },
                icon: const Icon(Icons.copy, size: 16),
                label: Text(l.copy),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckoutSheet extends StatefulWidget {
  final List<XboardPaymentMethod> methods;
  final int? planId;
  final String? period;

  /// Off when paying an order that already exists: its price was fixed when it
  /// was created, and a coupon field there would take input the panel ignores.
  final bool showCoupon;
  final int? orderAmountCents;
  final String Function(int cents) formatPrice;

  const _CheckoutSheet({
    required this.methods,
    this.planId,
    this.period,
    required this.formatPrice,
    this.showCoupon = true,
    this.orderAmountCents,
  });

  @override
  State<_CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends State<_CheckoutSheet> {
  late XboardPaymentMethod _method = widget.methods.first;
  final _couponController = TextEditingController();
  XboardCoupon? _appliedCoupon;
  String? _couponError;
  bool _checkingCoupon = false;

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  int get _discountCents {
    final base = widget.orderAmountCents;
    if (base == null || base <= 0 || _appliedCoupon == null) return 0;
    return _appliedCoupon!.discountFenFor(base);
  }

  int? get _discountedBaseCents {
    final base = widget.orderAmountCents;
    if (base == null) return null;
    return (base - _discountCents).clamp(0, base);
  }

  int _feeCentsFor(XboardPaymentMethod method, int baseAmount) {
    if (baseAmount <= 0 || !method.hasFee) return 0;
    return (baseAmount * (method.handlingFeePercent / 100)).round() +
        method.handlingFeeFixed;
  }

  Future<void> _applyCoupon() async {
    final code = _couponController.text.trim();
    if (code.isEmpty || widget.planId == null || widget.period == null) {
      return;
    }
    setState(() {
      _checkingCoupon = true;
      _couponError = null;
    });
    try {
      final coupon = await xboardApi.checkCoupon(
        code: code,
        planId: widget.planId!,
        period: widget.period!,
      );
      if (!mounted) return;
      setState(() {
        _appliedCoupon = coupon;
        _checkingCoupon = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _appliedCoupon = null;
        _couponError = e.toString();
        _checkingCoupon = false;
      });
    }
  }

  String? _feeSubtitle(AppLocalizations l, XboardPaymentMethod method) {
    if (!method.hasFee) return null;
    final parts = <String>[
      if (method.handlingFeePercent > 0) '${method.handlingFeePercent}%',
      if (method.handlingFeeFixed > 0)
        widget.formatPrice(method.handlingFeeFixed),
    ];
    final feeText = parts.join(' + ');
    final baseAmount = _discountedBaseCents;
    if (baseAmount == null || baseAmount <= 0) {
      return l.paymentFeeLabel('+$feeText');
    }
    final feeCents = _feeCentsFor(method, baseAmount);
    return l.paymentFeeLabel('+${widget.formatPrice(feeCents)} ($feeText)');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isLight = theme.brightness == Brightness.light;
    final l = context.appLocalizations;
    final baseCents = widget.orderAmountCents;
    final discountedBase = _discountedBaseCents;
    final feeCents = discountedBase != null
        ? _feeCentsFor(_method, discountedBase)
        : 0;
    final totalDue = discountedBase != null ? discountedBase + feeCents : null;

    return SafeArea(
      child: Padding(
        // Lift above the keyboard when the coupon field is focused.
        padding: EdgeInsets.fromLTRB(
          16,
          10,
          16,
          16 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.outlineVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    l.checkout,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  Material(
                    color: colors.surfaceContainerHighest.withValues(
                      alpha: isLight ? 0.65 : 0.45,
                    ),
                    shape: const CircleBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => Navigator.of(context).pop(),
                      customBorder: const CircleBorder(),
                      child: SizedBox.square(
                        dimension: 32,
                        child: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                l.paymentMethod,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              for (var i = 0; i < widget.methods.length; i++) ...[
                () {
                  final method = widget.methods[i];
                  final selected = _method.id == method.id;
                  final feeText = _feeSubtitle(l, method);
                  final bg = selected
                      ? colors.primary.withValues(alpha: isLight ? 0.06 : 0.14)
                      : (isLight ? Colors.white : colors.surfaceContainerLow);
                  final border = selected
                      ? colors.primary
                      : colors.outlineVariant.withValues(
                          alpha: isLight ? 0.65 : 0.4,
                        );
                  return Material(
                    color: bg,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: border,
                        width: selected ? 1.5 : 1.0,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => setState(() => _method = method),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            _PaymentBrandIcon(method: method),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    method.name,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (feeText != null) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      feeText,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: colors.onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: selected
                                      ? colors.primary
                                      : colors.outline,
                                  width: selected ? 2 : 1.5,
                                ),
                              ),
                              child: selected
                                  ? Center(
                                      child: Container(
                                        width: 10,
                                        height: 10,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: colors.primary,
                                        ),
                                      ),
                                    )
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }(),
                if (i < widget.methods.length - 1) const SizedBox(height: 10),
              ],
              const SizedBox(height: 14),
              if (widget.showCoupon) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _couponController,
                        textCapitalization: TextCapitalization.characters,
                        onChanged: (_) {
                          if (_appliedCoupon != null || _couponError != null) {
                            setState(() {
                              _appliedCoupon = null;
                              _couponError = null;
                            });
                          }
                        },
                        decoration: InputDecoration(
                          hintText: l.couponCodeOptional,
                          prefixIcon: const Icon(
                            Icons.local_offer_outlined,
                            size: 19,
                          ),
                          filled: true,
                          fillColor: isLight
                              ? colors.surfaceContainerLow
                              : colors.surfaceContainerHigh,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: colors.outlineVariant,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: colors.outlineVariant.withValues(
                                alpha: isLight ? 0.65 : 0.4,
                              ),
                            ),
                          ),
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 14,
                          ),
                          errorText: _couponError,
                        ),
                      ),
                    ),
                    if (widget.planId != null && widget.period != null) ...[
                      const SizedBox(width: 8),
                      SizedBox(
                        height: 48,
                        child: FilledButton.tonal(
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: _checkingCoupon ? null : _applyCoupon,
                          child: _checkingCoupon
                              ? const SizedBox.square(
                                  dimension: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(l.applyCoupon),
                        ),
                      ),
                    ],
                  ],
                ),
                if (_appliedCoupon != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    '${l.couponApplied(_appliedCoupon!.name)}'
                    '${_discountCents > 0 ? ' (-${widget.formatPrice(_discountCents)})' : ''}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: const Color(0xFF16A34A),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
              if (totalDue != null && baseCents != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isLight
                        ? colors.surfaceContainerLow
                        : colors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: colors.outlineVariant.withValues(
                        alpha: isLight ? 0.6 : 0.35,
                      ),
                    ),
                  ),
                  child: Column(
                    children: [
                      _PriceSummaryRow(
                        label: l.planPrice,
                        value: widget.formatPrice(baseCents),
                      ),
                      if (_discountCents > 0)
                        _PriceSummaryRow(
                          label: l.couponDiscount,
                          value: '-${widget.formatPrice(_discountCents)}',
                          valueColor: const Color(0xFF16A34A),
                        ),
                      if (feeCents > 0)
                        _PriceSummaryRow(
                          label: l.paymentFee,
                          value: '+${widget.formatPrice(feeCents)}',
                        ),
                      Divider(height: 16, color: colors.outlineVariant),
                      _PriceSummaryRow(
                        label: l.totalLabel,
                        value: widget.formatPrice(totalDue),
                        valueColor: colors.primary,
                        bold: true,
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () => Navigator.of(context).pop(
                    _CheckoutResult(
                      method: _method,
                      coupon: _couponController.text.trim().isEmpty
                          ? null
                          : _couponController.text.trim(),
                    ),
                  ),
                  child: Text(
                    l.continueToPayment,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: colors.onPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PeriodOptionCard extends StatelessWidget {
  final String title;
  final String priceLabel;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  const _PeriodOptionCard({
    required this.title,
    required this.priceLabel,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isLight = theme.brightness == Brightness.light;
    final bg = selected
        ? colors.primary
        : (isLight ? Colors.white : colors.surfaceContainerLow);
    final borderColor = selected
        ? colors.primary
        : colors.outlineVariant.withValues(alpha: isLight ? 0.65 : 0.40);
    final titleColor = selected ? colors.onPrimary : colors.onSurfaceVariant;
    final priceColor = selected ? colors.onPrimary : colors.onSurface;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: selected ? 1.5 : 1.0),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: colors.primary.withValues(alpha: isLight ? 0.25 : 0.35),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: titleColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  priceLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: priceColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PaymentBrandIcon extends StatelessWidget {
  final XboardPaymentMethod method;

  const _PaymentBrandIcon({required this.method});

  @override
  Widget build(BuildContext context) {
    final descriptor = '${method.name} ${method.icon ?? ''}'.toLowerCase();
    if (descriptor.contains('alipay') || descriptor.contains('支付宝')) {
      return _buildSquareBadge(
        const Color(0xFF1677FF),
        const Center(
          child: Text(
            '支',
            style: TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.w700,
              height: 1.0,
            ),
          ),
        ),
      );
    }
    if (descriptor.contains('wechat') ||
        descriptor.contains('wxpay') ||
        descriptor.contains('微信')) {
      return _buildSquareBadge(
        const Color(0xFF07C160),
        Center(
          child: CustomPaint(
            size: const Size(22, 22),
            painter: _WeChatPayLogoPainter(),
          ),
        ),
      );
    }
    if (descriptor.contains('usdt') ||
        descriptor.contains('crypto') ||
        descriptor.contains('trc') ||
        descriptor.contains('erc')) {
      return _buildSquareBadge(
        const Color(0xFF26A17B),
        const Center(
          child: Text(
            '₮',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              height: 1.0,
            ),
          ),
        ),
      );
    }
    if (descriptor.contains('paypal')) {
      return _buildSquareBadge(
        const Color(0xFF003087),
        const Center(
          child: Text(
            'P',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w900,
              height: 1.0,
            ),
          ),
        ),
      );
    }
    if (descriptor.contains('stripe') ||
        descriptor.contains('card') ||
        descriptor.contains('visa') ||
        descriptor.contains('master')) {
      return _buildSquareBadge(
        const Color(0xFF635BFF),
        const Center(
          child: Icon(
            Icons.credit_card_rounded,
            color: Colors.white,
            size: 20,
          ),
        ),
      );
    }
    return _buildSquareBadge(
      Theme.of(context).colorScheme.primary,
      const Center(
        child: Icon(
          Icons.account_balance_wallet_rounded,
          color: Colors.white,
          size: 20,
        ),
      ),
    );
  }

  Widget _buildSquareBadge(Color bg, Widget child) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: child,
    );
  }
}

class _WeChatPayLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final bubblePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // Speech bubble oval + tail mimicking the recognizable WeChat Pay emblem.
    final ovalRect = Rect.fromLTWH(w * 0.08, h * 0.14, w * 0.84, h * 0.66);
    canvas.drawOval(ovalRect, bubblePaint);
    final tail = Path()
      ..moveTo(w * 0.25, h * 0.72)
      ..lineTo(w * 0.16, h * 0.88)
      ..lineTo(w * 0.42, h * 0.78)
      ..close();
    canvas.drawPath(tail, bubblePaint);

    // Inner checkmark slash in WeChat green.
    final checkPaint = Paint()
      ..color = const Color(0xFF07C160)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.11
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final check = Path()
      ..moveTo(w * 0.30, h * 0.47)
      ..lineTo(w * 0.46, h * 0.60)
      ..lineTo(w * 0.73, h * 0.35);
    canvas.drawPath(check, checkPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PriceSummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool bold;

  const _PriceSummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = bold ? theme.textTheme.titleSmall : theme.textTheme.bodySmall;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Text(label, style: style),
          const Spacer(),
          Text(
            value,
            style: style?.copyWith(
              color: valueColor,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorRetry extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorRetry({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(message, textAlign: TextAlign.center),
          ),
          const SizedBox(height: 16),
          FilledButton.tonal(
            onPressed: onRetry,
            child: Text(context.appLocalizations.retry),
          ),
        ],
      ),
    );
  }
}

/// The two halves of the Premium page.
enum _PremiumTab { plans, orders }
