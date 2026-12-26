import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:longyunvpn/core/controller.dart';
import 'package:longyunvpn/core/interface.dart';
import 'package:longyunvpn/providers/auth.dart';
import 'package:mocktail/mocktail.dart';
import 'package:longyunvpn/models/models.dart';
import 'package:longyunvpn/providers/action.dart';
import 'package:longyunvpn/providers/config.dart';
import 'package:longyunvpn/providers/database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/riverpod.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('Confirmed selections', () {
    late ProviderContainer container;
    late _SelectionCore core;
    late Profile profile;
    late ProxiesAction action;
    const first = ChangeProxyParams(groupName: 'GLOBAL', proxyName: 'first');
    const second = ChangeProxyParams(groupName: 'GLOBAL', proxyName: 'second');

    Future<bool> select(String name) => action.changeProxy(
      groupName: 'GLOBAL',
      proxyName: name,
      closeActiveConnections: false,
    );
    String? saved() =>
        container.read(profilesProvider).first.selectedMap['GLOBAL'];

    setUp(() {
      profile = Profile.normal(
        label: 'test',
        url: 'https://sub/a',
      ).copyWith(selectedMap: {'GLOBAL': 'original'});
      container = ProviderContainer(
        overrides: [
          currentProfileIdProvider.overrideWithBuild((_, _) => profile.id),
          profilesProvider.overrideWith(() => _TestProfiles([profile])),
        ],
      );
      core = _SelectionCore();
      CoreController.setTestInstance(CoreController.test(core));
      action = container.read(proxiesActionProvider.notifier);
    });
    tearDown(() {
      container.dispose();
      CoreController.resetInstance();
    });

    test('failed switch preserves the previous selection', () async {
      when(() => core.changeProxy(first)).thenAnswer((_) async => 'rejected');
      expect(await select('first'), isFalse);
      expect(saved(), 'original');
    });

    test('overlapping switches commit in acknowledgment order', () async {
      final pending = Completer<String>();
      when(() => core.changeProxy(first)).thenAnswer((_) => pending.future);
      when(() => core.changeProxy(second)).thenAnswer((_) async => 'rejected');
      final a = select('first');
      final b = select('second');
      await Future<void>.delayed(Duration.zero);
      expect(saved(), 'original');
      verifyNever(() => core.changeProxy(second));
      pending.complete('');
      expect(await a, isTrue);
      expect(await b, isFalse);
      expect(saved(), 'first');
    });

    test('late selection cannot overwrite a different profile', () async {
      final pending = Completer<String>();
      when(() => core.changeProxy(first)).thenAnswer((_) => pending.future);
      final a = select('first');
      await Future<void>.delayed(Duration.zero);
      container.read(currentProfileIdProvider.notifier).value = profile.id + 1;
      pending.complete('');
      expect(await a, isFalse);
      expect(saved(), 'original');
    });
  });

  for (final applied in [false, true]) {
    test(
      'manual refresh awaits background download and apply=$applied',
      () async {
        final profile = Profile.normal(label: 'test', url: 'https://sub/a');
        final refresh = _DelayedProfilesAction();
        final setup = _DelayedSetupAction();
        final container = ProviderContainer(
          overrides: [
            currentProfileIdProvider.overrideWithBuild((_, _) => profile.id),
            profilesProvider.overrideWith(() => _TestProfiles([profile])),
            profilesActionProvider.overrideWith(() => refresh),
            setupActionProvider.overrideWith(() => setup),
            authProvider.overrideWith(_EmptyAuth.new),
          ],
        );
        addTearDown(container.dispose);
        final action = container.read(profilesActionProvider.notifier);
        final background = action.updateProfile(profile);
        final manual = action.updateProfile(profile, applyImmediately: true);
        expect(identical(background, manual), isTrue);
        expect(refresh.count, 1);
        refresh.download.complete(profile);
        await Future<void>.delayed(Duration.zero);
        expect(setup.count, 1);
        final outcome = expectLater(
          manual,
          applied ? completes : throwsA(isA<String>()),
        );
        setup.applied.complete(applied);
        await outcome;
      },
    );
  }
  group('ProfilesAction', () {
    test('keeps edited profile data when remote update fails', () async {
      final original = Profile.normal(label: 'old label', url: 'bad-url');
      final edited = original.copyWith(
        label: 'new label',
        url: 'still-bad-url',
      );
      final container = ProviderContainer(
        overrides: [
          currentProfileIdProvider.overrideWithBuild((_, _) => null),
          profilesProvider.overrideWith(() => _TestProfiles([original])),
        ],
      );
      addTearDown(container.dispose);

      expect(
        container.read(profilesProvider).getProfile(original.id),
        original,
      );

      await expectLater(
        container.read(profilesActionProvider.notifier).updateProfile(edited),
        throwsA(anything),
      );

      final profile = container.read(profilesProvider).getProfile(original.id);
      expect(profile?.label, edited.label);
      expect(profile?.url, edited.url);
    });

    test('dedupe moves the selection off a duplicate it deletes', () {
      // The selected profile being the later copy of a URL is exactly the
      // case that used to leave the selection pointing at nothing.
      final first = Profile.normal(label: 'kept', url: 'https://sub/a');
      final dup = Profile.normal(label: 'dup', url: 'https://sub/a');
      final other = Profile.normal(label: 'other', url: 'https://sub/b');
      final container = ProviderContainer(
        overrides: [
          currentProfileIdProvider.overrideWithBuild((_, _) => dup.id),
          profilesProvider.overrideWith(
            () => _TestProfiles([first, dup, other]),
          ),
        ],
      );
      addTearDown(container.dispose);

      container.read(profilesActionProvider.notifier).dedupeProfiles();

      expect(container.read(profilesProvider).map((p) => p.id), [
        first.id,
        other.id,
      ]);
      expect(container.read(currentProfileIdProvider), first.id);
    });

    test('dedupe leaves an unaffected selection alone', () {
      final first = Profile.normal(label: 'kept', url: 'https://sub/a');
      final dup = Profile.normal(label: 'dup', url: 'https://sub/a');
      final other = Profile.normal(label: 'other', url: 'https://sub/b');
      final container = ProviderContainer(
        overrides: [
          currentProfileIdProvider.overrideWithBuild((_, _) => other.id),
          profilesProvider.overrideWith(
            () => _TestProfiles([first, dup, other]),
          ),
        ],
      );
      addTearDown(container.dispose);

      container.read(profilesActionProvider.notifier).dedupeProfiles();

      expect(container.read(currentProfileIdProvider), other.id);
      expect(container.read(profilesProvider), hasLength(2));
    });
  });
}

class _TestProfiles extends Profiles {
  final List<Profile> initial;

  _TestProfiles(this.initial);

  @override
  List<Profile> build() => initial;

  @override
  void put(Profile profile) {
    final next = List<Profile>.from(state);
    final index = next.indexWhere((item) => item.id == profile.id);
    if (index == -1) {
      next.add(profile);
    } else {
      next[index] = profile;
    }
    state = next;
  }

  @override
  void del(int id) {
    state = state.where((item) => item.id != id).toList();
  }
}

class _SelectionCore extends Mock implements CoreHandlerInterface {}

class _DelayedProfilesAction extends ProfilesAction {
  final download = Completer<Profile>();
  int count = 0;
  @override
  Future<Profile> downloadProfile(Profile profile) {
    count++;
    return download.future;
  }
}

class _DelayedSetupAction extends SetupAction {
  int count = 0;
  final applied = Completer<bool>();
  @override
  Future<bool> applyProfile({
    bool silence = false,
    bool force = false,
    VoidCallback? preloadInvoke,
  }) {
    count++;
    return applied.future;
  }
}

class _EmptyAuth extends AuthNotifier {
  @override
  AuthState build() => const AuthState();
}
