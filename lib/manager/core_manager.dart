import 'dart:async';

import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/core/core.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/models/models.dart';
import 'package:longyunvpn/providers/action.dart';
import 'package:longyunvpn/providers/app.dart';
import 'package:longyunvpn/providers/config.dart';
import 'package:longyunvpn/providers/state.dart';
import 'package:longyunvpn/state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CoreManager extends ConsumerStatefulWidget {
  final Widget child;

  const CoreManager({super.key, required this.child});

  @override
  ConsumerState<CoreManager> createState() => _CoreContainerState();
}

class _CoreContainerState extends ConsumerState<CoreManager>
    with CoreEventListener {
  bool _clockSkewNotified = false;
  @override
  Widget build(BuildContext context) {
    return widget.child;
  }

  @override
  void initState() {
    super.initState();
    coreEventManager.addListener(this);
    ref.listenManual(currentProfileIdProvider, (prev, next) {
      if (prev != next) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ref.read(setupActionProvider.notifier).fullSetup();
        });
      }
    });
    ref.listenManual(updateParamsProvider, (prev, next) {
      if (prev != next) {
        final modeChanged = prev != null && prev.mode != next.mode;
        final portChanged = prev != null && prev.mixedPort != next.mixedPort;
        final tunChanged = prev != null && prev.tun.enable != next.tun.enable;
        if (modeChanged || portChanged || tunChanged) {
          final future = ref
              .read(setupActionProvider.notifier)
              .updateConfigNow(
                closeActiveConnections: modeChanged || tunChanged,
              );
          if (portChanged &&
              system.isDesktop &&
              ref.read(isStartProvider) &&
              ref.read(networkSettingProvider).systemProxy) {
            final bypassDomain = ref.read(networkSettingProvider).bypassDomain;
            unawaited(
              future.then((applied) async {
                if (applied &&
                    mounted &&
                    ref.read(updateParamsProvider).mixedPort ==
                        next.mixedPort &&
                    ref.read(isStartProvider) &&
                    ref.read(networkSettingProvider).systemProxy) {
                  await proxy?.startProxy(next.mixedPort, bypassDomain);
                }
              }),
            );
          }
        } else {
          ref.read(setupActionProvider.notifier).updateConfigDebounce();
        }
      }
    });
    ref.listenManual(coreProfileReloadKeyProvider, (prev, next) {
      if (prev != next) {
        ref
            .read(setupActionProvider.notifier)
            .applyProfileDebounce(silence: true);
      }
    });
    ref.listenManual(appSettingProvider.select((state) => state.openLogs), (
      prev,
      next,
    ) {
      if (next) {
        coreController.startLog();
      } else {
        coreController.stopLog();
      }
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    coreEventManager.removeListener(this);
    super.dispose();
  }

  @override
  Future<void> onDelay(Delay delay) async {
    super.onDelay(delay);
    final proxiesAction = ref.read(proxiesActionProvider.notifier);
    proxiesAction.setDelay(delay);
    debouncer.call(FunctionTag.updateDelay, () async {
      proxiesAction.updateGroupsDebounce();
    }, duration: const Duration(milliseconds: 5000));
  }

  @override
  void onLog(Log log) {
    ref.read(logsProvider.notifier).add(log);
    if (log.logLevel == LogLevel.error) {
      globalState.showNotifier(log.payload);
    }
    super.onLog(log);
  }

  @override
  void onRequest(TrackerInfo trackerInfo) async {
    ref.read(requestsProvider.notifier).addRequest(trackerInfo);
    super.onRequest(trackerInfo);
  }

  @override
  Future<void> onLoaded(String providerName) async {
    final ref = globalState.rootRef;
    ref
        .read(providersProvider.notifier)
        .setProvider(await coreController.getExternalProvider(providerName));
    debouncer.call(FunctionTag.loadedProvider, () async {
      ref.read(proxiesActionProvider.notifier).updateGroupsDebounce();
    }, duration: const Duration(milliseconds: 5000));
    super.onLoaded(providerName);
  }

  @override
  Future<void> onCrash(String message) async {
    final wasRunning = ref.read(isStartProvider);
    if (ref.read(coreStatusProvider) != CoreStatus.connected) {
      if (wasRunning && !ref.read(suspendProvider)) {
        ref.read(setupActionProvider.notifier).clearRunStateOnCrash();
        ref
            .read(coreActionProvider.notifier)
            .markCrashDropped(wasRunning: wasRunning);
      }
      return;
    }
    ref.read(coreStatusProvider.notifier).value = CoreStatus.disconnected;
    if (wasRunning) {
      ref.read(setupActionProvider.notifier).clearRunStateOnCrash();
    }
    if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
      context.showNotifier(message);
    }
    await ref
        .read(coreActionProvider.notifier)
        .recoverFromCrash(wasRunning: wasRunning);
    super.onCrash(message);
  }

  @override
  void onClockSkew(int offsetSeconds) {
    if (!_clockSkewNotified && offsetSeconds.abs() >= 15) {
      _clockSkewNotified = true;
      globalState.showNotifier(
        'Device clock is off by ${offsetSeconds.abs()}s; compensated automatically by NTP.',
      );
    }
    super.onClockSkew(offsetSeconds);
  }
}
