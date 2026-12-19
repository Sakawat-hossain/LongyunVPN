import 'dart:convert';

import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/models/models.dart';
import 'package:flutter/material.dart';
import 'package:longyunvpn/l10n/l10n.dart';
import 'package:test/test.dart';

/// Helper to round-trip a model through JSON encode/decode.
T roundTrip<T>(
  Object? Function() toJson,
  T Function(Map<String, Object?> json) fromJson,
) {
  final encoded = jsonEncode(toJson());
  final decoded = jsonDecode(encoded) as Map<String, Object?>;
  return fromJson(decoded);
}

void main() {
  _localeDefaults();
  _systemProxyDefaults();
  group('AppSettingProps JSON round-trip', () {
    test('default values survive round-trip', () {
      const props = AppSettingProps();
      final restored = roundTrip(
        () => props.toJson(),
        AppSettingProps.fromJson,
      );
      expect(restored.onlyStatisticsProxy, false);
      expect(restored.autoLaunch, false);
      expect(restored.silentLaunch, false);
      expect(restored.autoRun, false);
      expect(restored.openLogs, false);
      expect(restored.closeConnections, true);
      expect(restored.isAnimateToPage, true);
      expect(restored.autoCheckUpdate, true);
      // Expanded on a fresh install; see sidebar_default_test.dart.
      expect(restored.showLabel, true);
      expect(restored.minimizeOnExit, true);
      expect(restored.restoreStrategy, RestoreStrategy.compatible);
      expect(restored.testUrl, defaultTestUrl);
    });

    test('custom values survive round-trip', () {
      const props = AppSettingProps(
        locale: 'zh_CN',
        onlyStatisticsProxy: true,
        autoLaunch: true,
        closeConnections: false,
        testUrl: 'https://custom.test',
      );
      final restored = roundTrip(
        () => props.toJson(),
        AppSettingProps.fromJson,
      );
      expect(restored.locale, 'zh_CN');
      expect(restored.onlyStatisticsProxy, true);
      expect(restored.autoLaunch, true);
      expect(restored.closeConnections, false);
      expect(restored.testUrl, 'https://custom.test');
    });

    test('safeFromJson returns default on null', () {
      final result = AppSettingProps.safeFromJson(null);
      expect(result, isA<AppSettingProps>());
      expect(result.onlyStatisticsProxy, false);
    });

    test('safeFromJson returns default on invalid JSON', () {
      final result = AppSettingProps.safeFromJson({'invalid': 'data'});
      expect(result, isA<AppSettingProps>());
    });

    test('legacy Firebase fields in saved JSON are ignored cleanly', () {
      final restored = AppSettingProps.fromJson({
        'crashlytics': true,
        'analytics': true,
        'crashlyticsTip': true,
      });
      expect(restored.locale, 'en');
      expect(restored.minimizeOnExit, true);
    });
  });

  group('WindowProps JSON round-trip', () {
    test('default values', () {
      const props = WindowProps();
      expect(props.width, 0);
      expect(props.height, 0);
      expect(props.top, null);
      expect(props.left, null);
    });

    test('fromJson handles null', () {
      final props = WindowProps.fromJson(null);
      expect(props.width, 0);
    });

    test('size extension defaults to 680x580 when empty', () {
      const props = WindowProps();
      expect(props.size.width, 680);
      expect(props.size.height, 580);
    });

    test('size extension uses actual values', () {
      const props = WindowProps(width: 800, height: 600);
      expect(props.size.width, 800);
      expect(props.size.height, 600);
    });

    test('round-trip with values', () {
      const props = WindowProps(width: 1024, height: 768, top: 100, left: 200);
      final restored = roundTrip(() => props.toJson(), WindowProps.fromJson);
      expect(restored.width, 1024);
      expect(restored.height, 768);
      expect(restored.top, 100);
      expect(restored.left, 200);
    });
  });

  group('VpnProps JSON round-trip', () {
    test('default values', () {
      const props = VpnProps();
      expect(props.enable, true);
      expect(props.systemProxy, true);
      expect(props.ipv6, false);
      expect(props.allowBypass, false);
      expect(props.dnsHijacking, true);
      expect(props.accessControlProps.enable, false);
    });

    test('fromJson handles null', () {
      final props = VpnProps.fromJson(null);
      expect(props.enable, true);
    });

    test('round-trip with custom values', () {
      const accessControl = AccessControlProps(
        enable: true,
        mode: AccessControlMode.acceptSelected,
      );
      const props = VpnProps(
        enable: false,
        systemProxy: false,
        ipv6: true,
        accessControlProps: accessControl,
      );
      final restored = roundTrip(() => props.toJson(), VpnProps.fromJson);
      expect(restored.enable, false);
      expect(restored.systemProxy, false);
      expect(restored.ipv6, true);
    });
  });

  group('NetworkProps JSON round-trip', () {
    test('default values', () {
      const props = NetworkProps();
      expect(props.systemProxy, true);
      expect(props.bypassDomain, defaultBypassDomain);
      expect(props.routeMode, RouteMode.config);
      expect(props.autoSetSystemDns, true);
      expect(props.appendSystemDns, false);
    });

    test('round-trip with custom values', () {
      const props = NetworkProps(
        systemProxy: false,
        bypassDomain: ['example.com'],
        routeMode: RouteMode.bypassPrivate,
      );
      final restored = roundTrip(() => props.toJson(), NetworkProps.fromJson);
      expect(restored.systemProxy, false);
      expect(restored.bypassDomain, ['example.com']);
      expect(restored.routeMode, RouteMode.bypassPrivate);
    });
  });

  group('ProxiesStyleProps JSON round-trip', () {
    test('default values', () {
      const props = ProxiesStyleProps();
      expect(props.type, ProxiesType.tab);
      expect(props.sortType, ProxiesSortType.none);
      expect(props.layout, ProxiesLayout.standard);
    });

    test('round-trip with custom values', () {
      const props = ProxiesStyleProps(
        type: ProxiesType.list,
        sortType: ProxiesSortType.delay,
      );
      final restored = roundTrip(
        () => props.toJson(),
        ProxiesStyleProps.fromJson,
      );
      expect(restored.type, ProxiesType.list);
      expect(restored.sortType, ProxiesSortType.delay);
    });
  });

  group('ThemeProps JSON round-trip', () {
    test('default values', () {
      const props = ThemeProps();
      expect(props.primaryColor, null);
      expect(props.primaryColors, defaultPrimaryColors);
      expect(props.themeMode, ThemeMode.light);
      expect(props.pureBlack, false);
      expect(props.textScale.scale, 1.0);
    });

    test('safeFromJson returns default on null', () {
      final result = ThemeProps.safeFromJson(null);
      expect(result.themeMode, ThemeMode.light);
    });

    test('safeFromJson migrates legacy mauve default and keeps custom colors', () {
      final migrated = ThemeProps.safeFromJson({
        'primaryColor': 0xFFD8C0C3,
        'primaryColors': [0xFF795548, 0xFFD8C0C3, 0xFF665390],
      });
      expect(migrated.primaryColor, defaultPrimaryColor);
      expect(migrated.primaryColors, defaultPrimaryColors);

      final custom = ThemeProps.safeFromJson({
        'primaryColor': 0xFF123456,
        'primaryColors': defaultPrimaryColors,
      });
      expect(custom.primaryColor, 0xFF123456);
    });

    test('round-trip with custom values', () {
      const props = ThemeProps(
        primaryColor: 0xFF123456,
        themeMode: ThemeMode.light,
        pureBlack: true,
        textScale: TextScale(enable: true, scale: 1.5),
      );
      final restored = roundTrip(() => props.toJson(), ThemeProps.fromJson);
      expect(restored.primaryColor, 0xFF123456);
      expect(restored.themeMode, ThemeMode.light);
      expect(restored.pureBlack, true);
      expect(restored.textScale.scale, 1.5);
    });
  });

  group('AccessControlProps', () {
    test('currentList returns acceptList in acceptSelected mode', () {
      const props = AccessControlProps(
        enable: true,
        mode: AccessControlMode.acceptSelected,
        acceptList: ['app1', 'app2'],
        rejectList: ['app3'],
      );
      expect(props.currentList, ['app1', 'app2']);
    });

    test('currentList returns rejectList in rejectSelected mode', () {
      const props = AccessControlProps(
        enable: true,
        mode: AccessControlMode.rejectSelected,
        acceptList: ['app1'],
        rejectList: ['app3', 'app4'],
      );
      expect(props.currentList, ['app3', 'app4']);
    });
  });

  group('Config composite serialization', () {
    test('default Config round-trip', () {
      const config = Config(themeProps: ThemeProps());
      final restored = roundTrip(() => config.toJson(), Config.fromJson);
      expect(restored.currentProfileId, null);
      expect(restored.overrideDns, false);
      expect(restored.networkProps.systemProxy, true);
      expect(restored.vpnProps.enable, true);
      expect(restored.hotKeyActions, isEmpty);
    });

    test('realFromJson handles null', () {
      final result = Config.realFromJson(null);
      expect(result.appSettingProps.onlyStatisticsProxy, false);
    });

    test('full config round-trip', () {
      const config = Config(
        currentProfileId: 42,
        overrideDns: true,
        hotKeyActions: [],
        appSettingProps: AppSettingProps(locale: 'en', autoLaunch: true),
        networkProps: NetworkProps(systemProxy: false),
        vpnProps: VpnProps(enable: false),
        themeProps: ThemeProps(
          primaryColor: 0xFF00FF00,
          themeMode: ThemeMode.system,
        ),
        windowProps: WindowProps(width: 1280, height: 720),
      );
      final restored = roundTrip(() => config.toJson(), Config.fromJson);
      expect(restored.currentProfileId, 42);
      expect(restored.overrideDns, true);
      expect(restored.appSettingProps.locale, 'en');
      expect(restored.appSettingProps.autoLaunch, true);
      expect(restored.networkProps.systemProxy, false);
      expect(restored.vpnProps.enable, false);
      expect(restored.windowProps.width, 1280);
      expect(restored.windowProps.height, 720);
    });
  });
}

/// The UI language a new install starts in.
///
/// This used to be null, meaning "follow the system", so a Chinese, Japanese or
/// Russian desktop opened the app in that language before the user had chosen
/// anything. The product is sold and supported in English, so a fresh install
/// starts there and the language picker is how anyone moves off it.
void _localeDefaults() {
  group('AppSettingProps.locale', () {
    test('a fresh install is in English', () {
      expect(const AppSettingProps().locale, 'en');
    });

    test('a config that never stored a language is read as English', () {
      expect(AppSettingProps.fromJson(const {}).locale, 'en');
    });

    test('a language the user chose is kept', () {
      for (final locale in [
        'zh_CN',
        'zh_TW',
        'ja',
        'ko',
        'ru',
        'vi',
        'bn',
        'en',
      ]) {
        expect(
          AppSettingProps.fromJson({'locale': locale}).locale,
          locale,
          reason: '$locale was not preserved',
        );
      }
    });

    test('English is the first supported locale, so it is the fallback', () {
      // Flutter resolves an unsupported system language to supportedLocales
      // .first. Hindi and Arabic are not shipped; they must land on
      // English rather than on whichever translation happens to sort first.
      expect(
        AppLocalizations.supportedLocales.first.languageCode,
        'en',
      );
    });
  });
}

/// The system proxy toggle on a fresh install.
///
/// Enabled on a fresh install so first-time desktop users route traffic as soon
/// as they connect (ProxyManager only sets the OS proxy while connected). A saved
/// value always wins over the default, so an existing user who turned it off
/// keeps it off.
void _systemProxyDefaults() {
  group('NetworkProps.systemProxy', () {
    test('is on on a fresh install', () {
      expect(const NetworkProps().systemProxy, isTrue);
      expect(NetworkProps.fromJson(const {}).systemProxy, isTrue);
    });

    test('an existing user who had it on keeps it on', () {
      expect(NetworkProps.fromJson({'systemProxy': true}).systemProxy, isTrue);
    });

    test('an existing user who had it off keeps it off', () {
      expect(
        NetworkProps.fromJson({'systemProxy': false}).systemProxy,
        isFalse,
      );
    });

    test('the saved value survives a save and reload', () {
      for (final enabled in [false, true]) {
        final saved = const NetworkProps()
            .copyWith(systemProxy: enabled)
            .toJson();
        expect(NetworkProps.fromJson(saved).systemProxy, enabled);
      }
    });
  });

  group('Dns privacy-first defaults', () {
    test('uses Cloudflare and Quad9 DoH/DoT and excludes Mainland defaults', () {
      const dns = Dns();
      expect(dns.defaultNameserver, ['1.1.1.1', '9.9.9.9']);
      expect(dns.nameserver, [
        'https://1.1.1.1/dns-query',
        'https://9.9.9.9/dns-query',
      ]);
      expect(dns.proxyServerNameserver, [
        'https://1.1.1.1/dns-query',
        'https://9.9.9.9/dns-query',
      ]);
      expect(dns.fallback, isEmpty);
      expect(dns.fakeIpFilter, containsAll([
        '*.lan',
        '+.local',
        'dns.msftncsi.com',
        'captive.apple.com',
        'connectivitycheck.gstatic.com',
      ]));
      expect(dns.nameserverPolicy, {'geosite:cn': 'https://doh.pub/dns-query'});
      expect(dns.respectRules, isTrue);

      final combined = [
        ...dns.defaultNameserver,
        ...dns.nameserver,
        ...dns.proxyServerNameserver,
        ...dns.fallback,
        ...dns.nameserverPolicy.keys,
        ...dns.nameserverPolicy.values,
      ].join(' ');
      expect(combined, isNot(contains('223.5.5.5')));
      expect(combined, isNot(contains('114.114.114.114')));
      expect(combined, isNot(contains('dns.alidns.com')));
      expect(combined, isNot(contains('www.baidu.com')));
      expect(combined, isNot(contains('internal.crop.com')));
    });
  });
}
