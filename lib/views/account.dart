import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/providers/providers.dart';
import 'package:longyunvpn/state.dart';
import 'package:longyunvpn/views/account_center.dart';
import 'package:longyunvpn/views/in_app_browser.dart';
import 'package:longyunvpn/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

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
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: AccountSummary(),
      ),
    );
  }
}

/// The full account overview (plan, status, data, expiry, devices, balance,
/// Renew / Log out) as an embeddable widget — used both by [AccountView] and
/// inline on the Profiles page. Refreshes account info from the panel when
/// shown; renders nothing when logged out.
class AccountSummary extends ConsumerStatefulWidget {
  const AccountSummary({super.key});

  @override
  ConsumerState<AccountSummary> createState() => _AccountSummaryState();
}

class _AccountSummaryState extends ConsumerState<AccountSummary> {
  bool _resetting = false;
  bool _openingSso = false;
  XboardAccountStat? _stat;

  @override
  void initState() {
    super.initState();
    Future(() {
      if (!mounted) return;
      ref.read(authProvider.notifier).refresh();
      _loadStat();
    });
  }

  Future<void> _loadStat() async {
    try {
      final stat = await xboardApi.getAccountStat();
      if (mounted) setState(() => _stat = stat);
    } catch (_) {}
  }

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

  Future<void> _openWebPanelSso() async {
    if (_openingSso) return;
    setState(() => _openingSso = true);
    try {
      final url = await xboardApi.getQuickLoginUrl();
      if (!mounted) return;
      await openInApp(context, url: url, title: appBrandName);
    } catch (e) {
      if (e is XboardApiException && e.isAmbiguousWrite) {
        await ref.read(authProvider.notifier).refresh();
      }
      if (mounted) globalState.showNotifier(e.toString());
    } finally {
      if (mounted) setState(() => _openingSso = false);
    }
  }

  /// Regenerates the subscription URL on the panel, then re-imports it here.
  ///
  /// Confirmed first, because the panel also regenerates the account uuid — and
  /// that uuid is the credential every node authenticates with, so this device
  /// is only repaired by the re-import below; any *other* device keeps the old
  /// credentials and stops connecting until it re-imports too.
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
      // Re-import, switch to it, and drop the old one, whose credentials the
      // reset has just revoked - so this device keeps working.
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

  /// Signing out takes the account's subscription with it. Left behind, it
  /// stayed selected and kept working, so on a shared computer the next person
  /// to sign in - even one with no plan at all - was connecting on this
  /// account's plan. Signing back in re-imports it.
  Future<void> _handleLogout() async {
    final url = ref.read(authProvider).subscribeInfo?.subscribeUrl;
    if (url != null && url.isNotEmpty) {
      await ref.read(profilesActionProvider.notifier).removeProfilesForUrl(url);
    }
    // Pending order and order history belong to this account too.
    ref.invalidate(premiumProvider);
    await ref.read(authProvider.notifier).logout();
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
    final l = context.appLocalizations;
    final auth = ref.watch(authProvider);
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
    final daysLeft = expiryMs != null
        ? ((expiryMs - nowMs) / 86400000).ceil()
        : null;

    final (Color statusColor, String statusText) = switch (true) {
      _ when exhausted => (theme.colorScheme.error, l.statusTrafficExhausted),
      _ when !paidPlan || expired => (
        theme.colorScheme.error,
        expired ? l.statusExpired : l.statusInactive,
      ),
      _ => (Colors.green, l.statusActive),
    };

    final planName = sub?.plan?['name']?.toString() ?? '—';
    final deviceLimit = sub?.effectiveDeviceLimit;
    final total = sub?.transferEnable ?? user.transferEnable;
    final used = (sub?.u ?? 0) + (sub?.d ?? 0);
    final remaining = (total - used).clamp(0, total);
    final hasTraffic = total > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header
        Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Text(
                user.email.isNotEmpty ? user.email[0].toUpperCase() : '?',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: theme.colorScheme.onPrimaryContainer,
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
                    style: theme.textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      statusText,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        if (auth.isOffline) ...[
          Card(
            elevation: 0,
            margin: EdgeInsets.zero,
            color: theme.colorScheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  Icon(
                    Icons.cloud_off_outlined,
                    size: 18,
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      formatOfflineSnapshotLabel(l, auth.snapshotSavedAtMs),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSecondaryContainer,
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

        // Data usage
        if (hasTraffic) ...[
          Card(
            elevation: 0,
            margin: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.dataLabel, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: (used / total).clamp(0.0, 1.0).toDouble(),
                      minHeight: 10,
                      backgroundColor:
                          theme.colorScheme.surfaceContainerHighest,
                      valueColor: AlwaysStoppedAnimation(statusColor),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        l.usedOfTotal(_fmtBytes(used), _fmtBytes(total)),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        l.amountLeft(_fmtBytes(remaining)),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: statusColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],

        // Details
        _InfoTile(
          icon: Icons.workspace_premium,
          label: l.planLabel,
          value: planName,
        ),
        _InfoTile(
          icon: Icons.event,
          label: l.expires,
          value: expiryMs != null
              ? '${DateFormat.yMMMd().format(DateTime.fromMillisecondsSinceEpoch(expiryMs))}'
                    '${daysLeft != null && !expired ? '  ·  ${l.nDaysLeft(daysLeft)}' : ''}'
              : (paidPlan ? l.noExpiry : '—'),
        ),
        if (deviceLimit != null || sub?.hasAccountDeviceLimit == true)
          _InfoTile(
            icon: Icons.devices,
            label: l.deviceLimit,
            value: deviceLimit != null ? '$deviceLimit' : l.unlimited,
          ),
        _InfoTile(
          icon: Icons.account_balance_wallet,
          label: l.balance,
          value: '¥${(user.balance / 100).toStringAsFixed(2)}',
        ),
        if (user.commissionBalance > 0)
          _InfoTile(
            icon: Icons.payments_outlined,
            label: l.commissionLabel,
            value: '¥${(user.commissionBalance / 100).toStringAsFixed(2)}',
          ),
        const SizedBox(height: 12),

        // Account Services
        Card(
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.campaign_outlined),
                title: Text(l.announcements),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showNoticesSheet(context),
              ),
              const Divider(height: 0),
              ListTile(
                leading: const Icon(Icons.card_giftcard_outlined),
                title: const Text('Gift Card / Redeem'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const GiftCardView(),
                  ),
                ),
              ),
              const Divider(height: 0),
              ListTile(
                leading: const Icon(Icons.support_agent_outlined),
                title: const Text('Support Tickets'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if ((_stat?.openTickets ?? 0) > 0)
                      Badge(label: Text('${_stat!.openTickets}')),
                    const SizedBox(width: 4),
                    const Icon(Icons.chevron_right),
                  ],
                ),
                onTap: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const TicketsView(),
                    ),
                  );
                  if (mounted) _loadStat();
                },
              ),
              const Divider(height: 0),
              ListTile(
                leading: const Icon(Icons.group_add_outlined),
                title: const Text('Invite & Earn'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const InviteHubView(),
                  ),
                ),
              ),
              const Divider(height: 0),
              ListTile(
                leading: const Icon(Icons.devices_other_outlined),
                title: const Text('Active Sessions'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ActiveSessionsView(),
                  ),
                ),
              ),
              const Divider(height: 0),
              ListTile(
                leading: const Icon(Icons.lock_reset_outlined),
                title: const Text('Change Password'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showChangePasswordDialog(context),
              ),
              const Divider(height: 0),
              ListTile(
                leading: const Icon(Icons.open_in_browser_outlined),
                title: const Text('Web Panel (1-Click Login)'),
                trailing: _openingSso
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.chevron_right),
                onTap: _openWebPanelSso,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Reminder preferences
        Card(
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('Expiry email reminders'),
                value: user.remindExpire != 0,
                onChanged: (v) => _updateReminder(expire: v),
              ),
              const Divider(height: 0),
              SwitchListTile(
                title: const Text('Low-traffic email reminders'),
                value: user.remindTraffic != 0,
                onChanged: (v) => _updateReminder(traffic: v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Actions
        FilledButton.icon(
          onPressed: () => ref
              .read(currentPageLabelProvider.notifier)
              .toPage(PageLabel.premium),
          icon: const Icon(Icons.bolt, size: 20),
          label: Text(paidPlan ? l.renewUpgrade : l.getAPlan),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _resetting ? null : _handleResetSubscribeUrl,
          icon: _resetting
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.link_off, size: 20),
          label: Text(l.resetSubscribeUrl),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _handleLogout,
          icon: const Icon(Icons.logout, size: 20),
          label: Text(l.logOut),
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Fixed proportions rather than label + Spacer + value. With a Spacer each
    // row's value began wherever its own label happened to end, so the values
    // never lined up down the page, and an unconstrained label overflowed
    // instead of eliding once translated — German and Russian labels are
    // markedly longer than the English ones these widths were eyeballed on.
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            // Keeps the icon on the first text line when the value wraps.
            padding: const EdgeInsets.only(top: 1),
            child: Icon(
              icon,
              size: 20,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 4,
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 5,
            child: Text(
              value,
              textAlign: TextAlign.right,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
