import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/models/models.dart';
import 'package:longyunvpn/providers/providers.dart';
import 'package:longyunvpn/state.dart';

/// Center circular power button and connection status pill matching the
/// flagship desktop & mobile hero layout.
class HeroConnectButton extends ConsumerStatefulWidget {
  const HeroConnectButton({super.key});

  @override
  ConsumerState<HeroConnectButton> createState() => _HeroConnectButtonState();
}

class _HeroConnectButtonState extends ConsumerState<HeroConnectButton>
    with TickerProviderStateMixin {
  late final AnimationController _toggleController;
  late final AnimationController _pulseController;
  bool _isStart = false;

  @override
  void initState() {
    super.initState();
    _isStart = ref.read(isStartProvider);
    _toggleController = AnimationController(
      vsync: this,
      value: _isStart ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 220),
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    if (_isStart) {
      _pulseController.repeat(reverse: true);
    }
    ref.listenManual(isStartProvider, (prev, next) {
      if (next != _isStart) {
        _isStart = next;
        _syncAnimations();
      }
    });
  }

  @override
  void dispose() {
    _toggleController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _syncAnimations() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_isStart) {
        _toggleController.forward();
        _pulseController.repeat(reverse: true);
      } else {
        _toggleController.reverse();
        _pulseController.stop();
        _pulseController.value = 0;
      }
    });
  }

  void _handleToggle() {
    final hasProfile = ref.read(profilesProvider).isNotEmpty;
    if (!hasProfile) {
      globalState.showNotifier(context.appLocalizations.noSubscription);
      ref.read(currentPageLabelProvider.notifier).toPage(PageLabel.premium);
      return;
    }
    _isStart = !_isStart;
    _syncAnimations();
    debouncer.call(FunctionTag.updateStatus, () {
      ref
          .read(setupActionProvider.notifier)
          .updateStatus(_isStart, isInit: !ref.read(initProvider));
    }, duration: commonDuration);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    final primary = theme.colorScheme.primary;
    final l = context.appLocalizations;

    return Semantics(
      button: true,
      label: _isStart ? l.disconnectAction : l.connectAction,
      child: Tooltip(
        message: _isStart ? l.disconnectAction : l.connectAction,
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: Listenable.merge([_toggleController, _pulseController]),
            builder: (_, _) {
              final t = _toggleController.value.clamp(0.0, 1.0);
              final pulse = _pulseController.value;
              final haloAlpha = ((isLight ? 0.24 : 0.34) + 0.14 * pulse) * t;
              final outerOrbitalSize = 182.0 + (2.0 * pulse * t);
              final middleOrbitalSize = 156.0 + (1.5 * pulse * t);
              final orbitalOuterColor = Color.lerp(
                theme.colorScheme.outlineVariant.withValues(
                  alpha: isLight ? 0.22 : 0.14,
                ),
                primary.withValues(alpha: (isLight ? 0.18 : 0.24) + 0.06 * pulse),
                t,
              )!;
              final orbitalMiddleColor = Color.lerp(
                theme.colorScheme.outlineVariant.withValues(
                  alpha: isLight ? 0.32 : 0.22,
                ),
                primary.withValues(alpha: (isLight ? 0.32 : 0.42) + 0.08 * pulse),
                t,
              )!;
              final outerRingColor = Color.lerp(
                isLight
                    ? const Color(0xFFEAECEF)
                    : theme.colorScheme.surfaceContainerHighest,
                primary.withValues(alpha: isLight ? 0.16 : 0.24),
                t,
              )!;
              final innerRingBorder = Color.lerp(
                Colors.transparent,
                primary.withValues(alpha: isLight ? 0.65 : 0.80),
                t,
              )!;
              final innerFill = Color.lerp(
                isLight ? Colors.white : const Color(0xFF1F242D),
                primary,
                t,
              )!;
              final borderColor = Color.lerp(
                theme.colorScheme.outlineVariant.withValues(
                  alpha: isLight ? 0.55 : 0.35,
                ),
                Colors.white.withValues(alpha: isLight ? 0.85 : 0.22),
                t,
              )!;
              final iconColor = Color.lerp(
                isLight ? const Color(0xFF334155) : theme.colorScheme.onSurface,
                theme.colorScheme.onPrimary,
                t,
              )!;

              return GestureDetector(
                onTap: _handleToggle,
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: SizedBox.square(
                    dimension: 184,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        if (t > 0.01)
                          Container(
                            width: 184,
                            height: 184,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  primary.withValues(
                                    alpha: (isLight ? 0.22 : 0.30) * t,
                                  ),
                                  primary.withValues(
                                    alpha: (isLight ? 0.06 : 0.10) * t,
                                  ),
                                  primary.withValues(alpha: 0.0),
                                ],
                                stops: const [0.45, 0.78, 1.0],
                              ),
                            ),
                          ),
                        Container(
                          width: outerOrbitalSize,
                          height: outerOrbitalSize,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: orbitalOuterColor,
                              width: 1.2,
                            ),
                          ),
                        ),
                        Container(
                          width: middleOrbitalSize,
                          height: middleOrbitalSize,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: orbitalMiddleColor,
                              width: 1.4,
                            ),
                          ),
                        ),
                        Container(
                          width: 132,
                          height: 132,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: outerRingColor,
                            border: Border.all(
                              color: innerRingBorder,
                              width: 1.5,
                            ),
                            boxShadow: [
                              if (t > 0.01) ...[
                                BoxShadow(
                                  color: primary.withValues(alpha: haloAlpha),
                                  blurRadius: 28 + 12 * pulse,
                                  spreadRadius: 3 + 4 * pulse,
                                ),
                                BoxShadow(
                                  color: primary.withValues(alpha: 0.18 * t),
                                  blurRadius: 12,
                                  spreadRadius: 1,
                                ),
                              ] else
                                BoxShadow(
                                  color: Colors.black.withValues(
                                    alpha: isLight ? 0.06 : 0.28,
                                  ),
                                  blurRadius: 22,
                                  offset: const Offset(0, 8),
                                ),
                            ],
                          ),
                          padding: const EdgeInsets.all(8),
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: innerFill,
                              border: Border.all(color: borderColor, width: 2.5),
                            ),
                            child: Center(
                              child: Icon(
                                Icons.power_settings_new_rounded,
                                size: 42,
                                color: iconColor,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class HeroStatusPill extends ConsumerWidget {
  const HeroStatusPill({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.appLocalizations;
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    final isStart = ref.watch(isStartProvider);
    final runTime = ref.watch(runTimeProvider);
    final suspend = ref.watch(suspendProvider);
    final coreStatus = ref.watch(coreStatusProvider);
    final attempt = ref.watch(reconnectAttemptProvider);

    int? activeDelay;
    if (isStart) {
      final groups = ref.watch(currentGroupsStateProvider).value;
      final profile = ref.watch(currentProfileProvider);
      final allGroups = ref.watch(groupsProvider);
      Group? activeGroup;
      if (groups.isNotEmpty) {
        final name = profile?.currentGroupName;
        activeGroup = (name != null && name.isNotEmpty)
            ? (groups.getGroup(name) ?? groups.first)
            : groups.first;
      }
      if (activeGroup != null) {
        final selectedState = computeRealSelectedProxyState(
          activeGroup.name,
          groups: allGroups,
          selectedMap: profile?.selectedMap ?? const <String, String>{},
        );
        if (selectedState.proxyName.isNotEmpty) {
          final testUrl = (selectedState.testUrl != null &&
                  selectedState.testUrl!.isNotEmpty)
              ? selectedState.testUrl
              : activeGroup.testUrl;
          activeDelay = ref.watch(
            delayProvider(
              proxyName: selectedState.proxyName,
              testUrl: testUrl,
            ),
          );
        }
      }
    }

    final Color dotColor;
    final String label;
    if (coreStatus == CoreStatus.connecting && attempt > 0) {
      dotColor = const Color(0xFFF59E0B);
      label = l.reconnecting(attempt, CoreAction.maxReconnectAttempts);
    } else if (suspend) {
      dotColor = const Color(0xFFF59E0B);
      label = l.suspended;
    } else if (isStart) {
      dotColor = const Color(0xFF22C55E);
      final delaySuffix = (activeDelay != null && activeDelay > 0)
          ? ' · $activeDelay ms'
          : '';
      label = '${l.connected} · ${utils.getTimeText(runTime)}$delaySuffix';
    } else {
      dotColor = isLight ? const Color(0xFFCBD5E1) : const Color(0xFF64748B);
      label = l.notConnected;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      decoration: BoxDecoration(
        color: isLight ? Colors.white : theme.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(
            alpha: isLight ? 0.45 : 0.3,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isLight ? 0.04 : 0.2),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
              color: isStart
                  ? theme.colorScheme.onSurface
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
