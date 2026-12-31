import 'dart:async';
import 'dart:io';

import 'package:animations/animations.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'package:longyunvpn/common/theme.dart';
import 'package:longyunvpn/widgets/dialog.dart';
import 'package:longyunvpn/widgets/list.dart';
import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_color_utilities/palettes/core_palette.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:url_launcher/url_launcher.dart';

import 'common/common.dart';
import 'database/database.dart';
import 'enum/enum.dart';
import 'models/models.dart';
import 'providers/providers.dart';

// Android Studio, Flutter CLI and the Play pipeline can supply different
// APP_ENV values. Never mark an Android release as a preview on screen.
bool showBuildBanner({
  required bool android,
  required bool release,
  required String environment,
}) => !(android && release) && environment != 'stable';

class GlobalState {
  static GlobalState? _instance;
  final navigatorKey = GlobalKey<NavigatorState>();
  final bool isPre = showBuildBanner(
    android: Platform.isAndroid,
    release: kReleaseMode,
    environment: const String.fromEnvironment('APP_ENV'),
  );
  late final String coreSHA256;
  late final PackageInfo packageInfo;
  Function? updateCurrentDelayDebounce;
  late Measure measure;
  late CommonTheme theme;
  Color accentColor = const Color(defaultPrimaryColor);
  late ProviderContainer container;

  /// The app-root [ProviderContainer], for **out-of-widget code only** —
  /// managers, global HTTP/native callbacks, and top-level helpers that have no
  /// [WidgetRef] in scope. It is the same container the widget tree reads from
  /// via [UncontrolledProviderScope], so reads stay consistent.
  ///
  /// Widgets must NOT use this: use the `ref` from ConsumerWidget/ConsumerState
  /// instead, so provider scoping, disposal, and testability behave correctly.
  ProviderContainer get rootRef => container;

  bool needInitStatus = true;

  // ignore: deprecated_member_use
  CorePalette? corePalette;
  String? lastConfigMd5;
  VpnState? lastVpnState;
  bool isAttach = false;
  bool _deferredAutoUpdateCheckPending = false;
  bool _posixSignalHandlersInstalled = false;
  bool launchedFromAutostart = false;

  GlobalState._internal();

  factory GlobalState() {
    _instance ??= GlobalState._internal();
    return _instance!;
  }

  Future<ProviderContainer> init(
    int version, {
    List<String> launchArgs = const [],
  }) async {
    launchedFromAutostart = launchArgs.contains(kSilentLaunchArg);
    coreSHA256 = const String.fromEnvironment('CORE_SHA256');
    await _initDynamicColor();
    return _initData(version);
  }

  Future<void> _initDynamicColor() async {
    try {
      corePalette = await DynamicColorPlugin.getCorePalette();
      accentColor =
          await DynamicColorPlugin.getAccentColor() ??
          const Color(defaultPrimaryColor);
    } catch (_) {}
  }

  String get ua => container
      .read(patchClashConfigProvider.select((state) => state.globalUa))
      .takeFirstValid([packageInfo.ua]);

  BuildContext get _context => navigatorKey.currentContext!;

  Future<ProviderContainer> _initData(int version) async {
    final appState = AppState(
      brightness: WidgetsBinding.instance.platformDispatcher.platformBrightness,
      version: version,
      viewSize: Size.zero,
      requests: FixedList(maxLength),
      logs: FixedList(maxLength),
      traffics: FixedList(30),
      totalTraffic: const Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    final appStateOverrides = buildAppStateOverrides(appState);
    packageInfo = await PackageInfo.fromPlatform();
    final configMap = await preferences.getConfigMap();
    final config = await migration.migrationIfNeeded(
      configMap,
      sync: (data) async {
        final newConfigMap = data.configMap;
        final config = Config.realFromJson(newConfigMap);
        await Future.wait([
          database.restore(
            data.profiles,
            data.scripts,
            data.rules,
            data.links,
            data.proxyGroups,
          ),
          preferences.saveConfig(config),
        ]);
        return config;
      },
    );
    final configOverrides = buildConfigOverrides(config);
    container = ProviderContainer(
      overrides: [...appStateOverrides, ...configOverrides],
    );
    final profiles = await database.profilesDao.query().get();
    container.read(profilesProvider.notifier).setAndReorder(profiles);
    await trackingAppLocalizationsDelegate.load(
      utils.getLocaleForString(config.appSettingProps.locale) ??
          WidgetsBinding.instance.platformDispatcher.locale,
    );
    await window?.init(version, config.windowProps);
    return container;
  }

  Future<T?> loadingRun<T>(
    FutureOr<T> Function() futureFunction, {
    String? title,
    required LoadingTag? tag,
    bool silence = false,
  }) async {
    return globalState.safeRun(
      futureFunction,
      silence: silence,
      title: title,
      onStart: () {
        if (tag != null) {
          container.read(loadingProvider(tag).notifier).start();
        }
      },
      onEnd: () {
        if (tag != null) {
          container.read(loadingProvider(tag).notifier).stop();
        }
      },
    );
  }

  Future<T?> safeRun<T>(
    FutureOr<T> Function() futureFunction, {
    String? title,
    VoidCallback? onStart,
    VoidCallback? onEnd,
    bool silence = true,
  }) async {
    try {
      onStart?.call();
      return await futureFunction();
    } catch (e, s) {
      commonPrint.log('$title ===> $e, $s', logLevel: LogLevel.warning);
      if (silence) {
        showNotifier(e.toString());
      } else {
        showMessage(
          title: title ?? currentAppLocalizations.tip,
          message: TextSpan(text: e.toString()),
        );
      }
      return null;
    } finally {
      onEnd?.call();
    }
  }

  Future<bool?> showMessage({
    required InlineSpan message,
    BuildContext? context,
    String? title,
    String? confirmText,
    String? cancelText,
    bool cancelable = true,
    bool? dismissible,
  }) async {
    return showCommonDialog<bool>(
      context: context,
      dismissible: dismissible,
      child: Builder(
        builder: (context) {
          final appLocalizations = context.appLocalizations;
          return CommonDialog(
            title: title ?? appLocalizations.tip,
            actions: [
              if (cancelable)
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(false);
                  },
                  child: Text(cancelText ?? appLocalizations.cancel),
                ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(true);
                },
                child: Text(confirmText ?? appLocalizations.confirm),
              ),
            ],
            child: Container(
              width: 300,
              constraints: const BoxConstraints(maxHeight: 200),
              child: SingleChildScrollView(
                child: SelectableText.rich(
                  TextSpan(
                    style: Theme.of(context).textTheme.labelLarge,
                    children: [message],
                  ),
                  style: const TextStyle(overflow: TextOverflow.visible),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<bool?> showAllUpdatingMessagesDialog(
    List<UpdatingMessage> messages,
  ) async {
    return showCommonDialog<bool>(
      child: Builder(
        builder: (context) {
          final appLocalizations = currentAppLocalizations;
          return CommonDialog(
            padding: EdgeInsets.zero,
            title: appLocalizations.tip,
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(true);
                },
                child: Text(appLocalizations.confirm),
              ),
            ],
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 4),
              constraints: const BoxConstraints(maxHeight: 200),
              child: ListView.separated(
                itemBuilder: (_, index) {
                  final message = messages[index];
                  return ListItem(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    title: Text(message.label),
                    subtitle: Text(message.message),
                  );
                },
                itemCount: messages.length,
                separatorBuilder: (_, _) => const Divider(height: 0),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<T?> showCommonDialog<T>({
    required Widget child,
    BuildContext? context,
    bool? dismissible,
    bool filter = true,
  }) async {
    return showModal<T>(
      useRootNavigator: false,
      context: context ?? globalState.navigatorKey.currentContext!,
      configuration: FadeScaleTransitionConfiguration(
        barrierColor: Colors.black38,
        barrierDismissible: dismissible ?? true,
      ),
      builder: (_) => child,
      filter: filter ? commonFilter : null,
    );
  }

  void showNotifier(String text, {MessageActionState? actionState}) {
    if (text.isEmpty) {
      return;
    }
    navigatorKey.currentContext?.showNotifier(text, actionState: actionState);
  }

  Future<void> openUrl(String url) async {
    final res = await showMessage(
      message: TextSpan(text: url),
      title: currentAppLocalizations.externalLink,
      confirmText: currentAppLocalizations.go,
    );
    if (res != true) {
      return;
    }
    launchUrl(Uri.parse(url));
  }

  Future<void> attach() async {
    if (isAttach == true) {
      return;
    }
    await _initApp();
    isAttach = true;
  }

  Future<void> _initApp() async {
    final previousOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      commonPrint.log(
        'exception: ${details.exception} stack: ${details.stack}',
        logLevel: LogLevel.warning,
      );
      previousOnError?.call(details);
    };
    container.read(systemActionProvider.notifier).updateTray();
    // From a translocated copy this would register a login item at a path
    // that is gone after the next restart, replacing a working one.
    if (!system.isTranslocated) {
      autoLaunch?.updateStatus(container.read(appSettingProvider).autoLaunch);
    }
    final shouldStartHidden =
        system.isDesktop &&
        container.read(appSettingProvider).silentLaunch &&
        launchedFromAutostart &&
        !system.isTranslocated;
    if (!shouldStartHidden) {
      window?.show();
    } else {
      window?.hide();
    }
    await _handleFailedPreference();
    if (!await _handlerDisclaimer()) return;
    await _warnIfTranslocated();
    _installPosixSignalHandlers();
    if (system.isMacOS && !container.read(isStartProvider)) {
      final savedDnsMap = await preferences.getMacosOriginDnsMap();
      final legacyDns = await preferences.getMacosOriginDns();
      if (savedDnsMap.isNotEmpty || legacyDns != null) {
        unawaited(macOS?.updateDns(true));
      }
    }
    await container.read(coreActionProvider.notifier).connectCore();
    if (container.read(coreStatusProvider) == CoreStatus.connected) {
      await container.read(coreActionProvider.notifier).initCore();
      await container.read(setupActionProvider.notifier).initStatus();
    }
    container.read(initProvider.notifier).value = true;
    container.read(profilesActionProvider.notifier).autoUpdateProfiles();
    unawaited(
      container.read(commonActionProvider.notifier).cleanStaleUpdateArtifacts(),
    );
    final launchedHidden = shouldStartHidden;
    if (launchedHidden) {
      _deferredAutoUpdateCheckPending = true;
    } else {
      container.read(commonActionProvider.notifier).autoCheckUpdate();
    }
    permissions.check();
  }

  void triggerDeferredAutoUpdateCheck() {
    if (!_deferredAutoUpdateCheckPending) return;
    _deferredAutoUpdateCheckPending = false;
    container.read(commonActionProvider.notifier).autoCheckUpdate();
  }

  void _installPosixSignalHandlers() {
    if (_posixSignalHandlersInstalled ||
        (!Platform.isLinux && !Platform.isMacOS)) {
      return;
    }
    _posixSignalHandlersInstalled = true;
    for (final signal in [ProcessSignal.sigterm, ProcessSignal.sigint]) {
      try {
        signal.watch().listen((_) {
          unawaited(
            container.read(systemActionProvider.notifier).handleExit(true),
          );
        });
      } catch (_) {
        // Signal watching may be unsupported in embedded test runners.
      }
    }
  }

  // Asked on every launch until the app is moved: nothing else explains why
  // TUN fails to authorise, or why launch at startup forgets itself.
  Future<void> _warnIfTranslocated() async {
    if (!system.isTranslocated) return;
    await window?.show();
    final quit = await showMessage(
      title: currentAppLocalizations.appTranslocatedTitle,
      message: TextSpan(text: currentAppLocalizations.appTranslocatedMessage),
      confirmText: currentAppLocalizations.quitAndMove,
      cancelText: currentAppLocalizations.notNow,
    );
    if (quit != true) return;
    // Opens a Finder window on Applications to drag into.
    await Process.run('open', ['/Applications']);
    await container.read(systemActionProvider.notifier).handleExit();
  }

  Future<void> _handleFailedPreference() async {
    if (await preferences.isInit) return;
    await window?.show();
    final res = await showMessage(
      title: currentAppLocalizations.tip,
      message: TextSpan(text: currentAppLocalizations.cacheCorrupt),
    );
    if (res == true) {
      final file = File(await appPath.sharedPreferencesPath);
      await file.safeDelete();
    }
    await container.read(systemActionProvider.notifier).handleExit();
  }

  Future<bool> showDisclaimer() async {
    if (system.isAndroid) {
      final accepted =
          await showCommonDialog<bool>(
            dismissible: false,
            child: const AndroidVpnNotice(),
          ) ??
          false;
      return preferences.recordVpnNotice(accepted);
    }
    final l = currentAppLocalizations;
    return await showCommonDialog<bool>(
          dismissible: false,
          child: Builder(
            builder: (dialogContext) {
              final theme = Theme.of(dialogContext);
              final colors = theme.colorScheme;
              final isLight = theme.brightness == Brightness.light;
              return Dialog(
                insetPadding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 24,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: colors.primary.withValues(
                                  alpha: isLight ? 0.12 : 0.22,
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.verified_user_outlined,
                                size: 20,
                                color: colors.primary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                l.vpnDisclosureTitle,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 320),
                          child: Scrollbar(
                            thumbVisibility: false,
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: colors.surfaceContainerHighest
                                          .withValues(
                                            alpha: isLight ? 0.55 : 0.45,
                                          ),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Text(
                                      system.isAndroid
                                          ? l.vpnDisclosureBody
                                          : l.vpnDisclosureBodyDesktop,
                                      textAlign: TextAlign.justify,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            fontSize: 13.0,
                                            height: 1.5,
                                            color: colors.onSurface,
                                          ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    l.disclaimerDesc,
                                    textAlign: TextAlign.justify,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontSize: 13.0,
                                      height: 1.5,
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 14,
                                    runSpacing: 4,
                                    children: [
                                      TextButton(
                                        style: TextButton.styleFrom(
                                          padding: EdgeInsets.zero,
                                          minimumSize: Size.zero,
                                          tapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                        ),
                                        onPressed: () =>
                                            openUrl(appPrivacyPolicyUrl),
                                        child: Text(
                                          l.privacyPolicy,
                                          style: theme.textTheme.labelLarge
                                              ?.copyWith(
                                                color: colors.primary,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ),
                                      TextButton(
                                        style: TextButton.styleFrom(
                                          padding: EdgeInsets.zero,
                                          minimumSize: Size.zero,
                                          tapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                        ),
                                        onPressed: () =>
                                            openUrl(appTermsOfServiceUrl),
                                        child: Text(
                                          l.termsOfService,
                                          style: theme.textTheme.labelLarge
                                              ?.copyWith(
                                                color: colors.primary,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: () =>
                                    Navigator.of(_context).pop<bool>(false),
                                child: Text(l.exit),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 2,
                              child: FilledButton(
                                style: FilledButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: () =>
                                    Navigator.of(_context).pop<bool>(true),
                                child: Text(l.agree),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ) ??
        false;
  }

  Future<bool> _handlerDisclaimer() async {
    if (system.isAndroid) {
      if (await preferences.hasCurrentVpnNotice()) return true;
      if (await showDisclaimer()) return true;
      await container.read(systemActionProvider.notifier).handleExit();
      return false;
    }
    if (container.read(
      appSettingProvider.select((state) => state.disclaimerAccepted),
    )) {
      return true;
    }
    await window?.show();
    final isDisclaimerAccepted = await showDisclaimer();
    if (!isDisclaimerAccepted) {
      await container.read(systemActionProvider.notifier).handleExit();
      return false;
    }
    container
        .read(appSettingProvider.notifier)
        .update((state) => state.copyWith(disclaimerAccepted: true));
    return true;
  }
}

final globalState = GlobalState();

/// Separate from account terms. Android grants the actual system permission
/// only when starting the VPN after this disclosure.
class AndroidVpnNotice extends StatelessWidget {
  const AndroidVpnNotice({super.key});

  // Keep the closing Chinese phrase together, even when the phone's font
  // metrics change. Word joiners are for display only, never screen readers.
  static String _keepEndingTogether(String text) {
    if (!text.endsWith('。') || text.length < 5) return text;
    final end = text.substring(text.length - 5);
    if (!RegExp(r'^[\u4e00-\u9fff]{4}。$').hasMatch(end)) return text;
    return text.substring(0, text.length - 5) + end.split('').join('\u2060');
  }

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    final paragraphs = l.androidTunnelNotice.split('\n\n');
    final theme = Theme.of(context);
    const inset = EdgeInsets.symmetric(horizontal: 20, vertical: 24);
    const padding = EdgeInsets.fromLTRB(22, 16, 22, 14);
    final body = theme.textTheme.bodyMedium?.copyWith(height: 1.45);
    final fontSize = MediaQuery.textScalerOf(context).scale(body?.fontSize ?? 14);
    final width = MediaQuery.sizeOf(context).width - inset.horizontal - padding.horizontal;
    // Avoid stretching just two or three words across a large-text line.
    final alignment = width >= 18 * fontSize ? TextAlign.justify : TextAlign.start;
    final chinese = Localizations.localeOf(context).languageCode == 'zh';
    return AlertDialog(
      scrollable: true,
      insetPadding: inset,
      iconPadding: const EdgeInsets.only(top: 22, bottom: 10),
      icon: Image.asset(
        'assets/images/icon.png',
        width: 46,
        height: 46,
        excludeFromSemantics: true,
      ),
      titlePadding: const EdgeInsets.symmetric(horizontal: 18),
      title: Text(
        l.androidVpnTitle,
        textAlign: TextAlign.center,
        style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      contentPadding: padding,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < paragraphs.length; i++) ...[
            if (i != 0) const SizedBox(height: 12),
            Text(
              chinese ? _keepEndingTogether(paragraphs[i]) : paragraphs[i],
              semanticsLabel: paragraphs[i],
              textAlign: alignment,
              style: body,
            ),
          ],
        ],
      ),
      actionsAlignment: MainAxisAlignment.spaceEvenly,
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      actionsOverflowAlignment: OverflowBarAlignment.center,
      actionsOverflowButtonSpacing: 4,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l.declineVpn),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l.allowVpn),
        ),
      ],
    );
  }
}
