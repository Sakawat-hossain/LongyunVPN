import 'dart:math';

import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/models/clash_config.dart';
import 'package:longyunvpn/models/common.dart';
import 'package:longyunvpn/providers/providers.dart';
import 'package:longyunvpn/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'card.dart';
import 'common.dart';
import 'node_status.dart';

typedef ProxyGroupViewKeyMap =
    Map<String, GlobalObjectKey<_ProxyGroupViewState>>;

class ProxiesTabView extends ConsumerStatefulWidget {
  /// Set to true while a proxy-group tab is showing and false on Node Status,
  /// so the Servers page can hide the delay-test button there (Node Status has
  /// its own per-node checks and a Refresh Status action).
  final ValueNotifier<bool>? groupTabActive;

  const ProxiesTabView({super.key, this.groupTabActive});

  static Map<String, PageStorageKey> pageListStoreMap = {};

  @override
  ConsumerState<ProxiesTabView> createState() => ProxiesTabViewState();
}

class ProxiesTabViewState extends ConsumerState<ProxiesTabView>
    with TickerProviderStateMixin {
  TabController? _tabController;
  final _hasMoreButtonNotifier = ValueNotifier<bool>(false);
  ProxyGroupViewKeyMap _keyMap = {};

  @override
  void initState() {
    super.initState();
    ref.listenManual(proxiesTabControllerStateProvider, (prev, next) {
      if (prev == next) {
        return;
      }
      if (!stringListEquality.equals(prev?.a, next.a)) {
        _destroyTabController();
        final groupNames = next.a;
        // Every proxy group, plus the Node Status tab among them.
        // +1 for it; must match the tabs rendered in build().
        final length = groupNames.isEmpty ? 0 : groupNames.length + 1;
        // Open on the first group. Status no longer leads, so tab 0 is a
        // server list — which is what the page is for.
        _updateTabController(length, 0);
      }
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _destroyTabController();
    super.dispose();
  }

  void scrollToGroupSelected() {
    final currentGroupName = getCurrentGroupName();
    _keyMap[currentGroupName]?.currentState?.scrollToSelected();
  }

  Future<void> delayTestCurrentGroup() async {
    final currentGroupName = getCurrentGroupName();
    final currentState = _keyMap[currentGroupName]?.currentState;
    await delayTest(currentState?.currentProxies ?? [], currentState?.testUrl);
  }

  Widget _buildGroupView(
    Group group, {
    required int columns,
    required ProxyCardType cardType,
  }) {
    return ProxyGroupView(
      key: _keyMap.updateCacheValue(
        group.name,
        () => GlobalObjectKey<_ProxyGroupViewState>(group.name),
      ),
      group: group,
      columns: columns,
      cardType: cardType,
    );
  }

  Widget _buildMoreButton() {
    return Consumer(
      builder: (_, ref, _) {
        final isMobileView = ref.watch(isMobileViewProvider);
        return IconButton(
          onPressed: _showMoreMenu,
          icon: isMobileView
              ? const Icon(Icons.expand_more)
              : const Icon(Icons.chevron_right),
        );
      },
    );
  }

  void _showMoreMenu() {
    showSheet(
      context: context,
      props: const SheetProps(isScrollControlled: false),
      builder: (_) {
        return AdaptiveSheetScaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Consumer(
              builder: (_, ref, _) {
                final state = ref.watch(proxiesTabControllerStateProvider);
                final groupNames = state.a;
                final currentGroupName = state.b;
                return SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    runSpacing: 8,
                    spacing: 8,
                    children: [
                      for (final groupName in groupNames)
                        SettingTextCard(
                          groupName,
                          onPressed: () {
                            final index = groupNames.indexWhere(
                              (item) => item == groupName,
                            );
                            if (index == -1) return;
                            _tabController?.animateTo(
                              tabIndexForGroup(index, groupNames.length),
                            );
                            updateCurrentGroupName(groupName);
                            Navigator.of(context).pop();
                          },
                          isSelected: groupName == currentGroupName,
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
          title: context.appLocalizations.proxyGroup,
        );
      },
    );
  }

  void _tabControllerListener([int? index]) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      int? groupIndex = index;
      if (groupIndex == -1) {
        return;
      }
      if (groupIndex == null) {
        final currentIndex = _tabController?.index;
        groupIndex = currentIndex;
      }
      final currentGroups = getCurrentGroups();
      // Node Status has no backing group, and it is no longer tab 0 — ask which
      // group a tab maps to rather than assuming an offset.
      final realIndex = groupIndex == null
          ? null
          : groupIndexForTab(groupIndex, currentGroups.length);
      widget.groupTabActive?.value = realIndex != null;
      if (realIndex == null) {
        return;
      }
      final currentGroup = currentGroups[realIndex];
      updateCurrentGroupName(currentGroup.name);
    });
  }

  void _destroyTabController() {
    _tabController?.removeListener(_tabControllerListener);
    _tabController?.dispose();
    _tabController = null;
  }

  void _updateTabController(int length, int index) {
    _destroyTabController();
    if (length == 0) {
      return;
    }
    final realIndex = index == -1 ? 0 : index;
    _tabController ??= TabController(
      length: length,
      initialIndex: realIndex,
      vsync: this,
    );
    _tabControllerListener(realIndex);
    _tabController?.addListener(_tabControllerListener);
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    ref.watch(themeSettingProvider.select((state) => state.textScale));
    final state = ref.watch(proxiesTabStateProvider.select((state) => state));
    final groups = state.groups;
    if (groups.isEmpty) {
      // Subscription loaded but produced no nodes — guide the user to refresh
      // instead of showing an empty tab strip.
      return const NoNodesHint();
    }
    if (_tabController == null) {
      // Transient state while the tab controller is (re)built.
      return const SizedBox.shrink();
    }
    _keyMap = {};
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NotificationListener<ScrollMetricsNotification>(
          onNotification: (scrollNotification) {
            _hasMoreButtonNotifier.value =
                scrollNotification.metrics.maxScrollExtent > 0;
            return false;
          },
          child: ValueListenableBuilder(
            valueListenable: _hasMoreButtonNotifier,
            builder: (_, value, child) {
              return Stack(
                alignment: AlignmentDirectional.centerStart,
                children: [
                  TabBar(
                    controller: _tabController,
                    padding: EdgeInsets.only(
                      left: 16,
                      right: 16 + (value ? 16 : 0),
                    ),
                    dividerColor: Colors.transparent,
                    indicatorColor: context.colorScheme.primary,
                    indicatorWeight: 2.5,
                    labelColor: context.colorScheme.primary,
                    unselectedLabelColor: context.colorScheme.onSurfaceVariant,
                    labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    unselectedLabelStyle: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(fontWeight: FontWeight.w500),
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    overlayColor: const WidgetStatePropertyAll(
                      Colors.transparent,
                    ),
                    // Groups lead; Node Status follows the first few of them.
                    // See nodeStatusTabIndex.
                    tabs: [
                      for (var i = 0; i <= groups.length; i++)
                        if (i == nodeStatusTabIndex(groups.length))
                          Tab(child: Text(appLocalizations.nodeStatus))
                        else
                          Tab(
                            child: Builder(
                              builder: (context) => EmojiText(
                                groups[groupIndexForTab(i, groups.length)!]
                                    .name,
                                style: DefaultTextStyle.of(context).style,
                              ),
                            ),
                          ),
                    ],
                  ),
                  if (value) Positioned(right: 0, child: child!),
                ],
              );
            },
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    context.colorScheme.surface.opacity10,
                    context.colorScheme.surface,
                  ],
                  stops: const [0.0, 0.1],
                ),
              ),
              child: _buildMoreButton(),
            ),
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              for (var i = 0; i <= groups.length; i++)
                if (i == nodeStatusTabIndex(groups.length))
                  const NodeStatusView()
                else
                  _buildGroupView(
                    groups[groupIndexForTab(i, groups.length)!],
                    columns: state.columns,
                    cardType: state.proxyCardType,
                  ),
            ],
          ),
        ),
      ],
    );
  }
}

class ProxyGroupView extends ConsumerStatefulWidget {
  final Group group;
  final int columns;
  final ProxyCardType cardType;

  const ProxyGroupView({
    super.key,
    required this.group,
    required this.columns,
    required this.cardType,
  });

  @override
  ConsumerState<ProxyGroupView> createState() => _ProxyGroupViewState();
}

class _ProxyGroupViewState extends ConsumerState<ProxyGroupView> {
  late final ScrollController _controller;

  List<Proxy> currentProxies = [];
  String? testUrl;
  ProxyQuickFilter _quickFilter = ProxyQuickFilter.all;

  @override
  void initState() {
    super.initState();
    _controller = ScrollController();
  }

  PageStorageKey _getPageStorageKey() {
    final profile = ref.read(currentProfileProvider);
    final key =
        '${profile?.id}_${ScrollPositionCacheKey.proxiesTabList.name}_${widget.group.name}';
    return ProxiesTabView.pageListStoreMap.updateCacheValue(
      key,
      () => PageStorageKey(key),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void scrollToSelected() {
    if (!_controller.hasClients || _controller.position.maxScrollExtent == 0) {
      return;
    }
    _controller.animateTo(
      min(
        16 +
            getScrollToSelectedOffset(
              groupName: widget.group.name,
              proxies: currentProxies,
            ),
        _controller.position.maxScrollExtent,
      ),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeIn,
    );
  }

  @override
  Widget build(BuildContext context) {
    final group = widget.group;
    final allRealProxies = realServerNodes(group.all);
    final proxies = _quickFilter == ProxyQuickFilter.all
        ? allRealProxies
        : allRealProxies
            .where((proxy) => matchesProxyQuickFilter(proxy, _quickFilter))
            .toList();
    testUrl = group.testUrl;
    currentProxies = proxies;
    if (allRealProxies.isEmpty) {
      // A group with no proxies (e.g. an empty Auto Select) — show the same
      // "No nodes found / please refresh" hint instead of a blank grid.
      return const NoNodesHint();
    }
    final availableFilters = ProxyQuickFilter.values.where((filter) {
      if (filter == ProxyQuickFilter.all || filter == _quickFilter) {
        return true;
      }
      return allRealProxies.any((p) => matchesProxyQuickFilter(p, filter));
    }).toList();

    return Column(
      children: [
        if (availableFilters.length > 1)
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              itemCount: availableFilters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, index) {
                final filter = availableFilters[index];
                final selected = _quickFilter == filter;
                return FilterChip(
                  label: Text(filter.label),
                  selected: selected,
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onSelected: (_) {
                    setState(() {
                      _quickFilter =
                          selected ? ProxyQuickFilter.all : filter;
                    });
                  },
                );
              },
            ),
          ),
        Expanded(
          child: proxies.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'No nodes match "${_quickFilter.label}"',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () {
                          setState(() => _quickFilter = ProxyQuickFilter.all);
                        },
                        child: const Text('Show All'),
                      ),
                    ],
                  ),
                )
              : CommonScrollBar(
                  controller: _controller,
                  child: GridView.builder(
                    key: _getPageStorageKey(),
                    controller: _controller,
                    padding: EdgeInsets.only(
                      top: availableFilters.length > 1 ? 8 : 16,
                      left: 16,
                      right: 16,
                      bottom: 96,
                    ),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: widget.columns,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      mainAxisExtent: getItemHeight(widget.cardType),
                    ),
                    itemCount: currentProxies.length,
                    itemBuilder: (_, index) {
                      final proxy = currentProxies[index];
                      return ProxyCard(
                        testUrl: group.testUrl,
                        groupType: group.type,
                        type: widget.cardType,
                        proxy: proxy,
                        groupName: group.name,
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }
}

class DelayTestButton extends StatefulWidget {
  final Future Function() onClick;

  const DelayTestButton({super.key, required this.onClick});

  @override
  State<DelayTestButton> createState() => _DelayTestButtonState();
}

class _DelayTestButtonState extends State<DelayTestButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  Future<void> _healthcheck() async {
    if (_controller.isAnimating) {
      return;
    }
    _controller.forward();
    await widget.onClick();
    if (mounted) {
      _controller.reverse();
    }
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _animation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutBack),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    return AnimatedBuilder(
      animation: _controller.view,
      builder: (_, child) {
        return FadeTransition(
          opacity: _animation,
          child: ScaleTransition(scale: _animation, child: child),
        );
      },
      child: CommonFloatingActionButton(
        onPressed: _healthcheck,
        label: appLocalizations.delayTest,
        icon: const Icon(Icons.network_ping),
      ),
    );
  }
}
