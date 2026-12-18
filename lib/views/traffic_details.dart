import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/models/models.dart';
import 'package:longyunvpn/providers/providers.dart';
import 'package:longyunvpn/views/dashboard/subscription_status.dart';
import 'package:longyunvpn/widgets/widgets.dart';

/// Dedicated Traffic Details page for the sidebar: shows plan quota & reset
/// schedule, live session upload/download totals, and daily billed traffic rows.
class TrafficDetailsView extends ConsumerStatefulWidget {
  const TrafficDetailsView({super.key});

  @override
  ConsumerState<TrafficDetailsView> createState() => _TrafficDetailsViewState();
}

class _TrafficDetailsViewState extends ConsumerState<TrafficDetailsView> {
  late Future<List<DailyTrafficPoint>> _dailyFuture = _fetchDaily();

  Future<List<DailyTrafficPoint>> _fetchDaily() async {
    final logs = await xboardApi.getTrafficLogs();
    return aggregateDailyTraffic(logs, maxDays: 31).reversed.toList();
  }

  Future<void> _reload() async {
    final future = _fetchDaily();
    setState(() => _dailyFuture = future);
    await Future.wait([
      ref.read(authProvider.notifier).refresh(),
      future.catchError((Object _) => const <DailyTrafficPoint>[]),
    ]);
  }

  static String _formatBytes(num bytes) {
    final gb = bytes / (1024 * 1024 * 1024);
    if (gb >= 1) return '${gb.toStringAsFixed(gb >= 100 ? 0 : 2)} GB';
    final mb = bytes / (1024 * 1024);
    if (mb >= 1) return '${mb.toStringAsFixed(1)} MB';
    final kb = bytes / 1024;
    if (kb >= 1) return '${kb.toStringAsFixed(0)} KB';
    return '${bytes.toInt()} B';
  }

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    final theme = Theme.of(context);
    final sessionTraffic = ref.watch(totalTrafficProvider);
    final isLight = theme.brightness == Brightness.light;
    final cardShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(
        color: theme.colorScheme.outlineVariant.withValues(
          alpha: isLight ? 0.45 : 0.3,
        ),
      ),
    );

    return CommonScaffold(
      title: l.traffic,
      actions: [
        IconButton(
          tooltip: l.refresh,
          onPressed: _reload,
          icon: const Icon(Icons.refresh_rounded),
        ),
      ],
      body: RefreshIndicator(
        onRefresh: _reload,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SubscriptionStatusCard(),
            const SizedBox(height: 16),
            Card(
              elevation: 0,
              margin: EdgeInsets.zero,
              color: theme.colorScheme.surfaceContainer,
              shape: cardShape,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.sessionTraffic,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _SessionMetricTile(
                            icon: Icons.arrow_downward_rounded,
                            label: l.download,
                            value: sessionTraffic.down.traffic.show,
                            accent: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _SessionMetricTile(
                            icon: Icons.arrow_upward_rounded,
                            label: l.upload,
                            value: sessionTraffic.up.traffic.show,
                            accent: theme.colorScheme.secondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 0,
              margin: EdgeInsets.zero,
              color: theme.colorScheme.surfaceContainer,
              shape: cardShape,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.dailyUsageHistory,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FutureBuilder<List<DailyTrafficPoint>>(
                      future: _dailyFuture,
                      builder: (_, snap) {
                        if (snap.connectionState == ConnectionState.waiting) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 24),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        if (snap.hasError) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    snap.error.toString(),
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ),
                                TextButton(
                                  onPressed: _reload,
                                  child: Text(l.retry),
                                ),
                              ],
                            ),
                          );
                        }
                        final rows = snap.data ?? const [];
                        if (rows.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            child: Center(
                              child: Text(
                                l.noData,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          );
                        }
                        var maxBytes = 1;
                        for (final r in rows) {
                          if (r.totalBytes > maxBytes) maxBytes = r.totalBytes;
                        }
                        return Column(
                          children: [
                            for (var i = 0; i < rows.length; i++) ...[
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: 90,
                                      child: Text(
                                        rows[i].dateKey,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: theme
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                      ),
                                    ),
                                    Expanded(
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(4),
                                        child: LinearProgressIndicator(
                                          value: (rows[i].totalBytes / maxBytes)
                                              .clamp(0.02, 1.0),
                                          minHeight: 7,
                                          backgroundColor: theme
                                              .colorScheme
                                              .surfaceContainerHighest,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    SizedBox(
                                      width: 78,
                                      child: Text(
                                        _formatBytes(rows[i].totalBytes),
                                        textAlign: TextAlign.right,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (i < rows.length - 1) const Divider(height: 0),
                            ],
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SessionMetricTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color accent;

  const _SessionMetricTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHigh.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: accent.withValues(alpha: 0.12),
            child: Icon(icon, size: 16, color: accent),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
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
