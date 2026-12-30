import 'package:flutter_test/flutter_test.dart';
import 'package:longyunvpn/common/constant.dart';
import 'package:longyunvpn/common/task.dart';
import 'package:longyunvpn/models/clash_config.dart';
import 'package:longyunvpn/views/diagnostics.dart';
import 'package:longyunvpn/views/proxies/common.dart';

void main() {
  group('applyProtocolAndFailoverDefaults', () {
    test('sets chrome uTLS fingerprint and Cloudflare NTP when absent', () {
      final rawConfig = <String, dynamic>{};

      applyProtocolAndFailoverDefaults(rawConfig);

      expect(rawConfig['global-client-fingerprint'], 'chrome');
      expect(rawConfig['ntp'], {
        'enable': true,
        'server': 'time.cloudflare.com',
        'port': 123,
        'interval': 30,
        'write-to-system': false,
      });
    });

    test('preserves explicit global-client-fingerprint and ntp settings', () {
      final rawConfig = <String, dynamic>{
        'global-client-fingerprint': 'firefox',
        'ntp': {'enable': false, 'server': 'pool.ntp.org'},
      };

      applyProtocolAndFailoverDefaults(rawConfig);

      expect(rawConfig['global-client-fingerprint'], 'firefox');
      expect(rawConfig['ntp'], {'enable': false, 'server': 'pool.ntp.org'});
    });

    test('fills health-check defaults on automatic proxy groups cleanly', () {
      final rawConfig = <String, dynamic>{
        'proxy-groups': [
          {'name': 'Manual', 'type': 'select', 'proxies': ['Node A']},
          {'name': 'Auto', 'type': 'url-test', 'proxies': ['Node A', 'Node B']},
          {'name': 'Fallback', 'type': 'fallback', 'interval': 60, 'proxies': ['Node A', 'Node B']},
        ],
      };

      applyProtocolAndFailoverDefaults(rawConfig);

      final groups = rawConfig['proxy-groups'] as List;
      expect((groups[0] as Map).containsKey('interval'), isFalse);

      final auto = groups[1] as Map;
      expect(auto['interval'], 180);
      expect(auto['timeout'], 5000);
      expect(auto['max-failed-times'], 3);
      expect(auto['tolerance'], 50);

      final fb = groups[2] as Map;
      expect(fb['interval'], 60);
      expect(fb['timeout'], 5000);
      expect(fb['max-failed-times'], 3);
      expect(fb.containsKey('tolerance'), isFalse);
    });

    test('injects Smart Failover fallback group for select-only profiles', () {
      final rawConfig = <String, dynamic>{
        'proxies': [
          {'name': '剩余流量：100 GB', 'type': 'ss'},
          {'name': '🇺🇸 US REALITY', 'type': 'vless'},
          {'name': '🇯🇵 JP Hy2 Salamander', 'type': 'hysteria2'},
          {'name': 'DIRECT', 'type': 'direct'},
        ],
        'proxy-groups': [
          {
            'name': 'LongyunVPN',
            'type': 'select',
            'proxies': ['🇺🇸 US REALITY', '🇯🇵 JP Hy2 Salamander'],
          },
        ],
      };

      applyProtocolAndFailoverDefaults(rawConfig);

      final groups = rawConfig['proxy-groups'] as List;
      expect(groups.length, 2);

      final selectGroup = groups[0] as Map;
      expect((selectGroup['proxies'] as List).first, '🇺🇸 US REALITY');
      expect((selectGroup['proxies'] as List).last, 'Smart Failover');

      final smartFailover = groups[1] as Map;
      expect(smartFailover['name'], 'Smart Failover');
      expect(smartFailover['type'], 'fallback');
      expect(smartFailover['proxies'], ['🇺🇸 US REALITY', '🇯🇵 JP Hy2 Salamander']);
      expect(smartFailover['url'], defaultTestUrl);
      expect(smartFailover['interval'], 180);
      expect(smartFailover['timeout'], 5000);
      expect(smartFailover['max-failed-times'], 3);
      expect(smartFailover['lazy'], isTrue);
    });

    test('fallback cannot select a node from an unrelated group', () {
      for (final members in [['BD-A'], ['BD-B','BD-A']]) {
        final raw = <String, dynamic>{
          'proxies': [for (final name in ['BD-A','UK-A','BD-B']) {'name':name,'type':'vmess'}],
          'proxy-groups': [
            {'name':'BD','type':'select','proxies':members},
            {'name':'UK','type':'select','proxies':['UK-A']},
          ],
        };
        applyProtocolAndFailoverDefaults(raw);
        applyProtocolAndFailoverDefaults(raw);
        final groups = raw['proxy-groups'] as List;
        expect(groups.length, members.length == 1 ? 2 : 3);
        if (members.length == 2) expect(groups.last['proxies'], members);
      }
    });

    test('does not inject duplicate failover group if fallback or url-test already exists', () {
      final rawConfig = <String, dynamic>{
        'proxies': [
          {'name': 'Node 1', 'type': 'vless'},
          {'name': 'Node 2', 'type': 'hysteria2'},
        ],
        'proxy-groups': [
          {'name': 'Main', 'type': 'select', 'proxies': ['Auto Best', 'Node 1']},
          {'name': 'Auto Best', 'type': 'url-test', 'proxies': ['Node 1', 'Node 2']},
        ],
      };

      applyProtocolAndFailoverDefaults(rawConfig);

      final groups = rawConfig['proxy-groups'] as List;
      expect(groups.length, 2);
      expect((groups[0] as Map)['proxies'], ['Auto Best', 'Node 1']);
    });
  });

  group('NodeSpec.protocolSummary', () {
    test('formats VLESS-REALITY, Hysteria2 Salamander, and SS-2022 cleanly', () {
      const reality = NodeSpec(name: 'US-R', type: 'vless', isReality: true);
      const hy2 = NodeSpec(name: 'JP-H', type: 'hysteria2', obfs: 'salamander');
      const ss2022 = NodeSpec(
        name: 'SG-S',
        type: 'ss',
        cipher: '2022-blake3-aes-128-gcm',
      );
      const trojan = NodeSpec(name: 'HK-T', type: 'trojan');

      expect(reality.protocolSummary, 'vless (REALITY)');
      expect(hy2.protocolSummary, 'hysteria2 (salamander)');
      expect(ss2022.protocolSummary, 'ss-2022 (2022-blake3-aes-128-gcm)');
      expect(trojan.protocolSummary, 'trojan');
    });
  });

  group('ProxyQuickFilter & protocolBadgeLabel', () {
    test('identifies REALITY, SS-2022, and Salamander QUIC nodes', () {
      const reality = Proxy(name: '🇺🇸 US 06 | REALITY | 1x', type: 'vless');
      const hy2Salamander = Proxy(name: '🇯🇵 JP 02 Salamander', type: 'hysteria2');
      const ss2022 = Proxy(name: '🇸🇬 SG SS-2022 1x', type: 'ss');

      expect(protocolBadgeLabel(reality), 'REALITY');
      expect(protocolBadgeLabel(hy2Salamander), 'HY2');
      expect(protocolBadgeLabel(ss2022), 'SS-2022');

      expect(matchesProxyQuickFilter(reality, ProxyQuickFilter.vless), isTrue);
      expect(matchesProxyQuickFilter(hy2Salamander, ProxyQuickFilter.quic), isTrue);
      expect(matchesProxyQuickFilter(ss2022, ProxyQuickFilter.shadowsocks), isTrue);
      expect(matchesProxyQuickFilter(reality, ProxyQuickFilter.shadowsocks), isFalse);
    });
  });
}
