import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/models/models.dart';
import 'package:longyunvpn/providers/config.dart';
import 'package:longyunvpn/providers/state.dart';
import 'package:mocktail/mocktail.dart' show Mock, when;
import 'package:riverpod/riverpod.dart';

class _TestSystem extends Mock implements System {}

void main() {
  test('fresh Android keeps TUN on without the extra HTTP proxy', () {
    final android = _TestSystem();
    when(() => android.isAndroid).thenReturn(true);
    final config = Config.realFromJson(null, platform: android);
    expect(config.vpnProps, const VpnProps(systemProxy: false));
    expect(config.networkProps, const NetworkProps());
    expect(config.patchClashConfig, defaultClashConfig);
  });

  test('Android upgrades preserve both proxy choices and older defaults', () {
    final android = _TestSystem();
    when(() => android.isAndroid).thenReturn(true);
    for (final enabled in [true, false]) {
      final config = Config.realFromJson(
        null,
        platform: android,
      ).copyWith.vpnProps(systemProxy: enabled, enable: false);
      final saved = jsonDecode(jsonEncode(config)) as Map<String, dynamic>;
      final loaded = Config.realFromJson(saved, platform: android);
      expect(loaded.vpnProps, config.vpnProps);
      saved['vpnProps'].remove('systemProxy');
      expect(
        Config.realFromJson(saved, platform: android).vpnProps.systemProxy,
        isTrue,
      );
      saved.remove('vpnProps');
      expect(
        Config.realFromJson(saved, platform: android).vpnProps,
        defaultVpnProps,
      );
    }
  });

  test(
    'desktop first launch keeps the existing proxy and routing defaults',
    () {
      for (final windows in [true, false]) {
        final desktop = _TestSystem();
        when(() => desktop.isAndroid).thenReturn(false);
        when(() => desktop.isWindows).thenReturn(windows);
        final config = Config.realFromJson(null, platform: desktop);
        expect(config.networkProps.systemProxy, isTrue);
        expect(config.vpnProps, defaultVpnProps);
        expect(config.patchClashConfig.tun.strictRoute, windows);
      }
    },
  );

  for (final play in [false, true]) {
    test('Android preserves proxy-only mode and switching back (Play = $play)', () {
      debugPlayStoreDistributionOverride = play;
      addTearDown(() => debugPlayStoreDistributionOverride = null);
      for (final tun in [false, true]) {
        final config = const Config(themeProps: defaultThemeProps)
            .copyWith.vpnProps(enable: tun);
        final container = ProviderContainer(overrides: [
          ...buildConfigOverrides(config),
          currentProfileProvider.overrideWith((_) => null),
        ]);
        addTearDown(container.dispose);
        expect(container.read(vpnSettingProvider).enable, tun);
        expect(container.read(sharedStateProvider).vpnOptions?.enable, tun);
      }
    });

    test('Android proxy is optional and persists (Play = $play)', () {
      final android = _TestSystem();
      when(() => android.isAndroid).thenReturn(true);
      debugPlayStoreDistributionOverride = play;
      addTearDown(() => debugPlayStoreDistributionOverride = null);
      final initial = Config.realFromJson(null, platform: android);
      final container = ProviderContainer(
        overrides: buildConfigOverrides(initial),
      );
      addTearDown(container.dispose);
      expect(container.read(vpnSettingProvider).systemProxy, isFalse);
      expect(container.read(vpnSettingProvider).enable, isTrue);
      for (final enabled in [true, false]) {
        container
            .read(vpnSettingProvider.notifier)
            .update((s) => s.copyWith(systemProxy: enabled));
        final saved =
            jsonDecode(jsonEncode(container.read(configProvider)))
                as Map<String, dynamic>;
        final restored = Config.realFromJson(saved, platform: android);
        expect(restored.vpnProps.systemProxy, enabled);
        expect(restored.vpnProps.enable, isTrue);
      }
    });
  }
}
