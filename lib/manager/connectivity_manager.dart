import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/enum/enum.dart';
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

class _ConnectivityManagerState extends State<ConnectivityManager> {
  late StreamSubscription subscription;

  void _refreshSsidForResults(List<ConnectivityResult> results) {
    if (system.isAndroid && isPlayStoreDistribution) {
      globalState.rootRef.read(currentSSIDProvider.notifier).value = null;
      return;
    }
    final hasExcludeSsids = globalState.rootRef
        .read(excludeSSIDsProvider)
        .isNotEmpty;
    if (results.contains(ConnectivityResult.wifi) && hasExcludeSsids) {
      WifiSsidManager.instance
          .getSsid()
          .then((ssid) {
            if (!mounted) return;
            globalState.rootRef.read(currentSSIDProvider.notifier).value = ssid;
            commonPrint.log('Wi-fi SSID updated', logLevel: LogLevel.info);
          })
          .catchError((Object e) {
            commonPrint.log(
              'getSsid failed: $e',
              logLevel: LogLevel.warning,
            );
          });
    } else {
      globalState.rootRef.read(currentSSIDProvider.notifier).value = null;
    }
  }

  @override
  void initState() {
    super.initState();
    unawaited(
      Connectivity()
          .checkConnectivity()
          .then((results) {
            if (!mounted) return;
            _refreshSsidForResults(results);
          })
          .catchError((Object e) {
            commonPrint.log(
              'initial checkConnectivity failed: $e',
              logLevel: LogLevel.warning,
            );
          }),
    );
    subscription = Connectivity().onConnectivityChanged.listen((results) {
      _refreshSsidForResults(results);
      if (widget.onConnectivityChanged != null) {
        widget.onConnectivityChanged!(results);
      }
    });
  }

  @override
  void dispose() {
    subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
