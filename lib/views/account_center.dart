import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/providers/providers.dart';
import 'package:longyunvpn/state.dart';
import 'package:longyunvpn/widgets/widgets.dart';

String _formatCurrencyFen(num fen) {
  final yuan = fen / 100;
  return '¥${yuan.toStringAsFixed(yuan == yuan.roundToDouble() ? 0 : 2)}';
}

String _formatUnixTimestamp(int seconds) {
  if (seconds <= 0) return '—';
  final dt = DateTime.fromMillisecondsSinceEpoch(seconds * 1000);
  return DateFormat('yyyy-MM-dd HH:mm').format(dt);
}

/// Strips basic HTML markup from Xboard notice/knowledge bodies for readable
/// native rendering without executing untrusted markup.
String stripNoticeHtml(String raw) {
  return raw
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'</(p|div|li|h[1-6])>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'<[^>]+>'), '')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll(RegExp(r'\n{3,}'), '\n\n')
      .trim();
}

Future<void> showNoticesSheet(
  BuildContext context, {
  VoidCallback? onNoticesRead,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _NoticesBottomSheet(onNoticesRead: onNoticesRead),
  );
}

class _NoticesBottomSheet extends StatefulWidget {
  final VoidCallback? onNoticesRead;

  const _NoticesBottomSheet({this.onNoticesRead});

  @override
  State<_NoticesBottomSheet> createState() => _NoticesBottomSheetState();
}

class _NoticesBottomSheetState extends State<_NoticesBottomSheet> {
  late Future<List<XboardNotice>> _future = _fetchAndMarkSeen();

  Future<List<XboardNotice>> _fetchAndMarkSeen() async {
    final notices = await xboardApi.getNotices();
    if (notices.isNotEmpty) {
      await preferences.markNoticesSeen(notices.map((n) => n.id));
    }
    widget.onNoticesRead?.call();
    return notices;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.65,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      builder: (_, scrollController) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
              child: Row(
                children: [
                  const Icon(Icons.campaign_outlined),
                  const SizedBox(width: 10),
                  Text('Announcements', style: theme.textTheme.titleMedium),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const Divider(height: 0),
            Expanded(
              child: FutureBuilder<List<XboardNotice>>(
                future: _future,
                builder: (_, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snap.hasError) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(snap.error.toString()),
                          const SizedBox(height: 12),
                          FilledButton.tonal(
                            onPressed: () => setState(() {
                              _future = _fetchAndMarkSeen();
                            }),
                            child: Text(context.appLocalizations.retry),
                          ),
                        ],
                      ),
                    );
                  }
                  final notices = snap.data ?? const [];
                  if (notices.isEmpty) {
                    return const Center(child: Text('No announcements yet.'));
                  }
                  return ListView.separated(
                    controller: scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: notices.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, index) {
                      final n = notices[index];
                      return Card(
                        elevation: 0,
                        margin: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: theme.colorScheme.outlineVariant,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                n.title,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _formatUnixTimestamp(
                                  n.updatedAt > 0 ? n.updatedAt : n.createdAt,
                                ),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              if (n.content.isNotEmpty) ...[
                                const SizedBox(height: 10),
                                SelectableText(
                                  stripNoticeHtml(n.content),
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

Future<void> showChangePasswordDialog(BuildContext context) async {
  await globalState.showCommonDialog(child: const _ChangePasswordDialog());
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog();

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _oldController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _oldController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final oldPwd = _oldController.text;
    final newPwd = _newController.text;
    final confirmPwd = _confirmController.text;
    if (oldPwd.isEmpty || newPwd.length < 8) {
      setState(() => _error = 'New password must be at least 8 characters.');
      return;
    }
    if (newPwd != confirmPwd) {
      setState(() => _error = 'New passwords do not match.');
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await xboardApi.changePassword(
        oldPassword: oldPwd,
        newPassword: newPwd,
      );
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      globalState.showNotifier('Password updated.');
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    return CommonDialog(
      title: 'Change Password',
      actions: [
        TextButton(
          onPressed: _submitting
              ? null
              : () => Navigator.of(context, rootNavigator: true).pop(),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: _submitting ? null : _submit,
          child: _submitting
              ? const SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l.confirm),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _oldController,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Current password',
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _newController,
            obscureText: true,
            decoration: InputDecoration(
              labelText: l.newPassword,
              border: const OutlineInputBorder(),
              isDense: true,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _confirmController,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Confirm new password',
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              _error!,
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Gift Card preview, redemption, and usage history screen (`1C.4`).
class GiftCardView extends ConsumerStatefulWidget {
  const GiftCardView({super.key});

  @override
  ConsumerState<GiftCardView> createState() => _GiftCardViewState();
}

class _GiftCardViewState extends ConsumerState<GiftCardView> {
  final _codeController = TextEditingController();
  XboardGiftCardCheck? _preview;
  List<XboardGiftCardUsage> _history = const [];
  bool _loadingHistory = true;
  bool _checking = false;
  bool _redeeming = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    try {
      final rows = await xboardApi.getGiftCardHistory();
      if (!mounted) return;
      setState(() {
        _history = rows;
        _loadingHistory = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingHistory = false);
    }
  }

  Future<void> _check() async {
    final code = _codeController.text.trim();
    if (code.isEmpty) return;
    setState(() {
      _checking = true;
      _error = null;
      _preview = null;
    });
    try {
      final res = await xboardApi.checkGiftCard(code);
      if (!mounted) return;
      setState(() {
        _preview = res;
        _checking = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _checking = false;
      });
    }
  }

  Future<void> _redeem() async {
    if (_redeeming) return;
    final code = _codeController.text.trim();
    if (code.isEmpty) return;
    setState(() {
      _redeeming = true;
      _error = null;
    });
    final beforeUrl = ref.read(authProvider).subscribeInfo?.subscribeUrl;
    try {
      final msg = await xboardApi.redeemGiftCard(code);
      await ref.read(authProvider.notifier).refresh();
      if (!mounted) return;
      final afterAuth = ref.read(authProvider);
      final afterUrl = afterAuth.subscribeInfo?.subscribeUrl;
      if (afterAuth.hasActiveSubscription &&
          afterUrl != null &&
          afterUrl.isNotEmpty) {
        final profilesAction = ref.read(profilesActionProvider.notifier);
        final existing = ref
            .read(profilesProvider)
            .where((p) => p.url == afterUrl)
            .firstOrNull;
        if (existing == null || afterUrl != beforeUrl) {
          await profilesAction.adoptAccountProfile(
            afterUrl,
            replacedUrl: beforeUrl,
          );
        } else {
          await profilesAction.updateProfile(existing, showLoading: true);
        }
      }
      if (!mounted) return;
      globalState.showNotifier(msg);
      _codeController.clear();
      setState(() {
        _preview = null;
        _redeeming = false;
      });
      await _loadHistory();
    } catch (e) {
      if (e is XboardApiException && e.isAmbiguousWrite) {
        await ref.read(authProvider.notifier).refresh();
        await _loadHistory();
      }
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _redeeming = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return CommonScaffold(
      title: 'Gift Card',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _codeController,
            decoration: const InputDecoration(
              labelText: 'Gift card code',
              prefixIcon: Icon(Icons.card_giftcard),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _checking || _redeeming ? null : _check,
                  child: _checking
                      ? const SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Preview Rewards'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: _checking || _redeeming ? null : _redeem,
                  child: _redeeming
                      ? const SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Redeem'),
                ),
              ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(
              _error!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ],
          if (_preview != null) ...[
            const SizedBox(height: 14),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _preview!.templateName.isEmpty
                          ? 'Gift Card'
                          : _preview!.templateName,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (_preview!.templateTypeName.isNotEmpty)
                      Text(
                        _preview!.templateTypeName,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    const SizedBox(height: 8),
                    for (final e in _preview!.rewardPreview.entries)
                      Text('${e.key}: ${e.value}'),
                    if (!_preview!.canRedeem && _preview!.reason != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _preview!.reason!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
          Text('Redemption History', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          if (_loadingHistory)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(),
              ),
            )
          else if (_history.isEmpty)
            const Text('No gift card redemptions yet.')
          else
            for (final item in _history)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.redeem),
                title: Text(
                  item.templateName.isEmpty ? item.code : item.templateName,
                ),
                subtitle: Text(
                  '${item.code}${item.createdAt != null ? '  ·  ${item.createdAt}' : ''}',
                ),
                trailing: Text(item.templateTypeName),
              ),
        ],
      ),
    );
  }
}

/// Active account sessions list with per-session remote sign-out (`1C.5`).
class ActiveSessionsView extends StatefulWidget {
  const ActiveSessionsView({super.key});

  @override
  State<ActiveSessionsView> createState() => _ActiveSessionsViewState();
}

class _ActiveSessionsViewState extends State<ActiveSessionsView> {
  List<XboardActiveSession> _sessions = const [];
  final Set<String> _revokingIds = {};
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await xboardApi.getActiveSessions();
      if (!mounted) return;
      setState(() {
        _sessions = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _revoke(XboardActiveSession session) async {
    if (_revokingIds.contains(session.id)) return;
    setState(() => _revokingIds.add(session.id));
    try {
      await xboardApi.removeActiveSession(session.id);
      if (!mounted) return;
      globalState.showNotifier('Session revoked');
      await _load();
    } catch (e) {
      if (mounted) globalState.showNotifier(e.toString());
    } finally {
      if (mounted) setState(() => _revokingIds.remove(session.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return CommonScaffold(
      title: 'Active Sessions',
      actions: [
        IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
      ],
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text(_error!))
          : _sessions.isEmpty
          ? const Center(child: Text('No active sessions found.'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _sessions.length,
              separatorBuilder: (_, _) => const Divider(height: 0),
              itemBuilder: (_, index) {
                final s = _sessions[index];
                final meta = [
                  if (s.lastUsedAt != null) 'Last active: ${s.lastUsedAt}',
                  if (s.createdAt != null) 'Created: ${s.createdAt}',
                ].join('\n');
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.devices),
                  title: Text('Session #${s.id}'),
                  subtitle: Text(meta.isEmpty ? s.name : meta),
                  trailing: IconButton(
                    tooltip: 'Revoke session',
                    icon: _revokingIds.contains(s.id)
                        ? const SizedBox.square(
                            dimension: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            Icons.logout,
                            color: Theme.of(context).colorScheme.error,
                          ),
                    onPressed: _revokingIds.contains(s.id)
                        ? null
                        : () => _revoke(s),
                  ),
                );
              },
            ),
    );
  }
}

enum _TicketFilter { all, open, closed }

/// Support tickets list and inline same-page ticket composer (`1C.6`).
class TicketsView extends ConsumerStatefulWidget {
  final Future<List<XboardTicket>> Function()? loadTickets;
  final Future<void> Function({
    required String subject,
    required int level,
    required String message,
  })? createTicket;

  const TicketsView({
    super.key,
    this.loadTickets,
    this.createTicket,
  });

  @override
  ConsumerState<TicketsView> createState() => _TicketsViewState();
}

class _TicketsViewState extends ConsumerState<TicketsView> {
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  List<XboardTicket> _tickets = const [];
  _TicketFilter _filter = _TicketFilter.all;
  int _level = 1;
  bool _loading = true;
  bool _sending = false;
  String? _error;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final loader = widget.loadTickets ?? xboardApi.getTickets;
      final list = await loader();
      if (!mounted) return;
      setState(() {
        _tickets = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  static String _priorityLabel(int level) => switch (level) {
    0 => 'Low',
    2 => 'High',
    _ => 'Medium',
  };

  List<XboardTicket> get _filteredTickets => switch (_filter) {
    _TicketFilter.all => _tickets,
    _TicketFilter.open => _tickets.where((t) => !t.isClosed).toList(),
    _TicketFilter.closed => _tickets.where((t) => t.isClosed).toList(),
  };

  Future<void> _submit() async {
    if (_sending) return;
    final subject = _subjectController.text.trim();
    final msg = _messageController.text.trim();
    if (subject.isEmpty || msg.isEmpty) {
      setState(() => _submitError = 'Subject and message are required.');
      return;
    }
    setState(() {
      _sending = true;
      _submitError = null;
    });
    try {
      final creator = widget.createTicket ?? xboardApi.createTicket;
      await creator(subject: subject, level: _level, message: msg);
      if (!mounted) return;
      _subjectController.clear();
      _messageController.clear();
      setState(() {
        _level = 1;
        _sending = false;
      });
      globalState.showNotifier('Ticket submitted');
      await _load();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _submitError = e.toString();
      });
    }
  }

  Widget _buildPriorityPill({
    required BuildContext context,
    required int value,
    required String label,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isLight = theme.brightness == Brightness.light;
    final selected = _level == value;
    final bg = selected
        ? colors.primary.withValues(alpha: isLight ? 0.12 : 0.22)
        : (isLight ? const Color(0xFFF3F5F8) : colors.surfaceContainerHigh);
    final border = selected
        ? colors.primary
        : colors.outlineVariant.withValues(alpha: isLight ? 0.50 : 0.35);
    final fg = selected ? colors.primary : colors.onSurfaceVariant;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: _sending ? null : () => setState(() => _level = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected) ...[
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: colors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: fg,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterPill({
    required BuildContext context,
    required _TicketFilter value,
    required String label,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isLight = theme.brightness == Brightness.light;
    final selected = _filter == value;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: () => setState(() => _filter = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
          decoration: BoxDecoration(
            color: selected
                ? colors.primary
                : (isLight ? Colors.white : colors.surfaceContainerLow),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected
                  ? colors.primary
                  : colors.outlineVariant.withValues(
                      alpha: isLight ? 0.50 : 0.32,
                    ),
            ),
          ),
          child: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: selected ? colors.onPrimary : colors.onSurfaceVariant,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration({
    required BuildContext context,
    required String hintText,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isLight = theme.brightness == Brightness.light;
    final borderSide = BorderSide(
      color: colors.outlineVariant.withValues(alpha: isLight ? 0.55 : 0.38),
    );
    return InputDecoration(
      hintText: hintText,
      filled: true,
      fillColor: isLight
          ? const Color(0xFFF6F8FB)
          : colors.surfaceContainerLowest,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: borderSide,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: borderSide,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: colors.primary, width: 1.4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isLight = theme.brightness == Brightness.light;
    final cardBg = isLight ? Colors.white : colors.surfaceContainerLow;
    final cardBorder = colors.outlineVariant.withValues(
      alpha: isLight ? 0.50 : 0.32,
    );
    final visibleTickets = _filteredTickets;

    return CommonScaffold(
      title: 'Support Tickets',
      actions: [
        IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
      ],
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            24 + MobileFloatingNavScope.insetOf(context),
          ),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 860),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Inline New Support Ticket Composer Card
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: cardBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: colors.primary.withValues(
                                    alpha: isLight ? 0.12 : 0.20,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.headset_mic_outlined,
                                  size: 20,
                                  color: colors.primary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'New Support Ticket',
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Send us a message and track replies below.',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: colors.onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _subjectController,
                            enabled: !_sending,
                            textInputAction: TextInputAction.next,
                            decoration: _fieldDecoration(
                              context: context,
                              hintText: 'Subject',
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(right: 4),
                                child: Text(
                                  'Priority',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              _buildPriorityPill(
                                context: context,
                                value: 0,
                                label: 'Low',
                              ),
                              _buildPriorityPill(
                                context: context,
                                value: 1,
                                label: 'Medium',
                              ),
                              _buildPriorityPill(
                                context: context,
                                value: 2,
                                label: 'High',
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _messageController,
                            enabled: !_sending,
                            minLines: 4,
                            maxLines: 6,
                            decoration: _fieldDecoration(
                              context: context,
                              hintText: 'Describe your issue...',
                            ),
                          ),
                          if (_submitError != null) ...[
                            const SizedBox(height: 10),
                            Text(
                              _submitError!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.error,
                              ),
                            ),
                          ],
                          const SizedBox(height: 14),
                          Align(
                            alignment: Alignment.centerRight,
                            child: FilledButton.icon(
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                              onPressed: _sending ? null : _submit,
                              icon: _sending
                                  ? SizedBox.square(
                                      dimension: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: colors.onPrimary,
                                      ),
                                    )
                                  : const Icon(Icons.send_rounded, size: 17),
                              label: const Text('Submit Ticket'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),

                    // Same-page Your Tickets section header + filter pills
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 10,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Your Tickets',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: colors.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '${_tickets.length}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _buildFilterPill(
                              context: context,
                              value: _TicketFilter.all,
                              label: 'All',
                            ),
                            _buildFilterPill(
                              context: context,
                              value: _TicketFilter.open,
                              label: 'Open',
                            ),
                            _buildFilterPill(
                              context: context,
                              value: _TicketFilter.closed,
                              label: 'Closed',
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Tickets List / State Cards
                    if (_loading && _tickets.isEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: cardBorder),
                        ),
                        child: const Center(child: CircularProgressIndicator()),
                      )
                    else if (_error != null)
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: cardBorder),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _error!,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colors.error,
                              ),
                            ),
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              onPressed: _load,
                              icon: const Icon(Icons.refresh, size: 18),
                              label: const Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    else if (visibleTickets.isEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 30,
                        ),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: cardBorder),
                        ),
                        child: Center(
                          child: Text(
                            _tickets.isEmpty
                                ? 'No support tickets yet.'
                                : 'No matching tickets.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      )
                    else
                      for (var i = 0; i < visibleTickets.length; i++) ...[
                        if (i > 0) const SizedBox(height: 8),
                        _TicketRowCard(
                          ticket: visibleTickets[i],
                          priorityLabel: _priorityLabel(
                            visibleTickets[i].level,
                          ),
                          cardBg: cardBg,
                          cardBorder: cardBorder,
                          onTap: () async {
                            await Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => _TicketDetailView(
                                  ticketId: visibleTickets[i].id,
                                ),
                              ),
                            );
                            if (mounted) _load();
                          },
                        ),
                      ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TicketRowCard extends StatelessWidget {
  final XboardTicket ticket;
  final String priorityLabel;
  final Color cardBg;
  final Color cardBorder;
  final VoidCallback onTap;

  const _TicketRowCard({
    required this.ticket,
    required this.priorityLabel,
    required this.cardBg,
    required this.cardBorder,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isLight = theme.brightness == Brightness.light;
    final isOpen = !ticket.isClosed;
    const openGreen = Color(0xFF16A34A);

    return Material(
      color: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      ticket.subject,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${_formatUnixTimestamp(ticket.updatedAt)} · $priorityLabel',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isOpen
                      ? openGreen.withValues(alpha: isLight ? 0.12 : 0.22)
                      : colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isOpen) ...[
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: openGreen,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                    ],
                    Text(
                      isOpen ? 'Open' : 'Closed',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: isOpen ? openGreen : colors.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: colors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TicketDetailView extends StatefulWidget {
  final int ticketId;

  const _TicketDetailView({required this.ticketId});

  @override
  State<_TicketDetailView> createState() => _TicketDetailViewState();
}

class _TicketDetailViewState extends State<_TicketDetailView> {
  XboardTicket? _ticket;
  final _replyController = TextEditingController();
  bool _loading = true;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final t = await xboardApi.getTicketDetail(widget.ticketId);
      if (!mounted) return;
      setState(() {
        _ticket = t;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _reply() async {
    final text = _replyController.text.trim();
    if (text.isEmpty) return;
    setState(() => _sending = true);
    try {
      await xboardApi.replyTicket(id: widget.ticketId, message: text);
      _replyController.clear();
      await _load();
    } catch (e) {
      if (mounted) globalState.showNotifier(e.toString());
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _closeTicket() async {
    try {
      await xboardApi.closeTicket(widget.ticketId);
      await _load();
    } catch (e) {
      if (mounted) globalState.showNotifier(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = _ticket;
    return CommonScaffold(
      title: t?.subject ?? 'Ticket #${widget.ticketId}',
      actions: [
        if (t != null && !t.isClosed)
          TextButton(
            onPressed: _closeTicket,
            child: const Text('Close'),
          ),
      ],
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text(_error!))
          : t == null
          ? const SizedBox.shrink()
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: t.messages.length,
                    itemBuilder: (_, index) {
                      final m = t.messages[index];
                      return Align(
                        alignment: m.isMe
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          constraints: const BoxConstraints(maxWidth: 420),
                          decoration: BoxDecoration(
                            color: m.isMe
                                ? theme.colorScheme.primaryContainer
                                : theme.colorScheme.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SelectableText(m.message),
                              const SizedBox(height: 4),
                              Text(
                                _formatUnixTimestamp(m.createdAt),
                                style: theme.textTheme.labelSmall,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                if (!t.isClosed)
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _replyController,
                              decoration: const InputDecoration(
                                hintText: 'Write a reply...',
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton.filled(
                            onPressed: _sending ? null : _reply,
                            icon: const Icon(Icons.send),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

/// Invite & Earn referral hub with invite link generation & commission transfer (`1C.8`).
class InviteHubView extends ConsumerStatefulWidget {
  const InviteHubView({super.key});

  @override
  ConsumerState<InviteHubView> createState() => _InviteHubViewState();
}

class _InviteHubViewState extends ConsumerState<InviteHubView> {
  XboardInviteSummary? _summary;
  List<XboardCommissionLog> _logs = const [];
  bool _loading = true;
  bool _generating = false;
  bool _transferring = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await (
        xboardApi.getInviteSummary(),
        xboardApi.getInviteDetails(),
      ).wait;
      if (!mounted) return;
      setState(() {
        _summary = results.$1;
        _logs = results.$2;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _generateCode() async {
    if (_generating) return;
    setState(() => _generating = true);
    try {
      await xboardApi.createInviteCode();
      await _load();
    } catch (e) {
      if (e is XboardApiException && e.isAmbiguousWrite) {
        await _load();
      }
      if (mounted) globalState.showNotifier(e.toString());
    } finally {
      if (mounted) setState(() => _generating = false);
    }
  }

  Future<void> _transferToBalance() async {
    if (_transferring) return;
    final available = _summary?.availableCommissionFen ?? 0;
    if (available <= 0) {
      globalState.showNotifier('No commission balance available to transfer.');
      return;
    }
    final amountYuan = await globalState.showCommonDialog<double>(
      child: _TransferCommissionDialog(availableFen: available),
    );
    if (amountYuan == null ||
        !amountYuan.isFinite ||
        amountYuan <= 0 ||
        !mounted) {
      return;
    }
    final fen = (amountYuan * 100).round();
    if (fen <= 0 || fen > available) {
      globalState.showNotifier('Enter a valid amount within available balance.');
      return;
    }
    setState(() => _transferring = true);
    try {
      await xboardApi.transferCommission(fen);
      await ref.read(authProvider.notifier).refresh();
      await _load();
      if (mounted) globalState.showNotifier('Transferred to account balance.');
    } catch (e) {
      if (e is XboardApiException && e.isAmbiguousWrite) {
        await ref.read(authProvider.notifier).refresh();
        await _load();
      }
      if (mounted) globalState.showNotifier(e.toString());
    } finally {
      if (mounted) setState(() => _transferring = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final summary = _summary;
    return CommonScaffold(
      title: 'Invite & Earn',
      actions: [
        IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
      ],
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text(_error!))
          : summary == null
          ? const SizedBox.shrink()
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(color: theme.colorScheme.outlineVariant),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Commission Rate: ${summary.commissionRate}%',
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: 8),
                        Text('Invited Users: ${summary.registeredCount}'),
                        Text(
                          'Available Commission: ${_formatCurrencyFen(summary.availableCommissionFen)}',
                        ),
                        Text(
                          'Pending: ${_formatCurrencyFen(summary.pendingCommissionFen)}  ·  Total Earned: ${_formatCurrencyFen(summary.validCommissionFen)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            FilledButton.tonalIcon(
                              onPressed: _generating ? null : _generateCode,
                              icon: _generating
                                  ? const SizedBox.square(
                                      dimension: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.add_link),
                              label: const Text('Generate Invite Code'),
                            ),
                            OutlinedButton.icon(
                              onPressed:
                                  !_transferring &&
                                      summary.availableCommissionFen > 0
                                  ? _transferToBalance
                                  : null,
                              icon: _transferring
                                  ? const SizedBox.square(
                                      dimension: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.swap_horiz),
                              label: const Text('Transfer to Balance'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Invite Codes', style: theme.textTheme.titleSmall),
                const SizedBox(height: 6),
                if (summary.codes.isEmpty)
                  const Text('No invite codes yet. Tap Generate Invite Code.')
                else
                  for (final c in summary.codes)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.qr_code),
                      title: Text(c.code),
                      subtitle: Text('Clicks: ${c.pv}'),
                      trailing: IconButton(
                        tooltip: context.appLocalizations.copy,
                        icon: const Icon(Icons.copy),
                        onPressed: () {
                          final inviteUrl =
                              '$xboardPanelUrl#/register?code=${c.code}';
                          Clipboard.setData(ClipboardData(text: inviteUrl));
                          globalState.showNotifier(
                            context.appLocalizations.copySuccess,
                          );
                        },
                      ),
                    ),
                const SizedBox(height: 16),
                Text('Commission History', style: theme.textTheme.titleSmall),
                const SizedBox(height: 6),
                if (_logs.isEmpty)
                  const Text('No commission records yet.')
                else
                  for (final log in _logs)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        '+${_formatCurrencyFen(log.getAmount)} from ${log.tradeNo}',
                      ),
                      subtitle: Text(_formatUnixTimestamp(log.createdAt)),
                    ),
              ],
            ),
    );
  }
}

class _TransferCommissionDialog extends StatefulWidget {
  final int availableFen;

  const _TransferCommissionDialog({required this.availableFen});

  @override
  State<_TransferCommissionDialog> createState() =>
      _TransferCommissionDialogState();
}

class _TransferCommissionDialogState extends State<_TransferCommissionDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: (widget.availableFen / 100).toStringAsFixed(2),
  );
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _confirm() {
    final parsed = double.tryParse(_controller.text.trim());
    if (parsed == null || !parsed.isFinite || parsed <= 0) {
      setState(() => _error = 'Enter a valid amount greater than 0.');
      return;
    }
    final fen = (parsed * 100).round();
    if (fen <= 0 || fen > widget.availableFen) {
      setState(
        () => _error =
            'Amount cannot exceed ${_formatCurrencyFen(widget.availableFen)}.',
      );
      return;
    }
    Navigator.of(context, rootNavigator: true).pop(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    return CommonDialog(
      title: 'Transfer Commission to Balance',
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: _confirm,
          child: Text(l.confirm),
        ),
      ],
      child: TextField(
        controller: _controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        onSubmitted: (_) => _confirm(),
        decoration: InputDecoration(
          labelText:
              'Amount (CNY, max ${_formatCurrencyFen(widget.availableFen)})',
          errorText: _error,
          border: const OutlineInputBorder(),
          isDense: true,
        ),
      ),
    );
  }
}
