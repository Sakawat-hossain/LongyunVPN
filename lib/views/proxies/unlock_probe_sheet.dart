import 'package:flutter/material.dart';
import 'package:longyunvpn/core/core.dart';

/// Displays an interactive modal bottom sheet that probes ChatGPT, Claude,
/// Netflix, YouTube, and Disney+ directly through [proxyName] via the Go core
/// without changing the user's active tunnel node selection.
Future<void> showNodeUnlockProbeSheet(
  BuildContext context,
  String proxyName,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _NodeUnlockProbeSheet(proxyName: proxyName),
  );
}

class _NodeUnlockProbeSheet extends StatefulWidget {
  final String proxyName;

  const _NodeUnlockProbeSheet({required this.proxyName});

  @override
  State<_NodeUnlockProbeSheet> createState() => _NodeUnlockProbeSheetState();
}

class _NodeUnlockProbeSheetState extends State<_NodeUnlockProbeSheet> {
  NodeUnlockReport? _report;
  bool _running = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _runProbe();
  }

  Future<void> _runProbe() async {
    if (_running) return;
    setState(() {
      _running = true;
      _error = null;
    });
    try {
      final report = await coreController.probeNodeUnlock(widget.proxyName);
      if (!mounted) return;
      setState(() {
        _report = report;
        _error = report.error;
        _running = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _running = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final services = _report?.services ?? const <UnlockServiceResult>[];
    final titleName = (_report?.proxyName.isNotEmpty ?? false)
        ? _report!.proxyName
        : (widget.proxyName.isNotEmpty ? widget.proxyName : 'Active Proxy');

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome_outlined, color: colors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Streaming & AI Unlock Probe',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        titleName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Re-test',
                  onPressed: _running ? null : _runProbe,
                  icon: _running
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Probes directly through this outbound without changing your active tunnel node.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            if (_running && services.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 28),
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 12),
                    Text('Testing ChatGPT, Claude, Netflix, YouTube & Disney+...'),
                  ],
                ),
              )
            else if (_error != null && services.isEmpty)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _error!,
                  style: TextStyle(color: colors.onErrorContainer),
                ),
              )
            else ...[
              for (final item in services) _ServiceRow(item: item),
            ],
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _ServiceRow extends StatelessWidget {
  final UnlockServiceResult item;

  const _ServiceRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final (Color badgeBg, Color badgeFg, IconData icon, String label) =
        switch (item.status) {
      UnlockServiceStatus.unlocked => (
          const Color(0xFF1B5E20).withValues(alpha: 0.14),
          const Color(0xFF2E7D32),
          Icons.check_circle_outline,
          item.region != null ? 'Unlocked · ${item.region}' : 'Unlocked',
        ),
      UnlockServiceStatus.partial => (
          const Color(0xFFE65100).withValues(alpha: 0.14),
          const Color(0xFFEF6C00),
          Icons.info_outline,
          item.region != null ? 'Partial · ${item.region}' : 'Partial',
        ),
      UnlockServiceStatus.blocked => (
          colors.errorContainer.withValues(alpha: 0.7),
          colors.error,
          Icons.block_outlined,
          item.region != null ? 'Blocked · ${item.region}' : 'Blocked',
        ),
      UnlockServiceStatus.error => (
          colors.surfaceContainerHighest,
          colors.onSurfaceVariant,
          Icons.help_outline,
          'Timeout / Error',
        ),
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: badgeFg),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (item.detail != null || item.latencyMs != null)
                  Text(
                    [
                      if (item.detail != null) item.detail!,
                      if (item.latencyMs != null && item.latencyMs! > 0)
                        '${item.latencyMs} ms',
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: badgeFg,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
