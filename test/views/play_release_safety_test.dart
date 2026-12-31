import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:longyunvpn/common/constant.dart';
import 'package:longyunvpn/common/preferences.dart';
import 'package:longyunvpn/common/request.dart';
import 'package:longyunvpn/l10n/l10n.dart';
import 'package:longyunvpn/providers/providers.dart';
import 'package:longyunvpn/state.dart';
import 'package:longyunvpn/views/about.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => debugPlayStoreDistributionOverride = true);
  tearDown(() => debugPlayStoreDistributionOverride = null);

  test('Android release builds never display the preview ribbon', () {
    for (final env in ['', 'pre', 'stable']) {
      expect(
        showBuildBanner(android: true, release: true, environment: env),
        isFalse,
        reason: env,
      );
    }
    expect(
      showBuildBanner(android: true, release: false, environment: 'pre'),
      isTrue,
    );
    expect(
      showBuildBanner(android: false, release: true, environment: 'pre'),
      isTrue,
    );
    expect(
      showBuildBanner(android: false, release: true, environment: 'stable'),
      isFalse,
    );
  });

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

  test(
    'Play skips GitHub and panel checks even when automatic updates were enabled',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final actions = container.read(commonActionProvider.notifier);
      expect(usesDesktopUpdater, isFalse);
      expect(await request.checkForUpdate(), isNull);
      await actions.autoCheckUpdate();
      await actions.checkUpdateResultHandle(
        data: {'tag_name': 'v99.0', 'assets': []},
        isUser: true,
      );
    },
  );

  testWidgets(
    'Desktop keeps the release checker and has no Play rating row',
    (tester) async {
      debugPlayStoreDistributionOverride = false;
      expect(usesDesktopUpdater, isTrue);
      await tester.pumpWidget(app(const AboutLinks()));
      expect(find.text('Check for updates'), findsOneWidget);
      expect(find.text('Rate us'), findsNothing);
    },
    skip: Platform.isAndroid || Platform.isIOS,
  );

  testWidgets(
    'Both Play actions use the native listing and ignore duplicate taps',
    (tester) async {
      const channel = MethodChannel('$packageName/app');
      final messenger = tester.binding.defaultBinaryMessenger;
      final pending = Completer<bool>();
      final calls = <String>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method);
        expect(call.arguments, isNull);
        return calls.length == 1 ? pending.future : true;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      await tester.pumpWidget(app(const AboutLinks(showLeadingIcons: true)));
      final update = find.text('Check for updates');
      final rate = find.text('Rate us');
      expect(
        tester.getCenter(rate).dy,
        greaterThan(tester.getCenter(update).dy),
      );
      expect(find.byIcon(Icons.star_outline_rounded), findsOneWidget);
      await tester.tap(update);
      await tester.tap(rate);
      expect(calls, ['openGooglePlay']);
      pending.complete(true);
      await tester.pumpAndSettle();
      await tester.tap(rate);
      await tester.pumpAndSettle();
      expect(calls, ['openGooglePlay', 'openGooglePlay']);
    },
  );

  testWidgets('Localized Play actions stay usable after a failed launch', (
    tester,
  ) async {
    const channel = MethodChannel('$packageName/app');
    final messenger = tester.binding.defaultBinaryMessenger;
    var attempts = 0;
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'openGooglePlay');
      attempts++;
      if (attempts == 1) throw PlatformException(code: 'unavailable');
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    for (final locale in AppLocalizations.supportedLocales) {
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: AboutLinks()),
        ),
      );
      await tester.pumpAndSettle();
      final labels = AppLocalizations.of(
        tester.element(find.byType(AboutLinks)),
      );
      expect(find.text(labels.checkUpdate), findsOneWidget);
      await tester.tap(find.text(labels.rateUs));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    expect(attempts, AppLocalizations.supportedLocales.length);
  });

  testWidgets('Play About exposes support without the website or Telegram', (
    tester,
  ) async {
    await tester.pumpWidget(app(const AboutLinks()));
    await tester.pumpAndSettle();
    expect(find.text('Support · Android'), findsOneWidget);
    expect(find.text('Check for updates'), findsOneWidget);
    expect(find.text('Rate us'), findsOneWidget);
    expect(find.text('Telegram'), findsNothing);
    expect(find.text('Visit Website'), findsNothing);
  });
  testWidgets('VPN notice aligns its logo and text in every language', (
    tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    for (final width in [360.0, 390.0, 412.0, 320.0]) {
      await tester.binding.setSurfaceSize(
        Size(width, width == 320 ? 540 : 806),
      );
      for (final locale in AppLocalizations.supportedLocales) {
        await tester.pumpWidget(
          MaterialApp(
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: MediaQuery(
              data: MediaQueryData(
                size: Size(width, width == 320 ? 540 : 806),
                textScaler: TextScaler.linear(width == 320 ? 1.6 : 1.0),
              ),
              child: const Scaffold(body: AndroidVpnNotice()),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final labels = AppLocalizations.of(
          tester.element(find.byType(AndroidVpnNotice)),
        );
        final logo = find.image(const AssetImage('assets/images/icon.png'));
        expect(logo, findsOneWidget);
        expect(tester.getCenter(logo).dx, closeTo(width / 2, 1));
        expect(
          tester.getCenter(find.text(labels.androidVpnTitle)).dx,
          closeTo(width / 2, 1),
        );
        final lines = labels.androidTunnelNotice.split('\n\n');
        expect(lines, hasLength(3));
        expect(lines.first, contains('VpnService'));
        expect(lines.last, contains('ipwho.is'));
        Finder paragraph(String line) => find.byWidgetPredicate(
          (widget) => widget is Text && widget.semanticsLabel == line,
        );
        final start = tester.getTopLeft(paragraph(lines.first)).dx;
        for (final line in lines) {
          final target = paragraph(line);
          expect(tester.getTopLeft(target).dx, closeTo(start, 1));
          final text = tester.widget<Text>(target);
          expect(
            text.textAlign,
            width == 320 ? TextAlign.start : TextAlign.justify,
          );
          expect(text.data!.replaceAll('\u2060', ''), line);
          if (locale.languageCode == 'zh') {
            // Check the actual line positions of the closing four characters
            // and punctuation. Matching paragraph margins alone missed this.
            final render = tester.renderObject<RenderParagraph>(
              find.descendant(of: target, matching: find.byType(RichText)),
            );
            final content = text.data!;
            final boxes = render.getBoxesForSelection(
              TextSelection(
                baseOffset: line.length - 5,
                extentOffset: content.length,
              ),
            );
            expect(boxes, isNotEmpty);
            expect(
              boxes.map((box) => box.top).toSet(),
              hasLength(1),
              reason: '$locale at $width should keep the final phrase intact',
            );
          }
        }
        expect(find.text(labels.allowVpn).hitTestable(), findsOneWidget);
        expect(find.text(labels.declineVpn).hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull, reason: '$locale at $width');
      }
    }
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
