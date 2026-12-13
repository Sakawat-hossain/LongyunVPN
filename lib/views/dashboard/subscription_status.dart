import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/providers/providers.dart';
import 'package:longyunvpn/views/account_center.dart';
import 'package:longyunvpn/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// A premium-style subscription summary shown on the dashboard. It is purely
/// additive — it watches [authProvider] and rebuilds automatically whenever the
/// account info is refreshed from the Xboard API. It also pulls fresh account
/// info from the panel each time the dashboard opens, so usage/expiry stay
/// current after a profile/subscription update (which otherwise only refreshes
/// on app restart). Renders nothing when logged out.
class SubscriptionStatusCard extends ConsumerStatefulWidget {
  const SubscriptionStatusCard({super.key});

  @override
  ConsumerState<SubscriptionStatusCard> createState() =>
      _SubscriptionStatusCardState();
}

class _SubscriptionStatusCardState
    extends ConsumerState<SubscriptionStatusCard> {
  List<XboardTrafficLog> _trafficLogs = const [];
  int _noticeCount = 0;
  bool _showChart = false;

  @override
  void initState() {
    super.initState();
    // Re-fetch account info (traffic/expiry) whenever the dashboard is shown.
    Future(() {
      if (!mounted) return;
      ref.read(authProvider.notifier).refresh();
      _loadDashboardExtras();
    });
  }

  Future<void> _loadDashboardExtras() async {
    try {
      final results = await (
        xboardApi.getNotices(),
        xboardApi.getTrafficLogs(),
      ).wait;
      if (!mounted) return;
      setState(() {
        _noticeCount = results.$1.length;
        _trafficLogs = results.$2;
      });
    } catch (_) {}
  }

  static String? _formatResetCountdown(XboardSubscribeInfo? sub) {
    if (sub == null) return null;
    if (sub.nextResetAt != null && sub.nextResetAt! > 0) {
      final nowSec = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final diffSec = sub.nextResetAt! - nowSec;
      if (diffSec > 0) {
        final days = (diffSec / 86400).ceil();
        return 'Resets in ${days}d';
      }
    }
    if (sub.resetDay != null && sub.resetDay! > 0) {
      return 'Resets monthly (day ${sub.resetDay})';
    }
    return null;
  }

  static String _fmtBytes(num bytes) {
    final gb = bytes / (1024 * 1024 * 1024);
    if (gb >= 1) return '${gb.toStringAsFixed(gb >= 100 ? 0 : 1)} GB';
    final mb = bytes / (1024 * 1024);
    return '${mb.toStringAsFixed(0)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    if (auth.status != AuthStatus.loggedIn || auth.userInfo == null) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final l = context.appLocalizations;
    final user = auth.userInfo!;
    final sub = auth.subscribeInfo;

    final expiredAt = sub?.expiredAt ?? user.expiredAt;
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final expiryMs = expiredAt != null ? expiredAt * 1000 : null;
    final expired = expiryMs != null && expiryMs < nowMs;
    final daysLeft =
        expiryMs != null ? ((expiryMs - nowMs) / 86400000).ceil() : null;
    final active = auth.hasActiveSubscription;

    // Status → color/label.
    final (Color statusColor, String statusText) = switch (true) {
      _ when !active || expired => (
          const Color(0xFFE53935),
          expired ? l.statusExpired : l.statusInactive
        ),
      _ when daysLeft != null && daysLeft <= 7 => (
          const Color(0xFFFB8C00),
          l.statusExpiringSoon
        ),
      _ => (const Color(0xFF43A047), l.statusActive),
    };

    final planName = sub?.plan?['name']?.toString();
    final total = sub?.transferEnable ?? user.transferEnable;
    final used = (sub?.u ?? 0) + (sub?.d ?? 0);
    final hasTraffic = total > 0;
    final usedFraction = hasTraffic ? (used / total).clamp(0.0, 1.0) : 0.0;
    final remaining = (total - used).clamp(0, total);
    // Surface a reset shortcut when an active plan is running low on data.
    final lowTraffic = active && hasTraffic && usedFraction >= 0.9;
    final resetLabel = _formatResetCountdown(sub);

    // CommonCard keeps the radius, surface tone and grid spacing identical to
    // every other dashboard widget, and the status-tinted wash inside it gives
    // the card its own identity: it fades the current state's colour in from
    // the top-left, so an expiring or inactive plan is readable before you read
    // a single word.
    return CommonCard(
      padding: EdgeInsets.zero,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              statusColor.withValues(alpha: 0.10),
              statusColor.withValues(alpha: 0.0),
            ],
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: lock + Premium + status pill
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.workspace_premium, color: statusColor),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.premium, style: theme.textTheme.titleMedium),
                    if (planName != null && planName.isNotEmpty)
                      Text(
                        planName,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Announcements',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => showNoticesSheet(context),
                  icon: Badge(
                    isLabelVisible: _noticeCount > 0,
                    label: Text('$_noticeCount'),
                    child: const Icon(Icons.notifications_none, size: 20),
                  ),
                ),
                const SizedBox(width: 4),
                _StatusPill(color: statusColor, text: statusText),
              ],
            ),
            const SizedBox(height: 18),
            // Expiry + days-left
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.expires,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        )),
                    const SizedBox(height: 2),
                    Text(
                      expiryMs != null
                          ? DateFormat.yMMMd().format(
                              DateTime.fromMillisecondsSinceEpoch(expiryMs))
                          : l.noExpiry,
                      style: theme.textTheme.titleSmall,
                    ),
                  ],
                ),
                const Spacer(),
                _DaysLeft(
                  color: statusColor,
                  expired: expired,
                  daysLeft: daysLeft,
                ),
              ],
            ),
            if (hasTraffic) ...[
              const SizedBox(height: 18),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: usedFraction.toDouble(),
                  minHeight: 10,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  valueColor: AlwaysStoppedAnimation(statusColor),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    l.usedOfTotal(_fmtBytes(used), _fmtBytes(total)),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    l.amountLeft(_fmtBytes(remaining)),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              if (resetLabel != null || _trafficLogs.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (resetLabel != null)
                      Text(
                        resetLabel,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    const Spacer(),
                    if (_trafficLogs.isNotEmpty)
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        onPressed: () =>
                            setState(() => _showChart = !_showChart),
                        icon: Icon(
                          _showChart ? Icons.expand_less : Icons.bar_chart,
                          size: 16,
                        ),
                        label: Text(
                          _showChart ? 'Hide chart' : 'Daily traffic',
                          style: theme.textTheme.labelSmall,
                        ),
                      ),
                  ],
                ),
              ],
              if (_showChart && _trafficLogs.isNotEmpty) ...[
                const SizedBox(height: 8),
                _TrafficLogStrip(logs: _trafficLogs, accentColor: statusColor),
              ],
            ],
            const SizedBox(height: 18),
            Row(
              children: [
                if (lowTraffic) ...[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => ref
                          .read(currentPageLabelProvider.notifier)
                          .toPage(PageLabel.premium),
                      icon: const Icon(Icons.restart_alt, size: 20),
                      label: Text(l.resetData),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => ref
                        .read(currentPageLabelProvider.notifier)
                        .toPage(PageLabel.premium),
                    icon: const Icon(Icons.bolt, size: 20),
                    label: Text(expired || !active ? l.renewNow : l.managePlan),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final Color color;
  final String text;

  const _StatusPill({required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 9, color: color),
          const SizedBox(width: 6),
          Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

class _DaysLeft extends StatelessWidget {
  final Color color;
  final bool expired;
  final int? daysLeft;

  const _DaysLeft({
    required this.color,
    required this.expired,
    required this.daysLeft,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.appLocalizations;
    if (daysLeft == null) {
      return Text(l.lifetime,
          style: theme.textTheme.titleMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ));
    }
    if (expired) {
      return Text(l.statusExpired,
          style: theme.textTheme.titleMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ));
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          '$daysLeft',
          style: theme.textTheme.headlineSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(width: 4),
        Text(l.daysLeftLabel,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            )),
      ],
    );
  }
}

class _TrafficLogStrip extends StatelessWidget {
  final List<XboardTrafficLog> logs;
  final Color accentColor;

  const _TrafficLogStrip({required this.logs, required this.accentColor});

  @override
  Widget build(BuildContext context) {
    final recent = logs.take(30).toList().reversed.toList();
    var maxBytes = 1;
    for (final entry in recent) {
      if (entry.totalBytes > maxBytes) maxBytes = entry.totalBytes;
    }

    return SizedBox(
      height: 56,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final entry in recent)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 1.5),
                child: Tooltip(
                  message:
                      '${DateFormat('MM-dd').format(DateTime.fromMillisecondsSinceEpoch(entry.recordAt * 1000))}: '
                      '${_SubscriptionStatusCardState._fmtBytes(entry.totalBytes)}',
                  child: FractionallySizedBox(
                    heightFactor: (entry.totalBytes / maxBytes).clamp(0.12, 1.0),
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
