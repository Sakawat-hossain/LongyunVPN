import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/core/controller.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/models/models.dart';
import 'package:longyunvpn/widgets/widgets.dart';
import 'package:super_sliver_list/super_sliver_list.dart';

import 'item.dart';

enum ConnectionNetworkFilter { all, tcp, udp }

enum ConnectionSortBy { newest, download, upload, host }

class ConnectionsView extends ConsumerStatefulWidget {
  @visibleForTesting
  final Future<List<TrackerInfo>> Function()? fetchConnectionsOverride;
  @visibleForTesting
  final Future<void> Function(String id)? closeConnectionOverride;
  @visibleForTesting
  final VoidCallback? closeAllOverride;

  const ConnectionsView({
    super.key,
    this.fetchConnectionsOverride,
    this.closeConnectionOverride,
    this.closeAllOverride,
  });

  @override
  ConsumerState<ConnectionsView> createState() => _ConnectionsViewState();
}

class _ConnectionsViewState extends ConsumerState<ConnectionsView>
    with WidgetsBindingObserver {
  final _connectionsStateNotifier = ValueNotifier<TrackerInfosState>(
    const TrackerInfosState(),
  );
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  ConnectionNetworkFilter _networkFilter = ConnectionNetworkFilter.all;
  ConnectionSortBy _sortBy = ConnectionSortBy.newest;
  Timer? timer;
  bool _isTickerEnabled = true;
  bool _isAppResumed = true;
  bool _isPaused = false;
  bool _pollScheduled = false;

  bool get _shouldPoll =>
      mounted && _isTickerEnabled && _isAppResumed && !_isPaused;

  void _onSearch(String value) {
    _connectionsStateNotifier.value = _connectionsStateNotifier.value.copyWith(
      query: value,
    );
  }

  void _addKeyword(String keyword) {
    final trimmed = keyword.trim();
    if (trimmed.isEmpty) return;
    final current = _connectionsStateNotifier.value.keywords;
    if (current.contains(trimmed)) return;
    _connectionsStateNotifier.value = _connectionsStateNotifier.value.copyWith(
      keywords: [...current, trimmed],
    );
  }

  void _removeKeyword(String keyword) {
    final current = _connectionsStateNotifier.value.keywords;
    _connectionsStateNotifier.value = _connectionsStateNotifier.value.copyWith(
      keywords: current.where((k) => k != keyword).toList(),
    );
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _networkFilter = ConnectionNetworkFilter.all;
    });
    _connectionsStateNotifier.value = _connectionsStateNotifier.value.copyWith(
      query: '',
      keywords: const [],
    );
  }

  void _togglePaused() {
    setState(() {
      _isPaused = !_isPaused;
    });
    if (_isPaused) {
      _stopPolling();
    } else {
      _startPollingIfNeeded();
    }
  }

  void _stopPolling() {
    timer?.cancel();
    timer = null;
    _pollScheduled = false;
  }

  void _startPollingIfNeeded() {
    if (!_shouldPoll || _pollScheduled || timer != null) return;
    _pollScheduled = true;
    _updateConnectionsTask();
  }

  Future<void> _updateConnectionsTask() async {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _pollScheduled = false;
      if (!_shouldPoll) return;
      await _updateConnections();
      if (!_shouldPoll) return;
      timer?.cancel();
      timer = Timer(const Duration(seconds: 1), () {
        timer = null;
        if (_shouldPoll) {
          _updateConnectionsTask();
        }
      });
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final enabled = TickerMode.valuesOf(context).enabled;
    if (enabled != _isTickerEnabled) {
      _isTickerEnabled = enabled;
    }
    if (_shouldPoll) {
      _startPollingIfNeeded();
    } else {
      _stopPolling();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _isAppResumed = state == AppLifecycleState.resumed;
    if (_shouldPoll) {
      _startPollingIfNeeded();
    } else {
      _stopPolling();
    }
  }

  Future<void> _updateConnections() async {
    // Keep polling alive even if a single fetch fails during core restart.
    try {
      final fetcher = widget.fetchConnectionsOverride;
      final trackerInfos = fetcher != null
          ? await fetcher()
          : await coreController.getConnections();
      if (!mounted) return;
      _connectionsStateNotifier.value = _connectionsStateNotifier.value
          .copyWith(trackerInfos: trackerInfos);
    } catch (error) {
      commonPrint.log(
        'updateConnections error: $error',
        logLevel: LogLevel.warning,
      );
    }
  }

  Future<void> _handleBlockConnection(String id) async {
    final closer = widget.closeConnectionOverride;
    if (closer != null) {
      await closer(id);
    } else {
      await coreController.closeConnection(id);
    }
    await _updateConnections();
  }

  Future<void> _handleCloseAll() async {
    final closeAll = widget.closeAllOverride;
    if (closeAll != null) {
      closeAll();
    } else {
      coreController.closeConnections();
    }
    await _updateConnections();
  }

  List<TrackerInfo> _filterAndSort(TrackerInfosState state) {
    Iterable<TrackerInfo> items = state.list;
    if (_networkFilter == ConnectionNetworkFilter.tcp) {
      items = items.where((c) => c.metadata.network.toLowerCase() == 'tcp');
    } else if (_networkFilter == ConnectionNetworkFilter.udp) {
      items = items.where((c) => c.metadata.network.toLowerCase() == 'udp');
    }
    final list = items.toList();
    switch (_sortBy) {
      case ConnectionSortBy.newest:
        list.sort((a, b) => b.start.compareTo(a.start));
      case ConnectionSortBy.download:
        list.sort((a, b) => b.download.compareTo(a.download));
      case ConnectionSortBy.upload:
        list.sort((a, b) => b.upload.compareTo(a.upload));
      case ConnectionSortBy.host:
        list.sort((a, b) {
          final ah = (a.metadata.host.isNotEmpty
                  ? a.metadata.host
                  : a.metadata.destinationIP)
              .toLowerCase();
          final bh = (b.metadata.host.isNotEmpty
                  ? b.metadata.host
                  : b.metadata.destinationIP)
              .toLowerCase();
          return ah.compareTo(bh);
        });
    }
    return list;
  }

  String _sortLabel(ConnectionSortBy sortBy) {
    return switch (sortBy) {
      ConnectionSortBy.newest => 'Newest',
      ConnectionSortBy.download => 'Download',
      ConnectionSortBy.upload => 'Upload',
      ConnectionSortBy.host => 'Host',
    };
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopPolling();
    _connectionsStateNotifier.dispose();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    final isCompactScreen = MediaQuery.sizeOf(context).width < 520;

    return CommonScaffold(
      title: appLocalizations.connections,
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 6),
          child: _LiveStatusToggle(
            isPaused: _isPaused,
            compact: isCompactScreen,
            onTap: _togglePaused,
          ),
        ),
        ValueListenableBuilder<TrackerInfosState>(
          valueListenable: _connectionsStateNotifier,
          builder: (_, state, _) {
            final hasAny = state.trackerInfos.isNotEmpty;
            return Padding(
              padding: const EdgeInsets.only(right: 12),
              child: _CloseAllButton(
                enabled: hasAny,
                compact: isCompactScreen,
                onTap: hasAny ? _handleCloseAll : null,
              ),
            );
          },
        ),
      ],
      body: ValueListenableBuilder<TrackerInfosState>(
        valueListenable: _connectionsStateNotifier,
        builder: (context, state, _) {
          final allConnections = state.trackerInfos;
          final filteredConnections = _filterAndSort(state);
          final hasFilters =
              state.query.trim().isNotEmpty ||
              state.keywords.isNotEmpty ||
              _networkFilter != ConnectionNetworkFilter.all;

          var totalDownload = 0;
          var totalUpload = 0;
          for (final c in allConnections) {
            totalDownload += c.download;
            totalUpload += c.upload;
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              final horizontalPad = constraints.maxWidth >= 600 ? 20.0 : 14.0;
              final isWideToolbar = constraints.maxWidth >= 680;
              final isCompactCards = constraints.maxWidth < 460;

              final activeCountText = hasFilters && allConnections.isNotEmpty
                  ? '${filteredConnections.length} / ${allConnections.length}'
                  : '${allConnections.length}';

              final summaryCards = Row(
                children: [
                  Expanded(
                    child: _SummaryMetricCard(
                      label: isCompactCards ? 'Active' : 'Active Connections',
                      value: activeCountText,
                      compact: isCompactCards,
                      leading: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: _isPaused
                              ? const Color(0xFFF59E0B)
                              : const Color(0xFF22C55E),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: (_isPaused
                                      ? const Color(0xFFF59E0B)
                                      : const Color(0xFF22C55E))
                                  .withValues(alpha: 0.45),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: isCompactCards ? 8 : 12),
                  Expanded(
                    child: _SummaryMetricCard(
                      label: isCompactCards
                          ? appLocalizations.download
                          : 'Total ${appLocalizations.download}',
                      value: totalDownload.traffic.show,
                      compact: isCompactCards,
                      leading: _ArrowCircleBadge(
                        icon: Icons.arrow_downward_rounded,
                        accent: isLight
                            ? const Color(0xFF0284C7)
                            : const Color(0xFF38BDF8),
                        compact: isCompactCards,
                      ),
                    ),
                  ),
                  SizedBox(width: isCompactCards ? 8 : 12),
                  Expanded(
                    child: _SummaryMetricCard(
                      label: isCompactCards
                          ? appLocalizations.upload
                          : 'Total ${appLocalizations.upload}',
                      value: totalUpload.traffic.show,
                      compact: isCompactCards,
                      leading: _ArrowCircleBadge(
                        icon: Icons.arrow_upward_rounded,
                        accent: isLight
                            ? const Color(0xFF7C3AED)
                            : const Color(0xFFA78BFA),
                        compact: isCompactCards,
                      ),
                    ),
                  ),
                ],
              );

              final searchField = _SearchBox(
                controller: _searchController,
                hintText: isCompactCards
                    ? appLocalizations.search
                    : 'Search host, IP, process, or node...',
                onChanged: _onSearch,
                onClear: () {
                  _searchController.clear();
                  _onSearch('');
                },
              );

              final filterControls = Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _NetworkSegmentBar(
                    selected: _networkFilter,
                    onSelected: (value) {
                      setState(() => _networkFilter = value);
                    },
                  ),
                  const SizedBox(width: 8),
                  _SortMenuButton(
                    value: _sortBy,
                    labelBuilder: _sortLabel,
                    sortPrefix: appLocalizations.sort,
                    onSelected: (value) {
                      setState(() => _sortBy = value);
                    },
                  ),
                ],
              );

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPad,
                      12,
                      horizontalPad,
                      0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        summaryCards,
                        const SizedBox(height: 12),
                        if (isWideToolbar)
                          Row(
                            children: [
                              Expanded(child: searchField),
                              const SizedBox(width: 12),
                              filterControls,
                            ],
                          )
                        else ...[
                          searchField,
                          const SizedBox(height: 8),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: filterControls,
                          ),
                        ],
                        if (state.keywords.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              for (final keyword in state.keywords)
                                InputChip(
                                  label: Text(
                                    keyword,
                                    style: theme.textTheme.labelSmall,
                                  ),
                                  visualDensity: VisualDensity.compact,
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  onDeleted: () => _removeKeyword(keyword),
                                ),
                              TextButton(
                                onPressed: _resetFilters,
                                style: TextButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                ),
                                child: const Text('Clear'),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: allConnections.isEmpty
                        ? NullStatus(
                            label: appLocalizations.nullTip(
                              appLocalizations.connections,
                            ),
                            illustration: const ConnectionEmptyIllustration(),
                          )
                        : filteredConnections.isEmpty
                        ? _FilteredEmptyState(onReset: _resetFilters)
                        : SuperListView.separated(
                            controller: _scrollController,
                            padding: EdgeInsets.fromLTRB(
                              horizontalPad,
                              0,
                              horizontalPad,
                              20,
                            ),
                            itemCount: filteredConnections.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (_, index) {
                              final trackerInfo = filteredConnections[index];
                              return TrackerInfoItem(
                                key: Key(trackerInfo.id),
                                trackerInfo: trackerInfo,
                                onClickKeyword: _addKeyword,
                                trailing: _CloseRowButton(
                                  tooltip: appLocalizations.close,
                                  onPressed: () {
                                    _handleBlockConnection(trackerInfo.id);
                                  },
                                ),
                                detailTitle: appLocalizations.details(
                                  appLocalizations.connection,
                                ),
                              );
                            },
                          ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _LiveStatusToggle extends StatelessWidget {
  final bool isPaused;
  final bool compact;
  final VoidCallback onTap;

  const _LiveStatusToggle({
    required this.isPaused,
    required this.compact,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    final accent = isPaused
        ? const Color(0xFFF59E0B)
        : (isLight ? const Color(0xFF15803D) : const Color(0xFF22C55E));
    final label = isPaused ? 'Paused' : 'Live';

    return Tooltip(
      message: isPaused ? 'Resume live updates' : 'Pause live updates',
      child: Material(
        color: accent.withValues(alpha: isLight ? 0.12 : 0.15),
        shape: StadiumBorder(
          side: BorderSide(color: accent.withValues(alpha: 0.35)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 10 : 12,
              vertical: 6,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isPaused)
                  Icon(Icons.pause_rounded, size: 14, color: accent)
                else
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CloseAllButton extends StatelessWidget {
  final bool enabled;
  final bool compact;
  final VoidCallback? onTap;

  const _CloseAllButton({
    required this.enabled,
    required this.compact,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = enabled
        ? theme.colorScheme.error
        : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.45);
    final borderColor = enabled
        ? theme.colorScheme.error.withValues(alpha: 0.45)
        : theme.colorScheme.outlineVariant.withValues(alpha: 0.3);

    return Tooltip(
      message: 'Close All',
      child: Material(
        color: enabled
            ? theme.colorScheme.error.withValues(alpha: 0.08)
            : Colors.transparent,
        shape: StadiumBorder(side: BorderSide(color: borderColor)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 10 : 12,
              vertical: 6,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.close_rounded, size: 15, color: color),
                if (!compact) ...[
                  const SizedBox(width: 4),
                  Text(
                    'Close All',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryMetricCard extends StatelessWidget {
  final String label;
  final String value;
  final Widget leading;
  final bool compact;

  const _SummaryMetricCard({
    required this.label,
    required this.value,
    required this.leading,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 14,
        vertical: compact ? 10 : 12,
      ),
      decoration: BoxDecoration(
        color: isLight ? Colors.white : theme.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(
            alpha: isLight ? 0.5 : 0.30,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              leading,
              SizedBox(width: compact ? 6 : 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 6 : 8),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: (compact
                    ? theme.textTheme.titleMedium
                    : theme.textTheme.titleLarge)
                ?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
          ),
        ],
      ),
    );
  }
}

class _ArrowCircleBadge extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final bool compact;

  const _ArrowCircleBadge({
    required this.icon,
    required this.accent,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    final size = compact ? 20.0 : 24.0;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: accent.withValues(alpha: 0.14),
        border: Border.all(color: accent.withValues(alpha: 0.32)),
      ),
      child: Icon(icon, size: compact ? 12 : 14, color: accent),
    );
  }
}

class _SearchBox extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const _SearchBox({
    required this.controller,
    required this.hintText,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: isLight ? Colors.white : theme.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(
            alpha: isLight ? 0.5 : 0.30,
          ),
        ),
      ),
      child: Row(
        children: [
          const SizedBox(width: 12),
          Icon(
            Icons.search_rounded,
            size: 18,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              style: theme.textTheme.bodyMedium,
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (_, value, _) {
              if (value.text.isEmpty) {
                return const SizedBox(width: 12);
              }
              return IconButton(
                onPressed: onClear,
                visualDensity: VisualDensity.compact,
                iconSize: 16,
                icon: Icon(
                  Icons.close_rounded,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _NetworkSegmentBar extends StatelessWidget {
  final ConnectionNetworkFilter selected;
  final ValueChanged<ConnectionNetworkFilter> onSelected;

  const _NetworkSegmentBar({required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    return Container(
      height: 40,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: isLight ? Colors.white : theme.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(
            alpha: isLight ? 0.5 : 0.30,
          ),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final filter in ConnectionNetworkFilter.values)
            _SegmentItem(
              label: switch (filter) {
                ConnectionNetworkFilter.all => 'All',
                ConnectionNetworkFilter.tcp => 'TCP',
                ConnectionNetworkFilter.udp => 'UDP',
              },
              isActive: selected == filter,
              onTap: () => onSelected(filter),
            ),
        ],
      ),
    );
  }
}

class _SegmentItem extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _SegmentItem({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: isActive ? theme.colorScheme.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(9),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: isActive
                  ? theme.colorScheme.onPrimary
                  : theme.colorScheme.onSurfaceVariant,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _SortMenuButton extends StatelessWidget {
  final ConnectionSortBy value;
  final String Function(ConnectionSortBy) labelBuilder;
  final String sortPrefix;
  final ValueChanged<ConnectionSortBy> onSelected;

  const _SortMenuButton({
    required this.value,
    required this.labelBuilder,
    required this.sortPrefix,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    return PopupMenuButton<ConnectionSortBy>(
      initialValue: value,
      onSelected: onSelected,
      tooltip: sortPrefix,
      itemBuilder: (_) => [
        for (final option in ConnectionSortBy.values)
          PopupMenuItem(
            value: option,
            child: Row(
              children: [
                if (option == value)
                  Icon(
                    Icons.check_rounded,
                    size: 16,
                    color: theme.colorScheme.primary,
                  )
                else
                  const SizedBox(width: 16),
                const SizedBox(width: 8),
                Text(labelBuilder(option)),
              ],
            ),
          ),
      ],
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: isLight ? Colors.white : theme.colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: theme.colorScheme.outlineVariant.withValues(
              alpha: isLight ? 0.5 : 0.30,
            ),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$sortPrefix: ${labelBuilder(value)}',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 18,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _CloseRowButton extends StatelessWidget {
  final String tooltip;
  final VoidCallback onPressed;

  const _CloseRowButton({required this.tooltip, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: theme.colorScheme.surfaceContainerHighest.withValues(
          alpha: isLight ? 0.65 : 0.5,
        ),
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox(
            width: 28,
            height: 28,
            child: Icon(
              Icons.close_rounded,
              size: 15,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _FilteredEmptyState extends StatelessWidget {
  final VoidCallback onReset;

  const _FilteredEmptyState({required this.onReset});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.filter_list_off_rounded,
              size: 40,
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
            ),
            const SizedBox(height: 12),
            Text(
              'No matching connections',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            FilledButton.tonal(
              onPressed: onReset,
              child: const Text('Reset filters'),
            ),
          ],
        ),
      ),
    );
  }
}
