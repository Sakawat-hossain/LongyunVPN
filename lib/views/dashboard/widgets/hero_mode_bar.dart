import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/models/models.dart';
import 'package:longyunvpn/plugins/service.dart';
import 'package:longyunvpn/providers/providers.dart';

/// Floating horizontal mode/TUN pill bar matching the desktop redesign.
class HeroModeBar extends ConsumerWidget {
  const HeroModeBar({super.key});

  void _setMode(WidgetRef ref, Mode mode) {
    ref.read(setupActionProvider.notifier).changeMode(mode);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    final l = context.appLocalizations;
    final mode = ref.watch(
      patchClashConfigProvider.select((state) => state.mode),
    );
    final tunEnabled = system.isAndroid
        ? ref.watch(vpnSettingProvider.select((state) => state.enable))
        : ref.watch(
            patchClashConfigProvider.select((state) => state.tun.enable),
          );

    final primary = theme.colorScheme.primary;
    return LayoutBuilder(
      builder: (_, constraints) {
        final compact = constraints.maxWidth < 420;
        final ruleLabel = compact ? l.rule : l.ruleMode;
        final globalLabel = compact ? l.global : l.globalMode;
        final tunLabel = compact ? l.tun : l.tunMode;
        final cardBg = isLight
            ? Colors.white
            : theme.colorScheme.surfaceContainer;
        final cardBorder = theme.colorScheme.outlineVariant.withValues(
          alpha: isLight ? 0.45 : 0.30,
        );
        final cardShadows = [
          BoxShadow(
            color: Colors.black.withValues(alpha: isLight ? 0.045 : 0.22),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ];

        final modeCapsule = Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 5 : 6,
            vertical: compact ? 4 : 5,
          ),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: cardBorder),
            boxShadow: cardShadows,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _ModeChipButton(
                icon: compact ? null : Icons.alt_route_rounded,
                label: ruleLabel,
                selected: mode == Mode.rule,
                compact: compact,
                onTap: () => _setMode(ref, Mode.rule),
              ),
              const SizedBox(width: 4),
              _ModeChipButton(
                icon: compact ? null : Icons.language_rounded,
                label: globalLabel,
                selected: mode == Mode.global,
                compact: compact,
                onTap: () => _setMode(ref, Mode.global),
              ),
            ],
          ),
        );

        final tunCapsule = Container(
          padding: EdgeInsets.fromLTRB(
            compact ? 12 : 14,
            compact ? 4 : 5,
            compact ? 6 : 8,
            compact ? 4 : 5,
          ),
          decoration: BoxDecoration(
            color: tunEnabled
                ? Color.alphaBlend(
                    primary.withValues(alpha: isLight ? 0.08 : 0.16),
                    cardBg,
                  )
                : cardBg,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(
              color: tunEnabled
                  ? primary.withValues(alpha: isLight ? 0.28 : 0.42)
                  : cardBorder,
            ),
            boxShadow: cardShadows,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!compact) ...[
                Icon(
                  Icons.hub_outlined,
                  size: 16,
                  color: tunEnabled
                      ? primary
                      : theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                tunLabel,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: tunEnabled ? primary : theme.colorScheme.onSurface,
                ),
              ),
              SizedBox(width: compact ? 6 : 8),
              SizedBox(
                height: compact ? 24 : 26,
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: Switch(
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    activeThumbColor: theme.colorScheme.onPrimary,
                    activeTrackColor: primary,
                    value: tunEnabled,
                    onChanged: (value) {
                      if (system.isAndroid) {
                        ref
                            .read(vpnSettingProvider.notifier)
                            .update((state) => state.copyWith(enable: value));
                        if (ref.read(isStartProvider)) {
                          final sharedState = ref.read(sharedStateProvider);
                          final setupAction = ref.read(
                            setupActionProvider.notifier,
                          );
                          unawaited(() async {
                            await service?.syncState(
                              sharedState.needSyncSharedState,
                            );
                            await setupAction.handleStop();
                            await setupAction.updateStatus(true);
                          }());
                        }
                      } else {
                        ref.read(systemActionProvider.notifier).setTun(value);
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        );

        return FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              modeCapsule,
              if (!isPlayStoreDistribution) ...[
                SizedBox(width: compact ? 8 : 10),
                tunCapsule,
              ],
            ],
          ),
        );
      },
    );
  }
}

class _ModeChipButton extends StatelessWidget {
  final IconData? icon;
  final String label;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  const _ModeChipButton({
    this.icon,
    required this.label,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final fg = selected
        ? theme.colorScheme.onPrimary
        : theme.colorScheme.onSurfaceVariant;
    final radius = BorderRadius.circular(20);
    return Material(
      color: selected ? primary : Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        hoverColor: selected
            ? primary
            : theme.colorScheme.onSurface.withValues(alpha: 0.05),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 16 : 14,
            vertical: compact ? 7 : 8,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: compact ? 15 : 16, color: fg),
                SizedBox(width: compact ? 4 : 6),
              ],
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
