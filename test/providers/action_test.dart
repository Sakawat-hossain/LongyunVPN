import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show SizedBox;
import 'package:flutter_riverpod/flutter_riverpod.dart'
    show UncontrolledProviderScope;
import 'package:longyunvpn/manager/core_manager.dart';
import 'package:longyunvpn/common/xboard.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/providers/app.dart';
import 'package:longyunvpn/providers/login_sync.dart';
import 'package:longyunvpn/providers/state.dart';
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
  group('Android login profile sync', () {
    const url = 'https://example.invalid/sub';
    final saved = Profile.normal(label: 'Saved', url: url);
    final manual = Profile.normal(label: 'Manual');
    late _LoginAuth auth;
    late _LoginDownloads downloads;
    late _DelayedSetupAction setup;
    late ProviderContainer container;

    AuthState account({
      bool paid = true,
      bool offline = false,
      String link = url,
      int used = 0,
    }) => AuthState(
      status: AuthStatus.loggedIn,
      isOffline: offline,
      userInfo: XboardUserInfo(
        email: 'demo@example.invalid',
        balance: 0,
        transferEnable: 100,
        planId: paid ? 1 : null,
      ),
      subscribeInfo: XboardSubscribeInfo(
        subscribeUrl: link,
        transferEnable: 100,
        d: used,
      ),
    );

    void start({
      List<Profile> profiles = const [],
      int? selected,
      bool ready = true,
      AuthState? restored,
    }) {
      auth = _LoginAuth(restored);
      downloads = _LoginDownloads();
      setup = _DelayedSetupAction()..applied.complete(true);
      container = ProviderContainer(
        overrides: [
          currentProfileIdProvider.overrideWithBuild((_, _) => selected),
          profilesProvider.overrideWith(() => _TestProfiles(profiles)),
          profilesActionProvider.overrideWith(() => downloads),
          coreProfileReloadKeyProvider.overrideWith((_) => 0),
          setupActionProvider.overrideWith(() => setup),
          authProvider.overrideWith(() => auth),
          initProvider.overrideWithBuild((_, _) => ready),
          coreStatusProvider.overrideWithBuild(
            (_, _) => ready ? CoreStatus.connected : CoreStatus.disconnected,
          ),
        ],
      );
      addTearDown(container.dispose);
      container.listen(currentProfileIdProvider, (_, _) {});
      container.listen(isStartProvider, (_, _) {});
      container.listen(loginSyncProvider, (_, _) {});
    }

    testWidgets(
      'new login waits for startup, imports once without connecting',
      (tester) async {
        start(ready: false);
        final core = _SelectionCore();
        when(() => core.stopLog()).thenAnswer((_) async {});
        CoreController.setTestInstance(CoreController.test(core));
        addTearDown(CoreController.resetInstance);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const CoreManager(child: SizedBox()),
          ),
        );
        auth.emit(account());
        await tester.pump();
        expect(downloads.count, 0);
        container.read(initProvider.notifier).value = true;
        await tester.pump();
        expect(downloads.count, 0);
        container.read(coreStatusProvider.notifier).value =
            CoreStatus.connected;
        await tester.pump();
        expect(downloads.count, 1);
        downloads.done.complete();
        await tester.pump(const Duration(milliseconds: 10));
        await tester.pump(const Duration(milliseconds: 10));
        expect(setup.count, 1);
        final profile = container.read(profilesProvider).single;
        expect(profile.url, url);
        expect(container.read(currentProfileIdProvider), profile.id);
        expect(container.read(isStartProvider), isFalse);
        auth.emit(account(used: 10));
        await tester.pump();
        expect(downloads.count, 1);
      },
    );

    testWidgets(
      'saved URL still downloads and reapplies nodes, preserving choices',
      (tester) async {
        start(profiles: [saved], selected: saved.id);
        auth.emit(account());
        await tester.pump();
        final edited = saved.copyWith(selectedMap: {'GLOBAL': 'chosen'});
        container.read(profilesProvider.notifier).put(edited);
        downloads.done.complete();
        await tester.pump();
        expect(setup.count, 1);
        expect(
          container.read(profilesProvider).single.selectedMap,
          edited.selectedMap,
        );
        expect(
          container.read(profilesProvider).single.lastUpdateDate,
          isNotNull,
        );
      },
    );

    testWidgets(
      'missing plan or URL is rechecked once and late activation loads the nodes',
      (tester) async {
        start();
        auth.emit(account(paid: false, link: ''));
        await tester.pump(const Duration(seconds: 2));
        expect(auth.rechecks, 1);
        expect(downloads.count, 0);
        auth.emit(account(link: ''));
        await tester.pump();
        expect(downloads.count, 0);
        auth.emit(account());
        downloads.done.complete();
        await tester.pump(const Duration(seconds: 5));
        expect(downloads.count, 1);
        expect(auth.rechecks, 1);
        expect(container.read(profilesProvider).single.url, url);
      },
    );

    testWidgets(
      'offline and exhausted accounts do not download until eligible',
      (tester) async {
        start();
        auth.emit(account(offline: true));
        await tester.pump();
        auth.emit(account(used: 100));
        await tester.pump();
        expect(downloads.count, 0);
        auth.emit(account());
        downloads.done.complete();
        await tester.pump();
        expect(downloads.count, 1);
      },
    );

    testWidgets(
      'restore respects an unrelated profile, fresh login selects its own',
      (tester) async {
        start(
          profiles: [saved, manual],
          selected: manual.id,
          restored: account(),
        );
        await tester.pump();
        expect(downloads.count, 0);
        auth.emit(const AuthState(status: AuthStatus.loggedOut));
        auth.emit(account());
        downloads.done.complete();
        await tester.pump();
        expect(container.read(currentProfileIdProvider), saved.id);
        expect(container.read(profilesProvider), hasLength(2));
      },
    );

    for (final change in ['logout', 'switch', 'replace URL', 'session ended']) {
      testWidgets('drops a late account download after $change', (
        tester,
      ) async {
        start(profiles: [manual]);
        auth.emit(account());
        await tester.pump();
        expect(downloads.count, 1);
        switch (change) {
          case 'logout':
            auth.emit(const AuthState(status: AuthStatus.loggedOut));
          case 'switch':
            container.read(currentProfileIdProvider.notifier).value = manual.id;
          case 'replace URL':
            auth.emit(account(link: 'https://example.invalid/new'));
          case 'session ended':
            auth.generation++;
        }
        downloads.done.complete();
        await tester.pump();
        expect(downloads.maySave, isFalse);
        expect(container.read(profilesProvider), [manual]);
        expect(setup.count, 0);
      });
    }
    testWidgets(
      'temporary network failure retries once without duplicate nodes',
      (tester) async {
        start();
        downloads.failOnce = true;
        auth.emit(account());
        await tester.pump();
        expect(downloads.count, 1);
        downloads.done.complete();
        await tester.pump(const Duration(seconds: 1));
        expect(downloads.count, 2);
        expect(container.read(profilesProvider).single.url, url);
      },
    );
  });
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
  Future<Profile> downloadProfile(Profile profile, {bool Function()? canSave}) {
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

class _LoginAuth extends AuthNotifier {
  _LoginAuth(this.initial);
  final AuthState? initial;
  int rechecks = 0;
  int generation = 0;
  @override
  int get sessionEpoch => generation;
  @override
  AuthState build() => initial ?? const AuthState(status: AuthStatus.loggedOut);
  void emit(AuthState next) => state = next;
  @override
  Future<bool> refresh() async {
    rechecks++;
    return true;
  }
}

class _LoginDownloads extends ProfilesAction {
  final done = Completer<void>();
  int count = 0;
  bool maySave = false;
  bool failOnce = false;
  @override
  Future<Profile> downloadProfile(
    Profile profile, {
    bool Function()? canSave,
  }) async {
    count++;
    if (failOnce && count == 1) throw StateError('offline');
    await done.future;
    maySave = canSave?.call() ?? true;
    return profile.copyWith(lastUpdateDate: DateTime.now());
  }
}
