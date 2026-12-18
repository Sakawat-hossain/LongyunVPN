import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:longyunvpn/common/constant.dart';
import 'package:longyunvpn/common/measure.dart';
import 'package:longyunvpn/common/xboard.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/l10n/l10n.dart';
import 'package:longyunvpn/models/models.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:longyunvpn/providers/database.dart';
import 'package:longyunvpn/state.dart';
import 'package:longyunvpn/pages/login.dart';
import 'package:longyunvpn/pages/signup.dart';
import 'package:longyunvpn/providers/app.dart';
import 'package:longyunvpn/providers/auth.dart';
import 'package:longyunvpn/providers/premium.dart';
import 'package:longyunvpn/providers/state.dart';
import 'package:longyunvpn/views/account.dart';
import 'package:longyunvpn/views/premium.dart';
import 'package:longyunvpn/views/proxies/card.dart';
import 'package:longyunvpn/views/proxies/common.dart';
import 'package:longyunvpn/views/dashboard/widgets/country_flag_badge.dart';
import 'package:longyunvpn/views/tools.dart';

class _StubAuthNotifier extends AuthNotifier {
  final AuthState initial;
  _StubAuthNotifier(this.initial);

  @override
  AuthState build() => initial;

  @override
  Future<void> refresh() async {}
}

class _StubPremiumNotifier extends PremiumNotifier {
  final PremiumState initial;
  _StubPremiumNotifier(this.initial);

  @override
  PremiumState build() => initial;

  @override
  Future<void> loadPlans() async {}

  @override
  Future<void> loadOrders() async {}

  @override
  Future<PendingOrderResult> verifyPendingOrder({bool silent = true}) async =>
      PendingOrderResult.activated;
}

AuthState _activeAuthState() {
  final futureExpiry =
      DateTime.now().add(const Duration(days: 30)).millisecondsSinceEpoch ~/
      1000;
  return AuthState(
    status: AuthStatus.loggedIn,
    email: 'user@longyunvpn.com',
    userInfo: XboardUserInfo(
      email: 'user@longyunvpn.com',
      balance: 2500,
      transferEnable: 200 * 1024 * 1024 * 1024,
      expiredAt: futureExpiry,
      planId: 1,
    ),
    subscribeInfo: XboardSubscribeInfo(
      subscribeUrl: 'https://example.com/sub?token=abc',
      u: 10 * 1024 * 1024 * 1024,
      d: 20 * 1024 * 1024 * 1024,
      transferEnable: 200 * 1024 * 1024 * 1024,
      expiredAt: futureExpiry,
      deviceLimit: 5,
      plan: const {'id': 1, 'name': 'VIP Pro'},
    ),
  );
}

PremiumState _samplePremiumState() {
  return PremiumState(
    plans: [
      XboardPlan(
        id: 1,
        name: 'VIP Pro',
        tags: const ['Popular'],
        features: [
          XboardPlanFeature(feature: 'High-speed IPLC nodes', support: true),
          XboardPlanFeature(feature: 'Streaming unlock', support: true),
        ],
        periodPrices: const {'month_price': 2000, 'year_price': 18000},
        transferEnable: 200,
        speedLimit: 500,
        resetPrice: 1000,
      ),
    ],
    orders: [
      XboardOrder(
        tradeNo: 'ORD-20261218',
        period: 'month_price',
        totalAmount: 2000,
        status: 0,
        planName: 'VIP Pro',
      ),
    ],
  );
}

Widget _wrapApp(
  Widget child, {
  List<dynamic> overrides = const [],
}) {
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

  testWidgets('LoginPage shows Privacy Policy & Terms links with single Remember Me checkbox', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapApp(
        LoginPage(onSignUp: () {}, onForgotPassword: () {}),
        overrides: [
          authProvider.overrideWith(
            () => _StubAuthNotifier(const AuthState(status: AuthStatus.loggedOut)),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Checkbox), findsOneWidget);
    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(find.text('Terms of Service'), findsOneWidget);
  });

  testWidgets('SignUpPage requires Privacy Policy & Terms agreement before submitting', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapApp(
        SignUpPage(onBack: () {}),
        overrides: [
          authProvider.overrideWith(
            () => _StubAuthNotifier(const AuthState(status: AuthStatus.loggedOut)),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Terms of Service'), findsOneWidget);
    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(find.byType(Checkbox), findsOneWidget);

    Finder fieldFor(String label) => find.ancestor(
      of: find.text(label),
      matching: find.byType(TextFormField),
    );

    await tester.enterText(fieldFor('Email'), 'alice@example.com');
    await tester.enterText(fieldFor('Password'), 'password123');
    await tester.enterText(fieldFor('Confirm Password'), 'password123');
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Sign Up').last);
    await tester.tap(find.text('Sign Up').last);
    await tester.pumpAndSettle();

    expect(
      find.text('Please agree to the Terms of Service and Privacy Policy to continue.'),
      findsOneWidget,
    );
  });

  testWidgets('AccountSummary renders redesigned cards, Delete Account, and obeys Play Store flag', (
    tester,
  ) async {
    final activeAuth = _activeAuthState();

    // Direct mode shows Web Panel & Renew / Upgrade + Delete Account.
    debugPlayStoreDistributionOverride = false;
    addTearDown(() => debugPlayStoreDistributionOverride = null);

    await tester.pumpWidget(
      _wrapApp(
        const SingleChildScrollView(child: AccountSummary()),
        overrides: [
          authProvider.overrideWith(() => _StubAuthNotifier(activeAuth)),
          isMobileViewProvider.overrideWith((_) => true),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('user@longyunvpn.com'), findsOneWidget);
    expect(find.text('VIP Pro'), findsOneWidget);
    expect(find.text('Active Sessions'), findsOneWidget);
    expect(find.text('Change Password'), findsOneWidget);
    expect(find.text('Web Panel (1-Click Login)'), findsOneWidget);
    expect(find.text('Renew / Upgrade'), findsOneWidget);
    expect(find.text('Delete Account'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Play Store companion mode hides Web Panel SSO and Renew / Upgrade.
    debugPlayStoreDistributionOverride = true;
    await tester.pumpWidget(
      _wrapApp(
        const SingleChildScrollView(child: AccountSummary()),
        overrides: [
          authProvider.overrideWith(() => _StubAuthNotifier(activeAuth)),
          isMobileViewProvider.overrideWith((_) => true),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Web Panel (1-Click Login)'), findsNothing);
    expect(find.text('Renew / Upgrade'), findsNothing);
    expect(find.text('Delete Account'), findsOneWidget);
    expect(find.text('Log out'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('PremiumView switches cleanly between direct Plans/Orders and Play Store companion status', (
    tester,
  ) async {
    final activeAuth = _activeAuthState();
    final samplePremium = _samplePremiumState();

    // Direct mode: shows Plans/Orders pill bar and plan CTA.
    debugPlayStoreDistributionOverride = false;
    addTearDown(() => debugPlayStoreDistributionOverride = null);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(() => _StubAuthNotifier(activeAuth)),
          premiumProvider.overrideWith(() => _StubPremiumNotifier(samplePremium)),
          isMobileViewProvider.overrideWith((_) => true),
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
          home: PremiumView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Order history'), findsOneWidget);
    expect(find.text('VIP Pro'), findsOneWidget);
    expect(find.textContaining('Renew'), findsWidgets);
    expect(tester.takeException(), isNull);

    // Play Store mode: companion Subscription Status view with zero purchase CTAs.
    debugPlayStoreDistributionOverride = true;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(() => _StubAuthNotifier(activeAuth)),
          premiumProvider.overrideWith(() => _StubPremiumNotifier(samplePremium)),
          isMobileViewProvider.overrideWith((_) => true),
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
          home: PremiumView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Subscription Status'), findsWidgets);
    expect(find.text('Pay Now'), findsNothing);
    expect(find.textContaining('Buy'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('SettingsView groups sections cleanly, exposes legal links, and hides Invite on Play builds', (
    tester,
  ) async {
    globalState.packageInfo = PackageInfo(
      appName: 'LongyunVPN',
      packageName: 'com.longyunvpn.app',
      version: '1.6.2',
      buildNumber: '10602',
    );
    debugPlayStoreDistributionOverride = true;
    addTearDown(() => debugPlayStoreDistributionOverride = null);

    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          isMobileViewProvider.overrideWith((_) => true),
          viewWidthProvider.overrideWith((_) => 390),
          moreToolsSelectorStateProvider.overrideWith(
            (_) => MoreToolsSelectorState(
              navigationItems: [
                NavigationItem(
                  icon: const Icon(Icons.card_giftcard_outlined),
                  label: PageLabel.invite,
                  builder: (_) => const SizedBox.shrink(),
                ),
                NavigationItem(
                  icon: const Icon(Icons.headset_mic_outlined),
                  label: PageLabel.support,
                  builder: (_) => const SizedBox.shrink(),
                ),
              ],
            ),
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
          home: SettingsView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('General'), findsOneWidget);
    expect(find.text('Connection'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Diagnostics & More'), 250);
    await tester.pumpAndSettle();

    expect(find.text('Diagnostics & More'), findsOneWidget);
    expect(find.text('Support'), findsOneWidget);
    expect(find.text('Invite & Earn'), findsNothing);

    await tester.scrollUntilVisible(find.text('Legal & Privacy'), 250);
    await tester.pumpAndSettle();

    expect(find.text('Legal & Privacy'), findsOneWidget);
    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(find.text('Terms of Service'), findsOneWidget);
    expect(find.text('Disclaimer'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ProxyCard displays circular CountryFlagBadge without overflow at narrow mobile widths', (
    tester,
  ) async {
    for (final width in [360.0, 390.0]) {
      for (final cardType in ProxyCardType.values) {
        await tester.pumpWidget(
          _wrapApp(
            Builder(
              builder: (context) {
                globalState.measure = Measure.of(context, 1);
                return SizedBox(
                  width: (width - 40) / 2,
                  height: getItemHeight(cardType),
                  child: ProxyCard(
                    groupName: 'GLOBAL',
                    testUrl: null,
                    proxy: const Proxy(
                      name: 'USA 美国L06 | Reality | x1',
                      type: 'VLESS',
                    ),
                    groupType: GroupType.Selector,
                    type: cardType,
                  ),
                );
              },
            ),
            overrides: [
              profilesStreamProvider.overrideWith(
                (_) => Stream.value(const <Profile>[]),
              ),
            ],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.byType(CountryFlagBadge), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    }
  });
}
