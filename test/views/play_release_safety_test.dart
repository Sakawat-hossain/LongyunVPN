import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:longyunvpn/common/constant.dart';
import 'package:longyunvpn/common/preferences.dart';
import 'package:longyunvpn/l10n/l10n.dart';
import 'package:longyunvpn/providers/providers.dart';
import 'package:longyunvpn/state.dart';
import 'package:longyunvpn/views/about.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => debugPlayStoreDistributionOverride = true);
  tearDown(() => debugPlayStoreDistributionOverride = null);

  test(
    'a general disclaimer or obsolete notice never grants VPN consent',
    () async {
      SharedPreferences.setMockInitialValues({
        'disclaimerAccepted': true,
        'vpnNoticeVersion': 'v1',
      });
      final store = Preferences();
      expect(await store.hasCurrentVpnNotice(), isFalse);
      expect(await store.recordVpnNotice(true), isTrue);
      expect(await store.hasCurrentVpnNotice(), isTrue);
      expect(await store.recordVpnNotice(false), isFalse);
      expect(await store.hasCurrentVpnNotice(), isFalse);
    },
  );

  test(
    'Play legal links stay on the support-only site and direct links are unchanged',
    () {
      for (final link in [
        appTermsOfServiceUrl,
        appPrivacyPolicyUrl,
        appAccountDeletionUrl,
      ]) {
        expect(link, startsWith('https://longyunvpn.com/play/'));
      }
      debugPlayStoreDistributionOverride = false;
      expect(appPrivacyPolicyUrl, 'https://longyunvpn.com/privacy');
      expect(appTermsOfServiceUrl, 'https://longyunvpn.com/terms');
      expect(appAccountDeletionUrl, 'https://longyunvpn.com/delete-account');
    },
  );

  test('Play waits for a profile before configuring the tunnel', () async {
    final container = ProviderContainer(
      overrides: [currentProfileProvider.overrideWith((ref) => null)],
    );
    addTearDown(container.dispose);
    final previous = globalState.lastConfigMd5;
    addTearDown(() => globalState.lastConfigMd5 = previous);
    globalState.lastConfigMd5 = 'old-profile';
    final setup = container.read(setupActionProvider.notifier);
    expect(await setup.applyProfile(force: true), isFalse);
    expect(globalState.lastConfigMd5, isNull);
  });

  Widget app(Widget child) => MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );

  testWidgets('Play About exposes support without the website or Telegram', (
    tester,
  ) async {
    await tester.pumpWidget(app(const AboutLinks()));
    await tester.pumpAndSettle();
    expect(find.text('Support · Android'), findsOneWidget);
    expect(find.text('Telegram'), findsNothing);
    expect(find.text('Visit Website'), findsNothing);
  });
  testWidgets(
    'the standalone notice offers refusal, retry and affirmative consent',
    (tester) async {
      bool? choice;
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                choice = await showDialog<bool>(
                  context: context,
                  builder: (_) => const AndroidVpnNotice(),
                );
              },
              child: const Text('Start'),
            ),
          ),
        ),
      );
      for (final yes in [false, true]) {
        await tester.tap(find.text('Start'));
        await tester.pumpAndSettle();
        expect(find.textContaining('device limits'), findsOneWidget);
        expect(find.textContaining('uploaded and downloaded'), findsOneWidget);
        expect(find.text('Terms of Service'), findsNothing);
        await tester.tap(find.text(yes ? 'Allow VPN' : 'Decline'));
        await tester.pumpAndSettle();
        expect(choice, yes);
      }
    },
  );
}
