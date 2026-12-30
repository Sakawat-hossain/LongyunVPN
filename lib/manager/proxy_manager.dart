import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/models/models.dart';
import 'package:longyunvpn/providers/config.dart';
import 'package:longyunvpn/providers/state.dart';
import 'package:longyunvpn/state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProxyManager extends ConsumerStatefulWidget {
  final Widget child;

  const ProxyManager({super.key, required this.child});

  @override
  ConsumerState createState() => _ProxyManagerState();
}

class _ProxyManagerState extends ConsumerState<ProxyManager> {
  Future<void> _pendingUpdate = Future.value();
  int _revision = 0;

  Future<void> _updateProxy(ProxyState proxyState, int revision) async {
    if (!mounted || revision != _revision) return;
    final enable = proxyState.isStart && proxyState.systemProxy;
    final port = proxyState.port;
    final failure = await applyProxyChange(
      apply: () async => enable
          ? await proxy?.startProxy(port, proxyState.bassDomain)
          : await proxy?.stopProxy(port),
      isCurrent: () => mounted && revision == _revision,
      enable: enable,
      retryOnce: system.isMacOS,
    );
    if (failure == null || !mounted || revision != _revision) return;
    commonPrint.log('update system proxy failed', logLevel: LogLevel.warning);
    if (failure == ProxyFailure.enable) {
      ref
          .read(networkSettingProvider.notifier)
          .update((state) => state.copyWith(systemProxy: false));
      globalState.showNotifier(currentAppLocalizations.systemProxyFailed);
    } else {
      globalState.showNotifier(currentAppLocalizations.proxyRestoreFailed);
    }
  }

  void _scheduleUpdateProxy(ProxyState proxyState) {
    final revision = ++_revision;
    _pendingUpdate = _pendingUpdate
        .then((_) => _updateProxy(proxyState, revision))
        .catchError((Object error) {
          commonPrint.log(
            'update system proxy failed: $error',
            logLevel: LogLevel.warning,
          );
        });
  }

  @override
  void initState() {
    super.initState();
    ref.listenManual(proxyStateProvider, (prev, next) {
      if (prev != next) {
        _scheduleUpdateProxy(next);
      }
    }, fireImmediately: true);
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}

enum ProxyFailure { enable, restore }

/// Preserve the serialized platform calls. An old failure cannot undo a
/// newer request, even if the native method throws instead of returning false.
@visibleForTesting
Future<ProxyFailure?> applyProxyChange({
  required Future<bool?> Function() apply,
  required bool Function() isCurrent,
  required bool enable,
  bool retryOnce = false,
}) async {
  for (var attempt = 0; attempt < (retryOnce ? 2 : 1); attempt++) {
    if (attempt > 0) {
      await Future<void>.delayed(const Duration(milliseconds: 750));
      if (!isCurrent()) return null;
    }
    try {
      if (await apply() != false) return null;
    } catch (_) {
      // Use the same recovery path as an explicit failure.
    }
    if (!isCurrent()) return null;
  }
  return enable ? ProxyFailure.enable : ProxyFailure.restore;
}
