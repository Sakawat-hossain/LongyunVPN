import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:longyunvpn/common/constant.dart';
import 'package:longyunvpn/manager/window_manager.dart';

/// Verifies the frameless desktop window controls, non-blocking toolbar
/// pass-through inside [WindowHeaderContainer], and [WindowDragArea] drag and
/// double-tap maximize gestures.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<String> calls;

  setUp(() {
    calls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('window_manager'),
      (call) async {
        calls.add(call.method);
        return switch (call.method) {
          'isMaximized' || 'isAlwaysOnTop' || 'isFullScreen' => false,
          _ => null,
        };
      },
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('window_manager'),
      null,
    );
  });

  Future<void> pumpHeader(WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Stack(children: [WindowHeader()]),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets(
    'renders frameless 3 caption controls without redundant title text',
    (tester) async {
      await pumpHeader(tester);

      expect(find.text(appBrandName), findsNothing);
      expect(find.byIcon(Icons.remove_rounded), findsOneWidget);
      expect(find.byIcon(Icons.crop_square_rounded), findsOneWidget);
      expect(find.byIcon(Icons.close_rounded), findsOneWidget);
    },
  );

  testWidgets('top drag strip starts window dragging', (tester) async {
    await pumpHeader(tester);
    calls.clear();

    await tester.drag(
      find.byKey(const Key('window_drag_strip')),
      const Offset(60, 0),
    );
    await tester.pumpAndSettle();

    expect(calls, contains('startDragging'));
  });

  testWidgets(
    'WindowHeaderContainer passes top-bar button taps through under WindowHeader',
    (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: WindowHeaderContainer(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 160, top: 12),
                    child: IconButton(
                      key: const Key('toolbar_passthrough_btn'),
                      onPressed: () => tapped = true,
                      icon: const Icon(Icons.settings),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.byKey(const Key('toolbar_passthrough_btn')));
      await tester.pump();

      expect(tapped, isTrue);
    },
  );

  testWidgets('WindowDragArea supports drag and double-tap maximize', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 300,
            height: 40,
            child: WindowDragArea(
              key: Key('custom_drag_area'),
              child: SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    calls.clear();

    final area = find.byKey(const Key('custom_drag_area'));
    await tester.drag(area, const Offset(40, 0));
    await tester.pumpAndSettle();
    expect(calls, contains('startDragging'));

    calls.clear();
    await tester.tap(area);
    await tester.pump(const Duration(milliseconds: 40));
    await tester.tap(area);
    await tester.pumpAndSettle();
    expect(calls, contains('maximize'));
  });

  test('the brand name is separate from the machine-facing app name', () {
    // appName feeds install paths, the Windows service, the core binary and
    // release filenames. Those must not pick up two CJK characters because the
    // app wanted a localized display label.
    expect(appName, 'LongyunVPN');
    expect(appBrandName, contains(appName));
    expect(appBrandName, isNot(appName));
  });
}
