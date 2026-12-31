import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/providers/login_sync.dart';
import 'package:longyunvpn/providers/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'home.dart';
import 'login.dart';
import 'reset_password.dart';
import 'signup.dart';

class AuthGate extends ConsumerStatefulWidget {
  const AuthGate({super.key});

  @override
  ConsumerState<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends ConsumerState<AuthGate> {
  /// Which of the three signed-out forms is showing. Swapped with local
  /// state rather than Navigator routes for the reason below.
  _AuthForm _form = _AuthForm.login;
  bool _pendingProfileAdoption = false;

  @override
  void initState() {
    super.initState();
    Future(() {
      if (!mounted) return;
      ref.read(profilesActionProvider.notifier).dedupeProfiles();
    });
  }

  void _handleLoggedInTransition(AuthState next) {
    ref.read(premiumProvider.notifier).restorePendingOrder();
    ref.read(premiumProvider.notifier).loadOrders();
    if (next.hasPaidPlan) {
      // Android handles both immediate and delayed activation in loginSyncProvider.
      if (system.isAndroid) return;
      if (!ref.read(initProvider)) {
        _pendingProfileAdoption = true;
        return;
      }
      _pendingProfileAdoption = false;
      // Active/paid plan: ensure the subscription profile exists, then leave
      // the user on the normal Home/dashboard. Only import when it's missing so
      // returning users aren't yanked to the Profiles tab every launch
      // (existing profiles auto-update on their own schedule).
      final subscribeUrl = next.subscribeInfo?.subscribeUrl;
      if (subscribeUrl != null && subscribeUrl.isNotEmpty) {
        final exists = ref
            .read(profilesProvider)
            .any((p) => p.url == subscribeUrl);
        if (!exists) {
          // Adopt, not just import: a profile left selected from another
          // account would otherwise stay the one in use.
          ref
              .read(profilesActionProvider.notifier)
              .adoptAccountProfile(subscribeUrl)
              .then((_) {
                if (!mounted) return;
                ref
                    .read(currentPageLabelProvider.notifier)
                    .toPage(PageLabel.dashboard);
              });
        }
      }
    } else {
      _pendingProfileAdoption = false;
      final hasLocalProfiles = ref.read(profilesProvider).isNotEmpty;
      if (next.isOffline && (next.userInfo == null || hasLocalProfiles)) {
        return;
      }
      // No active plan (new or expired): route straight to Premium so the
      // user can buy a package. Don't force this on users with a plan.
      ref.read(currentPageLabelProvider.notifier).toPage(PageLabel.premium);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    if (system.isAndroid) ref.watch(loginSyncProvider);

    ref.listen(authProvider, (previous, next) {
      if (next.status == AuthStatus.loggedOut) {
        _pendingProfileAdoption = false;
        return;
      }
      if (next.status == AuthStatus.loggedIn &&
          previous?.status != AuthStatus.loggedIn) {
        _handleLoggedInTransition(next);
      }
    });

    ref.listen(initProvider, (previous, next) {
      if (next && previous != true && _pendingProfileAdoption) {
        final currentAuth = ref.read(authProvider);
        if (currentAuth.status == AuthStatus.loggedIn) {
          _handleLoggedInTransition(currentAuth);
        }
      }
    });

    ref.listen(isStartProvider, (previous, next) {
      if (next && previous != true && ref.read(authProvider).isOffline) {
        ref.read(authProvider.notifier).refresh();
      }
    });

    switch (authState.status) {
      case AuthStatus.unknown:
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      case AuthStatus.loggedOut:
        // Login/SignUp are swapped here via local state rather than
        // Navigator push/pop, since this widget already swaps in HomePage
        // reactively when authState flips to loggedIn — pushing a Navigator
        // route for SignUp would race with that swap on the same route
        // stack and could leave the engine mid-transition (observed as a
        // black screen on Windows).
        return switch (_form) {
          _AuthForm.signUp => SignUpPage(
            onBack: () => setState(() => _form = _AuthForm.login),
          ),
          _AuthForm.resetPassword => ResetPasswordPage(
            onBack: () => setState(() => _form = _AuthForm.login),
          ),
          _AuthForm.login => LoginPage(
            onSignUp: () => setState(() => _form = _AuthForm.signUp),
            onForgotPassword: () =>
                setState(() => _form = _AuthForm.resetPassword),
          ),
        };
      case AuthStatus.loggedIn:
        return Material(
          color: context.colorScheme.surface,
          child: Column(
            children: [
              if (authState.isOffline)
                _OfflineSessionBanner(
                  snapshotSavedAtMs: authState.snapshotSavedAtMs,
                  onRetry: () => ref.read(authProvider.notifier).refresh(),
                ),
              const Expanded(child: HomePage()),
            ],
          ),
        );
    }
  }
}

class _OfflineSessionBanner extends StatelessWidget {
  final int? snapshotSavedAtMs;
  final VoidCallback onRetry;

  const _OfflineSessionBanner({this.snapshotSavedAtMs, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final l = context.appLocalizations;
    return Material(
      color: colorScheme.secondaryContainer,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(
            children: [
              Icon(
                Icons.cloud_off_outlined,
                size: 18,
                color: colorScheme.onSecondaryContainer,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  formatOfflineSnapshotLabel(l, snapshotSavedAtMs),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSecondaryContainer,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  minimumSize: const Size(0, 32),
                ),
                onPressed: onRetry,
                child: Text(l.refresh),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The forms available before sign-in.
enum _AuthForm { login, signUp, resetPassword }
