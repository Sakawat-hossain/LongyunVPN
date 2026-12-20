import 'dart:async';

import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/core/controller.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/models/models.dart';
import 'package:longyunvpn/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:super_sliver_list/super_sliver_list.dart';

import 'item.dart';

class ConnectionsView extends ConsumerStatefulWidget {
  const ConnectionsView({super.key});

  @override
  ConsumerState<ConnectionsView> createState() => _ConnectionsViewState();
}

class _ConnectionsViewState extends ConsumerState<ConnectionsView>
    with WidgetsBindingObserver {
  final _connectionsStateNotifier = ValueNotifier<TrackerInfosState>(
    const TrackerInfosState(),
  );
  final ScrollController _scrollController = ScrollController();

  Timer? timer;
  bool _isTickerEnabled = true;
  bool _isAppResumed = true;
  bool _pollScheduled = false;

  bool get _shouldPoll => mounted && _isTickerEnabled && _isAppResumed;

  List<Widget> _buildActions() {
    return [
      IconButton(
        onPressed: () async {
          coreController.closeConnections();
          await _updateConnections();
        },
        icon: const Icon(Icons.delete_sweep_outlined),
      ),
    ];
  }

  void _onSearch(String value) {
    _connectionsStateNotifier.value = _connectionsStateNotifier.value.copyWith(
      query: value,
    );
  }

  void _onKeywordsUpdate(List<String> keywords) {
    _connectionsStateNotifier.value = _connectionsStateNotifier.value.copyWith(
      keywords: keywords,
    );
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
    // The poll loop schedules its next tick *after* awaiting this. Letting an
    // error escape — the core restarting, the service dropping — skipped that
    // scheduling and killed the loop for good, freezing the view on its last
    // snapshot until the page was closed and reopened.
    try {
      final trackerInfos = await coreController.getConnections();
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
    await coreController.closeConnection(id);
    await _updateConnections();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopPolling();
    _connectionsStateNotifier.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    return CommonScaffold(
      title: appLocalizations.connections,
      onKeywordsUpdate: _onKeywordsUpdate,
      searchState: AppBarSearchState(onSearch: _onSearch),
      actions: _buildActions(),
      body: ValueListenableBuilder<TrackerInfosState>(
        valueListenable: _connectionsStateNotifier,
        builder: (context, state, _) {
          final connections = state.list;
          if (connections.isEmpty) {
            return NullStatus(
              label: appLocalizations.nullTip(appLocalizations.connections),
              illustration: const ConnectionEmptyIllustration(),
            );
          }
          // Build rows lazily. The old code materialised every row on each
          // update — once a second — and then indexed that list from an
          // itemBuilder, so the laziness bought nothing. Worse, .separated()
          // interleaves dividers into a list of 2n-1 entries while itemCount
          // stayed at n, so only the first half of the connections were ever
          // reachable. Letting the list widget insert the separators fixes
          // both.
          return SuperListView.separated(
            controller: _scrollController,
            itemCount: connections.length,
            separatorBuilder: (_, _) => const Divider(height: 0),
            itemBuilder: (_, index) {
              final trackerInfo = connections[index];
              return TrackerInfoItem(
                key: Key(trackerInfo.id),
                trackerInfo: trackerInfo,
                onClickKeyword: (value) {
                  context.commonScaffoldState?.addKeyword(value);
                },
                trailing: IconButton(
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                  style: IconButton.styleFrom(minimumSize: Size.zero),
                  icon: const Icon(Icons.block),
                  onPressed: () {
                    _handleBlockConnection(trackerInfo.id);
                  },
                ),
                detailTitle: appLocalizations.details(
                  appLocalizations.connection,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
