import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/models/common.dart';
import 'package:longyunvpn/models/state.dart';
import 'package:longyunvpn/providers/providers.dart';
import 'package:longyunvpn/state.dart';
import 'package:longyunvpn/views/proxies/list.dart';
import 'package:longyunvpn/views/proxies/providers.dart';
import 'package:longyunvpn/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'common.dart';
import 'node_status.dart';
import 'setting.dart';
import 'tab.dart';

class ProxiesView extends ConsumerStatefulWidget {
  const ProxiesView({super.key});

  @override
  ConsumerState<ProxiesView> createState() => _ProxiesViewState();
}

class _ProxiesViewState extends ConsumerState<ProxiesView> {
  final GlobalKey<CommonScaffoldState> _scaffoldKey = GlobalKey();
  final GlobalKey<ProxiesTabViewState> _proxiesTabKey = GlobalKey();
  // False while the Node Status tab is showing, so the delay-test button is
  // hidden there (it has its own Refresh Status / per-node checks).
  final ValueNotifier<bool> _groupTabActive = ValueNotifier<bool>(false);
  bool _hasProviders = false;
  bool _isTab = false;

  List<Widget> _buildActions(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    return [
      if (_isTab)
        IconButton(
          onPressed: () {
            _proxiesTabKey.currentState?.scrollToGroupSelected();
          },
          icon: const Icon(Icons.adjust, weight: 1),
        ),
      CommonPopupBox(
        targetBuilder: (open) {
          return IconButton(
            onPressed: () {
              final isMobile = ref.read(isMobileViewProvider);
              open(offset: Offset(0, isMobile ? 0 : 20));
            },
            icon: const Icon(Icons.more_vert),
          );
        },
        popup: CommonPopupMenu(
          items: [
            PopupMenuItemData(
              icon: Icons.bolt,
              label: appLocalizations.quickConnect,
              onPressed: () => _quickConnect(context),
            ),
            if (!_isTab)
              PopupMenuItemData(
                icon: Icons.monitor_heart_outlined,
                label: appLocalizations.nodeStatus,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => CommonScaffold(
                        title: appLocalizations.nodeStatus,
                        body: const NodeStatusView(),
                      ),
                    ),
                  );
                },
              ),
            PopupMenuItemData(
              icon: Icons.tune,
              label: appLocalizations.settings,
              onPressed: () {
                showSheet(
                  context: context,
                  props: const SheetProps(isScrollControlled: true),
                  builder: (_) {
                    return AdaptiveSheetScaffold(
                      body: const ProxiesSetting(),
                      title: appLocalizations.settings,
                    );
                  },
                );
              },
            ),
            if (_hasProviders)
              PopupMenuItemData(
                icon: Icons.poll_outlined,
                label: appLocalizations.providers,
                onPressed: () {
                  showExtend(
                    context,
                    builder: (_) {
                      return const ProvidersView();
                    },
                  );
                },
              ),
          ],
        ),
      ),
    ];
  }

  Future<void> _quickConnect(BuildContext context) async {
    final l = context.appLocalizations;
    final groups = getGroups();
    final currentName = getCurrentGroupName() ?? '';
    final group =
        groups.getGroup(currentName) ??
        groups.where((g) => g.type == GroupType.Selector).firstOrNull ??
        groups.firstOrNull;
    if (group == null) return;
    final selected = await globalState.loadingRun<String?>(
      () => quickSelectFastest(group),
      title: l.quickConnect,
      tag: null,
    );
    if (!context.mounted) return;
    globalState.showNotifier(
      selected != null ? l.quickConnectedTo(selected) : l.quickConnectNoNode,
    );
  }

  Widget? _buildFAB() {
    if (!_isTab) return null;
    return ValueListenableBuilder<bool>(
      valueListenable: _groupTabActive,
      builder: (_, isGroupTab, _) {
        // Node Status has no group to delay-test.
        if (!isGroupTab) return const SizedBox.shrink();
        return DelayTestButton(
          onClick: () async {
            await _proxiesTabKey.currentState?.delayTestCurrentGroup();
          },
        );
      },
    );
  }

  void _onSearch(String value) {
    ref.read(queryProvider(QueryTag.proxies).notifier).value = value;
  }

  @override
  void initState() {
    super.initState();
    ref.listenManual(providersProvider.select((state) => state.isNotEmpty), (
      prev,
      next,
    ) {
      if (prev != next) {
        setState(() {
          _hasProviders = next;
        });
      }
    }, fireImmediately: true);
    ref.listenManual(
      proxiesStyleSettingProvider.select(
        (state) => state.type == ProxiesType.tab,
      ),
      (prev, next) {
        if (prev != next) {
          setState(() {
            _isTab = next;
          });
        }
      },
      fireImmediately: true,
    );
    ref.listenManual(
      currentPageLabelProvider.select((state) => state == PageLabel.proxies),
      (prev, next) {
        if (prev != next && next == false) {
          _scaffoldKey.currentState?.handleExitSearching();
        }
      },
    );
  }

  @override
  void dispose() {
    _groupTabActive.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Gate the whole Servers page. The list/tabs are shown only when the account
    // has an active subscription with a non-empty subscribe URL AND the
    // downloaded config actually yielded at least one proxy group with a
    // selectable node. Otherwise we show a clean empty state — "No Active
    // Subscription" when there is no usable plan, or "No Nodes Available" when
    // the subscription is active but produced no nodes. The tabs return
    // automatically once a valid subscription with nodes is loaded.
    final auth = ref.watch(authProvider);
    final subscribeUrlEmpty = auth.subscribeInfo != null &&
        auth.subscribeInfo!.subscribeUrl.isEmpty;
    if (!auth.hasActiveSubscription || subscribeUrlEmpty) {
      return CommonScaffold(
        key: _scaffoldKey,
        title: context.appLocalizations.proxies,
        body: NoSubscriptionView(
          trafficExhausted: auth.isTrafficExhausted,
        ),
      );
    }
    final rawGroups = ref.watch(groupsProvider);
    final mode = ref.watch(
      patchClashConfigProvider.select((state) => state.mode),
    );
    if (rawGroups.isEmpty || collectNodes(rawGroups).isEmpty) {
      return CommonScaffold(
        key: _scaffoldKey,
        title: context.appLocalizations.proxies,
        body: const NoSubscriptionView(noNodes: true),
      );
    }
    final groups = ref.watch(
      proxiesTabStateProvider.select((state) => state.groups),
    );
    final query = ref.watch(queryProvider(QueryTag.proxies));
    final proxiesType = ref.watch(
      proxiesStyleSettingProvider.select((state) => state.type),
    );
    final isLoading = ref.watch(loadingProvider(LoadingTag.proxies));
    final Widget body;
    if (mode == Mode.direct) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.alt_route, size: 44),
              const SizedBox(height: 12),
              Text(
                context.appLocalizations.direct,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              FilledButton.tonal(
                onPressed: () {
                  ref
                      .read(setupActionProvider.notifier)
                      .changeMode(Mode.rule);
                },
                child: Text(context.appLocalizations.rule),
              ),
            ],
          ),
        ),
      );
    } else if (groups.isEmpty && query.isNotEmpty) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.search_off, size: 44),
              const SizedBox(height: 12),
              Text(
                context.appLocalizations.noNodesFound,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              FilledButton.tonal(
                onPressed: () {
                  ref.read(queryProvider(QueryTag.proxies).notifier).value = '';
                  _scaffoldKey.currentState?.handleExitSearching();
                },
                child: Text(context.appLocalizations.reset),
              ),
            ],
          ),
        ),
      );
    } else {
      body = switch (proxiesType) {
        ProxiesType.tab => ProxiesTabView(
          key: _proxiesTabKey,
          groupTabActive: _groupTabActive,
        ),
        ProxiesType.list => const ProxiesListView(),
      };
    }
    return CommonScaffold(
      key: _scaffoldKey,
      isLoading: isLoading,
      resizeToAvoidBottomInset: false,
      floatingActionButton: _buildFAB(),
      actions: _buildActions(context),
      title: context.appLocalizations.proxies,
      searchState: AppBarSearchState(onSearch: _onSearch),
      body: body,
    );
  }
}
