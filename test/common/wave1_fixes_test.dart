import 'package:flutter_test/flutter_test.dart';
import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/models/models.dart';

void main() {
  group('Wave 1 — FutureExt.withTimeout', () {
    test('cancels fallback timer cleanly when future completes early', () async {
      var onLastCalled = false;
      final res = await Future<int>.value(42).withTimeout(
        timeout: const Duration(milliseconds: 50),
        onLast: () => onLastCalled = true,
      );
      expect(res, 42);
      await Future<void>.delayed(const Duration(milliseconds: 450));
      expect(onLastCalled, isFalse);
    });
  });

  group('Wave 1 — MacOS.deriveTunDnsServer', () {
    test('derives next address from fake-ip-range', () {
      expect(MacOS.deriveTunDnsServer('198.18.0.1/16'), '198.18.0.2');
      expect(MacOS.deriveTunDnsServer('198.20.0.1/16'), '198.20.0.2');
      expect(MacOS.deriveTunDnsServer('invalid'), '198.18.0.2');
      expect(MacOS.deriveTunDnsServer(null), '198.18.0.2');
    });
  });

  group('Wave 1 — Dns privacy-first defaults', () {
    test('keeps Cloudflare and Quad9 bootstrap servers', () {
      const dns = Dns();
      expect(dns.defaultNameserver, ['1.1.1.1', '9.9.9.9']);
      expect(dns.proxyServerNameserver, [
        'https://1.1.1.1/dns-query',
        'https://9.9.9.9/dns-query',
      ]);
    });
  });

  group('Wave 1 — makeRealProfileTask config hardening', () {
    test('handles fake-ip-filter-mode rule and whitelist safely', () async {
      final ruleRawConfig = <String, dynamic>{
        'dns': <String, dynamic>{
          'enable': true,
          'ipv6': true,
          'enhanced-mode': 'fake-ip',
          'fake-ip-filter-mode': 'rule',
          'fake-ip-filter': <String>['MATCH,fake-ip'],
        },
        'proxies': <dynamic>[],
        'proxy-groups': <dynamic>[],
        'rules': <String>['MATCH,DIRECT'],
      };
      final ruleProfile = await makeRealProfileTask(
        MakeRealProfileState(
          profilesPath: '/tmp',
          profileId: 1,
          overrideDns: false,
          appendSystemDns: false,
          defaultUA: 'LongyunVPN/test',
          realPatchConfig: const PatchClashConfig(ipv6: false),
          rawConfig: ruleRawConfig,
          addedRules: const [],
          rules: const [],
          proxyGroups: const [],
        ),
      );
      expect(
        ruleProfile.a,
        contains('DOMAIN,dns.msftncsi.com,real-ip'),
      );
      expect(
        ruleProfile.a.indexOf('DOMAIN,dns.msftncsi.com,real-ip'),
        lessThan(ruleProfile.a.indexOf('MATCH,fake-ip')),
      );
      expect(ruleProfile.a, contains('ipv6: false'));

      final whitelistRawConfig = <String, dynamic>{
        'dns': <String, dynamic>{
          'enable': true,
          'enhanced-mode': 'fake-ip',
          'fake-ip-filter-mode': 'whitelist',
          'fake-ip-filter': <String>['+.example.com'],
        },
        'proxies': <dynamic>[],
        'proxy-groups': <dynamic>[],
        'rules': <String>['MATCH,DIRECT'],
      };
      final whitelistProfile = await makeRealProfileTask(
        MakeRealProfileState(
          profilesPath: '/tmp',
          profileId: 2,
          overrideDns: false,
          appendSystemDns: false,
          defaultUA: 'LongyunVPN/test',
          realPatchConfig: const PatchClashConfig(),
          rawConfig: whitelistRawConfig,
          addedRules: const [],
          rules: const [],
          proxyGroups: const [],
        ),
      );
      expect(whitelistProfile.a, isNot(contains('dns.msftncsi.com')));
    });

    test('injects Cloudflare NTP over Go zero-value ntp map', () {
      final rawConfig = <String, dynamic>{
        'ntp': {
          'enable': false,
          'server': '',
          'port': 0,
        },
        'proxies': [],
        'proxy-groups': [],
      };
      applyProtocolAndFailoverDefaults(rawConfig);
      expect((rawConfig['ntp'] as Map)['enable'], isTrue);
      expect((rawConfig['ntp'] as Map)['server'], 'time.cloudflare.com');
    });

    test('converts custom ProxyGroup objects to cleaned maps', () async {
      final customRawConfig = <String, dynamic>{
        'proxies': <dynamic>[
          <String, dynamic>{'name': 'Node A', 'type': 'ss'},
        ],
        'proxy-groups': <dynamic>[],
        'rules': <String>['MATCH,Auto'],
      };
      final res = await makeRealProfileTask(
        MakeRealProfileState(
          profilesPath: '/tmp',
          profileId: 3,
          overrideDns: false,
          appendSystemDns: false,
          defaultUA: 'LongyunVPN/test',
          realPatchConfig: const PatchClashConfig(),
          rawConfig: customRawConfig,
          addedRules: const [],
          rules: const [],
          proxyGroups: const [
            ProxyGroup(
              id: 101,
              profileId: 3,
              name: 'Auto',
              type: GroupType.URLTest,
              proxies: ['Node A'],
            ),
          ],
        ),
      );
      expect(res.a, contains('interval: 180'));
      expect(res.a, isNot(contains('profileId:')));
      expect(res.a, isNot(contains('id: 101')));
    });
  });
}
