import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/l10n/l10n.dart';
import 'package:longyunvpn/manager/window_manager.dart';
import 'package:longyunvpn/providers/action.dart';
import 'package:longyunvpn/providers/config.dart';
import 'package:longyunvpn/views/dashboard/widgets/hero_mode_bar.dart';
import 'package:longyunvpn/views/dashboard/widgets/hero_node_card.dart';
import 'package:longyunvpn/views/dashboard/widgets/hero_speed_cards.dart';

class _FakeSetupAction extends SetupAction {
  @override
  void changeMode(Mode mode) {
    ref
        .read(patchClashConfigProvider.notifier)
        .update((state) => state.copyWith(mode: mode));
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
}
