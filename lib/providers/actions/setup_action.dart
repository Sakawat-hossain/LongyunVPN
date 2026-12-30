part of '../action.dart';

@Riverpod(keepAlive: true)
class SetupAction extends _$SetupAction {
  Timer? _updateTimer;
  DateTime? startTime;
  String? _lastRuleGroupName;
  int _statusOpId = 0;
  int _runtimeQuery = 0;
  Future<void> _profileWrites = Future.value();
  PatchClashConfig? _lastAppliedSettings;

  void _listenerError(String message) {
    if (message.startsWith('listeners stopped:')) {
      globalState.lastConfigMd5 = null;
      ref.read(realTunEnableProvider.notifier).value = false;
      clearRunStateOnCrash();
    }
  }

  bool _desiredStart = false;

  bool get isStart => startTime != null && startTime!.isBeforeNow;

  @override
  void build() {
    ref.onDispose(() => _updateTimer?.cancel());
  }

  SetupParams get _setupParams {
    final selectedMap = ref.read(selectedMapProvider);
    final testUrl = ref.read(
      appSettingProvider.select((state) => state.testUrl),
    );
    final blockQuic = ref.read(
      patchClashConfigProvider.select((state) => state.blockQuic),
    );
    return SetupParams(
      selectedMap: selectedMap,
      testUrl: testUrl,
      blockQuic: blockQuic,
    );
  }

  void fullSetup() {
    if (!ref.read(initProvider)) return;
    cancelDelayTests();
    ref.read(delayDataSourceProvider.notifier).value = {};
    applyProfile(force: true);
    ref.read(logsProvider.notifier).value = FixedList(500);
    ref.read(requestsProvider.notifier).value = FixedList(500);
  }

  /// How long to wait for the platform service to publish a run time after a
  /// start request, and how often to look while waiting.
  static const _startConfirmTimeout = Duration(seconds: 15);
  static const _startConfirmInterval = Duration(milliseconds: 300);

  /// Waits for the Android service to say it is actually running.
  ///
  /// The start call is answered before the tunnel exists — the method channel
  /// replies the moment the request is queued — so its return value proves
  /// nothing about whether establish() succeeded. A run time is published only
  /// once the service is genuinely up, and 0 (null here) is how it reports that
  /// it is not, which makes it the only honest signal available. Polling rather
  /// than reading once because the start runs on its own coroutine: checking
  /// immediately would call every slow-but-successful start a failure.
  Future<bool> _confirmStarted() async {
    final deadline = DateTime.now().add(_startConfirmTimeout);
    while (DateTime.now().isBefore(deadline)) {
      await _updateStartTime();
      if (startTime != null) {
        return true;
      }
      await Future.delayed(_startConfirmInterval);
    }
    return false;
  }

  Future<void> _handleStart({int? expectedOpId}) async {
    // Start first, then believe the service rather than the clock. This used to
    // open with `startTime ??= DateTime.now()`, which set a start time whether
    // or not anything started — so a refused establish(), a missing options
    // payload, or a bind that timed out all produced a running timer over a
    // tunnel that was never created. Every request then failed on a timeout
    // with nothing on screen, and nothing in the log, to explain it.
    // Suspended means no start was requested at all, so there is nothing for
    // the confirmation below to wait on.
    final didRequestStart = !ref.read(suspendProvider);
    if (didRequestStart) {
      final started = await coreController.startListener();
      if (!started) {
        commonPrint.log(
          'core failed to start listener',
          logLevel: LogLevel.error,
        );
        globalState.showNotifier(currentAppLocalizations.coreStartFailed);
        await handleStop();
        ref.read(runTimeProvider.notifier).value = null;
        return;
      }
    }
    if (expectedOpId != null && expectedOpId != _statusOpId) {
      if (!_desiredStart) {
        await handleStop();
      }
      return;
    }
    if (didRequestStart && Platform.isAndroid) {
      if (!await _confirmStarted()) {
        commonPrint.log(
          'the VPN service never reported a run time - the tunnel did not '
          'start; see the service log above for the reason',
          logLevel: LogLevel.error,
        );
        await handleStop();
        ref.read(runTimeProvider.notifier).value = null;
        return;
      }
      if (expectedOpId != null && expectedOpId != _statusOpId) {
        if (!_desiredStart) {
          await handleStop();
        }
        return;
      }
      globalState.lastVpnState = ref.read(vpnStateProvider);
    } else {
      startTime ??= DateTime.now();
    }
    //The local status must be updated when performing the run task
    ref.read(commonActionProvider.notifier).updateRunTime();
    ref.read(commonActionProvider.notifier).updateTraffic();
    _startPollingTimer();
  }

  void _startPollingTimer() {
    _updateTimer?.cancel();
    _updateTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      ref.read(commonActionProvider.notifier).updateRunTime();
      ref.read(commonActionProvider.notifier).updateTraffic();
    });
  }

  /// Stops the 1-second traffic/runtime polling while the app is backgrounded —
  /// that data only feeds the visible UI. The tunnel keeps running natively and
  /// runtime is recomputed from [startTime] on resume, so nothing is lost.
  void pausePolling() {
    _updateTimer?.cancel();
    _updateTimer = null;
  }

  /// Resumes polling when the app returns to the foreground. No-op when not
  /// running or already polling.
  void resumePolling() {
    if (!isStart || _updateTimer != null) return;
    ref.read(commonActionProvider.notifier).updateRunTime();
    // The gap while backgrounded can be minutes long. Measuring across it would
    // report the average over that whole window as the current speed, so start
    // a fresh baseline and let the next tick produce the first real sample.
    ref.read(commonActionProvider.notifier).resetTrafficBaseline();
    ref.read(commonActionProvider.notifier).updateTraffic();
    _startPollingTimer();
  }

  Future<void> _updateStartTime() async {
    final query = ++_runtimeQuery;
    final op = _statusOpId;
    final started = await service?.getRunTime();
    if (ref.mounted && op == _statusOpId && query == _runtimeQuery) {
      startTime = started;
    }
  }

  void clearRunStateOnCrash() {
    _runtimeQuery++;
    startTime = null;
    _updateTimer?.cancel();
    _updateTimer = null;
    ref.read(runTimeProvider.notifier).value = null;
  }

  Future<void> syncAndroidRunState() async {
    if (!system.isAndroid) return;
    await _updateStartTime();
    if (!ref.mounted) return;
    ref.read(commonActionProvider.notifier).updateRunTime();
    if (!isStart) {
      pausePolling();
    }
  }

  Future handleStop() async {
    _runtimeQuery++;
    final shouldFlushWindowsDns =
        Platform.isWindows &&
        (ref.read(realTunEnableProvider) ||
            ref.read(patchClashConfigProvider).tun.enable);
    startTime = null;
    _updateTimer?.cancel();
    _updateTimer = null;
    await coreController.stopListener();
    if (shouldFlushWindowsDns) {
      unawaited(
        Process.run('ipconfig', const [
          '/flushdns',
        ], runInShell: false).catchError((_) => ProcessResult(0, 1, '', '')),
      );
    }
  }

  Future<void> initStatus() async {
    if (!globalState.needInitStatus) {
      commonPrint.log('init status cancel');
      return;
    }
    commonPrint.log('init status');
    if (system.isAndroid) {
      await _updateStartTime();
    }
    final status = isStart == true
        ? true
        : ref.read(appSettingProvider).autoRun;
    if (status == true) {
      await updateStatus(true, isInit: true);
    } else {
      await applyProfile(force: true);
    }
  }

  Future<void> updateStatus(bool isStart, {bool isInit = false}) async {
    final opId = ++_statusOpId;
    _desiredStart = isStart;
    if (isStart) {
      ref.read(isConnectingProvider.notifier).value = true;
      try {
        if (!isInit) {
          if (system.isDesktop) {
            final tunEnable = ref.read(patchClashConfigProvider).tun.enable;
            final systemProxy = ref.read(networkSettingProvider).systemProxy;
            if (!systemProxy && !tunEnable) {
              // A fresh desktop install keeps systemProxy off until first use.
              // If neither systemProxy nor TUN is enabled when the user hits
              // Connect, enable systemProxy so traffic actually routes.
              ref
                  .read(networkSettingProvider.notifier)
                  .update((state) => state.copyWith(systemProxy: true));
            }
          }
          final res = await ref
              .read(coreActionProvider.notifier)
              .tryStartCore(true);
          if (res || opId != _statusOpId) return;
          if (!ref.read(initProvider)) return;
          if (system.isDesktop &&
              ref.read(patchClashConfigProvider).tun.enable) {
            final prevRealTun = ref.read(realTunEnableProvider);
            final adminRes = await _requestAdmin(true, startAfterRestart: true);
            if (adminRes.isError || opId != _statusOpId) return;
            final nextRealTun = adminRes.data ?? false;
            if (nextRealTun != prevRealTun) {
              final params = ref.read(updateParamsProvider);
              final message = await coreController.updateConfig(
                params.copyWith(tun: params.tun.forRuntime(nextRealTun)),
              );
              if (opId != _statusOpId) return;
              if (message.isNotEmpty) {
                ref.read(realTunEnableProvider.notifier).value = prevRealTun;
                _listenerError(message);
                globalState.showNotifier(message);
                return;
              }
            }
          }
          if (globalState.lastConfigMd5 == null) {
            final applied = await applyProfile(force: true, silence: true);
            if (!applied || opId != _statusOpId) {
              if (!applied && opId == _statusOpId) {
                ref.read(runTimeProvider.notifier).value = null;
              }
              return;
            }
          }
          await _handleStart(expectedOpId: opId);
        } else {
          globalState.needInitStatus = false;
          try {
            final applied = await applyProfile(force: true, silence: true);
            if (!applied || opId != _statusOpId) {
              if (!applied && opId == _statusOpId) {
                await handleStop();
                ref.read(runTimeProvider.notifier).value = null;
              }
              return;
            }
            await _handleStart(expectedOpId: opId);
          } catch (e) {
            // Resetting the run time is right, but throwing the reason away left
            // a failed connect with nothing behind it — not even a line in the
            // in-app log to say what went wrong.
            commonPrint.log(
              'start failed while applying profile: $e',
              logLevel: LogLevel.error,
            );
            await handleStop();
            ref.read(runTimeProvider.notifier).value = null;
          }
        }
      } finally {
        if (opId == _statusOpId) {
          ref.read(isConnectingProvider.notifier).value = false;
        }
      }
    } else {
      // User-initiated stop: abort any in-flight connect or auto-reconnect so
      // we don't fight the user's intent.
      debouncer.cancel(FunctionTag.updateStatus);
      debouncer.cancel(FunctionTag.applyProfile);
      ref.read(isConnectingProvider.notifier).value = false;
      ref.read(runTimeProvider.notifier).value = null;
      ref.read(coreActionProvider.notifier).cancelReconnect();
      await handleStop();
      coreController.resetTraffic();
      // Speed is a delta against the previous totals, so the baseline has to go
      // with them — otherwise the first sample after the next start divides a
      // stale delta by a one-second interval and reports a spike.
      ref.read(commonActionProvider.notifier).resetTrafficBaseline();
      ref.read(trafficsProvider.notifier).clear();
      ref.read(totalTrafficProvider.notifier).value = const Traffic();
      ref.read(runTimeProvider.notifier).value = null;
    }
  }

  Future<void> updateConfigDebounce() async {
    debouncer.call(FunctionTag.updateConfig, updateConfigNow);
  }

  Future<bool> updateConfigNow({bool closeActiveConnections = false}) async {
    final result = await globalState.safeRun<bool>(() async {
      final settings = ref.read(patchClashConfigProvider);
      final updateParams = ref.read(updateParamsProvider);
      final wasTunEnabled = ref.read(realTunEnableProvider);
      final res = await _resolveEffectiveTun(updateParams.tun.enable);
      if (res.isError || !ref.mounted) return false;
      final realTunEnable = res.data ?? false;
      final message = await coreController.updateConfig(
        updateParams.copyWith(tun: updateParams.tun.forRuntime(realTunEnable)),
      );
      if (!ref.mounted) return false;
      if (message.isNotEmpty) {
        _listenerError(message);
        if (ref.read(updateParamsProvider) == updateParams &&
            message.startsWith('listener update rejected:')) {
          ref.read(realTunEnableProvider.notifier).value = wasTunEnabled;
          final previous = _lastAppliedSettings;
          if (previous != null) {
            ref
                .read(patchClashConfigProvider.notifier)
                .update(
                  (s) => s.copyWith(
                    mixedPort: previous.mixedPort,
                    allowLan: previous.allowLan,
                    ipv6: previous.ipv6,
                    tun: previous.tun,
                    mode: previous.mode,
                  ),
                );
          }
        }
        throw message;
      }
      _lastAppliedSettings = settings;
      if (Platform.isWindows && wasTunEnabled && !realTunEnable) {
        // Drop cached 198.18.x.x fake-IP DNS entries when TUN shuts down so
        // System Proxy / direct connections resolve immediately.
        unawaited(
          Process.run('ipconfig', const [
            '/flushdns',
          ], runInShell: false).catchError((_) => ProcessResult(0, 1, '', '')),
        );
      }
      if (closeActiveConnections) {
        if (ref.read(appSettingProvider).closeConnections) {
          await coreController.closeConnections();
        } else {
          await coreController.resetConnections();
        }
      }
      return true;
    });
    return result ?? false;
  }

  void tryCheckIp() {
    final isTimeout = ref.read(
      networkDetectionProvider.select(
        (state) => state.ipInfo == null && state.isLoading == false,
      ),
    );
    if (!isTimeout) return;
    ref.read(checkIpNumProvider.notifier).add();
  }

  void applyProfileDebounce({bool silence = false, bool force = false}) {
    debouncer.call(FunctionTag.applyProfile, (silence, force) {
      applyProfile(silence: silence, force: force);
    }, args: [silence, force]);
  }

  Future<void> changeMode(Mode mode) async {
    final currentMode = ref.read(patchClashConfigProvider).mode;
    final currentGroup = ref.read(currentProfileProvider)?.currentGroupName;
    if (currentMode == Mode.rule &&
        currentGroup != null &&
        currentGroup.isNotEmpty &&
        currentGroup != GroupName.GLOBAL.name) {
      _lastRuleGroupName = currentGroup;
    }

    final proxiesAction = ref.read(proxiesActionProvider.notifier);
    if (mode == Mode.global) {
      final groups = ref.read(groupsProvider);
      final selectedMap = ref.read(selectedMapProvider);
      final target = resolveGlobalTargetProxy(
        groups: groups,
        selectedMap: selectedMap,
        preferredGroupName: _lastRuleGroupName ?? currentGroup,
      );
      if (target == null || target.isEmpty) {
        globalState.showNotifier(
          currentAppLocalizations.subscriptionApplyFailed,
        );
        return;
      }
      final currentGlobal = selectedMap[GroupName.GLOBAL.name] ?? '';
      if (currentGlobal != target) {
        final selected = await proxiesAction.changeProxy(
          groupName: GroupName.GLOBAL.name,
          proxyName: target,
          closeActiveConnections: false,
        );
        if (!selected || !ref.mounted) return;
      }
      proxiesAction.updateCurrentGroupName(GroupName.GLOBAL.name);
    } else if (mode == Mode.rule) {
      final groups = ref.read(groupsProvider);
      final restoreCandidate = _lastRuleGroupName;
      final restored =
          (restoreCandidate != null &&
              groups.getGroup(restoreCandidate) != null &&
              restoreCandidate != GroupName.GLOBAL.name)
          ? restoreCandidate
          : groups
                .where(
                  (g) => g.name != GroupName.GLOBAL.name && g.hidden == false,
                )
                .firstOrNull
                ?.name;
      if (restored != null && restored.isNotEmpty) {
        proxiesAction.updateCurrentGroupName(restored);
      }
    }

    ref
        .read(patchClashConfigProvider.notifier)
        .update((state) => state.copyWith(mode: mode));
  }

  void autoApplyProfile() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      applyProfile();
    });
  }

  Future<bool> applyProfile({
    bool silence = false,
    bool force = false,
    VoidCallback? preloadInvoke,
  }) async {
    return _setupConfig(
      force: force,
      silence: silence,
      preloadInvoke: preloadInvoke,
      onUpdated: () async {
        await ref.read(proxiesActionProvider.notifier).updateGroups();
        await ref.read(providersProvider.notifier).syncProviders();
      },
    );
  }

  Future<VM2<String, String>> getProfile({
    required SetupState setupState,
    required PatchClashConfig patchConfig,
  }) async {
    final profileId = setupState.profileId;
    if (profileId == null) return const VM2('', '');
    final defaultUA = globalState.packageInfo.ua;
    final networkVM2 = ref.read(
      networkSettingProvider.select(
        (state) => VM2(state.appendSystemDns, state.routeMode),
      ),
    );
    final overrideDns = ref.read(overrideDnsProvider);
    final appendSystemDns = networkVM2.a;
    final routeMode = networkVM2.b;
    final configMap = await coreController.getConfig(profileId);
    final List<Rule> addedRules = [];
    final List<ProxyGroup> proxyGroups = [];
    final List<Rule> rules = [];
    if (setupState.overwriteType == OverwriteType.custom) {
      proxyGroups.addAll(setupState.proxyGroups);
      rules.addAll(setupState.rules);
    } else {
      // OverwriteType.script is unsupported/hidden; treat legacy entries as standard.
      addedRules.addAll(setupState.addedRules);
    }
    final realPatchConfig = patchConfig.copyWith(
      tun: patchConfig.tun.getRealTun(routeMode),
    );
    final Map<String, dynamic> rawConfig = configMap;
    final directory = await appPath.profilesPath;
    final res = makeRealProfileTask(
      MakeRealProfileState(
        rules: rules,
        proxyGroups: proxyGroups,
        profilesPath: directory,
        profileId: profileId,
        rawConfig: rawConfig,
        realPatchConfig: realPatchConfig,
        overrideDns: overrideDns,
        appendSystemDns: appendSystemDns,
        addedRules: addedRules,
        defaultUA: defaultUA,
      ),
    );
    return res;
  }

  Future<String> getProfileWithId(int profileId) async {
    try {
      final setupState = await ref.read(setupStateProvider(profileId).future);
      final patchClashConfig = ref.read(patchClashConfigProvider);
      final res = await getProfile(
        setupState: setupState,
        patchConfig: patchClashConfig,
      );
      return res.a;
    } catch (e) {
      globalState.showNotifier(e.toString());
    }
    return '';
  }

  Future<Result<bool>> _resolveEffectiveTun(bool wantTun) async {
    if (wantTun && !isStart && !ref.read(isConnectingProvider)) {
      return Result.success(ref.read(realTunEnableProvider));
    }
    return _requestAdmin(
      wantTun,
      startAfterRestart: ref.read(isConnectingProvider),
    );
  }

  Future<Result<bool>> _requestAdmin(
    bool enableTun, {
    bool startAfterRestart = false,
  }) async {
    final realTunEnable = ref.read(realTunEnableProvider);
    if (enableTun != realTunEnable && realTunEnable == false) {
      final code = await system.authorizeCore();
      switch (code) {
        case AuthorizeCode.success:
          await ref
              .read(coreActionProvider.notifier)
              .restartCore(startAfterRestart || isStart);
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
              (ref.read(isStartProvider) || ref.read(isConnectingProvider)) &&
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

  Future<bool> _setupConfig({
    bool force = false,
    bool silence = false,
    VoidCallback? preloadInvoke,
    FutureOr Function()? onUpdated,
  }) async {
    var profile = ref.read(currentProfileProvider);
    // The core can start before sign-in. Wait for a real profile.
    if (profile == null) {
      globalState.lastConfigMd5 = null;
      return false;
    }
    final nextProfile = await profile.checkAndUpdateAndCopy();
    if (nextProfile != null) {
      profile = nextProfile;
      ref.read(profilesProvider.notifier).put(nextProfile);
    }
    commonPrint.log('setup ===> ${profile.id}');
    final patchConfig = ref.read(patchClashConfigProvider);
    final res = await _resolveEffectiveTun(patchConfig.tun.enable);
    if (res.isError) return false;
    final realTunEnable = res.data ?? false;
    final realPatchConfig = patchConfig.copyWith(
      tun: patchConfig.tun.forRuntime(realTunEnable),
    );
    final setupState = await ref.read(setupStateProvider(profile.id).future);
    if (system.isAndroid) {
      globalState.lastVpnState = ref.read(vpnStateProvider);
      final sharedState = ref.read(sharedStateProvider);
      preferences.saveShareState(sharedState);
    }
    final vm2 = await getProfile(
      setupState: setupState,
      patchConfig: realPatchConfig,
    );
    final yamlString = vm2.a;
    final yamlMd5 = vm2.b;
    if (yamlMd5 == globalState.lastConfigMd5 && force == false) {
      await onUpdated?.call();
      return true;
    }
    var succeeded = false;
    await globalState.loadingRun(
      () async {
        final previous = _profileWrites;
        final done = Completer<void>();
        _profileWrites = done.future;
        await previous;
        try {
          final target = File(await appPath.configFilePath);
          final staging = File(await appPath.coreTempFilePath);
          if (!ref.mounted ||
              ref.read(currentProfileProvider)?.id != profile?.id) {
            return;
          }
          final old = await target.exists() ? await target.readAsBytes() : null;
          try {
            await staging.parent.create(recursive: true);
            await staging.writeAsString(yamlString, flush: true);
            final validation = await coreController.validateConfig(
              staging.path,
            );
            if (validation.isNotEmpty) throw validation;
            if (!ref.mounted ||
                ref.read(currentProfileProvider)?.id != profile?.id) {
              return;
            }
            await staging.rename(target.path);
            try {
              final message = await coreController.setupConfig(
                setupState: setupState,
                params: _setupParams,
                preloadInvoke: preloadInvoke,
              );
              if (message.isNotEmpty) {
                _listenerError(message);
                throw message;
              }
            } catch (_) {
              globalState.lastConfigMd5 = null;
              if (old != null) {
                await staging.writeAsBytes(old, flush: true);
                await staging.rename(target.path);
              } else {
                await target.safeDelete();
              }
              rethrow;
            }
          } finally {
            await staging.safeDelete();
          }
          _lastAppliedSettings = patchConfig;
          globalState.lastConfigMd5 = yamlMd5;
          succeeded = true;
        } finally {
          done.complete();
        }
        if (succeeded && ref.mounted) await onUpdated?.call();
      },
      silence: true,
      tag: !silence ? LoadingTag.proxies : null,
    );
    return succeeded;
  }
}
