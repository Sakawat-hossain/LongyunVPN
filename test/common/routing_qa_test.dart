import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/common/leak_evidence.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/l10n/l10n.dart';
import 'package:longyunvpn/manager/proxy_manager.dart';
import 'package:longyunvpn/manager/status_manager.dart';
import 'package:longyunvpn/models/clash_config.dart';
import 'package:longyunvpn/models/config.dart';
import 'package:longyunvpn/models/state.dart';
import 'package:longyunvpn/providers/action.dart';
import 'package:longyunvpn/providers/config.dart';
import 'package:longyunvpn/providers/state.dart';
import 'package:longyunvpn/views/dashboard/widgets/routing_notice.dart';

void main() {
  const vpn = '192.0.2.15';
  const other = '203.0.113.10';
  const v6 = '2001:db8::1';
  LeakEvidence check({
    bool tun = true,
    bool missingStrict = false,
    String? exit = vpn,
    String? direct = vpn,
    String? exit6 = v6,
    String? direct6 = v6,
    String? dns = vpn,
    String? stun = vpn,
  }) => LeakEvidence(
    tun: tun,
    strictRequired: missingStrict,
    exit: exit,
    direct: direct,
    exit6: exit6,
    direct6: direct6,
    dns: dns,
    stun: stun,
  );

  group('Leak test evidence', () {
    test('both families and both UDP probes agree', () {
      expect(
        check(direct6: '2001:db8:0:0:0:0:0:1').verdict,
        LeakVerdict.protected,
      );
    });
    test('unavailable or incompatible addresses cannot be a match', () {
      for (final address in [null, '', 'invalid', v6]) {
        expect(compareProbe(address, vpn), ProbeResult.unknown);
      }
      expect(check(exit: null).verdict, LeakVerdict.error);
    });
    test('TUN cannot hide a conflicting UDP result', () {
      expect(check(dns: other).verdict, LeakVerdict.warn);
      expect(check(stun: other).verdict, LeakVerdict.warn);
    });
    test('missing DNS, STUN or IP responses are inconclusive', () {
      expect(check(stun: null).verdict, LeakVerdict.warn);
      expect(check(dns: null).verdict, LeakVerdict.warn);
      expect(check(direct: null).verdict, LeakVerdict.warn);
      expect(check(direct6: null).verdict, LeakVerdict.warn);
    });
    test('two unanswered IPv6 probes are inconclusive', () {
      for (final missing in [null, '', ' ']) {
        final evidence = check(exit6: missing, direct6: missing);
        expect(evidence.ipv6, ProbeResult.unknown);
        expect(evidence.verdict, LeakVerdict.warn);
      }
    });
    test('direct IPv6 without VPN IPv6 still warns', () {
      expect(check(exit6: null, direct6: v6).verdict, LeakVerdict.warn);
    });
    test('mismatched HTTP routes need review under TUN', () {
      expect(check(direct: other).verdict, LeakVerdict.warn);
      expect(check(direct6: '2001:db8::2').verdict, LeakVerdict.warn);
      expect(check(missingStrict: true).verdict, LeakVerdict.warn);
    });
    test('proxy only cannot certify system-wide protection', () {
      expect(check(tun: false).verdict, LeakVerdict.leak);
      expect(
        check(tun: false, direct: other, stun: other).verdict,
        LeakVerdict.warn,
      );
      expect(
        check(tun: false, direct: other, stun: '192.0.2.99').stunResult,
        ProbeResult.different,
      );
    });
  });

  group('Strict routing', () {
    test(
      'fresh Windows configuration prepares strict routing without starting TUN',
      () {
        final fresh = Config.realFromJson(null).patchClashConfig.tun;
        expect(fresh.enable, isFalse);
        expect(fresh.strictRoute, system.isWindows);
      },
    );
    test('saved false remains disabled and true survives serialization', () {
      for (final choice in [false, true]) {
        final config = Config.realFromJson(
          null,
        ).copyWith.patchClashConfig.tun(enable: true, strictRoute: choice);
        final saved = Config.realFromJson(
          jsonDecode(jsonEncode(config)) as Map<String, Object?>,
        ).patchClashConfig.tun;
        expect(saved.strictRoute, choice);
        expect(
          saved
              .getRealTun(RouteMode.config)
              .forRuntime(false)
              .toJson()['strict-route'],
          isFalse,
        );
        expect(
          saved
              .getRealTun(RouteMode.config)
              .forRuntime(true)
              .toJson()['strict-route'],
          choice,
        );
      }
    });
    test('explicit off is remembered over repeated TUN toggles', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final actions = c.read(systemActionProvider.notifier);
      Tun settings() => c.read(patchClashConfigProvider).tun;
      actions.setStrictRouting(true);
      expect(settings().enable, isTrue);
      expect(settings().strictRoute, isTrue);
      expect(c.read(updateParamsProvider).tun.strictRoute, isTrue);
      actions.setTun(false);
      expect(c.read(updateParamsProvider).tun.strictRoute, isFalse);
      actions.setTun(true);
      expect(c.read(updateParamsProvider).tun.strictRoute, isTrue);
      actions.setStrictRouting(false);
      expect(settings().enable, isTrue);
      actions.setTun(false);
      actions.setTun(true);
      expect(settings().strictRoute, isFalse);
    });
    test('only warns about the relevant active path', () {
      for (final proxy in [true, false]) {
        for (final strict in [true, false]) {
          expect(
            RoutingNoticeKind.resolve(tun: true, strict: strict, proxy: proxy),
            strict ? null : RoutingNoticeKind.dns,
          );
          expect(
            RoutingNoticeKind.resolve(tun: false, strict: strict, proxy: proxy),
            proxy ? RoutingNoticeKind.proxyOnly : null,
          );
        }
      }
    });
    testWidgets('routing toast expires once and never moves the dashboard', (
      tester,
    ) async {
      final manager = GlobalKey<StatusManagerState>();
      final mode = ValueNotifier<RoutingNoticeKind?>(null);
      addTearDown(mode.dispose);
      var enabled = 0;
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: StatusManager(
              key: manager,
              child: ValueListenableBuilder(
                valueListenable: mode,
                builder: (_, kind, _) => RoutingNotice(
                  kind: kind,
                  onEnable: () => enabled++,
                  child: const Scaffold(body: Center(child: Text('dashboard'))),
                ),
              ),
            ),
          ),
        ),
      );
      final dashboard = find.text('dashboard');
      final position = tester.getCenter(dashboard);
      final l = AppLocalizations.of(tester.element(dashboard));
      mode.value = RoutingNoticeKind.proxyOnly;
      await tester.pumpAndSettle();
      expect(find.text(l.proxyOnlyWarning), findsOneWidget);
      expect(tester.getCenter(dashboard), position);
      expect(tester.getCenter(find.byType(Card)).dx, greaterThan(position.dx));
      expect(tester.getCenter(find.byType(Card)).dy, lessThan(position.dy));
      final corner = tester.getTopRight(find.byType(Card));
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.text(l.proxyOnlyWarning), findsNothing);
      tester
          .element(find.byType(ValueListenableBuilder<RoutingNoticeKind?>))
          .markNeedsBuild();
      await tester.pumpAndSettle();
      expect(find.text(l.proxyOnlyWarning), findsNothing);
      mode.value = null;
      await tester.pumpAndSettle();
      manager.currentState!.message('subscription refreshed');
      mode.value = RoutingNoticeKind.proxyOnly;
      await tester.pumpAndSettle();
      expect(find.text('subscription refreshed'), findsOneWidget);
      expect(tester.getTopRight(find.byType(Card)), corner);
      mode.value = null;
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(find.text(l.proxyOnlyWarning), findsNothing);
      mode.value = RoutingNoticeKind.dns;
      await tester.pumpAndSettle();
      expect(find.text(l.tunDnsWarning), findsOneWidget);
      expect(tester.getTopRight(find.byType(Card)), corner);
      mode.value = null;
      await tester.pumpAndSettle();
      expect(find.text(l.tunDnsWarning), findsNothing);
      expect(enabled, 0);
      mode.value = RoutingNoticeKind.proxyOnly;
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.enableStrictTun));
      await tester.pumpAndSettle();
      expect(enabled, 1);
      expect(find.text(l.proxyOnlyWarning), findsNothing);
    });

    testWidgets(
      'stacked narrow toast wraps long text across multiple lines without ellipsis truncation',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 640));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final manager = GlobalKey<StatusManagerState>();
        const longMessage =
            'Strict routing is disabled while TUN is active, so DNS requests or WebRTC traffic might bypass the tunnel on your local network.';

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: StatusManager(
                key: manager,
                child: const Scaffold(body: SizedBox.shrink()),
              ),
            ),
          ),
        );

        manager.currentState!.enqueueMessage(
          longMessage,
          actionState: MessageActionState(
            actionText: 'Enable strict TUN',
            action: () {},
          ),
        );
        await tester.pumpAndSettle();

        final textFinder = find.text(longMessage);
        expect(textFinder, findsOneWidget);
        final textWidget = tester.widget<Text>(textFinder);
        expect(textWidget.maxLines, isNull);
        expect(textWidget.overflow, isNull);
        expect(tester.getSize(textFinder).height, greaterThan(30));
        expect(tester.takeException(), isNull);
      },
    );

    for (final brightness in Brightness.values) {
      testWidgets('routing notice wraps on narrow $brightness layouts', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        var taps = 0;
        for (final locale in AppLocalizations.supportedLocales) {
          for (final kind in RoutingNoticeKind.values) {
            await tester.pumpWidget(
              MaterialApp(
                locale: locale,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                theme: ThemeData(brightness: brightness),
                home: ProviderScope(
                  child: StatusManager(
                    child: RoutingNotice(
                      kind: kind,
                      onEnable: () => taps++,
                      child: const Scaffold(),
                    ),
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            await tester.tap(find.byType(FilledButton));
            await tester.pumpAndSettle();
          }
        }
        expect(taps, 2 * AppLocalizations.supportedLocales.length);
      });
    }
  });

  group('System proxy transitions', () {
    test(
      'native errors during restore and enable are surfaced separately',
      () async {
        for (final enable in [false, true]) {
          for (final throws in [false, true]) {
            expect(
              await applyProxyChange(
                enable: enable,
                apply: () async => throws ? throw StateError('native') : false,
                isCurrent: () => true,
              ),
              enable ? ProxyFailure.enable : ProxyFailure.restore,
            );
          }
        }
      },
    );
    test('late failures cannot undo the latest selection', () async {
      var current = true;
      final result = Completer<bool?>();
      final failure = applyProxyChange(
        enable: true,
        apply: () => result.future,
        isCurrent: () => current,
      );
      current = false;
      result.complete(false);
      expect(await failure, isNull);
    });
    test('success and unsupported platforms trigger no recovery', () async {
      for (final value in [true, null]) {
        expect(
          await applyProxyChange(
            enable: false,
            apply: () async => value,
            isCurrent: () => true,
          ),
          isNull,
        );
      }
    });
  });
}
