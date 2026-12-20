import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/providers/app.dart';
import 'package:longyunvpn/providers/config.dart';
import 'package:longyunvpn/state.dart';
import 'package:flutter/material.dart';
import 'package:wifi_ssid/wifi_ssid.dart';

class ConnectivityManager extends StatefulWidget {
  final Function(List<ConnectivityResult> results)? onConnectivityChanged;
  final Widget child;

  const ConnectivityManager({
    super.key,
    this.onConnectivityChanged,
    required this.child,
  });

  @override
  State<ConnectivityManager> createState() => _ConnectivityManagerState();
}

/// A later connectivity event takes precedence over an older snapshot or
/// SSID lookup. An excluded network must not suspend the next connection.
class NetworkSnapshotTracker {
  int _revision = 0;

  void invalidate() => _revision++;

  Future<void> refresh({
    required Future<List<ConnectivityResult>> Function() results,
    required bool Function() needsSsid,
    required Future<String?> Function() readSsid,
    required void Function(String?) publish,
  }) async {
    final revision = ++_revision;
    try {
      final networks = await results();
      if (revision != _revision) return;
      final ssid = networks.contains(ConnectivityResult.wifi) && needsSsid()
          ? await readSsid()
          : null;
      if (revision == _revision) publish(ssid);
    } catch (_) {
      if (revision == _revision) publish(null);
    }
  }
}

class _ConnectivityManagerState extends State<ConnectivityManager>
    with WidgetsBindingObserver {
  final _tracker = NetworkSnapshotTracker();
  late final StreamSubscription<List<ConnectivityResult>> subscription;

  void _refresh([List<ConnectivityResult>? current]) {
    unawaited(
      _tracker.refresh(
        results: () async =>
            current ?? await Connectivity().checkConnectivity(),
        needsSsid: () =>
            !(system.isAndroid && isPlayStoreDistribution) &&
            globalState.rootRef.read(excludeSSIDsProvider).isNotEmpty,
        readSsid: () => WifiSsidManager.instance.getSsid(),
        publish: (ssid) {
          if (mounted) {
            globalState.rootRef.read(currentSSIDProvider.notifier).value = ssid;
          }
        },
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
    subscription = Connectivity().onConnectivityChanged.listen((results) {
      _refresh(results);
      widget.onConnectivityChanged?.call(results);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tracker.invalidate();
    subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
