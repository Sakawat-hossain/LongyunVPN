import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/enum/enum.dart';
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
  bool _isActive = false;

  @override
  void initState() {
    super.initState();
    _isActive = _hasConnectionIntent;
    _toggleController = AnimationController(
      vsync: this,
      value: _isActive ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 220),
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );
    ref.listenManual(isStartProvider, (prev, next) => _refreshActive());
    ref.listenManual(isConnectingProvider, (prev, next) => _refreshActive());
    ref.listenManual(reconnectAttemptProvider, (_, _) => _refreshActive());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The faint expanding rings continue while disconnected. TickerMode
    // mutes offstage frames, and reduced motion keeps the static rings.
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulseController.stop();
    } else if (!_pulseController.isAnimating) {
      _pulseController.repeat();
    }
  }

  bool get _hasConnectionIntent =>
      ref.read(isStartProvider) ||
      ref.read(isConnectingProvider) ||
      (ref.read(reconnectAttemptProvider) > 0 &&
          ref.read(coreActionProvider.notifier).restoringTunnel);

  void _refreshActive() {
    final nextActive = _hasConnectionIntent;
    if (nextActive != _isActive) {
      setState(() => _isActive = nextActive);
      _syncAnimations();
    }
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
      if (_isActive) {
        _toggleController.forward();
      } else {
        _toggleController.reverse();
      }
    });
  }

  void _handleToggle() {
    if (_hasConnectionIntent) {
      ref.read(setupActionProvider.notifier).updateStatus(false, isInit: false);
      return;
    }
    final auth = ref.read(authProvider);
    final l = context.appLocalizations;
    if (auth.status == AuthStatus.loggedIn &&
        !auth.isOffline &&
        !auth.hasActiveSubscription) {
      globalState.showNotifier(
        auth.isTrafficExhausted
            ? l.statusTrafficExhausted
            : (auth.isExpired ? l.statusExpired : l.noSubscription),
      );
      ref.read(currentPageLabelProvider.notifier).toPage(PageLabel.premium);
      return;
    }
    final hasProfile = ref.read(profilesProvider).isNotEmpty;
    if (!hasProfile) {
      globalState.showNotifier(l.noSubscription);
      ref.read(currentPageLabelProvider.notifier).toPage(PageLabel.premium);
      return;
    }
    ref.read(setupActionProvider.notifier).updateStatus(true, isInit: false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    final primary = theme.colorScheme.primary;
    final l = context.appLocalizations;

    return Semantics(
      button: true,
      label: _isActive ? l.disconnectAction : l.connectAction,
      child: Tooltip(
        message: _isActive ? l.disconnectAction : l.connectAction,
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: Listenable.merge([_toggleController, _pulseController]),
            builder: (_, _) {
              final t = _toggleController.value.clamp(0.0, 1.0);
              final pulse = _pulseController.value;
              final breathe = 0.5 - 0.5 * _cosWave(pulse);
              final haloAlpha = ((isLight ? 0.24 : 0.34) + 0.14 * breathe) * t;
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
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 184 + (4 * t * breathe),
                          height: 184 + (4 * t * breathe),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                primary.withValues(
                                  alpha:
                                      (isLight ? 0.05 : 0.08) +
                                      (isLight ? 0.17 : 0.24) * t,
                                ),
                                primary.withValues(
                                  alpha:
                                      (isLight ? 0.015 : 0.03) +
                                      (isLight ? 0.05 : 0.08) * t,
                                ),
                                primary.withValues(alpha: 0.0),
                              ],
                              stops: const [0.45, 0.78, 1.0],
                            ),
                          ),
                        ),
                        for (var i = 0; i < 3; i++)
                          () {
                            final rawPhase = (pulse + i / 3) % 1.0;
                            final eased = Curves.easeOut.transform(rawPhase);
                            final ringSize =
                                134.0 + (48.0 + 12.0 * t) * eased;
                            final idleAlpha =
                                (1.0 - rawPhase) * (isLight ? 0.22 : 0.18);
                            final activeAlpha =
                                (1.0 - rawPhase) * (isLight ? 0.48 : 0.56);
                            final ringAlpha =
                                idleAlpha + (activeAlpha - idleAlpha) * t;
                            final idleColor = Color.lerp(
                              theme.colorScheme.outlineVariant,
                              primary,
                              0.45,
                            )!;
                            final ringColor = Color.lerp(
                              idleColor,
                              primary,
                              t,
                            )!.withValues(alpha: ringAlpha.clamp(0.0, 1.0));
                            return Container(
                              key: ValueKey('hero-ring-$i'),
                              width: ringSize,
                              height: ringSize,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: ringColor,
                                  width: 1.2 + 0.5 * (1.0 - rawPhase) * t,
                                ),
                              ),
                            );
                          }(),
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
                                  blurRadius: 28 + 12 * breathe,
                                  spreadRadius: 3 + 4 * breathe,
                                ),
                                BoxShadow(
                                  color: primary.withValues(alpha: 0.18 * t),
                                  blurRadius: 12,
                                  spreadRadius: 1,
                                ),
                              ] else
                                BoxShadow(
                                  color: primary.withValues(
                                    alpha:
                                        (isLight ? 0.04 : 0.08) +
                                        0.04 * breathe,
                                  ),
                                  blurRadius: 20 + 4 * breathe,
                                  offset: const Offset(0, 6),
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
  double _cosWave(double t) => math.cos(t * math.pi * 2);
}

class HeroStatusPill extends ConsumerWidget {
  const HeroStatusPill({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.appLocalizations;
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    final isStart = ref.watch(isStartProvider);
    final isConnecting = ref.watch(isConnectingProvider);
    final runTime = ref.watch(runTimeProvider);
    final suspend = ref.watch(suspendProvider);
    final coreStatus = ref.watch(coreStatusProvider);
    final attempt = ref.watch(reconnectAttemptProvider);
    final isLocalProxyOnly =
        isStart &&
        (system.isAndroid
            ? !ref.watch(vpnSettingProvider.select((s) => s.enable))
            : (!ref.watch(realTunEnableProvider) &&
                  !ref.watch(
                    networkSettingProvider.select((s) => s.systemProxy),
                  )));

    final Color dotColor;
    final String label;
    if (coreStatus == CoreStatus.connecting && attempt > 0) {
      dotColor = const Color(0xFFF59E0B);
      label = l.reconnecting(attempt, CoreAction.maxReconnectAttempts);
    } else if (isConnecting) {
      dotColor = const Color(0xFFF59E0B);
      label = l.connecting;
    } else if (isStart && suspend) {
      dotColor = const Color(0xFFF59E0B);
      label = l.suspended;
    } else if (isLocalProxyOnly) {
      dotColor = const Color(0xFFF59E0B);
      label = 'Local Proxy · ${utils.getTimeText(runTime)}';
    } else if (isStart) {
      dotColor = const Color(0xFF22C55E);
      label = '${l.connected} · ${utils.getTimeText(runTime)}';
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
              color: (isStart || isConnecting)
                  ? theme.colorScheme.onSurface
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
