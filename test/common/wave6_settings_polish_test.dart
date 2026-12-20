import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/l10n/l10n.dart';
import 'package:longyunvpn/l10n/l10n_en.dart';
import 'package:longyunvpn/models/clash_config.dart';
import 'package:longyunvpn/models/config.dart';
import 'package:longyunvpn/providers/action.dart';
import 'package:longyunvpn/providers/app.dart';
import 'package:longyunvpn/providers/auth.dart';
import 'package:longyunvpn/providers/config.dart';
import 'package:longyunvpn/providers/database.dart';
import 'package:longyunvpn/state.dart';
import 'package:longyunvpn/views/dashboard/dashboard.dart';

class _StubAuth extends AuthNotifier {
  @override
  AuthState build() => const AuthState(status: AuthStatus.loggedIn);

  @override
  Future<bool> refresh() async => true;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('H-31 & L-08 Validators & URL hardening', () {
    test('isValidPort enforces 1024..65535 and optional zero', () {
      expect(isValidPort(1024), isTrue);
      expect(isValidPort(7890), isTrue);
      expect(isValidPort(65535), isTrue);
      expect(isValidPort(50000), isTrue);
      expect(isValidPort(1023), isFalse);
      expect(isValidPort(65536), isFalse);
      expect(isValidPort(0), isFalse);
      expect(isValidPort(0, allowZero: true), isTrue);
    });

    test('isValidHostPort validates IPv4, IPv6, and domain endpoints', () {
      expect(isValidHostPort('127.0.0.1:53'), isTrue);
      expect(isValidHostPort('0.0.0.0:1053'), isTrue);
      expect(isValidHostPort('[::1]:5353'), isTrue);
      expect(isValidHostPort('localhost:8080'), isTrue);
      expect(isValidHostPort('127.0.0.1'), isFalse);
      expect(isValidHostPort('127.0.0.1:0'), isFalse);
      expect(isValidHostPort('127.0.0.1:70000'), isFalse);
      expect(isValidHostPort('bad host:53'), isFalse);
    });

    test('isValidCidr validates IPv4 and IPv6 CIDR ranges', () {
      expect(isValidCidr('198.18.0.1/16'), isTrue);
      expect(isValidCidr('0.0.0.0/0'), isTrue);
      expect(isValidCidr('fc00::/7'), isTrue);
      expect(isValidCidr('198.18.0.1/33'), isFalse);
      expect(isValidCidr('fc00::/129'), isFalse);
      expect(isValidCidr('not-an-ip/24'), isFalse);
      expect(isValidCidr('192.168.1.1'), isFalse);
    });

    test('isValidDnsServer validates supported DNS upstream formats', () {
      expect(isValidDnsServer('1.1.1.1'), isTrue);
      expect(isValidDnsServer('9.9.9.9:53'), isTrue);
      expect(isValidDnsServer('system'), isTrue);
      expect(isValidDnsServer('https://1.1.1.1/dns-query'), isTrue);
      expect(isValidDnsServer('tls://dns.google'), isTrue);
      expect(isValidDnsServer('quic://dns.adguard-dns.com'), isTrue);
      expect(isValidDnsServer('dhcp://auto'), isTrue);
      expect(isValidDnsServer('ftp://bad.example.com'), isFalse);
      expect(isValidDnsServer('has space'), isFalse);
      expect(isValidDnsServer(''), isFalse);
    });

    test('isValidProcessName rejects path separators and commas', () {
      expect(isValidProcessName('chrome.exe'), isTrue);
      expect(isValidProcessName('Google Chrome'), isTrue);
      expect(isValidProcessName('C:\\Program Files\\app.exe'), isFalse);
      expect(isValidProcessName('/usr/bin/curl'), isFalse);
      expect(isValidProcessName('foo,bar'), isFalse);
      expect(isValidProcessName('   '), isFalse);
    });

    test('String.isUrl trims whitespace and rejects ftp', () {
      expect('  https://example.com/geo.dat  '.isUrl, isTrue);
      expect('ftp://example.com/geo.dat'.isUrl, isFalse);
      expect('javascript:alert(1)'.isUrl, isFalse);
    });
  });

  group('H-32 Kill switch tied to TUN enable', () {
    test('TUN off suspends strict routing and preserves it for next use', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container
          .read(patchClashConfigProvider.notifier)
          .update(
            (s) => s.copyWith.tun(enable: true, strictRoute: true),
          );
      expect(container.read(patchClashConfigProvider).tun.enable, isTrue);
      expect(container.read(patchClashConfigProvider).tun.strictRoute, isTrue);

      container.read(systemActionProvider.notifier).setTun(false);
      expect(container.read(patchClashConfigProvider).tun.enable, isFalse);
      final saved = container.read(patchClashConfigProvider).tun;
      expect(saved.strictRoute, isTrue);
      expect(saved.forRuntime(false).strictRoute, isFalse);
      container.read(systemActionProvider.notifier).setTun(true);
      expect(container.read(patchClashConfigProvider).tun.strictRoute, isTrue);
    });
  });

  group('M-32 Autostart --silent arguments', () {
    test('buildWindowsAutoLaunchCommand quotes path and appends --silent', () {
      expect(
        buildWindowsAutoLaunchCommand(
          r'C:\Program Files\LongyunVPN\LongyunVPN.exe',
          args: const [kSilentLaunchArg],
        ),
        r'"C:\Program Files\LongyunVPN\LongyunVPN.exe" --silent',
      );
    });

    test('buildLinuxDesktopEntry appends --silent when requested', () {
      final entry = buildLinuxDesktopEntry(
        appName: 'LongyunVPN',
        appPath: '/opt/LongyunVPN/LongyunVPN',
        args: const [kSilentLaunchArg],
      );
      expect(entry, contains('Exec=/opt/LongyunVPN/LongyunVPN --silent'));
    });
  });

  group('L-05 GlobalState default accentColor', () {
    test('accentColor is safely initialized without calling init()', () {
      expect(globalState.accentColor, const Color(defaultPrimaryColor));
    });
  });

  group('L-07 Desktop Home light/dark toggle icon', () {
    testWidgets('shows sun icon in dark mode and moon icon in light mode', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(1200, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          authProvider.overrideWith(_StubAuth.new),
          viewSizeProvider.overrideWithBuild((_, _) => const Size(1200, 800)),
          themeSettingProvider.overrideWithBuild(
            (_, _) => const ThemeProps(themeMode: ThemeMode.dark),
          ),
          profilesStreamProvider.overrideWith(
            (_) => Stream.value(const []),
          ),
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
            home: Scaffold(body: DashboardView()),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(find.byIcon(Icons.wb_sunny_outlined), findsOneWidget);
      expect(find.byIcon(Icons.dark_mode_outlined), findsNothing);

      container
          .read(themeSettingProvider.notifier)
          .update((s) => s.copyWith(themeMode: ThemeMode.light));
      await tester.pump();

      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);
      expect(find.byIcon(Icons.wb_sunny_outlined), findsNothing);
    });
  });

  group('M-30 & L-08 Localization split and English casing polish', () {
    test('provides platform-specific disclosures and polished English labels', () {
      final l = AppLocalizationsEn();
      expect(l.vpnDisclosureBody, contains('VpnService'));
      expect(l.vpnDisclosureBodyDesktop, isNot(contains('VpnService')));
      expect(l.systemProxyDesc, contains('VpnService'));
      expect(l.systemProxyDescDesktop, isNot(contains('VpnService')));
      expect(l.tip, 'Tip');
      expect(l.silentLaunch, 'Silent Launch');
      expect(l.autoRun, 'Auto Run');
      expect(l.allowLan, 'Allow LAN');
      expect(l.proxyPort, 'Proxy Port');
      expect(l.accessControl, 'Access Control');
      expect(l.portTip('Mixed port'), contains('65535'));
      expect(l.portTip('Mixed port'), isNot(contains('49151')));
    });
  });

  group('M-33 DNS reset preserves ipv6', () {
    test('defaultDns.copyWith(ipv6: true) retains ipv6 setting', () {
      final reset = defaultDns.copyWith(ipv6: true);
      expect(reset.ipv6, isTrue);
    });
  });
}
