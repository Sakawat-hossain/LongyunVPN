import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/models/clash_config.dart';
import 'package:longyunvpn/providers/providers.dart';

void main() {
  group('applyBlockQuicRule', () {
    test('prepends UDP/443 REJECT rule when enabled', () {
      final rules = ['DOMAIN-SUFFIX,google.com,Proxy', 'MATCH,DIRECT'];

      final result = applyBlockQuicRule(rules, enabled: true);

      expect(result.first, blockQuicRule);
      expect(result.sublist(1), rules);
    });

    test('returns rules unchanged when disabled', () {
      final rules = ['DOMAIN-SUFFIX,google.com,Proxy', 'MATCH,DIRECT'];

      final result = applyBlockQuicRule(rules, enabled: false);

      expect(result, rules);
    });

    test('does not duplicate existing QUIC block rule variants', () {
      final existingLower = ['and, ((network, udp), (dst-port, 443)), reject'];
      final existingReversed = ['AND,((DST-PORT,443),(NETWORK,UDP)),REJECT-DROP'];

      expect(applyBlockQuicRule(existingLower, enabled: true), existingLower);
      expect(
        applyBlockQuicRule(existingReversed, enabled: true),
        existingReversed,
      );
    });
  });

  group('applyLinuxTunOffloadDefaults', () {
    test('sets gso and default gso-max-size on Linux when unset or zero', () {
      final tunA = <String, dynamic>{'enable': true};
      applyLinuxTunOffloadDefaults(tunA, isLinux: true);
      expect(tunA['gso'], isTrue);
      expect(tunA['gso-max-size'], 65536);

      final tunB = <String, dynamic>{'enable': true, 'gso-max-size': 0};
      applyLinuxTunOffloadDefaults(tunB, isLinux: true);
      expect(tunB['gso'], isTrue);
      expect(tunB['gso-max-size'], 65536);
    });

    test('preserves explicit non-zero gso-max-size on Linux', () {
      final tun = <String, dynamic>{'enable': true, 'gso-max-size': 32768};
      applyLinuxTunOffloadDefaults(tun, isLinux: true);
      expect(tun['gso'], isTrue);
      expect(tun['gso-max-size'], 32768);
    });

    test('does nothing when not running on Linux', () {
      final tun = <String, dynamic>{'enable': true};
      applyLinuxTunOffloadDefaults(tun, isLinux: false);
      expect(tun.containsKey('gso'), isFalse);
      expect(tun.containsKey('gso-max-size'), isFalse);
    });
  });

  group('PatchClashConfig.blockQuic serialization', () {
    test('defaults blockQuic to true when absent in persisted JSON', () {
      final config = PatchClashConfig.fromJson(const {});
      expect(config.blockQuic, isTrue);
    });

    test('round-trips block-quic JSON field cleanly', () {
      const disabled = PatchClashConfig(blockQuic: false);
      final encoded = jsonDecode(jsonEncode(disabled)) as Map<String, dynamic>;
      expect(encoded['block-quic'], isFalse);

      final decoded = PatchClashConfig.fromJson(encoded);
      expect(decoded.blockQuic, isFalse);
    });
  });

  group('SystemAction desktop TUN and System Proxy coexistence', () {
    test('TUN and System Proxy can both stay enabled or toggle independently', () {
      if (!system.isDesktop) {
        return;
      }
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.listen(networkSettingProvider, (_, _) {});
      container.listen(patchClashConfigProvider, (_, _) {});

      container
          .read(networkSettingProvider.notifier)
          .update((state) => state.copyWith(systemProxy: true));
      expect(container.read(networkSettingProvider).systemProxy, isTrue);

      // Enabling TUN must keep System Proxy enabled.
      container.read(systemActionProvider.notifier).setTun(true);
      expect(container.read(patchClashConfigProvider).tun.enable, isTrue);
      expect(container.read(networkSettingProvider).systemProxy, isTrue);

      // Disabling System Proxy leaves TUN enabled.
      container.read(systemActionProvider.notifier).setSystemProxy(false);
      expect(container.read(networkSettingProvider).systemProxy, isFalse);
      expect(container.read(patchClashConfigProvider).tun.enable, isTrue);

      // Re-enabling System Proxy keeps TUN enabled.
      container.read(systemActionProvider.notifier).setSystemProxy(true);
      expect(container.read(networkSettingProvider).systemProxy, isTrue);
      expect(container.read(patchClashConfigProvider).tun.enable, isTrue);

      // Disabling TUN leaves System Proxy enabled.
      container.read(systemActionProvider.notifier).setTun(false);
      expect(container.read(patchClashConfigProvider).tun.enable, isFalse);
      expect(container.read(networkSettingProvider).systemProxy, isTrue);
    });
  });
}
