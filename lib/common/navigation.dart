import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/models/models.dart';
import 'package:longyunvpn/views/views.dart';
import 'package:flutter/material.dart';

class Navigation {
  static Navigation? _instance;

  List<NavigationItem> getItems({
    bool openLogs = false,
    bool hasProxies = false,
  }) {
    return [
      NavigationItem(
        keep: false,
        icon: const Icon(Icons.home_outlined),
        label: PageLabel.dashboard,
        builder: (_) =>
            const DashboardView(key: GlobalObjectKey(PageLabel.dashboard)),
      ),
      NavigationItem(
        icon: const Icon(Icons.shopping_cart_outlined),
        label: PageLabel.premium,
        builder: (_) =>
            const PremiumView(key: GlobalObjectKey(PageLabel.premium)),
      ),
      NavigationItem(
        icon: const Icon(Icons.dns_outlined),
        label: PageLabel.proxies,
        builder: (_) =>
            const ProxiesView(key: GlobalObjectKey(PageLabel.proxies)),
        modes: const [NavigationItemMode.mobile, NavigationItemMode.desktop],
      ),
      NavigationItem(
        icon: const Icon(Icons.show_chart_rounded),
        label: PageLabel.connections,
        builder: (_) =>
            const ConnectionsView(key: GlobalObjectKey(PageLabel.connections)),
        description: 'connectionsDesc',
        modes: const [NavigationItemMode.desktop, NavigationItemMode.more],
      ),
      NavigationItem(
        icon: const Icon(Icons.pie_chart_outline_rounded),
        label: PageLabel.traffic,
        builder: (_) =>
            const TrafficDetailsView(key: GlobalObjectKey(PageLabel.traffic)),
        modes: const [NavigationItemMode.desktop, NavigationItemMode.more],
      ),
      NavigationItem(
        icon: const Icon(Icons.card_giftcard_outlined),
        label: PageLabel.invite,
        builder: (_) =>
            const InviteHubView(key: GlobalObjectKey(PageLabel.invite)),
        modes: const [NavigationItemMode.desktop, NavigationItemMode.more],
      ),
      NavigationItem(
        icon: const Icon(Icons.person_outline_rounded),
        label: PageLabel.account,
        builder: (_) =>
            const AccountView(key: GlobalObjectKey(PageLabel.account)),
        modes: const [NavigationItemMode.mobile, NavigationItemMode.desktop],
      ),
      NavigationItem(
        icon: const Icon(Icons.build_outlined),
        label: PageLabel.tools,
        builder: (_) => const ToolsView(key: GlobalObjectKey(PageLabel.tools)),
        modes: const [NavigationItemMode.desktop, NavigationItemMode.mobile],
      ),
      NavigationItem(
        icon: const Icon(Icons.headset_mic_outlined),
        label: PageLabel.support,
        builder: (_) =>
            const TicketsView(key: GlobalObjectKey(PageLabel.support)),
        modes: const [NavigationItemMode.desktop, NavigationItemMode.more],
      ),
      NavigationItem(
        icon: const Icon(Icons.folder_outlined),
        label: PageLabel.profiles,
        builder: (_) =>
            const ProfilesView(key: GlobalObjectKey(PageLabel.profiles)),
        modes: const [NavigationItemMode.more],
      ),
      NavigationItem(
        icon: const Icon(Icons.view_timeline_outlined),
        label: PageLabel.requests,
        builder: (_) =>
            const RequestsView(key: GlobalObjectKey(PageLabel.requests)),
        description: 'requestsDesc',
        modes: const [NavigationItemMode.more],
      ),
      NavigationItem(
        icon: const Icon(Icons.storage_outlined),
        label: PageLabel.resources,
        description: 'resourcesDesc',
        builder: (_) =>
            const ResourcesView(key: GlobalObjectKey(PageLabel.resources)),
        modes: const [NavigationItemMode.more],
      ),
      NavigationItem(
        icon: const Icon(Icons.adb_outlined),
        label: PageLabel.logs,
        builder: (_) => const LogsView(key: GlobalObjectKey(PageLabel.logs)),
        description: 'logsDesc',
        modes: openLogs ? const [NavigationItemMode.more] : const [],
      ),
      NavigationItem(
        icon: const Icon(Icons.settings_outlined),
        label: PageLabel.settings,
        builder: (_) =>
            const SettingsView(key: GlobalObjectKey(PageLabel.settings)),
        modes: const [NavigationItemMode.more],
      ),
    ];
  }

  Navigation._internal();

  factory Navigation() {
    _instance ??= Navigation._internal();
    return _instance!;
  }
}

final navigation = Navigation();
