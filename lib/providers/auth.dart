import 'dart:async' show AsyncError, ParallelWaitError;

import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/models/models.dart';
import 'package:longyunvpn/state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' hide AsyncError;

import 'action.dart';
import 'app.dart';
import 'database.dart';
import 'premium.dart';
import 'state.dart';

enum AuthStatus { unknown, loggedOut, loggedIn }

class AuthState {
  final AuthStatus status;
  final String? email;
  final XboardUserInfo? userInfo;
  final XboardSubscribeInfo? subscribeInfo;
  final bool isLoading;
  final bool isOffline;
  final int? snapshotSavedAtMs;
  final String? error;

  const AuthState({
    this.status = AuthStatus.unknown,
    this.email,
    this.userInfo,
    this.subscribeInfo,
    this.isLoading = false,
    this.isOffline = false,
    this.snapshotSavedAtMs,
    this.error,
  });

  int? get _effectiveExpiredAt => subscribeInfo?.expiredAt ?? userInfo?.expiredAt;

  bool get isExpired {
    final expiredAt = _effectiveExpiredAt;
    if (expiredAt == null) return false;
    return expiredAt * 1000 <= DateTime.now().millisecondsSinceEpoch;
  }

  /// True when the account owns a non-expired paid/lifetime plan (even if
  /// monthly traffic is temporarily exhausted).
  bool get hasPaidPlan {
    final info = userInfo;
    if (info == null || info.planId == null) return false;
    final expiredAt = _effectiveExpiredAt;
    // A dated plan is authoritative either way: the panel set that date, so
    // trust it without second-guessing the allowance (some panels express
    // "unlimited" as a zero transfer_enable).
    if (expiredAt != null) {
      return expiredAt * 1000 > DateTime.now().millisecondsSinceEpoch;
    }
    // No expiry is ambiguous. It means a lifetime plan, but it is also the
    // state of an account that was assigned a plan id without ever paying for
    // it — starting checkout is enough to get one. Treating that as Premium
    // handed out access for free, and the subscription it then imported had no
    // nodes in it, which is why the server list came up empty. A genuine
    // lifetime plan carries a data allowance; an unpaid one does not.
    final total = subscribeInfo?.transferEnable ?? info.transferEnable;
    return total > 0;
  }

  /// True when the account has an unexpired plan with a finite traffic cap and
  /// all traffic has been consumed (`u + d >= transfer_enable`).
  bool get isTrafficExhausted {
    if (!hasPaidPlan) return false;
    final info = userInfo;
    if (info == null) return false;
    final total = subscribeInfo?.transferEnable ?? info.transferEnable;
    if (total <= 0) return false;
    final used = (subscribeInfo?.u ?? 0) + (subscribeInfo?.d ?? 0);
    return used >= total;
  }

  /// True when the account is currently eligible to use nodes: has a paid,
  /// unexpired plan AND remaining traffic quota (matching panel UserService).
  bool get hasActiveSubscription => hasPaidPlan && !isTrafficExhausted;

  String? get activeProfileUrl {
    if (status != AuthStatus.loggedIn || isOffline || !hasActiveSubscription) {
      return null;
    }
    final url = subscribeInfo?.subscribeUrl;
    return url == null || url.trim().isEmpty ? null : url;
  }

  AuthState copyWith({
    AuthStatus? status,
    String? email,
    XboardUserInfo? userInfo,
    XboardSubscribeInfo? subscribeInfo,
    bool? isLoading,
    bool? isOffline,
    int? snapshotSavedAtMs,
    String? error,
  }) {
    return AuthState(
      status: status ?? this.status,
      email: email ?? this.email,
      userInfo: userInfo ?? this.userInfo,
      subscribeInfo: subscribeInfo ?? this.subscribeInfo,
      isLoading: isLoading ?? this.isLoading,
      isOffline: isOffline ?? this.isOffline,
      snapshotSavedAtMs: snapshotSavedAtMs ?? this.snapshotSavedAtMs,
      error: error,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  int _sessionEpoch = 0;
  // Changes immediately on logout, before asynchronous storage cleanup.
  int get sessionEpoch => _sessionEpoch;
  bool _rememberSession = true;
  Future<void>? _logoutFuture;
  Future<void> _pendingSessionWrites = Future.value();

  // Finish previously accepted writes before clearing storage on logout.
  // A secure-store error is still reported to the originating caller.
  Future<T> _writeSession<T>(Future<T> Function() save) {
    final operation = _pendingSessionWrites.then((_) => save());
    _pendingSessionWrites = operation.then<void>((_) {}, onError: (Object _) {});
    return operation;
  }

  @override
  AuthState build() {
    xboardApi.onUnauthorized = _handleUnauthorized;
    ref.onDispose(() {
      _sessionEpoch++;
      if (xboardApi.onUnauthorized == _handleUnauthorized) {
        xboardApi.onUnauthorized = null;
      }
    });
    _restoreSession();
    return const AuthState(status: AuthStatus.unknown);
  }

  Future<void> _handleUnauthorized() async {
    if (state.status != AuthStatus.loggedIn) return;
    commonPrint.log(
      'account session rejected (401/403), signing out',
      logLevel: LogLevel.warning,
    );
    await logout();
  }

  static bool _isPanelSubscribeUrl(String url) {
    final uri = Uri.tryParse(url.trim());
    if (uri == null || uri.host.isEmpty) return false;
    final lowerHost = uri.host.toLowerCase();
    final lowerPath = uri.path.toLowerCase();
    if (!lowerPath.contains('/subscribe') && !lowerPath.startsWith('/s/')) {
      return false;
    }
    for (final raw in [...buildXboardBaseUrls(), xboardPanelUrl]) {
      final parsed = Uri.tryParse(raw.trim());
      if (parsed != null && parsed.host.toLowerCase() == lowerHost) {
        return true;
      }
    }
    return false;
  }

  Future<int> _saveSessionSnapshots(
    XboardUserInfo userInfo,
    XboardSubscribeInfo subscribeInfo,
  ) async {
    final savedAtMs = DateTime.now().millisecondsSinceEpoch;
    await _writeSession(() async {
      await (
        preferences.setXboardUserSnapshot(userInfo),
        preferences.setXboardSubscribeSnapshot(subscribeInfo),
        preferences.setXboardSnapshotSavedAtMs(savedAtMs),
      ).wait;
    });
    return savedAtMs;
  }

  Future<void> _restoreSession() async {
    final epoch = _sessionEpoch;
    final token = await preferences.getXboardToken();
    if (epoch != _sessionEpoch) return;
    if (token == null || token.isEmpty) {
      await preferences.clearXboardSessionSnapshots();
      if (epoch != _sessionEpoch) return;
      state = const AuthState(status: AuthStatus.loggedOut);
      return;
    }
    xboardApi.setToken(token);
    _rememberSession = true;
    // Restoring the session must survive a flaky or not-yet-ready network. On
    // a cold start (especially on mobile, or right after boot) the first call
    // often fails simply because connectivity isn't up yet, so retry briefly
    // before drawing any conclusion about the token.
    Object? lastError;
    for (var attempt = 0; attempt < 3; attempt++) {
      try {
        // Independent panel calls — fetch in parallel to halve cold-start
        // session-restore latency (the app is blocked on AuthStatus.unknown
        // until both return).
        final (userInfo, subscribeInfo) = await (
          xboardApi.getUserInfo(),
          xboardApi.getSubscribe(),
        ).wait;
        if (epoch != _sessionEpoch) return;
        final savedAtMs = await _saveSessionSnapshots(userInfo, subscribeInfo);
        if (epoch != _sessionEpoch) return;
        state = AuthState(
          status: AuthStatus.loggedIn,
          email: userInfo.email,
          userInfo: userInfo,
          subscribeInfo: subscribeInfo,
          isOffline: false,
          snapshotSavedAtMs: savedAtMs,
        );
        return;
      } catch (e) {
        if (epoch != _sessionEpoch) return;
        lastError = e;
        if (_isAuthFailure(e)) break; // token really is dead — stop retrying
        if (attempt < 2) {
          await Future.delayed(Duration(milliseconds: 400 * (attempt + 1)));
          if (epoch != _sessionEpoch) return;
        }
      }
    }

    // Only destroy the saved token when the panel actually rejected it. The old
    // code cleared it on *any* error, so one failed request — no connectivity
    // at launch, a timeout, a 5xx — silently logged the user out and forced
    // them to type their credentials again. Keeping the token means the next
    // launch (or refresh) restores the session by itself.
    if (_isAuthFailure(lastError)) {
      await preferences.clearXboardToken();
      await preferences.clearXboardSessionSnapshots();
      if (epoch != _sessionEpoch) return;
      xboardApi.setToken(null);
      state = const AuthState(status: AuthStatus.loggedOut);
      return;
    }

    final cachedUser = await preferences.getXboardUserSnapshot();
    final cachedSubscribe = await preferences.getXboardSubscribeSnapshot();
    final savedAtMs = await preferences.getXboardSnapshotSavedAtMs();
    if (epoch != _sessionEpoch) return;
    if (cachedUser != null || cachedSubscribe != null) {
      commonPrint.log(
        'session restore failed, using cached offline snapshot: $lastError',
        logLevel: LogLevel.warning,
      );
      state = AuthState(
        status: AuthStatus.loggedIn,
        email: cachedUser?.email,
        userInfo: cachedUser,
        subscribeInfo: cachedSubscribe,
        isOffline: true,
        snapshotSavedAtMs: savedAtMs,
        error: lastError?.toString(),
      );
      return;
    }

    commonPrint.log(
      'session restore failed, keeping token: $lastError',
      logLevel: LogLevel.warning,
    );
    state = const AuthState(status: AuthStatus.loggedOut);
  }

  /// True only when the panel answered and rejected the token (401/403), as
  /// opposed to the request never getting through.
  static bool _isAuthFailure(Object? error) {
    if (error == null) return false;
    if (error is XboardApiException) return error.isAuthFailure;
    if (error is AsyncError) return _isAuthFailure(error.error);
    if (error is ParallelWaitError) return _isAuthFailure(error.errors);
    if (error is Iterable) return error.any(_isAuthFailure);
    if (error case (final a, final b)) {
      return _isAuthFailure(a) || _isAuthFailure(b);
    }
    if (error case (final a, final b, final c)) {
      return _isAuthFailure(a) || _isAuthFailure(b) || _isAuthFailure(c);
    }
    return false;
  }

  /// Signs in. [remember] decides whether the session survives a restart.
  ///
  /// Install credentials only while the originating login is still current.
  /// A remembered account can restore its session on the next launch.
  Future<bool> login(
    String email,
    String password, {
    bool remember = true,
  }) async {
    if (_logoutFuture != null || state.isLoading) return false;
    final epoch = ++_sessionEpoch;
    state = state.copyWith(isLoading: true, error: null);
    var stage = 'Sign-in';
    final timer = Stopwatch()..start();
    try {
      final token = await xboardApi.authenticate(email, password);
      if (!ref.mounted || epoch != _sessionEpoch) return false;
      xboardApi.setToken(token);
      // Sequential here (not parallelized) so a failing panel call surfaces its
      // own XboardApiException message to the login UI rather than a wrapped
      // ParallelWaitError.
      stage = 'Account';
      final userInfo = await xboardApi.getUserInfo();
      if (epoch != _sessionEpoch) return false;
      stage = 'Subscription';
      final subscribeInfo = await xboardApi.getSubscribe();
      if (epoch != _sessionEpoch) return false;

      _rememberSession = remember;
      int? savedAtMs;
      if (remember) {
        await _writeSession(() => preferences.setXboardToken(token));
        if (!ref.mounted || epoch != _sessionEpoch) return false;
        savedAtMs = await _saveSessionSnapshots(userInfo, subscribeInfo);
      } else {
        // Clear rather than merely skip. Someone who was remembered before and
        // is now signing in with the box unchecked would otherwise keep a
        // stale token on disk, and the next launch would restore the session
        // they just asked not to keep.
        await preferences.clearXboardToken();
        await preferences.clearXboardSessionSnapshots();
      }
      if (epoch != _sessionEpoch) return false;
      state = AuthState(
        status: AuthStatus.loggedIn,
        email: userInfo.email,
        userInfo: userInfo,
        subscribeInfo: subscribeInfo,
        isLoading: false,
        isOffline: false,
        snapshotSavedAtMs: savedAtMs,
      );
      return true;
    } catch (e) {
      if (epoch == _sessionEpoch) {
        xboardApi.setToken(null);
        final reason = e is XboardApiException ? e.transportReason : null;
        final code = e is XboardApiException ? e.statusCode : null;
        commonPrint.log(
          'Account request [$stage] ${reason ?? code ?? "failed"} after ${timer.elapsedMilliseconds} ms',
          logLevel: LogLevel.warning,
        );
        state = state.copyWith(
          isLoading: false,
          error: reason == null ? e.toString() : '$stage — $reason. Please try again.',
        );
      }
      return false;
    }
  }

  Future<bool> register(
    String email,
    String password, {
    String? emailCode,
    String? inviteCode,
    String captchaField = 'recaptcha_data',
    String? captchaToken,
  }) async {
    if (_logoutFuture != null || state.isLoading) return false;
    final epoch = ++_sessionEpoch;
    state = state.copyWith(isLoading: true, error: null);
    try {
      await xboardApi.register(
        email,
        password,
        emailCode: emailCode,
        inviteCode: inviteCode,
        captchaField: captchaField,
        captchaToken: captchaToken,
      );
      if (!ref.mounted || epoch != _sessionEpoch) return false;
      state = state.copyWith(isLoading: false);
      return await login(email, password);
    } catch (e) {
      if (!ref.mounted || epoch != _sessionEpoch) return false;
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<void> logout() {
    final existing = _logoutFuture;
    if (existing != null) return existing;
    final future = _performLogout();
    _logoutFuture = future;
    future.whenComplete(() {
      if (identical(_logoutFuture, future)) {
        _logoutFuture = null;
      }
    });
    return future;
  }

  Future<void> _performLogout() async {
    _sessionEpoch++;
    _rememberSession = true;
    final subscribeUrl = state.subscribeInfo?.subscribeUrl;
    // Drop outstanding work before storage cleanup yields to network callbacks.
    xboardApi.setToken(null);
    if (ref.exists(coreActionProvider)) {
      ref.read(coreActionProvider.notifier).cancelReconnect();
    }
    ref.invalidate(premiumProvider);
    await _pendingSessionWrites;
    await preferences.clearXboardToken();
    await preferences.clearXboardSessionSnapshots();
    await preferences.clearSeenNoticeIds();

    try {
      if (ref.read(isStartProvider) || ref.read(isConnectingProvider)) {
        await ref.read(setupActionProvider.notifier).updateStatus(false);
      }
    } catch (_) {}

    if (globalState.isAttach || ref.exists(profilesProvider)) {
      try {
        final profilesAction = ref.read(profilesActionProvider.notifier);
        if (subscribeUrl != null && subscribeUrl.isNotEmpty) {
          await profilesAction.removeProfilesForUrl(subscribeUrl);
        }
        final remainingPanelUrls = ref
            .read(profilesProvider)
            .map((p) => p.url)
            .where((url) => url.isNotEmpty && _isPanelSubscribeUrl(url))
            .toSet()
            .toList();
        for (final url in remainingPanelUrls) {
          await profilesAction.removeProfilesForUrl(url);
        }
      } catch (_) {}
    }

    try {
      ref.read(groupsProvider.notifier).value = [];
    } catch (_) {}
    try {
      ref.read(delayDataSourceProvider.notifier).value = {};
    } catch (_) {}
    try {
      ref.read(requestsProvider.notifier).clear();
    } catch (_) {}
    try {
      ref.read(trafficsProvider.notifier).clear();
    } catch (_) {}
    try {
      ref.read(totalTrafficProvider.notifier).value = const Traffic();
    } catch (_) {}
    try {
      ref.invalidate(premiumProvider);
    } catch (_) {}
    try {
      ref.read(currentPageLabelProvider.notifier).toPage(PageLabel.dashboard);
    } catch (_) {}

    if (globalState.isAttach &&
        (system.isAndroid || system.isMacOS || system.isWindows)) {
      try {
        await CookieManager.instance().deleteAllCookies();
      } catch (_) {}
    }
    if (globalState.isAttach) {
      try {
        globalState.navigatorKey.currentState?.popUntil(
          (route) => route.isFirst,
        );
      } catch (_) {}
    }

    state = const AuthState(status: AuthStatus.loggedOut);
  }

  Future<bool> refresh() async {
    if (state.status != AuthStatus.loggedIn) return false;
    final epoch = _sessionEpoch;
    try {
      final (userInfo, subscribeInfo) = await (
        xboardApi.getUserInfo(),
        xboardApi.getSubscribe(),
      ).wait;
      if (epoch != _sessionEpoch || state.status != AuthStatus.loggedIn) {
        return false;
      }
      final savedAtMs = _rememberSession
          ? await _saveSessionSnapshots(userInfo, subscribeInfo)
          : state.snapshotSavedAtMs;
      if (epoch != _sessionEpoch || state.status != AuthStatus.loggedIn) {
        return false;
      }
      state = state.copyWith(
        email: userInfo.email,
        userInfo: userInfo,
        subscribeInfo: subscribeInfo,
        isOffline: false,
        snapshotSavedAtMs: savedAtMs,
        error: null,
      );
      return true;
    } catch (e) {
      if (epoch != _sessionEpoch) return false;
      if (_isAuthFailure(e)) {
        commonPrint.log(
          'account session rejected on refresh, signing out: $e',
          logLevel: LogLevel.warning,
        );
        await logout();
        return false;
      }
      // Non-fatal: keep the existing session/state, just note why a background
      // refresh didn't land.
      commonPrint.log('account refresh failed: $e');
      if (state.isOffline) {
        state = state.copyWith(error: e.toString());
      }
      return false;
    }
  }

  /// Regenerates the account's subscription URL on the panel and refreshes the
  /// local session so [AuthState.subscribeInfo] carries the new URL.
  ///
  /// Destructive account-wide — see [XboardApi.resetSubscribeUrl]. Returns the
  /// new URL so the caller can re-import the profile; throws on failure.
  Future<String> resetSubscribeUrl() async {
    final url = await xboardApi.resetSubscribeUrl();
    // Pull the panel's own view back down rather than trusting the returned
    // string alone, so plan/traffic stay consistent with the new credentials.
    await refresh();
    return url;
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
