import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/l10n/l10n.dart';
import 'package:longyunvpn/providers/providers.dart';
import 'package:longyunvpn/views/account_center.dart';
import 'package:longyunvpn/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

enum ResetScheduleKind { none, today, inDays }

class ResetSchedule {
  final ResetScheduleKind kind;
  final int days;

  const ResetSchedule.none() : kind = ResetScheduleKind.none, days = 0;
  const ResetSchedule.today() : kind = ResetScheduleKind.today, days = 0;
  const ResetSchedule.inDays(this.days) : kind = ResetScheduleKind.inDays;

  bool get hasSchedule => kind != ResetScheduleKind.none;

  String? format(AppLocalizations l) => switch (kind) {
    ResetScheduleKind.none => null,
    ResetScheduleKind.today => l.resetsToday,
    ResetScheduleKind.inDays => days == 1 ? l.resetsInOneDay : l.resetsInDays(days),
  };
}

/// Resolves the next reset schedule from [sub], preferring `nextResetAt` and
/// falling back to the panel's `reset_day` (remaining days until reset).
ResetSchedule resolveResetSchedule(
  XboardSubscribeInfo? sub, {
  DateTime? now,
}) {
  if (sub == null) return const ResetSchedule.none();
  if (sub.nextResetAt != null && sub.nextResetAt! > 0) {
    final nowSec = (now ?? DateTime.now()).millisecondsSinceEpoch ~/ 1000;
    final diffSec = sub.nextResetAt! - nowSec;
    if (diffSec <= 0) {
      return const ResetSchedule.today();
    }
    return ResetSchedule.inDays((diffSec / 86400).ceil());
  }
  final remainingDays = sub.resetDay;
  if (remainingDays == null || remainingDays < 0) {
    return const ResetSchedule.none();
  }
  if (remainingDays == 0) {
    return const ResetSchedule.today();
  }
  return ResetSchedule.inDays(remainingDays);
}

class DailyTrafficPoint {
  final String dateKey;
  final String label;
  final int totalBytes;

  const DailyTrafficPoint({
    required this.dateKey,
    required this.label,
    required this.totalBytes,
  });
}

/// Groups traffic logs by the panel's `Asia/Shanghai` (UTC+8) accounting day
/// so multiple rate rows on the same date combine once without re-applying
/// `serverRate` (already billed by StatUserJob). Returns chronological order.
List<DailyTrafficPoint> aggregateDailyTraffic(
  List<XboardTrafficLog> logs, {
  int maxDays = 30,
}) {
  if (logs.isEmpty) return const [];
  final totalsByDay = <String, int>{};
  final labelsByDay = <String, String>{};
  for (final entry in logs) {
    if (entry.recordAt <= 0) continue;
    final shanghai = DateTime.fromMillisecondsSinceEpoch(
      entry.recordAt * 1000,
      isUtc: true,
    ).add(const Duration(hours: 8));
    final y = shanghai.year.toString().padLeft(4, '0');
    final m = shanghai.month.toString().padLeft(2, '0');
    final d = shanghai.day.toString().padLeft(2, '0');
    final key = '$y-$m-$d';
    totalsByDay[key] = (totalsByDay[key] ?? 0) + entry.totalBytes;
    labelsByDay[key] = '$m-$d';
  }
  final sortedKeys = totalsByDay.keys.toList()..sort();
  final sliced = sortedKeys.length > maxDays
      ? sortedKeys.sublist(sortedKeys.length - maxDays)
      : sortedKeys;
  return [
    for (final key in sliced)
      DailyTrafficPoint(
        dateKey: key,
        label: labelsByDay[key]!,
        totalBytes: totalsByDay[key]!,
      ),
  ];
}

/// Fetches dashboard notices and traffic logs independently so a failure or
/// unexpected row in one call cannot discard the other's results.
Future<({List<XboardNotice>? notices, List<XboardTrafficLog>? trafficLogs})>
loadDashboardExtrasSafely({
  required Future<List<XboardNotice>> Function() fetchNotices,
  required Future<List<XboardTrafficLog>> Function() fetchTrafficLogs,
}) async {
  Future<List<XboardNotice>?> safeNotices() async {
    try {
      return await fetchNotices();
    } catch (_) {
      return null;
    }
  }

  Future<List<XboardTrafficLog>?> safeLogs() async {
    try {
      return await fetchTrafficLogs();
    } catch (_) {
      return null;
    }
  }

  final results = await (safeNotices(), safeLogs()).wait;
  return (notices: results.$1, trafficLogs: results.$2);
}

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
    final extras = await loadDashboardExtrasSafely(
      fetchNotices: () => xboardApi.getNotices(),
      fetchTrafficLogs: () => xboardApi.getTrafficLogs(),
    );
    if (!mounted) return;
    setState(() {
      if (extras.notices != null) {
        _noticeCount = extras.notices!.length;
      }
      if (extras.trafficLogs != null) {
        _trafficLogs = extras.trafficLogs!;
      }
    });
  }

  static String? _formatResetCountdown(
    AppLocalizations l,
    XboardSubscribeInfo? sub,
  ) {
    return resolveResetSchedule(sub).format(l);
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
    final paidPlan = auth.hasPaidPlan;
    final exhausted = auth.isTrafficExhausted;

    // Status → color/label.
    final (Color statusColor, String statusText) = switch (true) {
      _ when exhausted => (const Color(0xFFE53935), l.statusTrafficExhausted),
      _ when !paidPlan || expired => (
        const Color(0xFFE53935),
        expired ? l.statusExpired : l.statusInactive,
      ),
      _ when daysLeft != null && daysLeft <= 7 => (
        const Color(0xFFFB8C00),
        l.statusExpiringSoon,
      ),
      _ => (const Color(0xFF43A047), l.statusActive),
    };

    final planName = sub?.plan?['name']?.toString();
    final total = sub?.transferEnable ?? user.transferEnable;
    final used = (sub?.u ?? 0) + (sub?.d ?? 0);
    final hasTraffic = total > 0;
    final usedFraction = hasTraffic ? (used / total).clamp(0.0, 1.0) : 0.0;
    final remaining = (total - used).clamp(0, total);
    // Surface a reset shortcut when a paid plan is running low or exhausted.
    final lowTraffic =
        exhausted || (active && hasTraffic && usedFraction >= 0.9);
    final resetLabel = _formatResetCountdown(l, sub);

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
                  tooltip: l.announcements,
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
                          _showChart ? l.hideChart : l.dailyTraffic,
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
                    label: Text(
                      expired || !paidPlan ? l.renewNow : l.managePlan,
                    ),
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
    final recent = aggregateDailyTraffic(logs);
    if (recent.isEmpty) return const SizedBox.shrink();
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
                      '${entry.label}: '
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
