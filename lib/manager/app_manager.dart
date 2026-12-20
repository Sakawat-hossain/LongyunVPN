import 'dart:async';

import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/core/controller.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/manager/window_manager.dart';
import 'package:longyunvpn/providers/providers.dart';
import 'package:longyunvpn/state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppStateManager extends ConsumerStatefulWidget {
  final Widget child;

  const AppStateManager({super.key, required this.child});

  @override
  ConsumerState<AppStateManager> createState() => _AppStateManagerState();
}

class _AppStateManagerState extends ConsumerState<AppStateManager>
    with WidgetsBindingObserver {
  int _resumeEpoch = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ref.listenManual(configProvider, (prev, next) {
      if (prev != next) {
        globalState.rootRef
            .read(storeActionProvider.notifier)
            .savePreferencesDebounce();
      }
    });
    ref.listenManual(needUpdateGroupsProvider, (prev, next) {
      if (prev != next) {
        globalState.rootRef
            .read(proxiesActionProvider.notifier)
            .updateGroupsDebounce();
      }
    });
    ref.listenManual(suspendProvider, (prev, next) {
      final isStart = ref.read(isStartProvider);
      if (prev != next && isStart) {
        debouncer.call(FunctionTag.suspend, () async {
          if (next == true) {
            await coreController.stopListener();
          } else {
            await coreController.startListener();
          }
        });
      }
    });
    if (system.isMacOS) {
      ref.listenManual(autoSetSystemDnsStateProvider, (prev, next) async {
        if (prev == next) {
          return;
        }
        final fakeIpRange = ref.read(
          patchClashConfigProvider.select((s) => s.dns.fakeIpRange),
        );
        if (next.a == true && next.b == true) {
          macOS?.updateDns(false, fakeIpRange: fakeIpRange);
        } else {
          macOS?.updateDns(true, fakeIpRange: fakeIpRange);
        }
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Future<void> didChangeAppLifecycleState(AppLifecycleState state) async {
    commonPrint.log('$state');
    if (state == AppLifecycleState.resumed) {
      final epoch = ++_resumeEpoch;
      permissions.check();
      render?.resume();
      // Reconcile native Android run state before resuming polling in case the
      // VPN was stopped via Quick Settings Tile or notification while backgrounded.
      if (system.isAndroid) {
        await ref.read(setupActionProvider.notifier).syncAndroidRunState();
        if (!mounted || epoch != _resumeEpoch) return;
      }
      // Resume the per-second traffic/runtime polling paused while backgrounded.
      ref.read(setupActionProvider.notifier).resumePolling();
      if (ref.read(authProvider).status == AuthStatus.loggedIn) {
        final pendingTradeNo = ref.read(premiumProvider).pendingTradeNo;
        final onPremium =
            ref.read(currentPageLabelProvider) == PageLabel.premium;
        if (pendingTradeNo != null) {
          unawaited(() async {
            try {
              final result = await ref
                  .read(premiumProvider.notifier)
                  .verifyPendingOrder();
              if (!mounted) return;
              if (result == PendingOrderResult.activated) {
                final l = context.appLocalizations;
                final syncFailed = ref.read(premiumProvider).accessSyncFailed;
                globalState.showNotifier(
                  syncFailed
                      ? l.accessSyncFailedHint
                      : l.subscriptionActiveImported,
                );
              }
            } catch (e) {
              commonPrint.log(
                'resume pending order verification failed: $e',
                logLevel: LogLevel.warning,
              );
            }
          }());
        } else if (onPremium) {
          ref.read(premiumProvider.notifier).loadOrders();
        }
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || epoch != _resumeEpoch) return;
        final ref = globalState.rootRef;
        if (system.isAndroid || system.isDesktop) {
          ref.read(coreActionProvider.notifier).tryStartCore();
        }
      });
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _resumeEpoch++;
      // Backgrounded: stop polling for stats nobody can see (saves battery).
      ref.read(setupActionProvider.notifier).pausePolling();
    }
  }

  @override
  void didChangePlatformBrightness() {
    globalState.rootRef.read(themeActionProvider.notifier).updateBrightness();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerHover: (_) {
        render?.resume();
      },
      child: widget.child,
    );
  }
}

class AppEnvManager extends StatelessWidget {
  final Widget child;

  const AppEnvManager({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    if (kDebugMode) {
      if (globalState.isPre) {
        return Banner(
          message: 'DEBUG',
          location: BannerLocation.topEnd,
          child: child,
        );
      }
    }
    if (globalState.isPre) {
      return Banner(
        message: 'PRE',
        location: BannerLocation.topEnd,
        child: child,
      );
    }
    return child;
  }
}

class AppSidebarContainer extends ConsumerWidget {
  final Widget child;

  const AppSidebarContainer({super.key, required this.child});

  // Widget _buildLoading() {
  //   return Consumer(
  //     builder: (_, ref, _) {
  //       final loading = ref.watch(loadingProvider);
  //       final isMobileView = ref.watch(isMobileViewProvider);
  //       return loading && !isMobileView
  //           ? RotatedBox(
  //               quarterTurns: 1,
  //               child: const LinearProgressIndicator(),
  //             )
  //           : Container();
  //     },
  //   );
  // }

  Widget _buildBackground({
    required BuildContext context,
    required Widget child,
  }) {
    final isLight = Theme.brightnessOf(context) == Brightness.light;
    final bgColor = isLight ? Colors.white : const Color(0xFF161920);
    return Material(
      color: bgColor,
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          border: Border(
            right: BorderSide(
              color: context.colorScheme.outlineVariant.withValues(
                alpha: isLight ? 0.35 : 0.25,
              ),
            ),
          ),
        ),
        child: child,
      ),
    );
  }

  void _updateSideBarWidth(WidgetRef ref, double contentWidth) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(sideWidthProvider.notifier).value =
          ref.read(viewSizeProvider.select((state) => state.width)) -
          contentWidth;
    });
  }

  void _handleToPage(PageLabel pageLabel) {
    globalState.rootRef
        .read(currentPageLabelProvider.notifier)
        .toPage(pageLabel);
  }

  Future<void> _handleLogout(BuildContext context, WidgetRef ref) async {
    final l = context.appLocalizations;
    final confirmed = await globalState.showMessage(
      title: l.logOut,
      message: TextSpan(text: l.logOutConfirm),
    );
    if (confirmed != true) return;
    await ref.read(authProvider.notifier).logout();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final navigationState = ref.watch(navigationStateProvider);
    final navigationItems = navigationState.navigationItems;
    final isMobileView = navigationState.viewMode == ViewMode.mobile;
    if (isMobileView) {
      return child;
    }
    final currentPageLabel = navigationState.pageLabel;
    final mainItems = navigationItems
        .where((item) => item.label != PageLabel.about)
        .toList();
    final aboutItem = navigationItems
        .where((item) => item.label == PageLabel.about)
        .firstOrNull;
    final showLabel = ref.watch(appSettingProvider).showLabel;
    final l = context.appLocalizations;
    final sidebarWidth = showLabel ? 212.0 : 72.0;

    return Row(
      children: [
        _buildBackground(
          context: context,
          child: SafeArea(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              width: sidebarWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (system.isMacOS) const SizedBox(height: 22),
                  WindowDragArea(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        showLabel ? 18 : 12,
                        12,
                        showLabel ? 10 : 12,
                        14,
                      ),
                      child: Row(
                      mainAxisAlignment: showLabel
                          ? MainAxisAlignment.spaceBetween
                          : MainAxisAlignment.center,
                      children: [
                        if (showLabel)
                          Flexible(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Image.asset(
                                  'assets/images/icon.png',
                                  width: 24,
                                  height: 24,
                                  filterQuality: FilterQuality.medium,
                                ),
                                const SizedBox(width: 9),
                                Flexible(
                                  child: Text(
                                    appName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.textTheme.titleMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: -0.2,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: showLabel
                              ? l.collapseSidebar
                              : l.expandSidebar,
                          onPressed: () {
                            ref
                                .read(appSettingProvider.notifier)
                                .update(
                                  (state) => state.copyWith(
                                    showLabel: !state.showLabel,
                                  ),
                                );
                          },
                          icon: showLabel
                              ? Icon(
                                  Icons.menu_open_rounded,
                                  size: 19,
                                  color: context.colorScheme.onSurfaceVariant,
                                )
                              : Image.asset(
                                  'assets/images/icon.png',
                                  width: 24,
                                  height: 24,
                                  filterQuality: FilterQuality.medium,
                                ),
                        ),
                      ],
                    ),
                  ),
                  ),
                  Expanded(
                    child: ScrollConfiguration(
                      behavior: HiddenBarScrollBehavior(),
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        itemCount: mainItems.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 3),
                        itemBuilder: (_, index) {
                          final item = mainItems[index];
                          final selected = item.label == currentPageLabel;
                          final labelText =
                              (isPlayStoreDistribution &&
                                  item.label == PageLabel.premium)
                              ? l.planLabel
                              : localizedMessageByKey(l, item.label.name);
                          return _SidebarNavItem(
                            icon: item.icon,
                            label: labelText,
                            selected: selected,
                            showLabel: showLabel,
                            onTap: () => _handleToPage(item.label),
                          );
                        },
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Divider(
                      height: 1,
                      color: context.colorScheme.outlineVariant.withValues(
                        alpha: 0.35,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 8, 10, 14),
                    child: Column(
                      children: [
                        if (aboutItem != null) ...[
                          _SidebarNavItem(
                            icon: aboutItem.icon,
                            label: l.about,
                            selected: currentPageLabel == PageLabel.about,
                            showLabel: showLabel,
                            onTap: () => _handleToPage(PageLabel.about),
                          ),
                          const SizedBox(height: 3),
                        ],
                        _SidebarNavItem(
                          icon: const Icon(Icons.logout_rounded),
                          label: l.logOut,
                          selected: false,
                          showLabel: showLabel,
                          isDestructive: true,
                          onTap: () => _handleLogout(context, ref),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          flex: 1,
          child: ClipRect(
            child: LayoutBuilder(
              builder: (_, constraints) {
                _updateSideBarWidth(ref, constraints.maxWidth);
                return child;
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _SidebarNavItem extends StatelessWidget {
  final Widget icon;
  final String label;
  final bool selected;
  final bool showLabel;
  final bool isDestructive;
  final VoidCallback onTap;

  const _SidebarNavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.showLabel,
    this.isDestructive = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final isLight = Theme.brightnessOf(context) == Brightness.light;
    final primary = scheme.primary;
    final fgColor = selected
        ? primary
        : isDestructive
        ? scheme.error.withValues(alpha: isLight ? 0.90 : 0.85)
        : (isLight ? const Color(0xFF475569) : scheme.onSurfaceVariant);
    final selectedBg = primary.withValues(alpha: isLight ? 0.10 : 0.18);

    final row = Material(
      color: selected ? selectedBg : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        hoverColor: selected
            ? selectedBg
            : isDestructive
            ? scheme.error.withValues(alpha: 0.08)
            : scheme.onSurface.withValues(alpha: 0.05),
        child: Container(
          height: 40,
          padding: EdgeInsets.symmetric(horizontal: showLabel ? 12 : 0),
          alignment: showLabel ? Alignment.centerLeft : Alignment.center,
          child: Row(
            mainAxisSize: showLabel ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: showLabel
                ? MainAxisAlignment.start
                : MainAxisAlignment.center,
            children: [
              IconTheme.merge(
                data: IconThemeData(color: fgColor, size: 19),
                child: icon,
              ),
              if (showLabel) ...[
                const SizedBox(width: 11),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: fgColor,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      fontSize: 13.5,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    if (showLabel) return row;
    return Tooltip(message: label, child: row);
  }
}
