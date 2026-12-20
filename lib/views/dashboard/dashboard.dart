import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/manager/window_manager.dart';
import 'package:longyunvpn/providers/providers.dart';
import 'package:longyunvpn/state.dart';
import 'package:longyunvpn/views/account_center.dart';
import 'package:longyunvpn/views/dashboard/subscription_status.dart';
import 'package:longyunvpn/views/theme.dart';
import 'package:longyunvpn/widgets/widgets.dart';

import 'widgets/hero_connect_button.dart';
import 'widgets/hero_mode_bar.dart';
import 'widgets/hero_node_card.dart';
import 'widgets/hero_speed_cards.dart';
import 'widgets/routing_notice.dart';

/// Flagship centered connection dashboard matching the LongyunVPN redesign:
/// top quick toolbar, centered power hero button + timer pill, floating
/// mode/TUN bar, active node switcher card, and dual speed sparklines.
class DashboardView extends ConsumerStatefulWidget {
  const DashboardView({super.key});

  @override
  ConsumerState<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends ConsumerState<DashboardView> {
  int _noticeCount = 0;

  @override
  void initState() {
    super.initState();
    Future(() {
      if (!mounted) return;
      ref.read(authProvider.notifier).refresh();
      _loadNotices();
    });
  }

  Future<void> _loadNotices() async {
    final extras = await loadDashboardExtrasSafely(
      fetchNotices: () => xboardApi.getNotices(),
      fetchTrafficLogs: () async => const <XboardTrafficLog>[],
    );
    if (!mounted || extras.notices == null) return;
    final seenIds = await preferences.getSeenNoticeIds();
    if (!mounted) return;
    final unread = extras.notices!.where((n) => !seenIds.contains(n.id)).length;
    setState(() => _noticeCount = unread);
  }

  Future<void> _handleRestartCore() async {
    final coreStatus = ref.read(coreStatusProvider);
    if (coreStatus == CoreStatus.connecting) return;
    final tip = coreStatus == CoreStatus.connected
        ? context.appLocalizations.forceRestartCoreTip
        : context.appLocalizations.restartCoreTip;
    final res = await globalState.showMessage(message: TextSpan(text: tip));
    if (res != true) return;
    ref.read(coreActionProvider.notifier).restartCore();
  }

  void _pushPage(Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    final l = context.appLocalizations;
    final coreStatus = ref.watch(coreStatusProvider);
    final attempt = ref.watch(reconnectAttemptProvider);
    final isMobile = ref.watch(isMobileViewProvider);
    final themeMode = ref.watch(
      themeSettingProvider.select((state) => state.themeMode),
    );
    final isDark =
        themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            Theme.brightnessOf(context) == Brightness.dark);

    final brandTitle = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/images/icon.png',
          width: 22,
          height: 22,
          filterQuality: FilterQuality.medium,
        ),
        const SizedBox(width: 8),
        Text(
          appName,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );

    final Widget? warningChip = coreStatus != CoreStatus.connected
        ? _CoreWarningChip(
            coreStatus: coreStatus,
            attempt: attempt,
            onTap: _handleRestartCore,
          )
        : null;

    final trailingTools = <Widget>[
      _ToolbarIconButton(
        tooltip: l.language,
        icon: Icons.translate_rounded,
        onTap: () => showLanguagePickerSheet(context, ref),
      ),
      if (system.isDesktop) ...[
        const SizedBox(width: 4),
        const _ToolbarSystemProxyToggle(),
        const SizedBox(width: 4),
      ],
      if (!isPlayStoreDistribution)
        _ToolbarIconButton(
          tooltip: l.giftCardTitle,
          icon: Icons.redeem_rounded,
          onTap: () => _pushPage(const GiftCardView()),
        ),
      _ToolbarIconButton(
        tooltip: l.theme,
        icon: Icons.palette_outlined,
        onTap: () => _pushPage(const ThemeView()),
      ),
      if (system.isDesktop)
        _ToolbarIconButton(
          tooltip: isDark ? l.light : l.dark,
          icon: isDark ? Icons.wb_sunny_outlined : Icons.dark_mode_outlined,
          onTap: () {
            ref
                .read(themeSettingProvider.notifier)
                .update(
                  (state) => state.copyWith(
                    themeMode: isDark ? ThemeMode.light : ThemeMode.dark,
                  ),
                );
          },
        ),
      _ToolbarIconButton(
        tooltip: l.announcements,
        icon: Icons.notifications_none_rounded,
        showBadge: _noticeCount > 0,
        onTap: () async {
          await showNoticesSheet(
            context,
            onNoticesRead: () {
              if (mounted) setState(() => _noticeCount = 0);
            },
          );
          if (mounted) await _loadNotices();
        },
      ),
      if (system.isDesktop)
        _ToolbarIconButton(
          tooltip: l.settings,
          icon: Icons.tune_rounded,
          onTap: () => ref
              .read(currentPageLabelProvider.notifier)
              .toPage(PageLabel.settings),
        ),
    ];

    final topBar = hasInlineWindowControls
        ? LayoutBuilder(
            builder: (_, barConstraints) {
              final singleRowThreshold = warningChip == null ? 480.0 : 600.0;
              if (!isMobile && barConstraints.maxWidth >= singleRowThreshold) {
                final maxToolsWidth =
                    (barConstraints.maxWidth -
                            kWindowControlsWidth -
                            (warningChip != null ? 160.0 : 36.0))
                        .clamp(0.0, double.infinity);
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 2, 0, 2),
                  child: Row(
                    children: [
                      if (warningChip != null) Flexible(child: warningChip),
                      const Expanded(
                        child: WindowDragArea(
                          child: SizedBox(height: kWindowCaptionHeight),
                        ),
                      ),
                      ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: maxToolsWidth),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: trailingTools,
                          ),
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 18,
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        color: theme.colorScheme.outlineVariant.withValues(
                          alpha: 0.45,
                        ),
                      ),
                      const SizedBox(width: kWindowControlsWidth),
                    ],
                  ),
                );
              }
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: kWindowCaptionHeight,
                    child: Row(
                      children: [
                        if (isMobile)
                          Padding(
                            padding: const EdgeInsets.only(left: 16),
                            child: WindowDragArea(child: brandTitle),
                          ),
                        const Expanded(
                          child: WindowDragArea(child: SizedBox.expand()),
                        ),
                        const SizedBox(width: kWindowControlsWidth),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 2, 12, 4),
                    child: Row(
                      children: [
                        if (warningChip != null) ...[
                          Flexible(child: warningChip),
                          const SizedBox(width: 8),
                        ],
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: trailingTools,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          )
        : Padding(
            padding: EdgeInsets.fromLTRB(
              isMobile ? 16 : 24,
              isMobile ? 8 : 12,
              18,
              4,
            ),
            child: Row(
              children: [
                if (isMobile) ...[
                  brandTitle,
                  if (warningChip != null) const SizedBox(width: 10),
                ],
                if (warningChip != null) Flexible(child: warningChip),
                const SizedBox(width: 8),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: trailingTools,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );

    final showRoutingNotice = system.isWindows &&
        ref.watch(isStartProvider) &&
        !ref.watch(isConnectingProvider) &&
        !ref.watch(suspendProvider);
    final notice = showRoutingNotice
        ? RoutingNoticeKind.resolve(
            tun: ref.watch(realTunEnableProvider),
            strict: ref.watch(
              patchClashConfigProvider.select((s) => s.tun.strictRoute),
            ),
            proxy: ref.watch(networkSettingProvider.select((s) => s.systemProxy)),
          )
        : null;
    final heroUpper = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const HeroConnectButton(),
        const SizedBox(height: 12),
        const HeroStatusPill(),
        const SizedBox(height: 16),
        const HeroModeBar(),
        if (notice != null)
          RoutingNotice(
            kind: notice,
            onEnable: () =>
                ref.read(systemActionProvider.notifier).setStrictRouting(true),
          ),
      ],
    );

    final bottomCards = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const HeroNodeCard(),
        const SizedBox(height: 14),
        const HeroSpeedCards(),
        if (isLight) const SizedBox(height: 2),
      ],
    );

    final floatingNavInset = MobileFloatingNavScope.insetOf(context);
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: SafeArea(
        bottom: floatingNavInset == 0,
        child: Column(
          children: [
            topBar,
            // Anchored hero layout: power hero comfortably centered above, node
            // and speed cards anchored cleanly near the bottom edge.
            Expanded(
              child: ScrollConfiguration(
                behavior: HiddenBarScrollBehavior(),
                child: LayoutBuilder(
                  builder: (_, constraints) {
                    final horizontalPad = isMobile ? 16.0 : 28.0;
                    final minAnchoredHeight =
                        (isMobile ? 530.0 : 515.0) + floatingNavInset;
                    // Allow the localized notice to wrap at any text scale.
                    if (notice == null &&
                        constraints.maxHeight >= minAnchoredHeight) {
                      return Padding(
                        padding: EdgeInsets.fromLTRB(
                          horizontalPad,
                          16,
                          horizontalPad,
                          16 + floatingNavInset,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 740),
                            child: Column(
                              children: [
                                const Spacer(flex: 4),
                                heroUpper,
                                const Spacer(flex: 2),
                                bottomCards,
                              ],
                            ),
                          ),
                        ),
                      );
                    }
                    return SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPad,
                        8,
                        horizontalPad,
                        16 + floatingNavInset,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 740),
                          child: Column(
                            children: [
                              heroUpper,
                              const SizedBox(height: 22),
                              bottomCards,
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToolbarIconButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;
  final bool showBadge;

  const _ToolbarIconButton({
    required this.tooltip,
    required this.icon,
    required this.onTap,
    this.showBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: isLight ? Colors.white : theme.colorScheme.surfaceContainer,
          shape: CircleBorder(
            side: BorderSide(
              color: theme.colorScheme.outlineVariant.withValues(
                alpha: isLight ? 0.45 : 0.30,
              ),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: SizedBox.square(
              dimension: 34,
              child: Center(
                child: Badge(
                  isLabelVisible: showBadge,
                  smallSize: 7,
                  backgroundColor: theme.colorScheme.primary,
                  child: Icon(
                    icon,
                    size: 18,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ToolbarSystemProxyToggle extends ConsumerWidget {
  const _ToolbarSystemProxyToggle();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l = context.appLocalizations;
    final systemProxy = ref.watch(
      networkSettingProvider.select((state) => state.systemProxy),
    );
    return Tooltip(
      message: l.systemProxy,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 2, right: 4),
            child: Text(
              l.systemProxy,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          SizedBox(
            height: 24,
            child: FittedBox(
              fit: BoxFit.contain,
              child: Switch(
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                value: systemProxy,
                onChanged: (value) {
                  ref.read(systemActionProvider.notifier).setSystemProxy(value);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CoreWarningChip extends StatelessWidget {
  final CoreStatus coreStatus;
  final int attempt;
  final VoidCallback onTap;

  const _CoreWarningChip({
    required this.coreStatus,
    required this.attempt,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.appLocalizations;
    final label = switch (coreStatus) {
      CoreStatus.connecting when attempt > 0 => l.reconnecting(
        attempt,
        CoreAction.maxReconnectAttempts,
      ),
      CoreStatus.connecting => l.connecting,
      CoreStatus.disconnected => l.disconnected,
      CoreStatus.connected => l.connected,
    };
    final bg = coreStatus == CoreStatus.disconnected
        ? theme.colorScheme.errorContainer
        : theme.colorScheme.secondaryContainer;
    final fg = coreStatus == CoreStatus.disconnected
        ? theme.colorScheme.onErrorContainer
        : theme.colorScheme.onSecondaryContainer;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (coreStatus == CoreStatus.connecting)
              SizedBox.square(
                dimension: 12,
                child: CircularProgressIndicator(strokeWidth: 2, color: fg),
              )
            else
              Icon(Icons.restart_alt_rounded, size: 14, color: fg),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
