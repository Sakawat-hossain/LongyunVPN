part of '../action.dart';

@Riverpod(keepAlive: true)
class SystemAction extends _$SystemAction {
  bool _isExiting = false;

  @override
  void build() {}

  Future<List<Package>> getPackages() async {
    if (ref.read(isMobileViewProvider)) {
      await Future.delayed(commonDuration);
    }
    if (ref.read(packagesProvider).isEmpty) {
      ref.read(packagesProvider.notifier).value =
          await app?.getPackages() ?? [];
    }
    return ref.read(packagesProvider);
  }

  Future<void> handleExit([bool needSave = true]) async {
    if (_isExiting) return;
    _isExiting = true;
    Future.delayed(const Duration(seconds: 8), () {
      system.exit();
    });
    try {
      final shouldFlushWindowsDns =
          Platform.isWindows &&
          (ref.read(realTunEnableProvider) ||
              ref.read(patchClashConfigProvider).tun.enable);
      await Future.wait([
        if (needSave) preferences.saveConfig(ref.read(configProvider)),
        if (macOS != null) macOS!.updateDns(true),
        if (proxy != null)
          proxy!.stopProxy(
            ref.read(patchClashConfigProvider.select((s) => s.mixedPort)),
          ),
        if (tray != null) tray!.destroy(),
        if (system.isDesktop) hotKeyManager.unregisterAll().catchError((_) {}),
      ]);
      await coreController.destroy();
      if (shouldFlushWindowsDns) {
        try {
          await Process.run(
            'ipconfig',
            const ['/flushdns'],
            runInShell: false,
          );
        } catch (_) {}
      }
      await window?.destroy();
      commonPrint.log('exit');
    } finally {
      system.exit();
    }
  }

  Future<void> handleBackOrExit() async {
    if (ref.read(backBlockProvider)) return;
    if (ref.read(appSettingProvider).minimizeOnExit) {
      if (system.isDesktop) {
        await preferences.saveConfig(ref.read(configProvider));
      }
      await system.back();
    } else {
      await handleExit();
    }
  }

  Future<void> updateVisible() async {
    final visible = await window?.isVisible;
    if (visible != null && !visible) {
      window?.show();
    } else {
      window?.hide();
    }
  }

  void setTun(bool enable) {
    ref
        .read(patchClashConfigProvider.notifier)
        .update((state) => state.copyWith.tun(enable: enable));
  }

  void setStrictRouting(bool enable) {
    ref.read(patchClashConfigProvider.notifier).update(
          (state) => state.copyWith.tun(
            enable: enable || state.tun.enable,
            strictRoute: enable,
          ),
        );
  }

  void setSystemProxy(bool enable) {
    ref
        .read(networkSettingProvider.notifier)
        .update((state) => state.copyWith(systemProxy: enable));
  }

  void updateTun() {
    setTun(!ref.read(patchClashConfigProvider).tun.enable);
  }

  void updateSystemProxy() {
    setSystemProxy(!ref.read(networkSettingProvider).systemProxy);
  }

  void updateAutoLaunch() {
    ref
        .read(appSettingProvider.notifier)
        .update((state) => state.copyWith(autoLaunch: !state.autoLaunch));
  }

  Future<void> updateTray() async {
    tray?.update(
      trayState: ref.read(trayStateProvider),
      traffic: ref.read(
        trafficsProvider.select(
          (state) => state.list.safeLast(const Traffic()),
        ),
      ),
    );
  }

  Future<void> updateLocalIp() async {
    ref.read(localIpProvider.notifier).value = null;
    await Future.delayed(commonDuration);
    ref.read(localIpProvider.notifier).value = await utils.getLocalIpAddress();
  }
}
