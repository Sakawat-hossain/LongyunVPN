import 'dart:async';

import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/providers/providers.dart';
import 'package:longyunvpn/state.dart';
import 'package:longyunvpn/views/account_center.dart';
import 'package:longyunvpn/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// Signs out the current account and clears its synced profile(s) from the device.
Future<void> signOutAndClearAccountProfiles(WidgetRef ref) async {
  final url = ref.read(authProvider).subscribeInfo?.subscribeUrl;
  if (url != null && url.isNotEmpty) {
    await ref.read(profilesActionProvider.notifier).removeProfilesForUrl(url);
  }
  ref.invalidate(premiumProvider);
  await ref.read(authProvider.notifier).logout();
}

/// Standalone Account page (reachable from the Profiles top-bar icon).
class AccountView extends ConsumerWidget {
  const AccountView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CommonScaffold(
      title: context.appLocalizations.account,
      actions: [
        IconButton(
          tooltip: context.appLocalizations.refresh,
          onPressed: () => ref.read(authProvider.notifier).refresh(),
          icon: const Icon(Icons.refresh),
        ),
      ],
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          32 + MobileFloatingNavScope.insetOf(context),
        ),
        child: const AccountSummary(),
      ),
    );
  }
}

/// The full account overview (plan, status, data, expiry, devices, balance,
/// services, reminders, actions, and account deletion) as an embeddable widget.
class AccountSummary extends ConsumerStatefulWidget {
  const AccountSummary({super.key});

  @override
  ConsumerState<AccountSummary> createState() => _AccountSummaryState();
}

class _AccountSummaryState extends ConsumerState<AccountSummary> {
  bool _resetting = false;
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    _countdownTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
    Future(() {
      if (!mounted) return;
      ref.read(authProvider.notifier).refresh();
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  static ({int days, int hours, int minutes}) _computeCountdownParts(
    int expiryMs,
    int nowMs,
  ) {
    final remainingMs = (expiryMs - nowMs).clamp(0, expiryMs);
    final totalMinutes = remainingMs ~/ 60000;
    final days = totalMinutes ~/ (60 * 24);
    final hours = (totalMinutes % (60 * 24)) ~/ 60;
    final minutes = totalMinutes % 60;
    return (days: days, hours: hours, minutes: minutes);
  }

  /// Regenerates the access key on the panel, then re-imports the profile here.
  Future<void> _handleResetSubscribeUrl() async {
    final l = context.appLocalizations;
    final confirmed = await globalState.showMessage(
      title: l.resetSubscribeUrl,
      message: TextSpan(text: l.resetSubscribeUrlTip),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _resetting = true);
    final oldUrl = ref.read(authProvider).subscribeInfo?.subscribeUrl;
    try {
      final url = await ref.read(authProvider.notifier).resetSubscribeUrl();
      if (!mounted) return;
      await ref
          .read(profilesActionProvider.notifier)
          .adoptAccountProfile(url, replacedUrl: oldUrl);
      if (mounted) globalState.showNotifier(l.resetSubscribeUrlSuccess);
    } catch (e) {
      if (e is XboardApiException && e.isAmbiguousWrite) {
        await ref.read(authProvider.notifier).refresh();
      }
      if (mounted) globalState.showNotifier(e.toString());
    } finally {
      if (mounted) setState(() => _resetting = false);
    }
  }

  Future<void> _handleLogout() async {
    final l = context.appLocalizations;
    final confirmed = await globalState.showMessage(
      title: l.logOut,
      message: TextSpan(text: l.logOutConfirm),
    );
    if (confirmed != true || !mounted) return;
    await signOutAndClearAccountProfiles(ref);
  }

  static String _fmtBytes(num bytes) {
    final gb = bytes / (1024 * 1024 * 1024);
    if (gb >= 1) return '${gb.toStringAsFixed(gb >= 100 ? 0 : 1)} GB';
    final mb = bytes / (1024 * 1024);
    return '${mb.toStringAsFixed(0)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isLight = theme.brightness == Brightness.light;
    final l = context.appLocalizations;
    final auth = ref.watch(authProvider);
    final isMobile = ref.watch(isMobileViewProvider);
    final user = auth.userInfo;
    if (auth.status != AuthStatus.loggedIn || user == null) {
      return const SizedBox.shrink();
    }

    final sub = auth.subscribeInfo;
    final paidPlan = auth.hasPaidPlan;
    final exhausted = auth.isTrafficExhausted;
    final expiredAt = sub?.expiredAt ?? user.expiredAt;
    final expiryMs = expiredAt != null ? expiredAt * 1000 : null;
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final expired = expiryMs != null && expiryMs <= nowMs;

    final (Color statusColor, String statusText) = switch (true) {
      _ when exhausted => (colors.error, l.statusTrafficExhausted),
      _ when !paidPlan || expired => (
        colors.error,
        expired ? l.statusExpired : l.statusInactive,
      ),
      _ => (const Color(0xFF16A34A), l.statusActive),
    };

    final planName = sub?.plan?['name']?.toString() ?? '—';
    final deviceLimit = sub?.effectiveDeviceLimit;
    final total = sub?.transferEnable ?? user.transferEnable;
    final used = (sub?.u ?? 0) + (sub?.d ?? 0);
    final remaining = (total - used).clamp(0, total);
    final hasTraffic = total > 0;
    final cardBg = isLight ? Colors.white : colors.surfaceContainerLow;
    final cardBorder = colors.outlineVariant.withValues(
      alpha: isLight ? 0.55 : 0.35,
    );
    final expiresValue = expiryMs != null
        ? DateFormat.yMMMd().format(
            DateTime.fromMillisecondsSinceEpoch(expiryMs),
          )
        : (paidPlan ? l.noExpiry : '—');
    final countdownParts = expiryMs != null
        ? _computeCountdownParts(expiryMs, nowMs)
        : null;
    final devicesValue = (deviceLimit != null || sub?.hasAccountDeviceLimit == true)
        ? (deviceLimit != null ? '$deviceLimit' : l.unlimited)
        : '—';

    final statusPill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: isLight ? 0.12 : 0.22),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: statusColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            statusText,
            style: theme.textTheme.labelMedium?.copyWith(
              color: statusColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Subscription Countdown Card
        _SubscriptionCountdownCard(
          backgroundColor: cardBg,
          borderColor: cardBorder,
          statusPill: statusPill,
          title: l.subscriptionCountdown,
          daysLabel: l.countdownDays,
          hoursLabel: l.countdownHours,
          minutesLabel: l.countdownMinutes,
          noExpiryLabel: l.noExpiry,
          hasLifetimeExpiry: expiryMs == null && paidPlan,
          parts: countdownParts,
          isMuted: !paidPlan || expired,
        ),
        const SizedBox(height: 12),

        if (auth.isOffline) ...[
          Card(
            elevation: 0,
            margin: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            color: colors.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Icon(
                    Icons.cloud_off_outlined,
                    size: 18,
                    color: colors.onSecondaryContainer,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      formatOfflineSnapshotLabel(l, auth.snapshotSavedAtMs),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSecondaryContainer,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => ref.read(authProvider.notifier).refresh(),
                    child: Text(l.refresh),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],

        // Data & Plan Card (Progress bar + 2x2 Metrics Grid)
        _AccountSectionCard(
          backgroundColor: cardBg,
          borderColor: cardBorder,
          radius: 20,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (hasTraffic) ...[
                Row(
                  children: [
                    Text(
                      l.dataLabel,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      l.amountLeft(_fmtBytes(remaining)),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: (used / total).clamp(0.0, 1.0).toDouble(),
                    minHeight: 8,
                    backgroundColor: colors.surfaceContainerHighest,
                    valueColor: AlwaysStoppedAnimation(statusColor),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l.usedOfTotal(_fmtBytes(used), _fmtBytes(total)),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 14),
                Divider(height: 1, color: cardBorder),
                const SizedBox(height: 14),
              ],
              Row(
                children: [
                  Expanded(
                    child: _MetricTile(
                      icon: Icons.workspace_premium_outlined,
                      tint: colors.primary,
                      label: l.planLabel,
                      value: planName,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MetricTile(
                      icon: Icons.event_outlined,
                      tint: const Color(0xFF2563EB),
                      label: l.expires,
                      value: expiresValue,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _MetricTile(
                      icon: Icons.devices_outlined,
                      tint: const Color(0xFF0D9488),
                      label: l.deviceLimit,
                      value: devicesValue,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MetricTile(
                      icon: Icons.account_balance_wallet_outlined,
                      tint: const Color(0xFFD97706),
                      label: l.balance,
                      value: '¥${(user.balance / 100).toStringAsFixed(2)}',
                    ),
                  ),
                ],
              ),
              if (user.commissionBalance > 0) ...[
                const SizedBox(height: 10),
                _MetricTile(
                  icon: Icons.payments_outlined,
                  tint: const Color(0xFF7C3AED),
                  label: l.commissionLabel,
                  value: '¥${(user.commissionBalance / 100).toStringAsFixed(2)}',
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 3. Account Profile Card
        _AccountSectionCard(
          backgroundColor: cardBg,
          borderColor: cardBorder,
          radius: 18,
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 23,
                backgroundColor: colors.primary.withValues(
                  alpha: isLight ? 0.12 : 0.22,
                ),
                child: Text(
                  user.email.isNotEmpty ? user.email[0].toUpperCase() : '?',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.email,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 14.5,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 5),
                    statusPill,
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 4. Primary Actions
        if (!isPlayStoreDistribution) ...[
          FilledButton.icon(
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            onPressed: () => ref
                .read(currentPageLabelProvider.notifier)
                .toPage(PageLabel.premium),
            icon: const Icon(Icons.bolt, size: 20),
            label: Text(paidPlan ? l.renewUpgrade : l.getAPlan),
          ),
          const SizedBox(height: 10),
        ],
        if (isMobile)
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: _resetting ? null : _handleResetSubscribeUrl,
                  icon: _resetting
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.key_rounded, size: 18),
                  label: Text(
                    l.resetSubscribeUrl,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: _handleLogout,
                  icon: const Icon(Icons.logout, size: 18),
                  label: Text(
                    l.logOut,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          )
        else
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: _resetting ? null : _handleResetSubscribeUrl,
                  icon: _resetting
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.key_rounded, size: 20),
                  label: Text(l.resetSubscribeUrl),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: _handleLogout,
                  icon: const Icon(Icons.logout, size: 20),
                  label: Text(l.logOut),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// Account management & security items (Active Sessions, Change Password,
/// Email Reminders, and Delete Account) rendered inside Settings.
class AccountSecuritySettingsCard extends ConsumerStatefulWidget {
  const AccountSecuritySettingsCard({super.key});

  @override
  ConsumerState<AccountSecuritySettingsCard> createState() =>
      _AccountSecuritySettingsCardState();
}

class _AccountSecuritySettingsCardState
    extends ConsumerState<AccountSecuritySettingsCard> {
  bool _deleting = false;

  Future<void> _updateReminder({bool? expire, bool? traffic}) async {
    try {
      await xboardApi.updateReminderPreferences(
        remindExpire: expire,
        remindTraffic: traffic,
      );
      await ref.read(authProvider.notifier).refresh();
      if (mounted) {
        globalState.showNotifier(context.appLocalizations.preferencesSaved);
      }
    } catch (e) {
      if (mounted) globalState.showNotifier(e.toString());
    }
  }

  Future<void> _handleDeleteAccount() async {
    if (_deleting) return;
    final l = context.appLocalizations;
    final email = ref.read(authProvider).userInfo?.email ?? '';
    final confirmed = await globalState.showCommonDialog<bool>(
      child: Builder(
        builder: (dialogContext) => CommonDialog(
          title: l.deleteAccountConfirmTitle,
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
                foregroundColor: Theme.of(dialogContext).colorScheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l.deleteAccount),
            ),
          ],
          child: Text(l.deleteAccountConfirmBody(email)),
        ),
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _deleting = true);
    try {
      await xboardApi.createTicket(
        subject: 'Account Deletion Request',
        level: 2,
        message:
            'User $email requested permanent account and data deletion from the LongyunVPN app at ${DateTime.now().toUtc().toIso8601String()}.',
      );
      if (!mounted) return;
      await signOutAndClearAccountProfiles(ref);
      await globalState.showCommonDialog<void>(
        child: Builder(
          builder: (dialogContext) => CommonDialog(
            title: l.deleteAccount,
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  globalState.openUrl(appAccountDeletionUrl);
                },
                child: Text(l.openWebDeletionPage),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(l.confirm),
              ),
            ],
            child: Text(l.deleteAccountSubmitted),
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      await globalState.showCommonDialog<void>(
        child: Builder(
          builder: (dialogContext) => CommonDialog(
            title: l.deleteAccount,
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(l.cancel),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  globalState.openUrl(appAccountDeletionUrl);
                },
                child: Text(l.openWebDeletionPage),
              ),
            ],
            child: Text(l.deleteAccountSubmitFailed),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isLight = theme.brightness == Brightness.light;
    final l = context.appLocalizations;
    final auth = ref.watch(authProvider);
    final user = auth.userInfo;
    if (auth.status != AuthStatus.loggedIn || user == null) {
      return const SizedBox.shrink();
    }

    final cardBg = isLight ? Colors.white : colors.surfaceContainerLow;
    final cardBorder = colors.outlineVariant.withValues(
      alpha: isLight ? 0.55 : 0.35,
    );

    return _AccountSectionCard(
      backgroundColor: cardBg,
      borderColor: cardBorder,
      radius: 18,
      child: Column(
        children: [
          ListTile(
            leading: const _AccountIconBadge(
              icon: Icons.devices_other_outlined,
              color: Color(0xFF2563EB),
            ),
            title: Text(l.activeSessions),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const ActiveSessionsView(),
              ),
            ),
          ),
          Divider(height: 0, color: cardBorder),
          ListTile(
            leading: const _AccountIconBadge(
              icon: Icons.lock_reset_outlined,
              color: Color(0xFF0D9488),
            ),
            title: Text(l.changePassword),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showChangePasswordDialog(context),
          ),
          Divider(height: 0, color: cardBorder),
          SwitchListTile(
            secondary: const _AccountIconBadge(
              icon: Icons.notifications_active_outlined,
              color: Color(0xFFD97706),
            ),
            title: Text(l.expiryEmailReminders),
            value: user.remindExpire != 0,
            onChanged: (v) => _updateReminder(expire: v),
          ),
          Divider(height: 0, color: cardBorder),
          SwitchListTile(
            secondary: const _AccountIconBadge(
              icon: Icons.data_usage_outlined,
              color: Color(0xFF7C3AED),
            ),
            title: Text(l.lowTrafficEmailReminders),
            value: user.remindTraffic != 0,
            onChanged: (v) => _updateReminder(traffic: v),
          ),
          Divider(height: 0, color: cardBorder),
          ListTile(
            enabled: !_deleting,
            leading: _AccountIconBadge(
              icon: Icons.delete_forever_outlined,
              color: colors.error,
            ),
            title: Text(
              l.deleteAccount,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              l.deleteAccountSubtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            trailing: _deleting
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(Icons.chevron_right, color: colors.error),
            onTap: _handleDeleteAccount,
          ),
        ],
      ),
    );
  }
}

class _AccountSectionCard extends StatelessWidget {
  final Widget child;
  final Color backgroundColor;
  final Color borderColor;
  final double radius;
  final EdgeInsetsGeometry? padding;

  const _AccountSectionCard({
    required this.child,
    required this.backgroundColor,
    required this.borderColor,
    this.radius = 18,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: padding != null ? Padding(padding: padding!, child: child) : child,
    );
  }
}

class _AccountIconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _AccountIconBadge({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.brightnessOf(context) == Brightness.light;
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: color.withValues(alpha: isLight ? 0.12 : 0.22),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 18, color: color),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final IconData icon;
  final Color tint;
  final String label;
  final String value;

  const _MetricTile({
    required this.icon,
    required this.tint,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isLight = theme.brightness == Brightness.light;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(
          alpha: isLight ? 0.45 : 0.35,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: tint),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}

class _SubscriptionCountdownCard extends StatelessWidget {
  final Color backgroundColor;
  final Color borderColor;
  final Widget statusPill;
  final String title;
  final String daysLabel;
  final String hoursLabel;
  final String minutesLabel;
  final String noExpiryLabel;
  final bool hasLifetimeExpiry;
  final ({int days, int hours, int minutes})? parts;
  final bool isMuted;

  const _SubscriptionCountdownCard({
    required this.backgroundColor,
    required this.borderColor,
    required this.statusPill,
    required this.title,
    required this.daysLabel,
    required this.hoursLabel,
    required this.minutesLabel,
    required this.noExpiryLabel,
    required this.hasLifetimeExpiry,
    required this.parts,
    required this.isMuted,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isLight = theme.brightness == Brightness.light;
    final days = (parts?.days ?? 0).toString().padLeft(2, '0');
    final hours = (parts?.hours ?? 0).toString().padLeft(2, '0');
    final minutes = (parts?.minutes ?? 0).toString().padLeft(2, '0');
    final separatorStyle = theme.textTheme.titleLarge?.copyWith(
      color: colors.onSurfaceVariant.withValues(alpha: 0.55),
      fontWeight: FontWeight.w700,
    );

    return _AccountSectionCard(
      backgroundColor: backgroundColor,
      borderColor: borderColor,
      radius: 20,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _AccountIconBadge(
                icon: Icons.timer_outlined,
                color: colors.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              statusPill,
            ],
          ),
          const SizedBox(height: 14),
          if (hasLifetimeExpiry)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest.withValues(
                  alpha: isLight ? 0.50 : 0.38,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.all_inclusive_rounded,
                    size: 22,
                    color: colors.primary,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      noExpiryLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            Row(
              children: [
                Expanded(
                  child: _CountdownUnitTile(
                    value: days,
                    label: daysLabel,
                    muted: isMuted,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(':', style: separatorStyle),
                ),
                Expanded(
                  child: _CountdownUnitTile(
                    value: hours,
                    label: hoursLabel,
                    muted: isMuted,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(':', style: separatorStyle),
                ),
                Expanded(
                  child: _CountdownUnitTile(
                    value: minutes,
                    label: minutesLabel,
                    muted: isMuted,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _CountdownUnitTile extends StatelessWidget {
  final String value;
  final String label;
  final bool muted;

  const _CountdownUnitTile({
    required this.value,
    required this.label,
    required this.muted,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isLight = theme.brightness == Brightness.light;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(
          alpha: isLight ? 0.50 : 0.38,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
                color: muted ? colors.onSurfaceVariant : colors.onSurface,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}
