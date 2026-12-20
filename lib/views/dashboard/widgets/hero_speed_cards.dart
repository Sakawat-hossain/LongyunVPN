import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/models/models.dart';
import 'package:longyunvpn/providers/app.dart';
import 'package:longyunvpn/widgets/widgets.dart';

/// Side-by-side Download and Upload live speed cards with area sparklines,
/// stacking vertically only on very narrow screens.
class HeroSpeedCards extends ConsumerWidget {
  const HeroSpeedCards({super.key});

  static const _seed = [Point(0, 0), Point(1, 0)];

  List<Point> _pointsFor(
    List<Traffic> traffics,
    num Function(Traffic t) selector,
  ) {
    final tail = traffics.length > 24
        ? traffics.sublist(traffics.length - 24)
        : traffics;
    return [
      ..._seed,
      for (var i = 0; i < tail.length; i++)
        Point((i + _seed.length).toDouble(), selector(tail[i]).toDouble()),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.appLocalizations;
    final theme = Theme.of(context);
    final isMobile = ref.watch(isMobileViewProvider);
    final traffics = ref.watch(trafficsProvider).list;
    final latest = traffics.isEmpty ? const Traffic() : traffics.last;
    final downPoints = _pointsFor(traffics, (t) => t.down);
    final upPoints = _pointsFor(traffics, (t) => t.up);

    return LayoutBuilder(
      builder: (_, constraints) {
        final downCard = _SpeedCard(
          icon: Icons.arrow_downward_rounded,
          label: l.downloadSpeed,
          speedText: '${latest.down.traffic.show}/s',
          points: downPoints,
          accent: theme.colorScheme.primary,
          isMobile: isMobile,
        );
        final upCard = _SpeedCard(
          icon: Icons.arrow_upward_rounded,
          label: l.uploadSpeed,
          speedText: '${latest.up.traffic.show}/s',
          points: upPoints,
          accent: theme.colorScheme.primary.withValues(alpha: 0.78),
          isMobile: isMobile,
        );

        if (constraints.maxWidth < 280) {
          return Column(
            children: [
              downCard,
              const SizedBox(height: 12),
              upCard,
            ],
          );
        }

        final spacing = constraints.maxWidth < 430 ? 10.0 : 14.0;
        return Row(
          children: [
            Expanded(child: downCard),
            SizedBox(width: spacing),
            Expanded(child: upCard),
          ],
        );
      },
    );
  }
}

class _SpeedCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String speedText;
  final List<Point> points;
  final Color accent;
  final bool isMobile;

  const _SpeedCard({
    required this.icon,
    required this.label,
    required this.speedText,
    required this.points,
    required this.accent,
    this.isMobile = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    return LayoutBuilder(
      builder: (_, cardConstraints) {
        final compact = cardConstraints.maxWidth < 195;
        final headerRow = Row(
          children: [
            Container(
              width: compact ? 22 : 24,
              height: compact ? 22 : 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accent.withValues(alpha: isLight ? 0.12 : 0.22),
              ),
              child: Icon(icon, size: compact ? 13 : 14, color: accent),
            ),
            SizedBox(width: compact ? 6 : 8),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        );

        final speedValue = FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            speedText,
            maxLines: 1,
            style: (compact
                    ? theme.textTheme.titleMedium
                    : theme.textTheme.titleLarge)
                ?.copyWith(
                  fontWeight: compact ? FontWeight.w800 : FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  letterSpacing: -0.3,
                ),
          ),
        );

        if (isMobile) {
          return Container(
            padding: compact
                ? const EdgeInsets.fromLTRB(12, 12, 12, 10)
                : const EdgeInsets.fromLTRB(14, 12, 14, 10),
            decoration: BoxDecoration(
              color: isLight
                  ? Colors.white
                  : theme.colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: theme.colorScheme.outlineVariant.withValues(
                  alpha: isLight ? 0.45 : 0.3,
                ),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isLight ? 0.04 : 0.2),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                headerRow,
                const SizedBox(height: 8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    speedText,
                    maxLines: 1,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 36,
                  child: LineChart(
                    gradient: true,
                    color: accent,
                    points: points,
                  ),
                ),
              ],
            ),
          );
        }

        return Container(
          padding: compact
              ? const EdgeInsets.fromLTRB(12, 12, 12, 12)
              : const EdgeInsets.fromLTRB(16, 14, 14, 14),
          decoration: BoxDecoration(
            color: isLight ? Colors.white : theme.colorScheme.surfaceContainer,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: theme.colorScheme.outlineVariant.withValues(
                alpha: isLight ? 0.45 : 0.3,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isLight ? 0.04 : 0.2),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              headerRow,
              SizedBox(height: compact ? 8 : 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(flex: 5, child: speedValue),
                  SizedBox(width: compact ? 6 : 8),
                  Expanded(
                    flex: 4,
                    child: SizedBox(
                      height: compact ? 32 : 40,
                      child: LineChart(
                        gradient: true,
                        color: accent,
                        points: points,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
