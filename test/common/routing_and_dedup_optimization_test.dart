import 'package:flutter_test/flutter_test.dart';
import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/models/models.dart';
import 'package:longyunvpn/providers/state.dart';
import 'package:longyunvpn/views/proxies/common.dart';

void main() {
  group('resolveGlobalTargetProxy', () {
    const groups = [
      Group(
        name: 'GLOBAL',
        type: GroupType.Selector,
        now: 'DIRECT',
        all: [
          Proxy(name: 'DIRECT', type: 'direct'),
          Proxy(name: 'REJECT', type: 'reject'),
          Proxy(name: 'HK-01', type: 'vless'),
          Proxy(name: 'JP-02', type: 'hysteria2'),
          Proxy(name: 'Proxy', type: 'selector'),
        ],
      ),
      Group(
        name: 'Proxy',
        type: GroupType.Selector,
        now: 'HK-01',
        all: [
          Proxy(name: 'HK-01', type: 'vless'),
          Proxy(name: 'JP-02', type: 'hysteria2'),
        ],
      ),
    ];

    test('falls back to active Rule node when GLOBAL is unset or DIRECT', () {
      expect(
        resolveGlobalTargetProxy(
          groups: groups,
          selectedMap: const {'GLOBAL': 'DIRECT', 'Proxy': 'JP-02'},
          preferredGroupName: 'Proxy',
        ),
        'JP-02',
      );
      expect(
        resolveGlobalTargetProxy(
          groups: groups,
          selectedMap: const {'Proxy': 'HK-01'},
          preferredGroupName: 'GLOBAL',
        ),
        'HK-01',
      );
    });

    test('preserves explicit real server already selected in GLOBAL', () {
      expect(
        resolveGlobalTargetProxy(
          groups: groups,
          selectedMap: const {'GLOBAL': 'JP-02', 'Proxy': 'HK-01'},
          preferredGroupName: 'Proxy',
        ),
        'JP-02',
      );
    });

    test('rejects nested direct, renamed direct and cyclic selectors', () {
      const invalid = [
        Group(
          name: 'GLOBAL',
          type: GroupType.Selector,
          all: [
            Proxy(name: 'Local', type: 'direct'),
            Proxy(name: 'Region', type: 'selector'),
          ],
        ),
        Group(
          name: 'Region',
          type: GroupType.Selector,
          now: 'DIRECT',
          all: [
            Proxy(name: 'DIRECT', type: 'direct'),
            Proxy(name: 'Region', type: 'selector'),
          ],
        ),
      ];
      for (final option in ['DIRECT', 'Region']) {
        expect(
          resolveGlobalTargetProxy(
            groups: invalid,
            selectedMap: {'GLOBAL': 'Region', 'Region': option},
          ),
          isNull,
        );
      }
    });

    test('falls back to first selectable node when Rule group has none', () {
      const onlyGlobal = [
        Group(
          name: 'GLOBAL',
          type: GroupType.Selector,
          all: [
            Proxy(name: 'DIRECT', type: 'direct'),
            Proxy(name: 'REJECT', type: 'reject'),
            Proxy(name: 'US-01', type: 'vless'),
          ],
        ),
      ];
      expect(
        resolveGlobalTargetProxy(groups: onlyGlobal, selectedMap: const {}),
        'US-01',
      );
    });
  });

  group('applyDefaultSnifferIfDisabled', () {
    test('enables sniffer when Go core returned zero-value disabled stub', () {
      final rawConfig = <String, dynamic>{
        'sniffer': {'enable': false, 'sniff': <String, dynamic>{}},
      };
      applyDefaultSnifferIfDisabled(rawConfig);
      final sniffer = rawConfig['sniffer'] as Map;
      expect(sniffer['enable'], isTrue);
      expect(sniffer['force-dns-mapping'], isTrue);
      expect(sniffer['parse-pure-ip'], isTrue);
      expect(
        (sniffer['sniff'] as Map).keys,
        containsAll(['HTTP', 'TLS', 'QUIC']),
      );
    });

    test('preserves explicit user sniffer configuration', () {
      final rawConfig = <String, dynamic>{
        'sniffer': {
          'enable': false,
          'sniff': {
            'TLS': {
              'ports': [443],
            },
          },
        },
      };
      applyDefaultSnifferIfDisabled(rawConfig);
      final sniffer = rawConfig['sniffer'] as Map;
      expect(sniffer['enable'], isFalse);
      final tls = (sniffer['sniff'] as Map)['TLS'] as Map;
      expect(tls['ports'], ['443']);
    });
  });

  group('resolveEffectiveFindProcessMode', () {
    test('clamps always to strict on desktop', () {
      expect(
        resolveEffectiveFindProcessMode(
          configured: FindProcessMode.always,
          splitTunnel: const SplitTunnelProps(),
          isDesktop: true,
        ),
        FindProcessMode.strict,
      );
    });

    test('promotes off to strict when desktop Split Tunnel is active', () {
      expect(
        resolveEffectiveFindProcessMode(
          configured: FindProcessMode.off,
          splitTunnel: const SplitTunnelProps(
            mode: SplitTunnelMode.exclude,
            processList: ['steam.exe'],
          ),
          isDesktop: true,
        ),
        FindProcessMode.strict,
      );
      expect(
        resolveEffectiveFindProcessMode(
          configured: FindProcessMode.off,
          splitTunnel: const SplitTunnelProps(
            mode: SplitTunnelMode.exclude,
            processList: [],
          ),
          isDesktop: true,
        ),
        FindProcessMode.off,
      );
    });
  });

  group('defaultBypassDomain & desktop Tun defaults', () {
    test('contains panel/local entries and excludes China sites & 172.2*', () {
      expect(
        defaultBypassDomain,
        containsAll([
          'admin.jsssbd.com',
          'api.jsssbd.com',
          '<local>',
          '::1',
          '169.254.*',
        ]),
      );
      expect(defaultBypassDomain, isNot(contains('*zhihu.com')));
      expect(defaultBypassDomain, isNot(contains('*jd.com')));
      expect(defaultBypassDomain, isNot(contains('172.2*')));
    });

    test(
      'Tun.getRealTun sets autoDetectInterface and routeExcludeAddress on desktop',
      () {
        if (!system.isDesktop) return;
        final real = const Tun().getRealTun(RouteMode.config);
        expect(real.autoRoute, isTrue);
        expect(real.autoDetectInterface, isTrue);
        expect(real.routeExcludeAddress, isNotEmpty);
        expect(real.routeExcludeAddress, contains('192.168.0.0/16'));
      },
    );
  });
}
