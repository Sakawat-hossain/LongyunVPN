import 'dart:async';
import 'dart:io';

import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/core/core.dart';
import 'package:longyunvpn/l10n/l10n.dart';
import 'package:longyunvpn/manager/hotkey_manager.dart';
import 'package:longyunvpn/manager/manager.dart';
import 'package:longyunvpn/plugins/app.dart';
import 'package:longyunvpn/providers/providers.dart';
import 'package:longyunvpn/state.dart';
import 'package:longyunvpn/views/dashboard/widgets/routing_notice.dart';
import 'package:longyunvpn/views/proxies/common.dart' show cancelDelayTests;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'pages/pages.dart';

class Application extends ConsumerStatefulWidget {
  const Application({super.key});

  @override
  ConsumerState<Application> createState() => ApplicationState();
}

class ApplicationState extends ConsumerState<Application> {
  Timer? _autoUpdateProfilesTaskTimer;

  final _pageTransitionsTheme = const PageTransitionsTheme(
    builders: <TargetPlatform, PageTransitionsBuilder>{
      TargetPlatform.android: commonSharedXPageTransitions,
      TargetPlatform.windows: commonSharedXPageTransitions,
      TargetPlatform.linux: commonSharedXPageTransitions,
      TargetPlatform.macOS: commonSharedXPageTransitions,
    },
  );

  ColorScheme _getAppColorScheme({
    required Brightness brightness,
    int? primaryColor,
  }) {
    return ref.read(genColorSchemeProvider(brightness));
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      if (globalState.navigatorKey.currentContext != null) {
        await globalState.attach();
      } else {
        exit(0);
      }
      _autoUpdateProfilesTask();
      if (!isPlayStoreDistribution) _initLink();
      app?.initShortcuts();
    });
  }

  void _initLink() {
    linkManager.initAppLinksListen((url) async {
      final res = await globalState.showMessage(
        title: currentAppLocalizations.addProfile,
        message: TextSpan(
          children: [
            TextSpan(text: currentAppLocalizations.doYouWantToPass),
            TextSpan(
              text: ' $url ',
              style: TextStyle(
                color: context.colorScheme.primary,
                decoration: TextDecoration.underline,
                decorationColor: context.colorScheme.primary,
              ),
            ),
            TextSpan(text: currentAppLocalizations.createProfile),
          ],
        ),
      );
      if (res != true) return;
      ref.read(profilesActionProvider.notifier).addProfileFormURL(url);
    });
  }

  void _autoUpdateProfilesTask() {
    _autoUpdateProfilesTaskTimer = Timer(const Duration(minutes: 20), () async {
      await ref.read(profilesActionProvider.notifier).autoUpdateProfiles();
      if (!mounted) return;
      _autoUpdateProfilesTask();
    });
  }

  Widget _buildPlatformState({required Widget child}) {
    if (system.isDesktop) {
      return WindowManager(
        child: TrayManager(
          child: HotKeyManager(child: ProxyManager(child: child)),
        ),
      );
    }
    return AndroidManager(child: TileManager(child: child));
  }

  Widget _buildState({required Widget child}) {
    return AppStateManager(
      child: CoreManager(
        child: ConnectivityManager(
          onConnectivityChanged: (results) async {
            commonPrint.log('connectivityChanged ${results.toString()}');
            cancelDelayTests();
            ref.read(delayDataSourceProvider.notifier).value = {};
            if (system.isDesktop && ref.read(isStartProvider)) {
              unawaited(coreController.resetConnections());
              if (system.isMacOS && !ref.read(suspendProvider)) {
                final mode = ref.read(autoSetSystemDnsStateProvider);
                if (mode.a && mode.b) {
                  await macOS?.updateDns(
                    false,
                    fakeIpRange: ref
                        .read(patchClashConfigProvider)
                        .dns
                        .fakeIpRange,
                  );
                }
              }
            }
          },
          child: child,
        ),
      ),
    );
  }

  Widget _buildPlatformApp({required Widget child}) {
    if (system.isDesktop) {
      return WindowHeaderContainer(
        child: system.isWindows ? WindowsRoutingNotices(child: child) : child,
      );
    }
    return VpnManager(child: child);
  }

  Widget _buildApp({required Widget child}) {
    return StatusManager(child: ThemeManager(child: child));
  }

  @override
  Widget build(context) {
    return Consumer(
      builder: (_, ref, child) {
        final locale = ref.watch(
          appSettingProvider.select((state) => state.locale),
        );
        final themeProps = ref.watch(themeSettingProvider);
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          navigatorKey: globalState.navigatorKey,
          localizationsDelegates: const [
            trackingAppLocalizationsDelegate,
            GlobalMaterialLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          builder: (_, child) {
            return AppEnvManager(
              child: _buildApp(
                child: _buildPlatformState(
                  child: _buildState(child: _buildPlatformApp(child: child!)),
                ),
              ),
            );
          },
          scrollBehavior: BaseScrollBehavior(),
          title: appName,
          locale: utils.getLocaleForString(locale),
          supportedLocales: AppLocalizations.supportedLocales,
          themeMode: themeProps.themeMode,
          theme: () {
            final baseScheme = _getAppColorScheme(
              brightness: Brightness.light,
              primaryColor: themeProps.primaryColor,
            );
            final lightScheme = baseScheme.copyWith(
              surface: const Color(0xFFF6F7F9),
              surfaceContainerLowest: Colors.white,
              surfaceContainerLow: Colors.white,
              surfaceContainer: Colors.white,
              surfaceContainerHigh: const Color(0xFFF1F3F6),
              surfaceContainerHighest: const Color(0xFFE8EBEF),
            );
            return ThemeData(
              useMaterial3: true,
              pageTransitionsTheme: _pageTransitionsTheme,
              colorScheme: lightScheme,
              scaffoldBackgroundColor: const Color(0xFFF6F7F9),
            );
          }(),
          darkTheme: () {
            final baseScheme = _getAppColorScheme(
              brightness: Brightness.dark,
              primaryColor: themeProps.primaryColor,
            ).toPureBlack(themeProps.pureBlack);
            final darkSurface = themeProps.pureBlack
                ? Colors.black
                : const Color(0xFF111318);
            final darkScheme = themeProps.pureBlack
                ? baseScheme
                : baseScheme.copyWith(
                    surface: darkSurface,
                    surfaceContainerLowest: const Color(0xFF0C0E12),
                    surfaceContainerLow: const Color(0xFF161920),
                    surfaceContainer: const Color(0xFF161920),
                    surfaceContainerHigh: const Color(0xFF1E222B),
                    surfaceContainerHighest: const Color(0xFF262B36),
                  );
            return ThemeData(
              useMaterial3: true,
              pageTransitionsTheme: _pageTransitionsTheme,
              colorScheme: darkScheme,
              scaffoldBackgroundColor: darkScheme.surface,
            );
          }(),
          home: child!,
        );
      },
      child: const AuthGate(),
    );
  }

  @override
  void dispose() {
    linkManager.destroy();
    _autoUpdateProfilesTaskTimer?.cancel();
    super.dispose();
  }
}
