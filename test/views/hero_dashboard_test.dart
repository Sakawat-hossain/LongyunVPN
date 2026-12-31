import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:longyunvpn/common/constant.dart';
import 'package:longyunvpn/common/navigation.dart';
import 'package:longyunvpn/core/controller.dart';
import 'package:longyunvpn/core/interface.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:mocktail/mocktail.dart';
import 'package:longyunvpn/l10n/l10n.dart';
import 'package:longyunvpn/manager/app_manager.dart';
import 'package:longyunvpn/manager/window_manager.dart';
import 'package:longyunvpn/models/clash_config.dart';
import 'package:longyunvpn/models/common.dart';
import 'package:longyunvpn/models/profile.dart';
import 'package:longyunvpn/models/state.dart';
import 'package:longyunvpn/pages/home.dart';
import 'package:longyunvpn/providers/action.dart';
import 'package:longyunvpn/providers/app.dart';
import 'package:longyunvpn/providers/auth.dart';
import 'package:longyunvpn/providers/config.dart';
import 'package:longyunvpn/providers/database.dart';
import 'package:longyunvpn/providers/state.dart';
import 'package:longyunvpn/state.dart';
import 'package:longyunvpn/views/about.dart';
import 'package:longyunvpn/views/dashboard/dashboard.dart';
import 'package:longyunvpn/views/dashboard/widgets/country_flag_badge.dart';
import 'package:longyunvpn/views/dashboard/widgets/hero_connect_button.dart';
import 'package:longyunvpn/views/dashboard/widgets/hero_mode_bar.dart';
import 'package:longyunvpn/views/dashboard/widgets/hero_node_card.dart';
import 'package:longyunvpn/views/dashboard/widgets/hero_speed_cards.dart';
import 'package:longyunvpn/views/tools.dart';
import 'package:longyunvpn/widgets/line_chart.dart';
import 'package:longyunvpn/widgets/scaffold.dart';
import 'package:package_info_plus/package_info_plus.dart';

class _FakeSetupAction extends SetupAction {
  @override
  Future<void> changeMode(Mode mode) async {
    ref
        .read(patchClashConfigProvider.notifier)
        .update((state) => state.copyWith(mode: mode));
  }
}

class _NoopAuthNotifier extends AuthNotifier {
  @override
  AuthState build() => const AuthState(status: AuthStatus.loggedIn);

  @override
  Future<bool> refresh() async => true;
}

class _MockCoreHandlerInterface extends Mock implements CoreHandlerInterface {}

class _RecordingProfilesAction extends ProfilesAction {
  bool? lastApplyImmediately;
  int updateCallCount = 0;

  @override
  Future<void> updateProfile(
    Profile profile, {
    bool showLoading = false,
    bool applyImmediately = false,
  }) async {
    updateCallCount++;
    lastApplyImmediately = applyImmediately;
  }
}

Widget _wrapWithApp(Widget child, {List<dynamic> overrides = const []}) {
  return ProviderScope(
    overrides: overrides.cast(),
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('countryEmojiForNode maps regions and preserves existing flags', () {
    expect(countryEmojiForNode('USA L06 Reality'), '🇺🇸');
    expect(countryEmojiForNode('香港 IEPL 01'), '🇭🇰');
    expect(countryEmojiForNode('日本 Tokyo 02'), '🇯🇵');
    expect(countryEmojiForNode('新加坡 SG-03'), '🇸🇬');
    expect(countryEmojiForNode('韩国春川 3x'), '🇰🇷');
    expect(countryEmojiForNode('🇸🇬 Direct Flag'), '🇸🇬');
    expect(countryEmojiForNode('Smart Failover'), '🌐');
  });

  testWidgets('WindowHeader shows 3 desktop controls without pin button', (
    tester,
  ) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('window_manager'), (
          call,
        ) async {
          return switch (call.method) {
            'isMaximized' || 'isAlwaysOnTop' || 'isFullScreen' => false,
            _ => null,
          };
        });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('window_manager'),
            null,
          );
    });

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Stack(children: [WindowHeader()])),
      ),
    );
    await tester.pump();
    tester.takeException();

    expect(find.byIcon(Icons.push_pin), findsNothing);
    expect(find.byIcon(Icons.push_pin_outlined), findsNothing);
    expect(find.byIcon(Icons.remove_rounded), findsOneWidget);
    expect(find.byIcon(Icons.crop_square_rounded), findsOneWidget);
    expect(find.byIcon(Icons.close_rounded), findsOneWidget);
  });

  testWidgets('HeroModeBar renders Rule, Global, and TUN controls', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapWithApp(
        const HeroModeBar(),
        overrides: [setupActionProvider.overrideWith(_FakeSetupAction.new)],
      ),
    );
    await tester.pump();

    expect(find.text('Rule Mode'), findsOneWidget);
    expect(find.text('Global Mode'), findsOneWidget);
    expect(find.text('TUN Mode'), findsOneWidget);
    expect(find.byType(Switch), findsOneWidget);

    await tester.tap(find.text('Global Mode'));
    await tester.pump();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(HeroModeBar)),
    );
    expect(container.read(patchClashConfigProvider).mode, Mode.global);

    await tester.tap(find.byType(Switch));
    await tester.pump();
    expect(container.read(patchClashConfigProvider).tun.enable, isTrue);
  });

  testWidgets('HeroModeBar enabling TUN keeps System Proxy enabled on desktop', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapWithApp(
        const HeroModeBar(),
        overrides: [setupActionProvider.overrideWith(_FakeSetupAction.new)],
      ),
    );
    await tester.pump();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(HeroModeBar)),
    );
    container.listen(networkSettingProvider, (_, _) {});
    container
        .read(networkSettingProvider.notifier)
        .update((state) => state.copyWith(systemProxy: true));
    expect(container.read(networkSettingProvider).systemProxy, isTrue);

    await tester.tap(find.byType(Switch));
    await tester.pump();

    expect(container.read(patchClashConfigProvider).tun.enable, isTrue);
    expect(container.read(networkSettingProvider).systemProxy, isTrue);
  });

  testWidgets('HeroSpeedCards renders Download Speed and Upload Speed cards', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapWithApp(
        const SizedBox(width: 640, child: HeroSpeedCards()),
      ),
    );
    await tester.pump();

    expect(find.text('Download Speed'), findsOneWidget);
    expect(find.text('Upload Speed'), findsOneWidget);
    expect(find.text('0B/s'), findsNWidgets(2));
  });

  test('countryCodeForNode extracts ISO codes and decodes flag emojis', () {
    expect(countryCodeForNode('USA 美国L06 | Reality | x1'), 'US');
    expect(countryCodeForNode('香港 IEPL 01'), 'HK');
    expect(countryCodeForNode('日本 Tokyo 02'), 'JP');
    expect(countryCodeForNode('新加坡 SG-03'), 'SG');
    expect(countryCodeForNode('韩国春川 3x'), 'KR');
    expect(countryCodeForNode('🇸🇬 Direct Flag'), 'SG');
    expect(countryCodeForNode('UK London 01'), 'GB');
    expect(countryCodeForNode('BD Dhaka 01'), 'BD');
    expect(countryCodeForNode('孟加拉 L01'), 'BD');
    expect(countryCodeForNode('Bangladesh High Speed'), 'BD');
    expect(countryCodeForNode('🇧🇩 BD-01'), 'BD');
    expect(countryCodeForNode('Traffic 252 GB'), isNull);
    expect(countryCodeForNode('Smart Failover'), isNull);
  });

  testWidgets('CountryFlagBadge paints vector circular flag instead of US or BD text', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapWithApp(
        const Row(
          children: [
            CountryFlagBadge(nodeName: 'USA 美国L06 | Reality | x1', size: 40),
            CountryFlagBadge(nodeName: 'BD Dhaka 01', size: 40),
            CountryFlagBadge(nodeName: 'Smart Failover', size: 40),
          ],
        ),
      ),
    );
    await tester.pump();

    expect(find.text('US'), findsNothing);
    expect(find.text('BD'), findsNothing);
    expect(
      find.descendant(
        of: find.byType(CountryFlagBadge).at(0),
        matching: find.byType(CustomPaint),
      ),
      findsAtLeastNWidgets(1),
    );
    expect(
      find.descendant(
        of: find.byType(CountryFlagBadge).at(1),
        matching: find.byType(CustomPaint),
      ),
      findsAtLeastNWidgets(1),
    );
    expect(find.byIcon(Icons.public_rounded), findsOneWidget);
  });

  testWidgets(
    'DashboardView anchors cards near bottom on desktop and fits compact height cleanly',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(960, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authProvider.overrideWith(_NoopAuthNotifier.new),
            setupActionProvider.overrideWith(_FakeSetupAction.new),
            profilesStreamProvider.overrideWith(
              (_) => Stream.value(const <Profile>[]),
            ),
          ],
          child: const MaterialApp(
            locale: Locale('en'),
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: DashboardView(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull);

      final speedRect = tester.getRect(find.byType(HeroSpeedCards));
      expect(speedRect.bottom, greaterThan(560));
      expect(speedRect.bottom, lessThanOrEqualTo(640));

      // Compact height falls back to scrolling without overflow.
      await tester.binding.setSurfaceSize(const Size(420, 420));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'medium desktop pane keeps toolbar on one row with breathing room above hero',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(528, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authProvider.overrideWith(_NoopAuthNotifier.new),
            setupActionProvider.overrideWith(_FakeSetupAction.new),
            coreStatusProvider.overrideWithBuild((_, _) => CoreStatus.connected),
            isMobileViewProvider.overrideWith((_) => false),
            profilesStreamProvider.overrideWith(
              (_) => Stream.value(const <Profile>[]),
            ),
          ],
          child: const MaterialApp(
            locale: Locale('en'),
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: DashboardView(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull);

      final bellRect = tester.getRect(
        find.byIcon(Icons.notifications_none_rounded),
      );
      expect(bellRect.top, lessThan(kWindowCaptionHeight));
      expect(find.byIcon(Icons.translate_rounded), findsOneWidget);
      expect(find.byIcon(Icons.redeem_rounded), findsOneWidget);
      expect(find.byIcon(Icons.palette_outlined), findsOneWidget);
      expect(
        find.byIcon(Icons.dark_mode_outlined).evaluate().isNotEmpty ||
            find.byIcon(Icons.wb_sunny_outlined).evaluate().isNotEmpty,
        isTrue,
      );
      expect(find.byIcon(Icons.tune_rounded), findsOneWidget);

      final connectRect = tester.getRect(find.byType(HeroConnectButton));
      expect(connectRect.top - bellRect.bottom, greaterThanOrEqualTo(24));

      final speedRect = tester.getRect(find.byType(HeroSpeedCards));
      expect(speedRect.bottom, greaterThan(560));
    },
  );

  testWidgets(
    'narrow mobile-width desktop places brand in top row and keeps all tools visible',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(380, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authProvider.overrideWith(_NoopAuthNotifier.new),
            setupActionProvider.overrideWith(_FakeSetupAction.new),
            coreStatusProvider.overrideWithBuild((_, _) => CoreStatus.connected),
            isMobileViewProvider.overrideWith((_) => true),
            profilesStreamProvider.overrideWith(
              (_) => Stream.value(const <Profile>[]),
            ),
          ],
          child: const MaterialApp(
            locale: Locale('en'),
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: DashboardView(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull);

      final titleRect = tester.getRect(find.text(appName));
      expect(titleRect.bottom, lessThanOrEqualTo(kWindowCaptionHeight + 2));

      expect(find.byIcon(Icons.translate_rounded), findsOneWidget);
      expect(find.byIcon(Icons.palette_outlined), findsOneWidget);
      expect(
        find.byIcon(Icons.dark_mode_outlined).evaluate().isNotEmpty ||
            find.byIcon(Icons.wb_sunny_outlined).evaluate().isNotEmpty,
        isTrue,
      );
      expect(find.byIcon(Icons.tune_rounded), findsOneWidget);
      for (final icon in const [
        Icons.translate_rounded,
        Icons.redeem_rounded,
        Icons.palette_outlined,
        Icons.notifications_none_rounded,
        Icons.tune_rounded,
      ]) {
        final rect = tester.getRect(find.byIcon(icon));
        expect(rect.right, lessThanOrEqualTo(380));
        expect(rect.top, greaterThanOrEqualTo(kWindowCaptionHeight - 2));
      }
    },
  );

  testWidgets(
    'phone layout places Download and Upload speed cards side by side near bottom',
    (tester) async {
      debugPlayStoreDistributionOverride = true;
      addTearDown(() => debugPlayStoreDistributionOverride = null);
      await tester.binding.setSurfaceSize(const Size(390, 780));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authProvider.overrideWith(_NoopAuthNotifier.new),
            setupActionProvider.overrideWith(_FakeSetupAction.new),
            coreStatusProvider.overrideWithBuild((_, _) => CoreStatus.connected),
            isMobileViewProvider.overrideWith((_) => true),
            profilesStreamProvider.overrideWith(
              (_) => Stream.value(const <Profile>[]),
            ),
          ],
          child: const MaterialApp(
            locale: Locale('en'),
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: DashboardView(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull);

      expect(find.byTooltip('Gift Card'), findsOneWidget);
      expect(
        find.descendant(of: find.byType(HeroModeBar), matching: find.byType(Switch)),
        findsOneWidget,
      );
      final downRect = tester.getRect(find.text('Download Speed'));
      final upRect = tester.getRect(find.text('Upload Speed'));
      expect(downRect.top, closeTo(upRect.top, 2.0));
      expect(downRect.right, lessThan(upRect.left));

      final speedRect = tester.getRect(find.byType(HeroSpeedCards));
      expect(speedRect.bottom, greaterThan(680));
    },
  );

  test(
    'navigation unifies Settings across mobile and desktop, retires Tools, and differentiates Invite icon',
    () {
      final allItems = navigation.getItems(hasProxies: true);
      final mobileItems = allItems
          .where((item) => item.modes.contains(NavigationItemMode.mobile))
          .toList();
      expect(
        mobileItems.map((e) => e.label).toList(),
        [
          PageLabel.dashboard,
          PageLabel.premium,
          PageLabel.proxies,
          PageLabel.account,
          PageLabel.settings,
        ],
      );
      expect(mobileItems.last.icon.icon, Icons.settings_outlined);

      final desktopItems = allItems
          .where((item) => item.modes.contains(NavigationItemMode.desktop))
          .toList();
      expect(desktopItems.any((e) => e.label == PageLabel.tools), isFalse);
      expect(desktopItems.any((e) => e.label == PageLabel.settings), isTrue);
      expect(desktopItems.any((e) => e.label == PageLabel.about), isTrue);
      expect(mobileItems.any((e) => e.label == PageLabel.about), isFalse);
      expect(allItems.any((e) => e.label == PageLabel.profiles), isFalse);
      final inviteItem = desktopItems.firstWhere(
        (e) => e.label == PageLabel.invite,
      );
      expect(inviteItem.icon.icon, Icons.group_add_outlined);
    },
  );

  testWidgets('HeroStatusPill omits latency ms when connected', (tester) async {
    await tester.pumpWidget(
      _wrapWithApp(
        const HeroStatusPill(),
        overrides: [
          runTimeProvider.overrideWithBuild((_, _) => 122000),
          delayDataSourceProvider.overrideWithBuild(
            (_, _) => const {'https://cp.cloudflare.com/generate_204': {'Node A': 215}},
          ),
        ],
      ),
    );
    await tester.pump();

    expect(find.textContaining('Connected · 00:02:02'), findsOneWidget);
    expect(find.textContaining('ms'), findsNothing);
  });

  testWidgets(
    'HeroNodeCard at phone width renders Option A single-row card with signal ping, circular refresh, and chevron',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      const nodeName = 'USA L06 Reality';
      const testUrl = 'https://cp.cloudflare.com/generate_204';
      const activeGroup = Group(
        name: 'GLOBAL',
        type: GroupType.Selector,
        now: nodeName,
        testUrl: testUrl,
        all: [
          Proxy(name: nodeName, type: 'vless'),
        ],
      );

      await tester.pumpWidget(
        _wrapWithApp(
          const Padding(
            padding: EdgeInsets.all(16),
            child: HeroNodeCard(),
          ),
          overrides: [
            isMobileViewProvider.overrideWith((_) => true),
            profilesStreamProvider.overrideWith(
              (_) => Stream.value(const <Profile>[]),
            ),
            groupsProvider.overrideWithBuild((_, _) => const [activeGroup]),
            currentGroupsStateProvider.overrideWithValue(
              const GroupsState(value: [activeGroup]),
            ),
            delayDataSourceProvider.overrideWithBuild(
              (_, _) => const {
                testUrl: {nodeName: 48},
              },
            ),
          ],
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);

      expect(find.text(nodeName), findsOneWidget);
      expect(find.text('GLOBAL'), findsNothing);
      expect(find.text('Reality'), findsOneWidget);
      expect(find.byIcon(Icons.signal_cellular_alt_rounded), findsOneWidget);
      expect(find.text('48 ms'), findsOneWidget);
      expect(find.byIcon(Icons.refresh_rounded), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
      expect(find.byType(FilledButton), findsNothing);
      expect(find.text('Switch Node'), findsNothing);

      final refreshRect = tester.getRect(find.byIcon(Icons.refresh_rounded));
      final chevronRect = tester.getRect(
        find.byIcon(Icons.chevron_right_rounded),
      );
      expect(refreshRect.center.dy, closeTo(chevronRect.center.dy, 2.0));
      expect(refreshRect.right, lessThan(chevronRect.left));
    },
  );

  testWidgets(
    'HeroSpeedCards at phone width renders side-by-side 3-layer cards with full-width sparklines cleanly',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        _wrapWithApp(
          const Padding(
            padding: EdgeInsets.all(16),
            child: HeroSpeedCards(),
          ),
          overrides: [isMobileViewProvider.overrideWith((_) => true)],
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);

      final downRect = tester.getRect(find.text('Download Speed'));
      final upRect = tester.getRect(find.text('Upload Speed'));
      expect(downRect.top, closeTo(upRect.top, 2.0));
      expect(downRect.right, lessThan(upRect.left));
      expect(find.byType(LineChart), findsNWidgets(2));

      final downSpeedRect = tester.getRect(find.text('0B/s').first);
      final downChartRect = tester.getRect(find.byType(LineChart).first);
      expect(downSpeedRect.top, greaterThan(downRect.bottom));
      expect(downChartRect.top, greaterThan(downSpeedRect.bottom));
      expect(downChartRect.width, greaterThan(110));
    },
  );

  testWidgets(
    'MobileFloatingNavScope defaults to 0.0 and HomePage renders icon-only floating glass nav in Stack',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      double? standaloneInset;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              standaloneInset = MobileFloatingNavScope.insetOf(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(standaloneInset, 0.0);

      final mobileItems = navigation
          .getItems(hasProxies: true)
          .where((item) => item.modes.contains(NavigationItemMode.mobile))
          .toList();
      final navState = NavigationState(
        pageLabel: PageLabel.dashboard,
        navigationItems: mobileItems,
        viewMode: ViewMode.mobile,
        locale: 'en',
        currentIndex: 0,
      );

      double? scopedInset;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            navigationStateProvider.overrideWithValue(navState),
            currentNavigationItemsStateProvider.overrideWithValue(
              NavigationItemsState(value: mobileItems),
            ),
            isMobileViewProvider.overrideWith((_) => true),
            authProvider.overrideWith(_NoopAuthNotifier.new),
            setupActionProvider.overrideWith(_FakeSetupAction.new),
            profilesStreamProvider.overrideWith(
              (_) => Stream.value(const <Profile>[]),
            ),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (_) => const HomePage(),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull);

      expect(find.byType(BackdropFilter), findsNothing);
      final dockContainer = tester.widgetList<Container>(
        find.byType(Container),
      ).firstWhere((container) {
        final decoration = container.decoration;
        return decoration is BoxDecoration &&
            decoration.color == Colors.white &&
            decoration.borderRadius == BorderRadius.circular(999);
      });
      expect(dockContainer.constraints?.maxHeight, 58.0);
      // Icon-only floating dock: no visible text labels for nav items.
      expect(find.text('Home'), findsNothing);
      expect(find.text('Nodes'), findsNothing);
      expect(find.text('Account'), findsNothing);
      expect(find.text('Settings'), findsNothing);
      expect(find.byIcon(Icons.home_rounded), findsOneWidget);
      expect(find.byIcon(Icons.settings_outlined), findsOneWidget);

      final scopeWidget = tester.widget<MobileFloatingNavScope>(
        find.byType(MobileFloatingNavScope),
      );
      scopedInset = scopeWidget.bottomInset;
      expect(scopedInset, greaterThanOrEqualTo(68.0));
    },
  );

  testWidgets(
    'HeroNodeCard on desktop shows node name, protocol · mode · ping, and side-by-side buttons',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(640, 400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      const nodeName = 'USA 美国L07 | Hy2 | x1';
      const testUrl = 'https://cp.cloudflare.com/generate_204';
      const activeGroup = Group(
        name: 'GLOBAL',
        type: GroupType.Selector,
        now: nodeName,
        testUrl: testUrl,
        all: [
          Proxy(name: nodeName, type: 'hysteria2'),
        ],
      );

      await tester.pumpWidget(
        _wrapWithApp(
          const Padding(
            padding: EdgeInsets.all(16),
            child: HeroNodeCard(),
          ),
          overrides: [
            isMobileViewProvider.overrideWith((_) => false),
            setupActionProvider.overrideWith(_FakeSetupAction.new),
            profilesStreamProvider.overrideWith(
              (_) => Stream.value(const <Profile>[]),
            ),
            groupsProvider.overrideWithBuild((_, _) => const [activeGroup]),
            currentGroupsStateProvider.overrideWithValue(
              const GroupsState(value: [activeGroup]),
            ),
            delayDataSourceProvider.overrideWithBuild(
              (_, _) => const {
                testUrl: {nodeName: 218},
              },
            ),
          ],
        ),
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(HeroNodeCard)),
      );
      container
          .read(patchClashConfigProvider.notifier)
          .update((state) => state.copyWith(mode: Mode.global));
      await tester.pump();
      expect(tester.takeException(), isNull);

      expect(find.text(nodeName), findsOneWidget);
      expect(find.text('GLOBAL'), findsNothing);
      expect(find.textContaining('Hysteria2 · Global · 218 ms'), findsOneWidget);

      final refreshBtn = tester.getRect(find.byType(FilledButton).at(0));
      final switchBtn = tester.getRect(find.byType(FilledButton).at(1));
      expect(refreshBtn.height, greaterThanOrEqualTo(40));
      expect(switchBtn.height, greaterThanOrEqualTo(40));
      final refreshRect = tester.getRect(find.text('Refresh'));
      final switchRect = tester.getRect(find.text('Switch Node'));
      expect(refreshRect.top, closeTo(switchRect.top, 2.0));
      expect(refreshRect.right, lessThan(switchRect.left));

      container
          .read(patchClashConfigProvider.notifier)
          .update((state) => state.copyWith(mode: Mode.rule));
      await tester.pump();
      expect(find.textContaining('Hysteria2 · Rule · 218 ms'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Switch Node sheet uses checkmark-free pills and clipped Material cards with no overlap',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      const testUrl = 'https://cp.cloudflare.com/generate_204';
      const nodes = [
        Proxy(name: 'DIRECT', type: 'direct'),
        Proxy(name: 'REJECT', type: 'reject'),
        Proxy(name: 'KR 韩国L02 | x2', type: 'vmess'),
        Proxy(name: 'JP 日本L01 | x2', type: 'vmess'),
        Proxy(name: 'USA 美国L06 | Reality | x1', type: 'vless'),
      ];
      const g1 = Group(
        name: 'GLOBAL',
        type: GroupType.Selector,
        now: 'KR 韩国L02 | x2',
        testUrl: testUrl,
        all: nodes,
      );
      const g2 = Group(
        name: 'LongyunVPN',
        type: GroupType.Selector,
        now: 'JP 日本L01 | x2',
        testUrl: testUrl,
        all: nodes,
      );
      const g3 = Group(
        name: 'Auto Select',
        type: GroupType.URLTest,
        now: 'USA 美国L06 | Reality | x1',
        testUrl: testUrl,
        all: nodes,
      );

      await tester.pumpWidget(
        _wrapWithApp(
          const Padding(
            padding: EdgeInsets.all(16),
            child: HeroNodeCard(),
          ),
          overrides: [
            isMobileViewProvider.overrideWith((_) => true),
            setupActionProvider.overrideWith(_FakeSetupAction.new),
            profilesStreamProvider.overrideWith(
              (_) => Stream.value(const <Profile>[]),
            ),
            groupsProvider.overrideWithBuild((_, _) => const [g1, g2, g3]),
            currentGroupsStateProvider.overrideWithValue(
              const GroupsState(value: [g1, g2, g3]),
            ),
            delayDataSourceProvider.overrideWithBuild(
              (_, _) => const {
                testUrl: {'KR 韩国L02 | x2': 112},
              },
            ),
          ],
        ),
      );
      await tester.pump();
      await tester.tap(find.text('KR 韩国L02 | x2'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(ChoiceChip), findsNothing);
      expect(find.byType(ListTile), findsNothing);
      expect(find.text('DIRECT'), findsNothing);
      expect(find.text('REJECT'), findsNothing);
      expect(find.text('GLOBAL'), findsOneWidget);
      expect(find.text('LongyunVPN'), findsOneWidget);
      expect(find.text('Auto Select'), findsOneWidget);

      final groupBarRect = tester.getRect(find.text('GLOBAL'));
      final firstNodeRect = tester.getRect(find.text('KR 韩国L02 | x2').last);
      expect(firstNodeRect.top, greaterThanOrEqualTo(groupBarRect.bottom));
    },
  );

  testWidgets(
    'HeroStatusPill shows Connecting while connecting and switches cleanly to Connected or Not connected',
    (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: Center(child: HeroStatusPill())),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Not connected'), findsOneWidget);

      container.read(isConnectingProvider.notifier).value = true;
      await tester.pump();
      expect(find.text('Connecting...'), findsOneWidget);
      expect(find.text('Not connected'), findsNothing);

      container.read(runTimeProvider.notifier).value = 5000;
      container.read(isConnectingProvider.notifier).value = false;
      await tester.pump();
      expect(find.textContaining('Connected · 00:00:05'), findsOneWidget);

      container.read(runTimeProvider.notifier).value = null;
      await tester.pump();
      expect(find.text('Not connected'), findsOneWidget);
    },
  );

  testWidgets(
    'HeroConnectButton tracks isConnectingProvider and resets to Connect when a start fails',
    (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: Center(child: HeroConnectButton())),
          ),
        ),
      );
      await tester.pump();
      expect(find.byTooltip('Connect'), findsOneWidget);

      final ring = find.byKey(const ValueKey('hero-ring-0'));
      final initialSize = tester.getSize(ring);
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.getSize(ring).width, greaterThan(initialSize.width));

      container.read(isConnectingProvider.notifier).value = true;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byTooltip('Disconnect'), findsOneWidget);

      // Connect failed: isConnecting returns to false while runTime stays null.
      container.read(isConnectingProvider.notifier).value = false;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byTooltip('Connect'), findsOneWidget);
      final idleSize = tester.getSize(ring);
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.getSize(ring), isNot(idleSize));
    },
  );

  testWidgets(
    'AppSidebarContainer desktop footer shows About and Log out without Dark/Light toggle',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          viewSizeProvider.overrideWithBuild((_, _) => const Size(1200, 800)),
          authProvider.overrideWith(_NoopAuthNotifier.new),
          profilesStreamProvider.overrideWith(
            (_) => Stream.value(const <Profile>[]),
          ),
        ],
      );
      addTearDown(container.dispose);
      globalState.container = container;

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            locale: Locale('en'),
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: AppSidebarContainer(child: SizedBox.expand()),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);

      expect(find.text('About'), findsOneWidget);
      expect(find.text('Log out'), findsOneWidget);
      expect(find.text('Dark'), findsNothing);
      expect(find.text('Light'), findsNothing);

      await tester.tap(find.text('About'));
      await tester.pump();
      expect(container.read(currentPageLabelProvider), PageLabel.about);
    },
  );

  void ensurePackageInfo() {
    try {
      globalState.packageInfo.version;
    } catch (_) {
      globalState.packageInfo = PackageInfo(
        appName: 'LongyunVPN',
        packageName: 'com.longyunvpn.app',
        version: '1.6.4',
        buildNumber: '10604',
      );
    }
  }

  testWidgets('AboutView renders identity card, version badge, and links', (
    tester,
  ) async {
    ensurePackageInfo();
    await tester.binding.setSurfaceSize(const Size(1024, 768));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _wrapWithApp(const AboutView()),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);

    expect(find.text('About'), findsOneWidget);
    expect(find.text(appName), findsOneWidget);
    expect(find.text('v${globalState.packageInfo.version}'), findsOneWidget);
    expect(find.text('Check for updates'), findsOneWidget);
    final websiteLinks = isPlayStoreDistribution ? findsNothing : findsOneWidget;
    expect(find.text('Visit our website'), websiteLinks);
    expect(find.text('Telegram'), websiteLinks);
    expect(
      find.text('Support · Android'),
      isPlayStoreDistribution ? findsOneWidget : findsNothing,
    );
  });

  testWidgets(
    'SettingsView hides duplicate About block on desktop and keeps it on mobile view',
    (tester) async {
      ensurePackageInfo();
      await tester.binding.setSurfaceSize(const Size(1024, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        _wrapWithApp(
          const SettingsView(),
          overrides: [
            authProvider.overrideWith(_NoopAuthNotifier.new),
            isMobileViewProvider.overrideWith((_) => false),
            viewWidthProvider.overrideWith((_) => 1024),
            moreToolsSelectorStateProvider.overrideWith(
              (_) => const MoreToolsSelectorState(navigationItems: []),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      final aboutLink = find.text(
        isPlayStoreDistribution ? 'Support · Android' : 'Telegram',
      );
      expect(aboutLink, findsNothing);

      await tester.binding.setSurfaceSize(const Size(390, 844));
      await tester.pumpWidget(
        KeyedSubtree(
          key: const ValueKey('mobile-settings'),
          child: _wrapWithApp(
            const SettingsView(),
            overrides: [
              authProvider.overrideWith(_NoopAuthNotifier.new),
              isMobileViewProvider.overrideWith((_) => true),
              viewWidthProvider.overrideWith((_) => 390),
              moreToolsSelectorStateProvider.overrideWith(
                (_) => const MoreToolsSelectorState(navigationItems: []),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(aboutLink, 300);
      expect(aboutLink, findsOneWidget);
    },
  );

  testWidgets(
    'HeroNodeCard refresh applies immediately and auto-pings the active node',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final mockCore = _MockCoreHandlerInterface();
      CoreController.setTestInstance(CoreController.test(mockCore));
      addTearDown(CoreController.resetInstance);

      const nodeName = 'USA L06 Reality';
      const testUrl = 'https://cp.cloudflare.com/generate_204';
      const profile = Profile(
        id: 1,
        label: 'Primary',
        currentGroupName: 'GLOBAL',
        selectedMap: {'GLOBAL': nodeName},
        autoUpdateDuration: Duration(hours: 24),
      );
      const activeGroup = Group(
        name: 'GLOBAL',
        type: GroupType.Selector,
        now: nodeName,
        testUrl: testUrl,
        all: [
          Proxy(name: nodeName, type: 'vless'),
        ],
      );

      when(() => mockCore.asyncTestDelay(any(), nodeName)).thenAnswer(
        (_) async => jsonEncode({
          'url': testUrl,
          'name': nodeName,
          'value': 123,
        }),
      );

      final fakeProfilesAction = _RecordingProfilesAction();

      await tester.pumpWidget(
        _wrapWithApp(
          const Padding(
            padding: EdgeInsets.all(16),
            child: HeroNodeCard(),
          ),
          overrides: [
            isMobileViewProvider.overrideWith((_) => true),
            currentProfileIdProvider.overrideWithBuild((_, _) => profile.id),
            profilesStreamProvider.overrideWith(
              (_) => Stream.value(const [profile]),
            ),
            profilesActionProvider.overrideWith(() => fakeProfilesAction),
            groupsProvider.overrideWithBuild((_, _) => const [activeGroup]),
            currentGroupsStateProvider.overrideWithValue(
              const GroupsState(value: [activeGroup]),
            ),
            delayDataSourceProvider.overrideWithBuild((_, _) => const {}),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Untested'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.refresh_rounded));
      await tester.pumpAndSettle();

      expect(fakeProfilesAction.updateCallCount, 1);
      expect(fakeProfilesAction.lastApplyImmediately, isTrue);
      verify(() => mockCore.asyncTestDelay(testUrl, nodeName)).called(1);
      expect(find.text('123 ms'), findsOneWidget);
    },
  );

  testWidgets(
    'HeroNodeCard refresh still writes final delay if widget unmounts mid-ping',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final mockCore = _MockCoreHandlerInterface();
      CoreController.setTestInstance(CoreController.test(mockCore));
      addTearDown(CoreController.resetInstance);

      const nodeName = 'USA L06 Reality';
      const testUrl = 'https://cp.cloudflare.com/generate_204';
      const profile = Profile(
        id: 1,
        label: 'Primary',
        currentGroupName: 'GLOBAL',
        selectedMap: {'GLOBAL': nodeName},
        autoUpdateDuration: Duration(hours: 24),
      );
      const activeGroup = Group(
        name: 'GLOBAL',
        type: GroupType.Selector,
        now: nodeName,
        testUrl: testUrl,
        all: [
          Proxy(name: nodeName, type: 'vless'),
        ],
      );

      final delayCompleter = Completer<String>();
      when(() => mockCore.asyncTestDelay(any(), nodeName)).thenAnswer(
        (_) => delayCompleter.future,
      );

      final fakeProfilesAction = _RecordingProfilesAction();
      final container = ProviderContainer(
        overrides: [
          isMobileViewProvider.overrideWith((_) => true),
          currentProfileIdProvider.overrideWithBuild((_, _) => profile.id),
          profilesStreamProvider.overrideWith(
            (_) => Stream.value(const [profile]),
          ),
          profilesActionProvider.overrideWith(() => fakeProfilesAction),
          groupsProvider.overrideWithBuild((_, _) => const [activeGroup]),
          currentGroupsStateProvider.overrideWithValue(
            const GroupsState(value: [activeGroup]),
          ),
          delayDataSourceProvider.overrideWithBuild((_, _) => const {}),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            locale: Locale('en'),
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: Padding(
                padding: EdgeInsets.all(16),
                child: HeroNodeCard(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.refresh_rounded));
      await tester.pump();
      await tester.pump();

      expect(container.read(delayDataSourceProvider)[testUrl]?[nodeName], 0);

      // Unmount HeroNodeCard before the delay probe completes.
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: SizedBox.shrink()),
        ),
      );
      await tester.pump();

      delayCompleter.complete(
        jsonEncode({'url': testUrl, 'name': nodeName, 'value': 123}),
      );
      await tester.pump();

      expect(container.read(delayDataSourceProvider)[testUrl]?[nodeName], 123);
    },
  );
}
