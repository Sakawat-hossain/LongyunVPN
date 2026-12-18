import 'dart:io';

import 'package:longyunvpn/common/common.dart';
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
  List<NavigationItem> navigationItems,
) {
  return Column(
    children: [
      for (final navigationItem in navigationItems) ...[
        ListItem.open(
          leading: navigationItem.icon,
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
    final navigationItems =
        ref.watch(moreToolsSelectorStateProvider).navigationItems;
    return Column(
      children: [
        ListHeader(title: context.appLocalizations.other),
        if (navigationItems.isNotEmpty) ...[
          _buildMoreToolsNavList(context, navigationItems),
          const Divider(height: 0),
        ],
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
    final developerMode = ref.watch(
      appSettingProvider.select((state) => state.developerMode),
    );
    final settingsItems = <Widget>[
      const _LocaleItem(),
      const _ThemeItem(),
      const _BackupItem(),
      if (system.isDesktop) const _HotkeyItem(),
      if (system.isWindows) const _LoopbackItem(),
      if (system.isAndroid) const _AccessItem(),
      const _ConfigItem(),
      const _AdvancedConfigItem(),
      const _SettingItem(),
      if (system.isDesktop) const _SplitTunnelItem(),
      const _DiagnosticsItem(),
      const _LeakTestItem(),
    ];
    final bodyChildren = <Widget>[
      for (var i = 0; i < settingsItems.length; i++) ...[
        settingsItems[i],
        if (i < settingsItems.length - 1) const Divider(height: 0),
      ],
      if (isMobile) ...[
        _MoreToolsOtherSection(enableDeveloperMode: developerMode),
        ListHeader(title: context.appLocalizations.about),
        const _InfoItem(),
        const AboutLinks(),
      ],
    ];
    return CommonScaffold(
      title: context.appLocalizations.settings,
      body: ListView.builder(
        itemCount: bodyChildren.length,
        itemBuilder: (_, index) => bodyChildren[index],
        padding: const EdgeInsets.only(bottom: 20),
      ),
    );
  }
}

class _LocaleItem extends ConsumerWidget {
  const _LocaleItem();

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
      leading: const Icon(Icons.language_outlined),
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
  const _ThemeItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.open(
      leading: const Icon(Icons.style),
      title: Text(context.appLocalizations.theme),
      subtitle: Text(context.appLocalizations.themeDesc),
      delegate: const OpenDelegate(widget: ThemeView()),
    );
  }
}

class _BackupItem extends StatelessWidget {
  const _BackupItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.open(
      leading: const Icon(Icons.cloud_sync),
      title: Text(context.appLocalizations.backupAndRestore),
      subtitle: Text(context.appLocalizations.backupAndRestoreDesc),
      delegate: const OpenDelegate(widget: BackupAndRestore()),
    );
  }
}

class _HotkeyItem extends StatelessWidget {
  const _HotkeyItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.open(
      leading: const Icon(Icons.keyboard),
      title: Text(context.appLocalizations.hotkeyManagement),
      subtitle: Text(context.appLocalizations.hotkeyManagementDesc),
      delegate: const OpenDelegate(widget: HotKeyView()),
    );
  }
}

class _LoopbackItem extends StatelessWidget {
  const _LoopbackItem();

  @override
  Widget build(BuildContext context) {
    return ListItem(
      leading: const Icon(Icons.lock),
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
  const _AccessItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.open(
      leading: const Icon(Icons.view_list),
      title: Text(context.appLocalizations.accessControl),
      subtitle: Text(context.appLocalizations.accessControlDesc),
      delegate: const OpenDelegate(widget: AccessView()),
    );
  }
}

class _ConfigItem extends StatelessWidget {
  const _ConfigItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.open(
      leading: const Icon(Icons.edit),
      title: Text(context.appLocalizations.basicConfig),
      subtitle: Text(context.appLocalizations.basicConfigDesc),
      delegate: const OpenDelegate(widget: ConfigView()),
    );
  }
}

class _AdvancedConfigItem extends StatelessWidget {
  const _AdvancedConfigItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.open(
      leading: const Icon(Icons.build),
      title: Text(context.appLocalizations.advancedConfig),
      subtitle: Text(context.appLocalizations.advancedConfigDesc),
      delegate: const OpenDelegate(widget: AdvancedConfigView()),
    );
  }
}

class _SettingItem extends StatelessWidget {
  const _SettingItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.open(
      leading: const Icon(Icons.settings),
      title: Text(context.appLocalizations.application),
      subtitle: Text(context.appLocalizations.applicationDesc),
      delegate: const OpenDelegate(widget: ApplicationSettingView()),
    );
  }
}

class _DiagnosticsItem extends StatelessWidget {
  const _DiagnosticsItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.open(
      leading: const Icon(Icons.network_check),
      title: Text(context.appLocalizations.diagnostics),
      subtitle: Text(context.appLocalizations.diagnosticsDesc),
      delegate: const OpenDelegate(widget: DiagnosticsView()),
    );
  }
}

class _SplitTunnelItem extends StatelessWidget {
  const _SplitTunnelItem();

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    return ListItem.open(
      leading: const Icon(Icons.call_split),
      title: Text(l.splitTunnelTitle),
      subtitle: Text(l.splitTunnelMenuDesc),
      delegate: const OpenDelegate(widget: SplitTunnelView()),
    );
  }
}

class _LeakTestItem extends StatelessWidget {
  const _LeakTestItem();

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    return ListItem.open(
      leading: const Icon(Icons.security),
      title: Text(l.leakTestTitle),
      subtitle: Text(l.leakTestMenuDesc),
      delegate: const OpenDelegate(widget: LeakTestView()),
    );
  }
}

class _DisclaimerItem extends ConsumerWidget {
  const _DisclaimerItem();

  @override
  Widget build(BuildContext context, ref) {
    return ListItem(
      leading: const Icon(Icons.gavel),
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
  const _DeveloperItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.open(
      leading: const Icon(Icons.developer_board),
      title: Text(context.appLocalizations.developerMode),
      delegate: const OpenDelegate(widget: DeveloperView()),
    );
  }
}
