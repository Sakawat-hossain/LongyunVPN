part of '../action.dart';

@Riverpod(keepAlive: true)
class CoreAction extends _$CoreAction {
  Timer? _reconnectTimer;
  int _reconnectAttempts = 0;
  static const maxReconnectAttempts = 5;
  static const _reconnectDelaysSeconds = [2, 4, 8, 16, 30];

  @override
  void build() {}

  /// Cancels any pending auto-reconnect and resets the backoff. Call on a
  /// user-initiated stop or after a successful (re)connect.
  void cancelReconnect() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _reconnectAttempts = 0;
    ref.read(reconnectAttemptProvider.notifier).value = 0;
  }

  /// Backoff delay for reconnect [attempt] (0-based), or null once the attempt
  /// cap is reached (i.e. give up). Pure — the backoff *policy*, separated from
  /// the scheduling mechanism so it can be unit-tested.
  static Duration? reconnectDelayFor(int attempt) {
    if (attempt >= maxReconnectAttempts) return null;
    final index = attempt.clamp(0, _reconnectDelaysSeconds.length - 1);
    return Duration(seconds: _reconnectDelaysSeconds[index]);
  }

  /// Schedules an auto-reconnect after an *unexpected* core drop, with capped
  /// exponential backoff. Gives up after [maxReconnectAttempts].
  ///
  /// This runs whether or not the tunnel was running. The core process is not
  /// only the tunnel — it is also what answers for the proxy list, delays and
  /// traffic — so a core that dies while the user is merely browsing the
  /// Servers page has to be brought back too. Bailing out on `!isStart` (which
  /// is what this used to do) meant a dead core was left dead for the rest of
  /// the session, and the Servers page stayed empty until the app was
  /// restarted. Only an explicit suspend is a reason not to reconnect.
  void scheduleReconnect() {
    if (ref.read(suspendProvider)) {
      cancelReconnect();
      return;
    }
    final delay = reconnectDelayFor(_reconnectAttempts);
    if (delay == null) {
      cancelReconnect();
      globalState.showNotifier(
        currentAppLocalizations.reconnectFailed,
        actionState: MessageActionState(
          actionText: currentAppLocalizations.retry,
          action: () {
            cancelReconnect();
            // Retry what the user actually had: restart the tunnel only if it
            // was running, otherwise just bring the core back.
            if (ref.read(isStartProvider)) {
              ref.read(setupActionProvider.notifier).updateStatus(true);
            } else {
              restartCore();
            }
          },
        ),
      );
      return;
    }
    _reconnectAttempts++;
    ref.read(reconnectAttemptProvider.notifier).value = _reconnectAttempts;
    // Surface the recovery in the UI (the start button already renders this).
    ref.read(coreStatusProvider.notifier).value = CoreStatus.connecting;
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(delay, () async {
      // The user may have suspended while we were waiting.
      if (ref.read(suspendProvider)) {
        cancelReconnect();
        return;
      }
      try {
        // Start the tunnel again only if it was up when the core died; a core
        // that dropped while disconnected is restored without connecting, which
        // is what restartCore(false) does.
        await restartCore(ref.read(isStartProvider));
      } catch (e) {
        commonPrint.log(
          'auto-reconnect attempt failed: $e',
          logLevel: LogLevel.warning,
        );
      }
      if (ref.read(coreStatusProvider) == CoreStatus.connected) {
        cancelReconnect();
      } else {
        scheduleReconnect();
      }
    });
  }

  Future<void> initCore() async {
    final isInit = await coreController.isInit;

    final version = ref.read(versionProvider);
    if (!isInit) {
      final res = await coreController.init(version);
      commonPrint.log('init result: $res');
      if (res) {
        unawaited(
          coreController.maybeAutoUpdateGeoData(
            geoXUrl: ref.read(patchClashConfigProvider).geoXUrl,
          ),
        );
      }
    } else {
      await ref.read(proxiesActionProvider.notifier).updateGroups();
    }
  }

  Future<void> connectCore() async {
    ref.read(coreStatusProvider.notifier).value = CoreStatus.connecting;
    // Belt and braces around preload. The status is set to connecting before
    // it runs and only corrected afterwards, so anything that stops preload
    // returning leaves the app on "Connecting..." forever with a core that was
    // never initialised — every later call then answers "not initialized" and
    // nothing on screen explains why. init() is bounded now; this guarantees
    // the status resolves even if some other await below it stalls.
    String message;
    try {
      final result = await Future.wait([
        coreController.preload(),
        Future.delayed(const Duration(milliseconds: 300)),
      ]).timeout(const Duration(seconds: 30));
      message = result[0];
    } catch (e) {
      commonPrint.log('connectCore failed: $e', logLevel: LogLevel.error);
      message = currentAppLocalizations.coreStartFailed;
    }
    if (message.isNotEmpty) {
      ref.read(coreStatusProvider.notifier).value = CoreStatus.disconnected;
      globalState.showNotifier(message);
      return;
    }
    ref.read(coreStatusProvider.notifier).value = CoreStatus.connected;
  }

  Future<Result<bool>> requestAdmin(bool enableTun) async {
    final realTunEnable = ref.read(realTunEnableProvider);
    if (enableTun != realTunEnable && realTunEnable == false) {
      final code = await system.authorizeCore();
      switch (code) {
        case AuthorizeCode.success:
          await restartCore();
          return Result.error('');
        case AuthorizeCode.none:
          break;
        case AuthorizeCode.error:
          enableTun = false;
          if (ref.read(patchClashConfigProvider).tun.enable) {
            ref
                .read(patchClashConfigProvider.notifier)
                .update((state) => state.copyWith.tun(enable: false));
          }
          if (system.isDesktop &&
              ref.read(isStartProvider) &&
              !ref.read(networkSettingProvider).systemProxy) {
            ref
                .read(networkSettingProvider.notifier)
                .update((state) => state.copyWith(systemProxy: true));
          }
          break;
      }
    }
    ref.read(realTunEnableProvider.notifier).value = enableTun;
    return Result.success(enableTun);
  }

  Future<void> restartCore([bool start = false]) async {
    final isDisconnected =
        ref.read(coreStatusProvider) == CoreStatus.disconnected;
    ref.read(coreStatusProvider.notifier).value = CoreStatus.disconnected;
    await coreController.shutdown(!isDisconnected);
    await connectCore();
    await initCore();
    if (start || ref.read(isStartProvider)) {
      await ref
          .read(setupActionProvider.notifier)
          .updateStatus(true, isInit: true);
    } else {
      await ref.read(setupActionProvider.notifier).applyProfile(force: true);
    }
  }

  Future<bool> tryStartCore([bool start = false]) async {
    if (coreController.isCompleted) return false;
    await restartCore(start);
    return true;
  }

  void handleCoreDisconnected() {
    ref.read(coreStatusProvider.notifier).value = CoreStatus.disconnected;
  }
}
