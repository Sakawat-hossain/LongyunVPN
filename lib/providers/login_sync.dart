import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/enum/enum.dart';

import 'providers.dart';

/// Android sign-in may finish before the VPN engine or the profile database.
/// Only react to access becoming usable, never to ordinary usage counter updates.
final loginSyncProvider = Provider.autoDispose<void>((ref) {
  Timer? recheck;
  ref.onDispose(() => recheck?.cancel());
  var pending = false;
  var freshLogin = false;
  var epoch = -1;

  void runIfReady() {
    if (!pending ||
        !ref.read(initProvider) ||
        ref.read(coreStatusProvider) != CoreStatus.connected) {
      return;
    }
    pending = false;
    final session = epoch;
    final fresh = freshLogin;
    freshLogin = false;
    // A restored session may already be signed in during the first build.
    scheduleMicrotask(() async {
      if (!ref.mounted ||
          session != ref.read(authProvider.notifier).sessionEpoch) {
        return;
      }
      if (ref.read(premiumProvider).isSyncingAccess) return;
      try {
        await ref
            .read(profilesActionProvider.notifier)
            .syncLoginProfile(freshLogin: fresh);
      } catch (_) {
        // Never put credential-bearing subscription URLs in logs.
        commonPrint.log(
          'Login profile sync failed',
          logLevel: LogLevel.warning,
        );
      }
    });
  }

  ref.listen(initProvider, (_, _) => runIfReady());
  ref.listen(coreStatusProvider, (_, _) => runIfReady());
  ref.listen(authProvider, (previous, next) {
    if (next.status != AuthStatus.loggedIn) {
      recheck?.cancel();
      pending = freshLogin = false;
      return;
    }
    final signedIn = previous?.status != AuthStatus.loggedIn;
    if (signedIn) {
      epoch = ref.read(authProvider.notifier).sessionEpoch;
      freshLogin = previous?.status == AuthStatus.loggedOut;
    }
    if (next.activeProfileUrl == null) {
      pending = false;
      // Some accounts get their plan or URL just after the login response.
      // Allow one delayed recheck, without polling expired or exhausted plans.
      if (signedIn &&
          !next.isOffline &&
          !next.isExpired &&
          !next.isTrafficExhausted) {
        recheck?.cancel();
        recheck = Timer(const Duration(seconds: 2), () {
          if (!ref.mounted ||
              ref.read(authProvider.notifier).sessionEpoch != epoch) {
            return;
          }
          if (ref.read(authProvider).activeProfileUrl == null &&
              !ref.read(premiumProvider).isSyncingAccess) {
            unawaited(ref.read(authProvider.notifier).refresh());
          }
        });
      }
      return;
    }
    recheck?.cancel();
    if (previous?.activeProfileUrl != null) return;
    if (ref.read(premiumProvider).isSyncingAccess) {
      freshLogin = false;
      return;
    }
    pending = true;
    runIfReady();
  }, fireImmediately: true);
});
