import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:longyunvpn/l10n/l10n.dart';
import 'package:longyunvpn/views/dashboard/widgets/hero_connect_button.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/manager/connectivity_manager.dart';
import 'package:longyunvpn/providers/providers.dart';

class _Core extends CoreAction {
  int attempts = 0;
  int failures = 0;
  Completer<void>? shutdownGate;
  Completer<void>? initGate;

  @override
  Future<void> shutdownCore(bool graceful) async {
    await shutdownGate?.future;
  }

  @override
  Future<void> connectCore() async {
    attempts++;
    ref.read(coreStatusProvider.notifier).value = attempts <= failures
        ? CoreStatus.disconnected
        : CoreStatus.connected;
  }

  @override
  Future<void> initCore() async {
    await initGate?.future;
  }
}

class _Setup extends SetupAction {
  int starts = 0;
  int stops = 0;
  @override
  Future<void> updateStatus(bool isStart, {bool isInit = false}) async {
    if (!isStart) {
      stops++;
      ref.read(coreActionProvider.notifier).cancelReconnect();
      return;
    }
    starts++;
    ref.read(runTimeProvider.notifier).value = 1;
  }
}

void main() {
  group('Unexpected core termination', () {
    late ProviderContainer c;
    late _Core core;
    late _Setup setup;
    setUp(() {
      c = ProviderContainer(
        overrides: [
          coreActionProvider.overrideWith(_Core.new),
          setupActionProvider.overrideWith(_Setup.new),
          suspendProvider.overrideWith((_) => false),
        ],
      );
      core = c.read(coreActionProvider.notifier) as _Core;
      setup = c.read(setupActionProvider.notifier) as _Setup;
    });
    tearDown(() => c.dispose());

    testWidgets('power button cancels a pending tunnel retry', (tester) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: Center(child: HeroConnectButton())),
          ),
        ),
      );
      await tester.pump();
      core.markCrashDropped(wasRunning: true);
      await tester.pump();
      expect(find.byTooltip('Disconnect'), findsOneWidget);
      await tester.tap(find.byType(HeroConnectButton));
      await tester.pump();
      await tester.pump(const Duration(seconds: 12));
      expect(setup.stops, 1);
      expect(core.attempts, 0);
      expect(find.byTooltip('Connect'), findsOneWidget);
    });

    testWidgets(
      'duplicate crash reports and two failures preserve retry delays and tunnel intent',
      (tester) async {
        core.failures = 2;
        core.markCrashDropped(wasRunning: true);
        core.markCrashDropped(wasRunning: false);
        expect(c.read(reconnectAttemptProvider), 1);
        await tester.pump(const Duration(seconds: 2));
        expect(core.attempts, 1);
        expect(c.read(reconnectAttemptProvider), 2);
        await tester.pump(const Duration(seconds: 3));
        expect(core.attempts, 1);
        await tester.pump(const Duration(seconds: 1));
        expect(c.read(reconnectAttemptProvider), 3);
        await tester.pump(const Duration(seconds: 8));
        expect(core.attempts, 3);
        expect(setup.starts, 1);
        expect(c.read(reconnectAttemptProvider), 0);
      },
    );

    testWidgets(
      'disconnect while shutdown is pending does not schedule a restart',
      (tester) async {
        core.shutdownGate = Completer<void>();
        final future = core.recoverFromCrash(wasRunning: true);
        core.cancelReconnect();
        core.shutdownGate!.complete();
        await future;
        await tester.pump(const Duration(seconds: 10));
        expect(core.attempts, 0);
        expect(setup.starts, 0);
      },
    );

    testWidgets(
      'disconnect during initialization prevents delayed tunnel startup',
      (tester) async {
        core.initGate = Completer<void>();
        core.markCrashDropped(wasRunning: true);
        await tester.pump(const Duration(seconds: 2));
        expect(core.attempts, 1);
        core.cancelReconnect();
        core.initGate!.complete();
        await tester.pump(const Duration(seconds: 60));
        expect(setup.starts, 0);
        expect(c.read(reconnectAttemptProvider), 0);
      },
    );
  });

  group('Network changes and wake', () {
    test(
      'a delayed excluded Wi-Fi result cannot suspend the new connection',
      () async {
        final tracker = NetworkSnapshotTracker();
        final waiting = Completer<String?>();
        final received = <String?>[];
        Future<void> emit(ConnectivityResult type) => tracker.refresh(
          results: () async => [type],
          needsSsid: () => true,
          readSsid: () => waiting.future,
          publish: received.add,
        );
        final old = emit(ConnectivityResult.wifi);
        await Future<void>.delayed(Duration.zero);
        await emit(ConnectivityResult.ethernet);
        waiting.complete('excluded');
        await old;
        expect(received, [null]);
      },
    );
    test(
      'late wake snapshot and disposal cannot overwrite newer observations',
      () async {
        final tracker = NetworkSnapshotTracker();
        final received = <String?>[];
        final old = Completer<List<ConnectivityResult>>();
        Future<void> sample(Future<List<ConnectivityResult>> source) =>
            tracker.refresh(
              results: () => source,
              needsSsid: () => true,
              readSsid: () async => 'current',
              publish: received.add,
            );
        final pending = sample(old.future);
        await sample(Future.value([ConnectivityResult.wifi]));
        old.complete([ConnectivityResult.none]);
        await pending;
        final disposed = sample(Future.value([ConnectivityResult.none]));
        tracker.invalidate();
        await disposed;
        expect(received, ['current']);
      },
    );
  });
}
