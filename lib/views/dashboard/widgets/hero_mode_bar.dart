import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/enum/enum.dart';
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

    return LayoutBuilder(
      builder: (_, constraints) {
        final compact = constraints.maxWidth < 380;
        final tunLabel = compact ? l.tun : l.tunMode;
        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 6 : 8,
            vertical: compact ? 5 : 6,
          ),
          decoration: BoxDecoration(
            color: isLight ? Colors.white : theme.colorScheme.surfaceContainer,
            borderRadius: BorderRadius.circular(compact ? 22 : 16),
            border: Border.all(
              color: theme.colorScheme.outlineVariant.withValues(
                alpha: isLight ? 0.45 : 0.3,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isLight ? 0.045 : 0.22),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _ModeChipButton(
                  icon: Icons.alt_route_rounded,
                  label: l.ruleMode,
                  selected: mode == Mode.rule,
                  compact: compact,
                  onTap: () => _setMode(ref, Mode.rule),
                ),
                SizedBox(width: compact ? 4 : 6),
                _ModeChipButton(
                  icon: Icons.language_rounded,
                  label: l.globalMode,
                  selected: mode == Mode.global,
                  compact: compact,
                  onTap: () => _setMode(ref, Mode.global),
                ),
                if (!compact)
                  Container(
                    width: 1,
                    height: 20,
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    color: theme.colorScheme.outlineVariant.withValues(
                      alpha: 0.45,
                    ),
                  )
                else
                  const SizedBox(width: 8),
                if (!compact) ...[
                  Icon(
                    Icons.hub_outlined,
                    size: 16,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  tunLabel,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                SizedBox(width: compact ? 4 : 6),
                SizedBox(
                  height: compact ? 24 : 28,
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: Switch(
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      activeThumbColor: theme.colorScheme.onPrimary,
                      activeTrackColor: theme.colorScheme.primary,
                      value: tunEnabled,
                      onChanged: (value) {
                        if (system.isAndroid) {
                          ref
                              .read(vpnSettingProvider.notifier)
                              .update((state) => state.copyWith(enable: value));
                        } else {
                          ref
                              .read(patchClashConfigProvider.notifier)
                              .update(
                                (state) => state.copyWith.tun(enable: value),
                              );
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ModeChipButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  const _ModeChipButton({
    required this.icon,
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
    final radius = BorderRadius.circular(compact ? 16 : 10);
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
            horizontal: compact ? 10 : 14,
            vertical: compact ? 7 : 8,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: compact ? 15 : 16, color: fg),
              SizedBox(width: compact ? 4 : 6),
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
