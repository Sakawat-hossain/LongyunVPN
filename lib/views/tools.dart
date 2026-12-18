import 'dart:io';

import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/l10n/l10n.dart';
import 'package:longyunvpn/models/models.dart';
import 'package:longyunvpn/providers/providers.dart';
import 'package:longyunvpn/state.dart';
import 'package:longyunvpn/views/about.dart';
import 'package:longyunvpn/views/access.dart';
import 'package:longyunvpn/views/application_setting.dart';
import 'package:longyunvpn/views/backup_and_restore.dart';
import 'package:longyunvpn/views/config/config.dart';
import 'package:longyunvpn/views/hotkey.dart';
import 'package:longyunvpn/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' show dirname, join;

import 'config/advanced.dart';
import 'developer.dart';
import 'diagnostics.dart';
import 'leak_test.dart';
import 'split_tunnel.dart';
import 'theme.dart';

Widget _buildMoreToolsNavList(
  BuildContext context,
  List<NavigationItem> navigationItems, {
  Color? badgeColor,
}) {
  return Column(
    children: [
      for (final navigationItem in navigationItems) ...[
        ListItem.open(
          leading: badgeColor != null
              ? _SettingsIconBadge(
                  icon: navigationItem.icon.icon ?? Icons.apps_outlined,
                  color: badgeColor,
                )
              : navigationItem.icon,
          title: Text(
            localizedMessageByKey(
              context.appLocalizations,
              navigationItem.label.name,
            ),
          ),
          subtitle: navigationItem.description != null
              ? Text(
                  localizedMessageByKey(
                    context.appLocalizations,
                    navigationItem.description!,
                  ),
                )
              : null,
          delegate: OpenDelegate(widget: navigationItem.builder(context)),
        ),
        if (navigationItems.last != navigationItem) const Divider(height: 0),
      ],
    ],
  );
}

class _MoreToolsOtherSection extends ConsumerWidget {
  final bool enableDeveloperMode;

  const _MoreToolsOtherSection({required this.enableDeveloperMode});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final navigationItems = ref
        .watch(moreToolsSelectorStateProvider)
        .navigationItems
        .where(
          (item) =>
              !(isPlayStoreDistribution && item.label == PageLabel.invite),
        )
        .toList();
    return Column(
      children: [
        ListHeader(title: context.appLocalizations.other),
        if (navigationItems.isNotEmpty) ...[
          _buildMoreToolsNavList(context, navigationItems),
          const Divider(height: 0),
        ],
        const _PrivacyPolicyItem(),
        const Divider(height: 0),
        const _TermsOfServiceItem(),
        const Divider(height: 0),
        const _DisclaimerItem(),
        if (enableDeveloperMode) ...[
          const Divider(height: 0),
          const _DeveloperItem(),
        ],
      ],
    );
  }
}

class ToolsView extends ConsumerStatefulWidget {
  const ToolsView({super.key});

  @override
  ConsumerState<ToolsView> createState() => _ToolViewState();
}

class _ToolViewState extends ConsumerState<ToolsView> {
  // About (was "More"): the app info entry.
  List<Widget> _getAboutList() {
    return generateSection(
      title: context.appLocalizations.about,
      items: [const _InfoItem()],
      isFirst: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm2 = ref.watch(
      appSettingProvider.select(
        (state) => VM2(state.locale, state.developerMode),
      ),
    );
    final items = [
      ..._getAboutList(),
      _MoreToolsOtherSection(enableDeveloperMode: vm2.b),
      // Update check + community links sit at the very bottom of the page.
      const AboutLinks(),
    ];
    return CommonScaffold(
      title: context.appLocalizations.tools,
      body: ListView.builder(
        key: toolsStoreKey,
        itemCount: items.length,
        itemBuilder: (_, index) => items[index],
        padding: const EdgeInsets.only(bottom: 20),
      ),
    );
  }
}

/// Settings page.
///
/// Desktop reaches this from the Home toolbar; mobile uses it directly as the
/// 5th bottom tab and appends the mobile-only tools, disclaimer, and about
/// sections below the core settings list.
class SettingsView extends ConsumerWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMobile = ref.watch(isMobileViewProvider);
    final l = context.appLocalizations;
    final developerMode = ref.watch(
      appSettingProvider.select((state) => state.developerMode),
    );
    final moreItems = ref
        .watch(moreToolsSelectorStateProvider)
        .navigationItems
        .where(
          (item) =>
              !(isPlayStoreDistribution && item.label == PageLabel.invite),
        )
        .toList();

    final generalItems = <Widget>[
      const _LocaleItem(useBadge: true),
      const _ThemeItem(useBadge: true),
      const _BackupItem(useBadge: true),
      const _SettingItem(useBadge: true),
      if (system.isDesktop) const _HotkeyItem(useBadge: true),
      if (system.isWindows) const _LoopbackItem(useBadge: true),
    ];

    final connectionItems = <Widget>[
      if (system.isAndroid) const _AccessItem(useBadge: true),
      const _ConfigItem(useBadge: true),
      const _AdvancedConfigItem(useBadge: true),
      if (system.isDesktop) const _SplitTunnelItem(useBadge: true),
    ];

    final diagnosticsItems = <Widget>[
      const _DiagnosticsItem(useBadge: true),
      const _LeakTestItem(useBadge: true),
    ];

    final legalItems = <Widget>[
      const _PrivacyPolicyItem(useBadge: true),
      const _TermsOfServiceItem(useBadge: true),
      const _DisclaimerItem(useBadge: true),
      if (developerMode) const _DeveloperItem(useBadge: true),
    ];

    return CommonScaffold(
      title: l.settings,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
        children: [
          _SettingsSectionHeader(title: l.generalSection),
          _SettingsGroupCard(items: generalItems),
          const SizedBox(height: 16),
          _SettingsSectionHeader(title: l.connectionSection),
          _SettingsGroupCard(items: connectionItems),
          const SizedBox(height: 16),
          _SettingsSectionHeader(title: l.diagnosticsAndMoreSection),
          _SettingsGroupCard(
            items: [
              ...diagnosticsItems,
              if (isMobile && moreItems.isNotEmpty)
                _buildMoreToolsNavList(
                  context,
                  moreItems,
                  badgeColor: const Color(0xFF0D9488),
                ),
            ],
          ),
          const SizedBox(height: 16),
          _SettingsSectionHeader(title: l.legalAndPrivacy),
          _SettingsGroupCard(items: legalItems),
          if (isMobile) ...[
            const SizedBox(height: 16),
            _SettingsSectionHeader(title: l.about),
            const _SettingsGroupCard(
              radius: 20,
              items: [
                _InfoItem(),
                AboutLinks(),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _LocaleItem extends ConsumerWidget {
  final bool useBadge;
  const _LocaleItem({this.useBadge = false});

  String _getLocaleString(BuildContext context, Locale? locale) {
    if (locale == null) return context.appLocalizations.defaultText;
    return localizedMessageByKey(context.appLocalizations, locale.toString());
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(
      appSettingProvider.select((state) => state.locale),
    );
    final subTitle = locale ?? context.appLocalizations.defaultText;
    final currentLocale = utils.getLocaleForString(locale);
    return ListItem<Locale?>.options(
      leading: useBadge
          ? const _SettingsIconBadge(
              icon: Icons.language_outlined,
              color: Color(0xFF2563EB),
            )
          : const Icon(Icons.language_outlined),
      title: Text(context.appLocalizations.language),
      subtitle: Text(
        localizedMessageByKey(context.appLocalizations, subTitle),
      ),
      delegate: OptionsDelegate(
        title: context.appLocalizations.language,
        options: [
          null,
          ...AppLocalizations.supportedLocales.where(
            (l) => l.toString() != 'zh',
          ),
        ],
        onChanged: (Locale? locale) {
          ref
              .read(appSettingProvider.notifier)
              .update((state) => state.copyWith(locale: locale?.toString()));
        },
        textBuilder: (locale) => _getLocaleString(context, locale),
        value: currentLocale,
      ),
    );
  }
}

class _ThemeItem extends StatelessWidget {
  final bool useBadge;
  const _ThemeItem({this.useBadge = false});

  @override
  Widget build(BuildContext context) {
    return ListItem.open(
      leading: useBadge
          ? const _SettingsIconBadge(
              icon: Icons.style_outlined,
              color: Color(0xFF7C3AED),
            )
          : const Icon(Icons.style),
      title: Text(context.appLocalizations.theme),
      subtitle: Text(context.appLocalizations.themeDesc),
      delegate: const OpenDelegate(widget: ThemeView()),
    );
  }
}

class _BackupItem extends StatelessWidget {
  final bool useBadge;
  const _BackupItem({this.useBadge = false});

  @override
  Widget build(BuildContext context) {
    return ListItem.open(
      leading: useBadge
          ? const _SettingsIconBadge(
              icon: Icons.cloud_sync_outlined,
              color: Color(0xFF0D9488),
            )
          : const Icon(Icons.cloud_sync),
      title: Text(context.appLocalizations.backupAndRestore),
      subtitle: Text(context.appLocalizations.backupAndRestoreDesc),
      delegate: const OpenDelegate(widget: BackupAndRestore()),
    );
  }
}

class _HotkeyItem extends StatelessWidget {
  final bool useBadge;
  const _HotkeyItem({this.useBadge = false});

  @override
  Widget build(BuildContext context) {
    return ListItem.open(
      leading: useBadge
          ? const _SettingsIconBadge(
              icon: Icons.keyboard_outlined,
              color: Color(0xFF475569),
            )
          : const Icon(Icons.keyboard),
      title: Text(context.appLocalizations.hotkeyManagement),
      subtitle: Text(context.appLocalizations.hotkeyManagementDesc),
      delegate: const OpenDelegate(widget: HotKeyView()),
    );
  }
}

class _LoopbackItem extends StatelessWidget {
  final bool useBadge;
  const _LoopbackItem({this.useBadge = false});

  @override
  Widget build(BuildContext context) {
    return ListItem(
      leading: useBadge
          ? const _SettingsIconBadge(
              icon: Icons.lock_outline,
              color: Color(0xFF475569),
            )
          : const Icon(Icons.lock),
      title: Text(context.appLocalizations.loopback),
      subtitle: Text(context.appLocalizations.loopbackDesc),
      onTap: () {
        windows?.runas(
          '"${join(dirname(Platform.resolvedExecutable), "EnableLoopback.exe")}"',
          '',
        );
      },
    );
  }
}

class _AccessItem extends StatelessWidget {
  final bool useBadge;
  const _AccessItem({this.useBadge = false});

  @override
  Widget build(BuildContext context) {
    return ListItem.open(
      leading: useBadge
          ? const _SettingsIconBadge(
              icon: Icons.view_list_outlined,
              color: Color(0xFF2563EB),
            )
          : const Icon(Icons.view_list),
      title: Text(context.appLocalizations.accessControl),
      subtitle: Text(context.appLocalizations.accessControlDesc),
      delegate: const OpenDelegate(widget: AccessView()),
    );
  }
}

class _ConfigItem extends StatelessWidget {
  final bool useBadge;
  const _ConfigItem({this.useBadge = false});

  @override
  Widget build(BuildContext context) {
    return ListItem.open(
      leading: useBadge
          ? const _SettingsIconBadge(
              icon: Icons.edit_outlined,
              color: Color(0xFFD97706),
            )
          : const Icon(Icons.edit),
      title: Text(context.appLocalizations.basicConfig),
      subtitle: Text(context.appLocalizations.basicConfigDesc),
      delegate: const OpenDelegate(widget: ConfigView()),
    );
  }
}

class _AdvancedConfigItem extends StatelessWidget {
  final bool useBadge;
  const _AdvancedConfigItem({this.useBadge = false});

  @override
  Widget build(BuildContext context) {
    return ListItem.open(
      leading: useBadge
          ? const _SettingsIconBadge(
              icon: Icons.build_outlined,
              color: appBrandColor,
            )
          : const Icon(Icons.build),
      title: Text(context.appLocalizations.advancedConfig),
      subtitle: Text(context.appLocalizations.advancedConfigDesc),
      delegate: const OpenDelegate(widget: AdvancedConfigView()),
    );
  }
}

class _SettingItem extends StatelessWidget {
  final bool useBadge;
  const _SettingItem({this.useBadge = false});

  @override
  Widget build(BuildContext context) {
    return ListItem.open(
      leading: useBadge
          ? const _SettingsIconBadge(
              icon: Icons.settings_outlined,
              color: Color(0xFF475569),
            )
          : const Icon(Icons.settings),
      title: Text(context.appLocalizations.application),
      subtitle: Text(context.appLocalizations.applicationDesc),
      delegate: const OpenDelegate(widget: ApplicationSettingView()),
    );
  }
}

class _DiagnosticsItem extends StatelessWidget {
  final bool useBadge;
  const _DiagnosticsItem({this.useBadge = false});

  @override
  Widget build(BuildContext context) {
    return ListItem.open(
      leading: useBadge
          ? const _SettingsIconBadge(
              icon: Icons.network_check_outlined,
              color: Color(0xFF16A34A),
            )
          : const Icon(Icons.network_check),
      title: Text(context.appLocalizations.diagnostics),
      subtitle: Text(context.appLocalizations.diagnosticsDesc),
      delegate: const OpenDelegate(widget: DiagnosticsView()),
    );
  }
}

class _SplitTunnelItem extends StatelessWidget {
  final bool useBadge;
  const _SplitTunnelItem({this.useBadge = false});

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    return ListItem.open(
      leading: useBadge
          ? const _SettingsIconBadge(
              icon: Icons.call_split_outlined,
              color: Color(0xFF2563EB),
            )
          : const Icon(Icons.call_split),
      title: Text(l.splitTunnelTitle),
      subtitle: Text(l.splitTunnelMenuDesc),
      delegate: const OpenDelegate(widget: SplitTunnelView()),
    );
  }
}

class _LeakTestItem extends StatelessWidget {
  final bool useBadge;
  const _LeakTestItem({this.useBadge = false});

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    return ListItem.open(
      leading: useBadge
          ? const _SettingsIconBadge(
              icon: Icons.security_outlined,
              color: Color(0xFFD97706),
            )
          : const Icon(Icons.security),
      title: Text(l.leakTestTitle),
      subtitle: Text(l.leakTestMenuDesc),
      delegate: const OpenDelegate(widget: LeakTestView()),
    );
  }
}

class _PrivacyPolicyItem extends StatelessWidget {
  final bool useBadge;
  const _PrivacyPolicyItem({this.useBadge = false});

  @override
  Widget build(BuildContext context) {
    return ListItem(
      leading: useBadge
          ? const _SettingsIconBadge(
              icon: Icons.privacy_tip_outlined,
              color: Color(0xFF2563EB),
            )
          : const Icon(Icons.privacy_tip_outlined),
      title: Text(context.appLocalizations.privacyPolicy),
      trailing: const Icon(Icons.launch, size: 18),
      onTap: () => globalState.openUrl(appPrivacyPolicyUrl),
    );
  }
}

class _TermsOfServiceItem extends StatelessWidget {
  final bool useBadge;
  const _TermsOfServiceItem({this.useBadge = false});

  @override
  Widget build(BuildContext context) {
    return ListItem(
      leading: useBadge
          ? const _SettingsIconBadge(
              icon: Icons.description_outlined,
              color: Color(0xFF0D9488),
            )
          : const Icon(Icons.description_outlined),
      title: Text(context.appLocalizations.termsOfService),
      trailing: const Icon(Icons.launch, size: 18),
      onTap: () => globalState.openUrl(appTermsOfServiceUrl),
    );
  }
}

class _DisclaimerItem extends ConsumerWidget {
  final bool useBadge;
  const _DisclaimerItem({this.useBadge = false});

  @override
  Widget build(BuildContext context, ref) {
    return ListItem(
      leading: useBadge
          ? const _SettingsIconBadge(
              icon: Icons.gavel_outlined,
              color: appBrandColor,
            )
          : const Icon(Icons.gavel),
      title: Text(context.appLocalizations.disclaimer),
      onTap: () async {
        final isDisclaimerAccepted = await globalState.showDisclaimer();
        if (!isDisclaimerAccepted) {
          await ref.read(systemActionProvider.notifier).handleExit();
        }
      },
    );
  }
}

/// About shown inline on the Tools page — no tap-through, since it is just app
/// info plus two links.
class _InfoItem extends StatelessWidget {
  const _InfoItem();

  @override
  Widget build(BuildContext context) {
    return const AboutContent();
  }
}

class _DeveloperItem extends StatelessWidget {
  final bool useBadge;
  const _DeveloperItem({this.useBadge = false});

  @override
  Widget build(BuildContext context) {
    return ListItem.open(
      leading: useBadge
          ? const _SettingsIconBadge(
              icon: Icons.developer_board_outlined,
              color: Color(0xFF7C3AED),
            )
          : const Icon(Icons.developer_board),
      title: Text(context.appLocalizations.developerMode),
      delegate: const OpenDelegate(widget: DeveloperView()),
    );
  }
}

class _SettingsSectionHeader extends StatelessWidget {
  final String title;
  const _SettingsSectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _SettingsGroupCard extends StatelessWidget {
  final List<Widget> items;
  final double radius;

  const _SettingsGroupCard({required this.items, this.radius = 18});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isLight = theme.brightness == Brightness.light;
    final bg = isLight ? Colors.white : colors.surfaceContainerLow;
    final borderColor = colors.outlineVariant.withValues(
      alpha: isLight ? 0.55 : 0.35,
    );
    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < items.length; i++) ...[
            items[i],
            if (i < items.length - 1) Divider(height: 0, color: borderColor),
          ],
        ],
      ),
    );
  }
}

class _SettingsIconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _SettingsIconBadge({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.brightnessOf(context) == Brightness.light;
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: color.withValues(alpha: isLight ? 0.12 : 0.22),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 18, color: color),
    );
  }
}
