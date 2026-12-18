import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/l10n/l10n.dart';
import 'package:longyunvpn/providers/providers.dart';
import 'package:longyunvpn/state.dart';
import 'package:longyunvpn/views/account_center.dart';
import 'package:longyunvpn/views/dashboard/subscription_status.dart';
import 'package:longyunvpn/views/theme.dart';
import 'package:longyunvpn/views/tools.dart';
import 'package:longyunvpn/widgets/widgets.dart';

import 'widgets/hero_connect_button.dart';
import 'widgets/hero_mode_bar.dart';
import 'widgets/hero_node_card.dart';
import 'widgets/hero_speed_cards.dart';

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
    setState(() => _noticeCount = extras.notices!.length);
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

  Future<void> _showLanguageSheet() async {
    final l = context.appLocalizations;
    final currentLocaleStr = ref.read(appSettingProvider).locale;
    final currentLocale = utils.getLocaleForString(currentLocaleStr);
    final options = <Locale?>[
      null,
      ...AppLocalizations.supportedLocales.where((loc) => loc.toString() != 'zh'),
    ];
    await showSheet(
      context: context,
      builder: (_) => AdaptiveSheetScaffold(
        title: l.language,
        body: ListView.separated(
          padding: const EdgeInsets.all(12),
          itemCount: options.length,
          separatorBuilder: (_, _) => const Divider(height: 0),
          itemBuilder: (ctx, index) {
            final loc = options[index];
            final label = loc == null
                ? ctx.appLocalizations.defaultText
                : localizedMessageByKey(ctx.appLocalizations, loc.toString());
            final selected = loc == currentLocale;
            return ListTile(
              title: Text(label),
              trailing: selected
                  ? Icon(
                      Icons.check_rounded,
                      color: Theme.of(ctx).colorScheme.primary,
                    )
                  : null,
              onTap: () {
                ref
                    .read(appSettingProvider.notifier)
                    .update((state) => state.copyWith(locale: loc?.toString()));
                Navigator.of(ctx).pop();
              },
            );
          },
        ),
      ),
    );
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

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            // Top toolbar: core status on left if degraded/reconnecting; clean
            // action icons + System Proxy toggle on right.
            Padding(
              padding: EdgeInsets.fromLTRB(isMobile ? 16 : 24, 12, 18, 4),
              child: Row(
                children: [
                  if (isMobile) ...[
                    Image.asset(
                      'assets/images/icon.png',
                      width: 24,
                      height: 24,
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
                  if (coreStatus != CoreStatus.connected) ...[
                    if (isMobile) const SizedBox(width: 10),
                    _CoreWarningChip(
                      coreStatus: coreStatus,
                      attempt: attempt,
                      onTap: _handleRestartCore,
                    ),
                  ],
                  const Spacer(),
                  _ToolbarIconButton(
                    tooltip: l.language,
                    icon: Icons.translate_rounded,
                    onTap: _showLanguageSheet,
                  ),
                  if (system.isDesktop) ...[
                    const SizedBox(width: 4),
                    _ToolbarSystemProxyToggle(),
                  ],
                  const SizedBox(width: 2),
                  _ToolbarIconButton(
                    tooltip: l.giftCardTitle,
                    icon: Icons.card_giftcard_outlined,
                    onTap: () => _pushPage(const GiftCardView()),
                  ),
                  _ToolbarIconButton(
                    tooltip: l.theme,
                    icon: Icons.palette_outlined,
                    onTap: () => _pushPage(const ThemeView()),
                  ),
                  _ToolbarIconButton(
                    tooltip: l.announcements,
                    icon: Icons.notifications_none_rounded,
                    showBadge: _noticeCount > 0,
                    onTap: () => showNoticesSheet(context),
                  ),
                  _ToolbarIconButton(
                    tooltip: l.settings,
                    icon: Icons.tune_rounded,
                    onTap: () => _pushPage(const SettingsView()),
                  ),
                ],
              ),
            ),
            // Centered hero stack
            Expanded(
              child: ScrollConfiguration(
                behavior: HiddenBarScrollBehavior(),
                child: LayoutBuilder(
                  builder: (_, constraints) {
                    return SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        isMobile ? 16 : 32,
                        12,
                        isMobile ? 16 : 32,
                        24,
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: (constraints.maxHeight - 36).clamp(
                            0.0,
                            double.infinity,
                          ),
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 660),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                const HeroConnectButton(),
                                const SizedBox(height: 16),
                                const HeroStatusPill(),
                                const SizedBox(height: 22),
                                const HeroModeBar(),
                                const SizedBox(height: 22),
                                const HeroNodeCard(),
                                const SizedBox(height: 14),
                                const HeroSpeedCards(),
                                if (isLight) const SizedBox(height: 4),
                              ],
                            ),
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
    return IconButton(
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      onPressed: onTap,
      icon: Badge(
        isLabelVisible: showBadge,
        smallSize: 7,
        backgroundColor: theme.colorScheme.primary,
        child: Icon(
          icon,
          size: 20,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _ToolbarSystemProxyToggle extends ConsumerWidget {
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
            padding: const EdgeInsets.only(left: 4, right: 4),
            child: Text(
              l.systemProxy,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          SizedBox(
            height: 26,
            child: FittedBox(
              fit: BoxFit.contain,
              child: Switch(
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                value: systemProxy,
                onChanged: (value) {
                  ref
                      .read(networkSettingProvider.notifier)
                      .update((state) => state.copyWith(systemProxy: value));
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
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: fg,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
