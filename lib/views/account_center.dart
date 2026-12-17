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

Future<void> showNoticesSheet(BuildContext context) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const _NoticesBottomSheet(),
  );
}

class _NoticesBottomSheet extends StatefulWidget {
  const _NoticesBottomSheet();

  @override
  State<_NoticesBottomSheet> createState() => _NoticesBottomSheetState();
}

class _NoticesBottomSheetState extends State<_NoticesBottomSheet> {
  late Future<List<XboardNotice>> _future = xboardApi.getNotices();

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
                              _future = xboardApi.getNotices();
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
    final code = _codeController.text.trim();
    if (code.isEmpty) return;
    setState(() {
      _redeeming = true;
      _error = null;
    });
    try {
      final msg = await xboardApi.redeemGiftCard(code);
      await ref.read(authProvider.notifier).refresh();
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
    try {
      await xboardApi.removeActiveSession(session.id);
      if (!mounted) return;
      globalState.showNotifier('Session revoked');
      await _load();
    } catch (e) {
      if (mounted) globalState.showNotifier(e.toString());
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
                    icon: Icon(
                      Icons.logout,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    onPressed: () => _revoke(s),
                  ),
                );
              },
            ),
    );
  }
}

/// Support tickets list, creation with 1-click diagnostic snapshot, and replies (`1C.6`).
class TicketsView extends ConsumerStatefulWidget {
  const TicketsView({super.key});

  @override
  ConsumerState<TicketsView> createState() => _TicketsViewState();
}

class _TicketsViewState extends ConsumerState<TicketsView> {
  List<XboardTicket> _tickets = const [];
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
      final list = await xboardApi.getTickets();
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

  String _diagnosticSummary() {
    final config = ref.read(patchClashConfigProvider);
    final isStart = ref.read(isStartProvider);
    final coreStatus = ref.read(coreStatusProvider);
    final version = globalState.packageInfo.version;
    return [
      '--- App Diagnostics ---',
      'App: $appName v$version',
      'OS: ${system.isWindows ? "Windows" : system.isMacOS ? "macOS" : system.isLinux ? "Linux" : "Android"}',
      'Core: ${coreStatus.name} (tunnelActive=$isStart)',
      'Mode: ${config.mode.name}, TUN: ${config.tun.enable}, IPv6: ${config.ipv6}',
    ].join('\n');
  }

  Future<void> _newTicket() async {
    final created = await showDialog<bool>(
      context: context,
      builder: (_) => _CreateTicketDialog(diagnosticSummary: _diagnosticSummary()),
    );
    if (created == true && mounted) {
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return CommonScaffold(
      title: 'Support Tickets',
      actions: [
        IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
      ],
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _newTicket,
        icon: const Icon(Icons.add),
        label: const Text('New Ticket'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text(_error!))
          : _tickets.isEmpty
          ? const Center(child: Text('No support tickets yet.'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _tickets.length,
              separatorBuilder: (_, _) => const Divider(height: 0),
              itemBuilder: (_, index) {
                final t = _tickets[index];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(t.subject),
                  subtitle: Text(_formatUnixTimestamp(t.updatedAt)),
                  trailing: Chip(
                    label: Text(t.isClosed ? 'Closed' : 'Open'),
                    backgroundColor: t.isClosed
                        ? Theme.of(context).colorScheme.surfaceContainerHighest
                        : Colors.green.withValues(alpha: 0.14),
                  ),
                  onTap: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => _TicketDetailView(ticketId: t.id),
                      ),
                    );
                    if (mounted) _load();
                  },
                );
              },
            ),
    );
  }
}

class _CreateTicketDialog extends StatefulWidget {
  final String diagnosticSummary;

  const _CreateTicketDialog({required this.diagnosticSummary});

  @override
  State<_CreateTicketDialog> createState() => _CreateTicketDialogState();
}

class _CreateTicketDialogState extends State<_CreateTicketDialog> {
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  int _level = 1;
  bool _attachDiag = true;
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final subject = _subjectController.text.trim();
    final msg = _messageController.text.trim();
    if (subject.isEmpty || msg.isEmpty) {
      setState(() => _error = 'Subject and message are required.');
      return;
    }
    final fullMessage = _attachDiag ? '$msg\n\n${widget.diagnosticSummary}' : msg;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await xboardApi.createTicket(
        subject: subject,
        level: _level,
        message: fullMessage,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return CommonDialog(
      title: 'New Support Ticket',
      actions: [
        TextButton(
          onPressed: _sending ? null : () => Navigator.of(context).pop(false),
          child: Text(context.appLocalizations.cancel),
        ),
        FilledButton(
          onPressed: _sending ? null : _submit,
          child: const Text('Submit'),
        ),
      ],
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _subjectController,
              decoration: const InputDecoration(
                labelText: 'Subject',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<int>(
              initialValue: _level,
              decoration: const InputDecoration(
                labelText: 'Priority',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              items: const [
                DropdownMenuItem(value: 0, child: Text('Low')),
                DropdownMenuItem(value: 1, child: Text('Medium')),
                DropdownMenuItem(value: 2, child: Text('High')),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _level = v);
              },
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _messageController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Message',
                border: OutlineInputBorder(),
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Attach diagnostic summary'),
              subtitle: const Text('OS, core state, TUN/mode (no tokens)'),
              value: _attachDiag,
              onChanged: (v) => setState(() => _attachDiag = v),
            ),
            if (_error != null)
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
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
    try {
      await xboardApi.createInviteCode();
      await _load();
    } catch (e) {
      if (e is XboardApiException && e.isAmbiguousWrite) {
        await _load();
      }
      if (mounted) globalState.showNotifier(e.toString());
    }
  }

  Future<void> _transferToBalance() async {
    final available = _summary?.availableCommissionFen ?? 0;
    if (available <= 0) {
      globalState.showNotifier('No commission balance available to transfer.');
      return;
    }
    final controller = TextEditingController(
      text: (available / 100).toStringAsFixed(2),
    );
    final amountYuan = await globalState.showCommonDialog<double>(
      child: CommonDialog(
        title: 'Transfer Commission to Balance',
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
            child: Text(context.appLocalizations.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(
              context,
              rootNavigator: true,
            ).pop(double.tryParse(controller.text.trim())),
            child: Text(context.appLocalizations.confirm),
          ),
        ],
        child: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'Amount (CNY, max ${_formatCurrencyFen(available)})',
            border: const OutlineInputBorder(),
            isDense: true,
          ),
        ),
      ),
    );
    controller.dispose();
    if (amountYuan == null || amountYuan <= 0 || !mounted) return;
    final fen = (amountYuan * 100).round();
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
                              onPressed: _generateCode,
                              icon: const Icon(Icons.add_link),
                              label: const Text('Generate Invite Code'),
                            ),
                            OutlinedButton.icon(
                              onPressed: summary.availableCommissionFen > 0
                                  ? _transferToBalance
                                  : null,
                              icon: const Icon(Icons.swap_horiz),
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
