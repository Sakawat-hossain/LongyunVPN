part of '../action.dart';

@Riverpod(keepAlive: true)
class CommonAction extends _$CommonAction {
  @override
  void build() {}

  void updateStart() {
    if (ref.read(isConnectingProvider)) {
      return;
    }
    ref
        .read(setupActionProvider.notifier)
        .updateStatus(!ref.read(isStartProvider));
  }

  void updateSpeedStatistics() {
    ref
        .read(appSettingProvider.notifier)
        .update((state) => state.copyWith(showTrayTitle: !state.showTrayTitle));
  }

  void updateMode() {
    final current = ref.read(patchClashConfigProvider).mode;
    final nextMode = current == Mode.rule ? Mode.global : Mode.rule;
    ref.read(setupActionProvider.notifier).changeMode(nextMode);
  }

  void updateRunTime() {
    final startTime = ref.read(setupActionProvider.notifier).startTime;
    if (startTime != null) {
      final startTimeStamp = startTime.millisecondsSinceEpoch;
      final nowTimeStamp = DateTime.now().millisecondsSinceEpoch;
      ref.read(runTimeProvider.notifier).value = nowTimeStamp - startTimeStamp;
    } else {
      ref.read(runTimeProvider.notifier).value = null;
    }
  }

  final _rateMeter = TrafficRateMeter();
  bool _sampling = false;

  /// Samples throughput once and appends it to the speed history.
  ///
  /// Speed is computed from the cumulative counters and the measured interval,
  /// not from the core's own per-second figure. That figure is a snapshot the
  /// core refreshes on a one-second ticker of its own, and this poll runs on a
  /// separate one-second timer, so the two clocks drift against each other. As
  /// the phase slides, one poll reads a snapshot it has already reported and
  /// the next skips a whole second that is never reported at all — a duplicate
  /// then a gap, over and over. On a perfectly steady download that alone draws
  /// a line that keeps stepping up and down, which is what the speed graph was
  /// doing. Dividing a counter delta by the time actually elapsed cannot alias:
  /// nothing is double-counted and nothing is dropped, however the two timers
  /// happen to line up, and a late poll is corrected by its own longer interval
  /// rather than showing up as a spike.
  Future<void> updateTraffic() async {
    // One sample at a time. Timer.periodic does not wait for the previous run,
    // and on a slow device two overlapping calls would take their deltas from
    // the same baseline and each report roughly half the real speed.
    if (_sampling) return;
    _sampling = true;
    try {
      final onlyStatisticsProxy = ref.read(
        appSettingProvider.select((state) => state.onlyStatisticsProxy),
      );
      final total = await coreController.getTotalTraffic(onlyStatisticsProxy);
      ref.read(totalTrafficProvider.notifier).value = total;

      final speed = _rateMeter.sample(
        total,
        onlyProxy: onlyStatisticsProxy,
        nowMs: DateTime.now().millisecondsSinceEpoch,
      );
      // Null means there was no interval worth measuring across — the first
      // sample after a reset, or a change of accounting scope. Reporting a
      // figure there would be worse than reporting nothing.
      if (speed == null) return;
      ref.read(trafficsProvider.notifier).addTraffic(speed);
    } finally {
      _sampling = false;
    }
  }

  /// Drops the speed baseline so the next sample starts a fresh interval.
  void resetTrafficBaseline() => _rateMeter.reset();

  Future<void> autoCheckUpdate() async {
    // Play Store builds and iOS rely on their respective stores for app
    // updates and must never self-update APKs out-of-band.
    if (Platform.isIOS || (Platform.isAndroid && isPlayStoreDistribution)) {
      return;
    }
    if (!ref.read(appSettingProvider).autoCheckUpdate) return;
    // checkForUpdate now throws when the check could not be made. An automatic
    // check is background work nobody asked for, so a failure is logged and
    // dropped rather than interrupting with a dialog — the manual check in
    // Settings is where a person asking the question gets an answer.
    final Map<String, dynamic>? res;
    try {
      res = await request.checkForUpdate();
    } catch (e) {
      commonPrint.log('auto update check failed: $e', logLevel: LogLevel.info);
      return;
    }
    // Automatic checks honor a previously-skipped version so the user isn't
    // re-nagged about it (a manual check from Settings bypasses this).
    final tagName = res?['tag_name']?.toString() ?? '';
    if (tagName.isNotEmpty &&
        await preferences.getSkippedUpdateVersion() == tagName) {
      return;
    }
    if (res == null) return;
    await checkUpdateResultHandle(data: res);
  }

  /// Sweeps leftover installers/partials from the private app data directory
  /// on startup once the app has started cleanly.
  Future<void> cleanStaleUpdateArtifacts() async {
    if (Platform.isIOS || (Platform.isAndroid && isPlayStoreDistribution)) {
      return;
    }
    try {
      await _cleanStaleDownloads(await appPath.homeDirPath, null);
    } catch (_) {
      // Best-effort housekeeping.
    }
  }

  Future<void> checkUpdateResultHandle({
    Map<String, dynamic>? data,
    bool isUser = false,
  }) async {
    if (data != null) {
      final l = currentAppLocalizations;
      final tagName = data['tag_name']?.toString() ?? '';
      final body = data['body'];
      final submits = utils.parseReleaseBody(body);
      final currentVersion = globalState.packageInfo.version;

      final context = globalState.navigatorKey.currentContext;
      if (context == null) return;
      final textTheme = context.textTheme;

      final installerAsset = await _installerAssetFor(data['assets']);
      final fallbackUrl = data['html_url']?.toString();
      final sizeText = installerAsset != null && installerAsset['size'] is num
          ? ' (${_formatSize((installerAsset['size'] as num).toInt())})'
          : '';
      final canInstall = installerAsset != null;
      final messageSpan = TextSpan(
        style: textTheme.bodyMedium,
        children: [
          TextSpan(text: '${l.currentVersion}: v$currentVersion\n'),
          TextSpan(
            text: '${l.latestVersion}: $tagName$sizeText\n\n',
            style: textTheme.titleSmall,
          ),
          for (final submit in submits) TextSpan(text: '• $submit \n'),
        ],
      );

      final bool shouldUpdate;
      if (isUser) {
        final res = await globalState.showMessage(
          title: l.discoverNewVersion,
          message: messageSpan,
          confirmText: canInstall ? l.updateNow : l.goDownload,
        );
        shouldUpdate = res == true;
      } else {
        final action = await globalState.showCommonDialog<String>(
          child: Builder(
            builder: (dialogContext) => CommonDialog(
              title: l.discoverNewVersion,
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop('skip'),
                  child: Text(l.skipThisVersion),
                ),
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop('later'),
                  child: Text(l.notNow),
                ),
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop('update'),
                  child: Text(canInstall ? l.updateNow : l.goDownload),
                ),
              ],
              child: Container(
                width: 300,
                constraints: const BoxConstraints(maxHeight: 200),
                child: SingleChildScrollView(
                  child: SelectableText.rich(
                    TextSpan(
                      style: Theme.of(dialogContext).textTheme.labelLarge,
                      children: [messageSpan],
                    ),
                    style: const TextStyle(overflow: TextOverflow.visible),
                  ),
                ),
              ),
            ),
          ),
        );
        shouldUpdate = action == 'update';
        if (action == 'skip' && tagName.isNotEmpty) {
          // Only explicit "Skip this version" suppresses this tag on future
          // auto-checks — pressing Back or "Not now" leaves it eligible.
          await preferences.setSkippedUpdateVersion(tagName);
        }
      }

      if (shouldUpdate) {
        if (canInstall) {
          await _downloadAndLaunchInstaller(
            installerAsset,
            assets: data['assets'],
            fallbackUrl: fallbackUrl,
          );
        } else {
          _openReleasesPage(fallbackUrl);
        }
      }
    } else if (isUser) {
      globalState.showMessage(
        title: currentAppLocalizations.checkUpdate,
        message: TextSpan(text: currentAppLocalizations.checkUpdateError),
        cancelable: false,
      );
    }
  }

  void _openReleasesPage([String? url]) {
    final target = (url != null && url.isNotEmpty)
        ? url
        : 'https://github.com/$repository/releases/latest';
    final uri = Uri.tryParse(target);
    if (uri != null && (uri.scheme == 'https' || uri.scheme == 'http')) {
      launchUrl(uri);
    }
  }

  /// Returns true only for HTTPS download URLs served by GitHub or its asset
  /// CDN (`*.githubusercontent.com`).
  @visibleForTesting
  static bool isTrustedReleaseDownloadUrl(String? rawUrl) {
    if (rawUrl == null || rawUrl.trim().isEmpty) return false;
    final uri = Uri.tryParse(rawUrl.trim());
    if (uri == null || uri.scheme != 'https' || uri.path.isEmpty) {
      return false;
    }
    final host = uri.host.toLowerCase();
    return host == 'github.com' || host.endsWith('.githubusercontent.com');
  }

  /// Extracts the lowercase 64-char SHA-256 hex digest for [assetName] from a
  /// standard `sha256sum` text file.
  @visibleForTesting
  static String? parseSha256Sums(String content, String assetName) {
    final targetLower = p.basename(assetName.trim()).toLowerCase();
    if (targetLower.isEmpty) return null;
    final lineRegex = RegExp(r'^([a-fA-F0-9]{64})\s+\*?(.+)$');
    for (final rawLine in content.split(RegExp(r'\r?\n'))) {
      final line = rawLine.trim();
      if (line.isEmpty) continue;
      final match = lineRegex.firstMatch(line);
      if (match == null) continue;
      final hex = match.group(1)!.toLowerCase();
      final file = p.basename(match.group(2)!.trim()).toLowerCase();
      if (file == targetLower) return hex;
    }
    return null;
  }

  /// Pure asset selector matching platform, architecture, and install mode.
  @visibleForTesting
  static Map<String, dynamic>? selectInstallerAsset(
    Object? assets, {
    required String platform,
    Abi? abi,
    Map<String, String>? environment,
    bool isPlayStore = false,
    bool isWindowsInstalledBuild = true,
    List<String> androidSupportedAbis = const [],
    bool isLinuxAppImageWritable = false,
  }) {
    if (assets is! List) return null;
    final candidates = assets.whereType<Map<String, dynamic>>();
    String nameOf(Map<String, dynamic> a) =>
        (a['name'] ?? '').toString().toLowerCase();
    final currentAbi = abi ?? Abi.current();
    final env = environment ?? Platform.environment;

    if (platform == 'windows') {
      // Portable .zip builds have no unins000.exe; send them to Releases
      // instead of spawning a second Program Files installation.
      if (!isWindowsInstalledBuild) return null;
      final exeAssets = candidates
          .where((a) => nameOf(a).endsWith('.exe'))
          .toList();
      if (exeAssets.isEmpty) return null;
      final envArch =
          '${env['PROCESSOR_ARCHITEW6432'] ?? ''} '
                  '${env['PROCESSOR_ARCHITECTURE'] ?? ''}'
              .toLowerCase();
      final isArm64 =
          currentAbi == Abi.windowsArm64 || envArch.contains('arm64');
      final isX64 = currentAbi == Abi.windowsX64;
      if (isArm64) {
        for (final asset in exeAssets) {
          if (nameOf(asset).contains('arm64')) return asset;
        }
        // Windows on ARM runs amd64 installers under emulation.
        for (final asset in exeAssets) {
          if (nameOf(asset).contains('amd64')) return asset;
        }
        return null;
      }
      if (isX64) {
        // Never fall back from amd64 to arm64.
        for (final asset in exeAssets) {
          if (nameOf(asset).contains('amd64')) return asset;
        }
        return null;
      }
      return null;
    }

    if (platform == 'android') {
      if (isPlayStore) return null;
      final apkAssets = candidates
          .where((a) => nameOf(a).endsWith('.apk'))
          .toList();
      if (apkAssets.isEmpty) return null;
      for (final rawAbi in androidSupportedAbis) {
        final candidateAbi = rawAbi.trim().toLowerCase();
        if (candidateAbi.isEmpty) continue;
        // Bounded match so a 32-bit "x86" device doesn't claim "x86_64".
        final abiPattern = RegExp(
          '(^|[^a-z0-9])${RegExp.escape(candidateAbi)}([^a-z0-9_]|\$)',
        );
        for (final asset in apkAssets) {
          if (abiPattern.hasMatch(nameOf(asset))) return asset;
        }
      }
      return null;
    }

    if (platform == 'linux') {
      if (!isLinuxAppImageWritable) return null;
      final images = candidates
          .where((a) => nameOf(a).endsWith('.appimage'))
          .toList();
      if (images.isEmpty) return null;
      final archTag = switch (currentAbi) {
        Abi.linuxX64 => 'amd64',
        Abi.linuxArm64 => 'arm64',
        _ => null,
      };
      if (archTag == null) return null;
      for (final image in images) {
        if (nameOf(image).contains(archTag)) return image;
      }
      return null;
    }

    if (platform == 'macos') {
      final dmgs = candidates
          .where((a) => nameOf(a).endsWith('.dmg'))
          .toList();
      if (dmgs.isEmpty) return null;
      final archTag = switch (currentAbi) {
        Abi.macosArm64 => 'arm64',
        Abi.macosX64 => 'amd64',
        _ => null,
      };
      if (archTag == null) return null;
      for (final dmg in dmgs) {
        if (nameOf(dmg).contains(archTag)) return dmg;
      }
      return null;
    }

    return null;
  }

  /// Picks the release asset that can update *this* build in place: the Windows
  /// installed setup EXE, the APK for a supported Android ABI, a writable Linux
  /// AppImage, or the arch-matched macOS DMG (downloaded, verified, and opened).
  Future<Map<String, dynamic>?> _installerAssetFor(Object? assets) async {
    if (Platform.isWindows) {
      final hasUninstaller = File(
        p.join(appPath.executableDirPath, 'unins000.exe'),
      ).existsSync();
      return selectInstallerAsset(
        assets,
        platform: 'windows',
        isWindowsInstalledBuild: hasUninstaller,
      );
    }

    if (Platform.isAndroid) {
      if (isPlayStoreDistribution) return null;
      final supportedAbis = await app?.getSupportedAbis() ?? const [];
      return selectInstallerAsset(
        assets,
        platform: 'android',
        isPlayStore: isPlayStoreDistribution,
        androidSupportedAbis: supportedAbis,
      );
    }

    if (Platform.isLinux) {
      final appImagePath = _runningAppImagePath();
      if (appImagePath == null) return null;
      final writable = await _isDirectoryWritable(p.dirname(appImagePath));
      return selectInstallerAsset(
        assets,
        platform: 'linux',
        isLinuxAppImageWritable: writable,
      );
    }

    if (Platform.isMacOS) {
      return selectInstallerAsset(assets, platform: 'macos');
    }

    return null;
  }

  Future<bool> _isDirectoryWritable(String dirPath) async {
    final probe = File(
      p.join(dirPath, '.longyunvpn-write-probe-$pid'),
    );
    try {
      await probe.writeAsBytes(const <int>[], flush: true);
      await probe.delete();
      return true;
    } catch (_) {
      await probe.safeDelete();
      return false;
    }
  }

  /// Path of the running AppImage, or null when this isn't one (a deb/rpm
  /// install, running from source, or any non-Linux platform).
  String? _runningAppImagePath() {
    if (!Platform.isLinux) return null;
    final path = Platform.environment['APPIMAGE'];
    if (path == null || path.isEmpty) return null;
    return path;
  }

  /// Removes installers left behind by previous updates. They are tens of
  /// megabytes each and nothing else ever cleans them up, so without this the
  /// data directory grows by one installer per release. Only ever touches the
  /// extensions the updater itself writes.
  Future<void> _cleanStaleDownloads(String dirPath, String? keepPath) async {
    try {
      await for (final entity in Directory(dirPath).list(followLinks: false)) {
        if (entity is! File) continue;
        if (keepPath != null && entity.path == keepPath) continue;
        final lower = entity.path.toLowerCase();
        if (lower.endsWith('.exe') ||
            lower.endsWith('.apk') ||
            lower.endsWith('.dmg') ||
            lower.endsWith('.exe.part') ||
            lower.endsWith('.apk.part') ||
            lower.endsWith('.dmg.part')) {
          await entity.safeDelete();
        }
      }
    } catch (_) {
      // Best-effort housekeeping — never let it block an update.
    }
  }

  Future<String?> _resolveExpectedSha256(
    Map<String, dynamic> asset,
    String assetName,
    Object? allAssets,
  ) async {
    final inline = _expectedSha256(asset['digest']);
    if (inline != null) return inline;
    if (allAssets is! List) return null;
    for (final candidate in allAssets.whereType<Map<String, dynamic>>()) {
      final candidateName = (candidate['name'] ?? '').toString();
      if (candidateName.toUpperCase() != 'SHA256SUMS') continue;
      final sumsUrl = candidate['browser_download_url']?.toString();
      if (!isTrustedReleaseDownloadUrl(sumsUrl)) continue;
      final text = await request.fetchTextUrl(sumsUrl!);
      if (text == null) return null;
      return parseSha256Sums(text, assetName);
    }
    return null;
  }

  String _formatSize(int bytes) {
    final mb = bytes / (1024 * 1024);
    if (mb >= 1) return '${mb.toStringAsFixed(1)} MB';
    return '${(bytes / 1024).toStringAsFixed(0)} KB';
  }

  /// Downloads the release installer and launches it. User settings, session
  /// and profiles survive because they live in the app's data directory, which
  /// the installer doesn't touch. Falls back to the releases page on failure.
  Future<void> _downloadAndLaunchInstaller(
    Map<String, dynamic> asset, {
    Object? assets,
    String? fallbackUrl,
  }) async {
    final l = currentAppLocalizations;
    final url = asset['browser_download_url']?.toString();
    final rawName = asset['name']?.toString();
    final name = rawName == null ? null : p.basename(rawName.trim());
    if (url == null ||
        !isTrustedReleaseDownloadUrl(url) ||
        name == null ||
        name.isEmpty ||
        name == '.' ||
        name == '..') {
      commonPrint.log(
        'Refusing untrusted or invalid release asset',
        logLevel: LogLevel.warning,
      );
      _openReleasesPage(fallbackUrl);
      return;
    }
    // Resolve expected digest BEFORE downloading a large binary (inline GitHub
    // digest with SHA256SUMS asset fallback).
    final expectedSha = await _resolveExpectedSha256(asset, name, assets);
    if (expectedSha == null) {
      commonPrint.log(
        'installer verification failed: missing SHA-256 digest for $name',
        logLevel: LogLevel.warning,
      );
      globalState.showNotifier(l.updateVerificationFailed);
      _openReleasesPage(fallbackUrl);
      return;
    }

    // Save to the app's private data dir rather than the world-writable system
    // temp, so no other user/process can swap the file between verification and
    // launch (closes the TOCTOU window).
    final appImagePath = _runningAppImagePath();
    final savePath = appImagePath ?? p.join(await appPath.homeDirPath, name);
    // A cancelled download can still be closing a file when a retry begins.
    final partPath = appImagePath == null
        ? p.join(
            p.dirname(savePath),
            '${p.basenameWithoutExtension(name)}-$pid-'
            '${DateTime.now().microsecondsSinceEpoch}${p.extension(name)}.part',
          )
        : p.join(
            p.dirname(appImagePath),
            '.${p.basename(appImagePath)}.$pid.part',
          );

    var reuseExisting = false;
    if (appImagePath == null) {
      await _cleanStaleDownloads(p.dirname(savePath), savePath);
      final existing = File(savePath);
      if (existing.existsSync()) {
        final existingSha = await _sha256OfFile(savePath);
        if (existingSha != null &&
            existingSha.toLowerCase() == expectedSha.toLowerCase() &&
            (!Platform.isWindows ||
                await _verifyWindowsInstallerSignature(savePath))) {
          reuseExisting = true;
        } else {
          await existing.safeDelete();
        }
      }
    } else {
      await File(partPath).safeDelete();
    }

    if (!reuseExisting) {
      final cancelToken = CancelToken();
      final ok = await globalState.showCommonDialog<bool>(
        dismissible: false,
        child: UpdateProgressDialog(
          url: url,
          savePath: partPath,
          cancelToken: cancelToken,
        ),
      );
      if (ok != true || cancelToken.isCancelled) {
        await File(partPath).safeDelete();
        if (!cancelToken.isCancelled) {
          globalState.showNotifier(l.updateDownloadFailed);
          _openReleasesPage(fallbackUrl);
        }
        return;
      }
      final actualSha = await _sha256OfFile(partPath);
      if (actualSha == null ||
          actualSha.toLowerCase() != expectedSha.toLowerCase()) {
        commonPrint.log(
          'installer verification failed: expected=$expectedSha actual=$actualSha',
          logLevel: LogLevel.warning,
        );
        await File(partPath).safeDelete();
        globalState.showNotifier(l.updateVerificationFailed);
        _openReleasesPage(fallbackUrl);
        return;
      }
      if (Platform.isWindows &&
          !await _verifyWindowsInstallerSignature(partPath)) {
        await File(partPath).safeDelete();
        globalState.showNotifier(l.updateVerificationFailed);
        _openReleasesPage(fallbackUrl);
        return;
      }
    }
    if (appImagePath != null) {
      // Replace the running AppImage with the verified one and relaunch. The
      // rename is atomic and the running process keeps the old inode open, so
      // if any step fails, the image on disk is untouched.
      try {
        final chmod = await Process.run('chmod', ['+x', partPath]);
        if (chmod.exitCode != 0) {
          throw ProcessException(
            'chmod',
            ['+x', partPath],
            chmod.stderr.toString(),
          );
        }
        await File(partPath).rename(appImagePath);
      } catch (e) {
        commonPrint.log(
          'AppImage self-update failed: $e',
          logLevel: LogLevel.warning,
        );
        await File(partPath).safeDelete();
        globalState.showNotifier(l.updateDownloadFailed);
        _openReleasesPage(fallbackUrl);
        return;
      }
      globalState.showNotifier(l.installerLaunched);
      try {
        await ref.read(setupActionProvider.notifier).updateStatus(false);
      } catch (_) {}
      try {
        await proxy?.stopProxy(
          ref.read(patchClashConfigProvider.select((s) => s.mixedPort)),
        );
      } catch (_) {}
      try {
        await coreController.destroy();
      } catch (_) {}
      try {
        await preferences.saveConfig(ref.read(configProvider));
      } catch (_) {}
      await singleInstanceLock.release();
      try {
        final env = Map<String, String>.from(Platform.environment);
        final oldAppDir = env.remove('APPDIR');
        env.remove('APPIMAGE');
        env.remove('ARGV0');
        env.remove('OWD');
        env.remove('APPIMAGE_EXTRACT_AND_RUN');
        final ldPath = env['LD_LIBRARY_PATH'];
        if (oldAppDir != null && oldAppDir.isNotEmpty && ldPath != null) {
          final cleaned = ldPath
              .split(':')
              .where((entry) => entry.isNotEmpty && !entry.startsWith(oldAppDir))
              .join(':');
          if (cleaned.isEmpty) {
            env.remove('LD_LIBRARY_PATH');
          } else {
            env['LD_LIBRARY_PATH'] = cleaned;
          }
        }
        await Process.start(
          appImagePath,
          const [],
          mode: ProcessStartMode.detached,
          includeParentEnvironment: false,
          environment: env,
        );
      } catch (e) {
        commonPrint.log(
          'AppImage relaunch failed: $e',
          logLevel: LogLevel.warning,
        );
        return;
      }
      await window?.destroy();
      exit(0);
    }

    if (!reuseExisting) {
      try {
        await File(partPath).rename(savePath);
      } catch (e) {
        commonPrint.log(
          'installer rename failed: $e',
          logLevel: LogLevel.warning,
        );
        await File(partPath).safeDelete();
        globalState.showNotifier(l.updateDownloadFailed);
        _openReleasesPage(fallbackUrl);
        return;
      }
    }

    if (Platform.isAndroid) {
      final status = await app!.installApkStatus(savePath);
      if (status == InstallApkStatus.permissionRequired) {
        globalState.showNotifier(l.installPermissionRequired);
      } else if (status == InstallApkStatus.error) {
        globalState.showNotifier(l.updateDownloadFailed);
        _openReleasesPage(fallbackUrl);
      }
      return;
    }

    if (Platform.isMacOS) {
      try {
        await Process.start('open', [savePath], mode: ProcessStartMode.detached);
        globalState.showNotifier(l.installerLaunched);
      } catch (e) {
        commonPrint.log(
          'macOS DMG open failed: $e',
          logLevel: LogLevel.warning,
        );
        globalState.showNotifier(l.updateDownloadFailed);
        _openReleasesPage(fallbackUrl);
      }
      return;
    }

    final code = windows!.runasResult(
      savePath,
      '/SILENT /SUPPRESSMSGBOXES /NORESTART',
    );
    if (code > 32) {
      globalState.showNotifier(l.installerLaunched);
    } else if (code == 5 || code == 1223) {
      // User cancelled UAC elevation; do not misreport as a download failure.
      commonPrint.log(
        'Windows installer UAC cancelled (code=$code)',
        logLevel: LogLevel.info,
      );
    } else {
      globalState.showNotifier(l.updateDownloadFailed);
      _openReleasesPage(fallbackUrl);
    }
  }

  /// Verifies Authenticode signature integrity on Windows installers.
  ///
  /// Rejects corrupted/tampered signatures outright; when the currently running
  /// executable itself carries a valid Authenticode signature, also requires
  /// the downloaded installer to carry a valid signature from the same
  /// publisher Subject.
  Future<bool> _verifyWindowsInstallerSignature(String filePath) async {
    try {
      final result = await Process.run(
        'powershell',
        [
          '-NoProfile',
          '-NonInteractive',
          '-Command',
          r'''
$ErrorActionPreference = 'Stop'
$target = Get-AuthenticodeSignature -LiteralPath $env:LONGYUN_VERIFY_TARGET
$badStatuses = @('HashMismatch', 'UnknownError', 'NotTrusted', 'NotSupportedFileFormat', 'Incompatible')
if ($badStatuses -contains $target.Status.ToString()) {
  Write-Error "Invalid Authenticode status: $($target.Status)"
  exit 2
}
$self = Get-AuthenticodeSignature -LiteralPath $env:LONGYUN_VERIFY_SELF
if ($self.Status -eq 'Valid') {
  if ($target.Status -ne 'Valid') {
    Write-Error "Signed build refuses unsigned update ($($target.Status))"
    exit 3
  }
  $selfSubject = $self.SignerCertificate.Subject
  $targetSubject = $target.SignerCertificate.Subject
  if ([string]::IsNullOrWhiteSpace($selfSubject) -or ($selfSubject -ne $targetSubject)) {
    Write-Error "Signer publisher mismatch"
    exit 4
  }
}
exit 0
''',
        ],
        environment: {
          'LONGYUN_VERIFY_TARGET': filePath,
          'LONGYUN_VERIFY_SELF': Platform.resolvedExecutable,
        },
      ).timeout(const Duration(seconds: 20));
      if (result.exitCode != 0) {
        commonPrint.log(
          'Windows Authenticode check failed (${result.exitCode}): ${result.stderr}',
          logLevel: LogLevel.warning,
        );
        return false;
      }
      return true;
    } catch (e) {
      commonPrint.log(
        'Windows Authenticode check error: $e',
        logLevel: LogLevel.warning,
      );
      return false;
    }
  }

  /// Parses GitHub's asset `digest` field (`sha256:<hex>`) into the bare hex
  /// hash, or null when absent or not a SHA256 digest.
  String? _expectedSha256(Object? digest) {
    if (digest is! String) return null;
    final parts = digest.split(':');
    if (parts.length == 2 && parts[0].toLowerCase() == 'sha256') {
      final hex = parts[1].trim();
      return hex.isNotEmpty ? hex : null;
    }
    return null;
  }

  /// Streams [path] through SHA256 (chunked — never loads the whole installer
  /// into memory). Returns the lowercase hex digest, or null on read error.
  Future<String?> _sha256OfFile(String path) async {
    try {
      final digest = await sha256.bind(File(path).openRead()).first;
      return digest.toString();
    } catch (_) {
      return null;
    }
  }
}
