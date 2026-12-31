import 'dart:io';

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
import 'package:longyunvpn/views/account_center.dart';
import 'package:longyunvpn/views/application_setting.dart';
import 'package:longyunvpn/views/diagnostics.dart';
import 'package:longyunvpn/views/premium.dart';
import 'package:longyunvpn/views/proxies/card.dart';
import 'package:longyunvpn/views/proxies/common.dart';
import 'package:longyunvpn/views/proxies/node_status.dart';
import 'package:longyunvpn/views/dashboard/widgets/country_flag_badge.dart';
import 'package:longyunvpn/views/tools.dart';

class _StubAuthNotifier extends AuthNotifier {
  final AuthState initial;
  _StubAuthNotifier(this.initial);

  @override
  AuthState build() => initial;

  @override
  Future<bool> refresh() async => true;
}

class _StubPremiumNotifier extends PremiumNotifier {
  final PremiumState initial;
  _StubPremiumNotifier(this.initial);

  @override
  PremiumState build() => initial;

  @override
  Future<void> loadPlans() async {}

  @override
  Future<List<XboardPaymentMethod>> loadPaymentMethods() async =>
      [XboardPaymentMethod(id: 1, name: 'Test gateway')];

  @override
  Future<void> loadOrders({bool reconcileCompleted = true}) async {}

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
    expect(find.text('LongyunVPN'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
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

  testWidgets('AccountSummary retains Renew and Reset Access Key in both builds', (
    tester,
  ) async {
    final activeAuth = _activeAuthState();

    // Direct mode shows Renew / Upgrade, Reset Access Key & Log out, with Web Panel and security settings removed.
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

    expect(find.text('Subscription Countdown'), findsNothing);
    expect(find.text('DAYS'), findsOneWidget);
    expect(find.text('HRS'), findsOneWidget);
    expect(find.text('MIN'), findsOneWidget);
    expect(find.text('SEC'), findsOneWidget);
    expect(find.text('user@longyunvpn.com'), findsOneWidget);
    expect(find.text('VIP Pro'), findsOneWidget);
    expect(find.text('Renew / Upgrade'), findsOneWidget);
    expect(find.text('Reset Access Key'), findsOneWidget);
    expect(find.text('Log out'), findsOneWidget);
    expect(find.text('Web Panel (1-Click Login)'), findsNothing);
    expect(find.text('Active Sessions'), findsNothing);
    expect(find.text('Change Password'), findsNothing);
    expect(find.text('Delete Account'), findsNothing);
    expect(find.textContaining('days left'), findsNothing);

    final countdownRect = tester.getRect(find.text('DAYS'));
    final dataRect = tester.getRect(find.text('Data'));
    final emailRect = tester.getRect(find.text('user@longyunvpn.com'));
    final renewRect = tester.getRect(find.text('Renew / Upgrade'));
    final resetRect = tester.getRect(find.text('Reset Access Key'));
    expect(countdownRect.bottom, lessThan(dataRect.top));
    expect(dataRect.bottom, lessThan(emailRect.top));
    expect(emailRect.bottom, lessThan(renewRect.top));
    expect(renewRect.bottom, lessThan(resetRect.top));
    expect(tester.takeException(), isNull);

    // Desktop view keeps the Subscription Countdown header alongside all 4 units.
    await tester.pumpWidget(
      KeyedSubtree(
        key: const ValueKey('account_desktop'),
        child: _wrapApp(
          const SingleChildScrollView(child: AccountSummary()),
          overrides: [
            authProvider.overrideWith(() => _StubAuthNotifier(activeAuth)),
            isMobileViewProvider.overrideWith((_) => false),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Subscription Countdown'), findsOneWidget);
    expect(find.text('DAYS'), findsOneWidget);
    expect(find.text('HRS'), findsOneWidget);
    expect(find.text('MIN'), findsOneWidget);
    expect(find.text('SEC'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // The Play build must retain the same account actions.
    debugPlayStoreDistributionOverride = true;
    await tester.pumpWidget(
      KeyedSubtree(
        key: const ValueKey('account_play_mobile'),
        child: _wrapApp(
          const SingleChildScrollView(child: AccountSummary()),
          overrides: [
            authProvider.overrideWith(() => _StubAuthNotifier(activeAuth)),
            isMobileViewProvider.overrideWith((_) => true),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Subscription Countdown'), findsNothing);
    expect(find.text('Web Panel (1-Click Login)'), findsNothing);
    expect(find.text('Renew / Upgrade'), findsOneWidget);
    expect(find.text('Reset Access Key'), findsOneWidget);
    expect(find.text('Log out'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('PremiumView renders period cards without ChoiceChip checkmarks', (
    tester,
  ) async {
    final activeAuth = _activeAuthState();
    final samplePremium = _samplePremiumState();

    // Direct mode: shows Plans/Orders pill bar, period cards (not ChoiceChip), and plan CTA.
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
    expect(find.byType(ChoiceChip), findsNothing);
    expect(find.text('Monthly'), findsOneWidget);
    expect(find.text('Yearly'), findsOneWidget);
    expect(find.textContaining('Renew'), findsWidgets);
    expect(tester.takeException(), isNull);

    // Mount a new Play screen, with the same plans, periods and pending order.
    debugPlayStoreDistributionOverride = true;
    await tester.pumpWidget(
      ProviderScope(
        key: const ValueKey('play_plans'),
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

    expect(find.text('VIP Pro'), findsOneWidget);
    expect(find.text('Monthly'), findsOneWidget);
    expect(find.text('Yearly'), findsOneWidget);
    expect(find.textContaining('Renew'), findsWidgets);
    final renew = find.textContaining('Renew ·');
    await tester.ensureVisible(renew);
    await tester.tap(renew);
    await tester.pumpAndSettle();
    expect(find.text('Payment method'), findsOneWidget);
    expect(find.text('Test gateway'), findsOneWidget);
    Navigator.of(tester.element(find.text('Payment method'))).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Order history'));
    await tester.pumpAndSettle();
    expect(find.text('Pay now'), findsOneWidget);
    expect(find.text('Cancel order'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Play Settings keeps Account & Security and Invite, hides Backup and Profiles', (
    tester,
  ) async {
    final activeAuth = _activeAuthState();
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
          authProvider.overrideWith(() => _StubAuthNotifier(activeAuth)),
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

    expect(find.text('Account & Security'), findsOneWidget);
    expect(find.text('Active Sessions'), findsOneWidget);
    expect(find.text('Change Password'), findsOneWidget);
    expect(find.text('Expiry email reminders'), findsOneWidget);
    expect(find.text('Low-traffic email reminders'), findsOneWidget);
    expect(find.text('Delete Account'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('General'), 250);
    await tester.pumpAndSettle();
    expect(find.text('General'), findsOneWidget);
    expect(find.text('Backup and Restore'), findsNothing);

    await tester.scrollUntilVisible(find.text('Connection'), 250);
    await tester.pumpAndSettle();
    expect(find.text('Connection'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Diagnostics & More'), 250);
    await tester.pumpAndSettle();

    expect(find.text('Diagnostics & More'), findsOneWidget);
    expect(find.text('Diagnostics'), findsNothing);
    expect(find.text('Leak test'), findsOneWidget);
    expect(find.text('Support'), findsOneWidget);
    expect(find.text('Invite & Earn'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Legal & Privacy'), 250);
    await tester.pumpAndSettle();

    expect(find.text('Legal & Privacy'), findsOneWidget);
    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(find.text('Terms of Service'), findsOneWidget);
    expect(find.text('Disclaimer'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ApplicationSettingView hides updater and battery optimization on Play builds', (
    tester,
  ) async {
    debugPlayStoreDistributionOverride = true;
    addTearDown(() => debugPlayStoreDistributionOverride = null);

    await tester.pumpWidget(_wrapApp(const ApplicationSettingView()));
    await tester.pumpAndSettle();

    expect(find.text('Ignore Battery Optimization'), findsNothing);
    expect(find.text('Auto check updates'), findsNothing);
  });

  testWidgets('ApplicationSettingView shows Auto check updates on non-Play builds', (
    tester,
  ) async {
    debugPlayStoreDistributionOverride = false;
    addTearDown(() => debugPlayStoreDistributionOverride = null);

    await tester.pumpWidget(_wrapApp(const ApplicationSettingView()));
    await tester.pumpAndSettle();

    final target = find.text('Auto check updates');
    await tester.scrollUntilVisible(
      target,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(target, findsOneWidget);
  });

  test('formatDiagnosticNodeHeader omits raw server host, IP, and port', () {
    const spec = NodeSpec(
      name: 'USA L06 | Reality | x1',
      type: 'vless',
      server: '162.35.23.82',
      port: 443,
      isReality: true,
    );
    final header = formatDiagnosticNodeHeader(spec);
    expect(header, contains('USA L06 | Reality | x1'));
    expect(header, contains('vless (REALITY)'));
    expect(header, isNot(contains('162.35.23.82')));
    expect(header, isNot(contains('443')));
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

  test('parseNodeStatusProxiesInIsolate parses YAML proxies in background isolate', () async {
    final tempDir = await Directory.systemTemp.createTemp('longyun_node_status_');
    addTearDown(() => tempDir.delete(recursive: true));
    final file = File('${tempDir.path}/profile.yaml');
    await file.writeAsString('''
proxies:
  - name: "USA L06 | Reality | x1"
    type: vless
    server: 203.0.113.10
    port: 443
  - name: "JP L01 | Hy2 | x1"
    type: hysteria2
    server: 203.0.113.11
    port: "8443"
''');

    final parsed = await parseNodeStatusProxiesInIsolate(file.path);
    expect(parsed.length, 2);
    expect(parsed[0].name, 'USA L06 | Reality | x1');
    expect(parsed[0].type, 'vless');
    expect(parsed[0].port, 443);
    expect(parsed[1].name, 'JP L01 | Hy2 | x1');
    expect(parsed[1].type, 'hysteria2');
    expect(parsed[1].port, 8443);
  });

  testWidgets(
    'TicketsView shows inline composer without dialog or diagnostic toggle, filters tickets, and submits cleanly',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(900, 820));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final tickets = <XboardTicket>[
        const XboardTicket(
          id: 1,
          subject: 'Connection help on JP node',
          level: 1,
          status: 0,
          replyStatus: 0,
          createdAt: 1755350000,
          updatedAt: 1755355200,
        ),
        const XboardTicket(
          id: 2,
          subject: 'Billing inquiry',
          level: 0,
          status: 1,
          replyStatus: 0,
          createdAt: 1755300000,
          updatedAt: 1755334500,
        ),
      ];
      Map<String, dynamic>? submitted;

      await tester.pumpWidget(
        _wrapApp(
          TicketsView(
            loadTickets: () async => List<XboardTicket>.from(tickets),
            createTicket: ({
              required String subject,
              required int level,
              required String message,
            }) async {
              submitted = {
                'subject': subject,
                'level': level,
                'message': message,
              };
              tickets.insert(
                0,
                XboardTicket(
                  id: 3,
                  subject: subject,
                  level: level,
                  status: 0,
                  replyStatus: 0,
                  createdAt: 1755400000,
                  updatedAt: 1755400000,
                ),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Inline composer only — no FAB popup and no diagnostic summary toggle.
      expect(find.text('New Support Ticket'), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsNothing);
      expect(find.text('New Ticket'), findsNothing);
      expect(find.text('Attach diagnostic summary'), findsNothing);
      expect(find.text('Low'), findsOneWidget);
      expect(find.text('Medium'), findsOneWidget);
      expect(find.text('High'), findsOneWidget);

      // List + filter pills.
      expect(find.text('Your Tickets'), findsOneWidget);
      expect(find.text('Connection help on JP node'), findsOneWidget);
      expect(find.text('Billing inquiry'), findsOneWidget);

      await tester.tap(find.text('Closed').first);
      await tester.pumpAndSettle();
      expect(find.text('Connection help on JP node'), findsNothing);
      expect(find.text('Billing inquiry'), findsOneWidget);

      await tester.tap(find.text('Open').first);
      await tester.pumpAndSettle();
      expect(find.text('Connection help on JP node'), findsOneWidget);
      expect(find.text('Billing inquiry'), findsNothing);

      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();

      // Submit inline with High priority and confirm no diagnostics appended.
      await tester.tap(find.text('High'));
      await tester.enterText(
        find.widgetWithText(TextField, 'Subject'),
        'Need assistance',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Describe your issue...'),
        'Latency spiked today.',
      );
      await tester.tap(find.text('Submit Ticket'));
      await tester.pumpAndSettle();

      expect(submitted, {
        'subject': 'Need assistance',
        'level': 2,
        'message': 'Latency spiked today.',
      });
      expect(find.text('Need assistance'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
