import 'dart:convert';
import 'dart:io';

import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/models/models.dart';
import 'package:longyunvpn/providers/providers.dart';
import 'package:longyunvpn/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class _AddProcessDialog extends StatefulWidget {
  const _AddProcessDialog();

  @override
  State<_AddProcessDialog> createState() => _AddProcessDialogState();
}

class _AddProcessDialogState extends State<_AddProcessDialog> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (!isValidProcessName(name)) {
      setState(() => _error = context.appLocalizations.invalidFormatTip);
      return;
    }
    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    return AlertDialog(
      title: Text(l.splitTunnelAddTitle),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(
          hintText: l.splitTunnelAddHint,
          errorText: _error,
        ),
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.cancel),
        ),
        TextButton(
          onPressed: _submit,
          child: Text(l.add),
        ),
      ],
    );
  }
}

// ── View ─────────────────────────────────────────────────────────────────────

class SplitTunnelView extends ConsumerWidget {
  const SplitTunnelView({super.key});

  void _setMode(WidgetRef ref, SplitTunnelMode mode) {
    ref
        .read(patchClashConfigProvider.notifier)
        .update((state) => state.copyWith.splitTunnel(mode: mode));
    if (mode == SplitTunnelMode.include) {
      final config = ref.read(patchClashConfigProvider);
      if (config.mode == Mode.global) {
        final groups = ref.read(groupsProvider);
        final globalGroup = groups.getGroup(GroupName.GLOBAL.name);
        if (globalGroup != null && globalGroup.now == 'DIRECT') {
          final fallback = groups
              .where(
                (g) =>
                    g.name != GroupName.GLOBAL.name &&
                    g.type == GroupType.Selector,
              )
              .firstOrNull;
          if (fallback != null) {
            ref.read(proxiesActionProvider.notifier).changeProxy(
                  groupName: GroupName.GLOBAL.name,
                  proxyName: fallback.name,
                );
          }
        }
      }
    }
    ref.read(setupActionProvider.notifier).applyProfileDebounce(silence: true);
  }

  void _setList(WidgetRef ref, List<String> list) {
    ref
        .read(patchClashConfigProvider.notifier)
        .update((state) => state.copyWith.splitTunnel(processList: list));
  }

  Future<void> _addProcess(
    BuildContext context,
    WidgetRef ref,
    List<String> current,
  ) async {
    final value = await showDialog<String>(
      context: context,
      builder: (_) => const _AddProcessDialog(),
    );
    final name = value?.trim() ?? '';
    if (name.isEmpty || current.contains(name)) return;
    _setList(ref, [...current, name]);
  }

  Future<void> _pickRunningApp(
    BuildContext context,
    WidgetRef ref,
    List<String> current,
  ) async {
    final chosen = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _RunningAppsPickerSheet(existing: current.toSet()),
    );
    if (chosen == null || chosen.isEmpty || current.contains(chosen)) return;
    _setList(ref, [...current, chosen]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.appLocalizations;
    final theme = Theme.of(context);
    final props = ref.watch(
      patchClashConfigProvider.select((state) => state.splitTunnel),
    );
    final mode = props.mode;
    final list = props.processList;

    return CommonScaffold(
      title: l.splitTunnelTitle,
      floatingActionButton: mode == SplitTunnelMode.off
          ? null
          : FloatingActionButton(
              onPressed: () => _addProcess(context, ref, list),
              child: const Icon(Icons.add),
            ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 88),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Text(l.splitTunnelIntro, style: theme.textTheme.bodyMedium),
          ),
          _ModeTile(
            label: l.splitTunnelModeOff,
            description: l.splitTunnelModeOffDesc,
            selected: mode == SplitTunnelMode.off,
            onTap: () => _setMode(ref, SplitTunnelMode.off),
          ),
          _ModeTile(
            label: l.splitTunnelModeExclude,
            description: l.splitTunnelModeExcludeDesc,
            selected: mode == SplitTunnelMode.exclude,
            onTap: () => _setMode(ref, SplitTunnelMode.exclude),
          ),
          _ModeTile(
            label: l.splitTunnelModeInclude,
            description: l.splitTunnelModeIncludeDesc,
            selected: mode == SplitTunnelMode.include,
            onTap: () => _setMode(ref, SplitTunnelMode.include),
          ),
          if (mode != SplitTunnelMode.off) ...[
            const Divider(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l.splitTunnelAppsHeader,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                  if (system.isDesktop)
                    TextButton.icon(
                      icon: const Icon(Icons.apps, size: 18),
                      label: Text(l.splitTunnelPickRunningApp),
                      onPressed: () => _pickRunningApp(context, ref, list),
                    ),
                ],
              ),
            ),
            if (list.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Text(
                  l.splitTunnelEmptyList,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              )
            else
              for (final name in list)
                ListTile(
                  leading: const Icon(Icons.terminal),
                  title: Text(name),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _setList(
                      ref,
                      list.where((item) => item != name).toList(),
                    ),
                  ),
                ),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              l.splitTunnelFootnote,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeTile extends StatelessWidget {
  final String label;
  final String description;
  final bool selected;
  final VoidCallback onTap;

  const _ModeTile({
    required this.label,
    required this.description,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Icon(
        selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
        color: selected ? theme.colorScheme.primary : null,
      ),
      title: Text(label),
      subtitle: Text(description),
      onTap: onTap,
    );
  }
}

List<String> parseTasklistCsvProcesses(String stdoutText) {
  const skipLower = {
    'system idle process',
    'system',
    'registry',
    'memory compression',
    'smss.exe',
    'csrss.exe',
    'wininit.exe',
    'services.exe',
    'lsass.exe',
    'fontdrvhost.exe',
    'svchost.exe',
    'conhost.exe',
  };
  final byLower = <String, String>{};
  for (final rawLine in const LineSplitter().convert(stdoutText)) {
    final line = rawLine.trim();
    if (line.isEmpty) continue;
    String name;
    if (line.startsWith('"')) {
      final endQuote = line.indexOf('"', 1);
      if (endQuote <= 1) continue;
      name = line.substring(1, endQuote).trim();
    } else {
      final comma = line.indexOf(',');
      name = (comma > 0 ? line.substring(0, comma) : line).trim();
    }
    if (name.isEmpty) continue;
    final lower = name.toLowerCase();
    if (skipLower.contains(lower)) continue;
    byLower.putIfAbsent(lower, () => name);
  }
  final out = byLower.values.toList()
    ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  return out;
}

List<String> parsePsProcessNames(String stdoutText) {
  final byLower = <String, String>{};
  for (final rawLine in const LineSplitter().convert(stdoutText)) {
    final trimmed = rawLine.trim();
    if (trimmed.isEmpty) continue;
    final base = trimmed.split('/').last.trim();
    if (base.isEmpty || base.startsWith('(')) continue;
    byLower.putIfAbsent(base.toLowerCase(), () => base);
  }
  final out = byLower.values.toList()
    ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  return out;
}

Future<List<String>> listRunningProcessNames() async {
  try {
    if (Platform.isWindows) {
      final res = await Process.run('tasklist', ['/FO', 'CSV', '/NH']);
      if (res.exitCode == 0) {
        return parseTasklistCsvProcesses('${res.stdout}');
      }
    } else if (Platform.isMacOS || Platform.isLinux) {
      final res = await Process.run('ps', ['-eo', 'comm=']);
      if (res.exitCode == 0) {
        return parsePsProcessNames('${res.stdout}');
      }
    }
  } catch (_) {}
  return const [];
}

class _RunningAppsPickerSheet extends StatefulWidget {
  final Set<String> existing;

  const _RunningAppsPickerSheet({required this.existing});

  @override
  State<_RunningAppsPickerSheet> createState() =>
      _RunningAppsPickerSheetState();
}

class _RunningAppsPickerSheetState extends State<_RunningAppsPickerSheet> {
  final _searchController = TextEditingController();
  List<String>? _apps;

  @override
  void initState() {
    super.initState();
    listRunningProcessNames().then((names) {
      if (mounted) setState(() => _apps = names);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    final query = _searchController.text.trim().toLowerCase();
    final filtered = (_apps ?? const <String>[])
        .where((name) => query.isEmpty || name.toLowerCase().contains(query))
        .toList();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.65,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      builder: (context, scrollController) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l.splitTunnelFilterProcessesHint,
                isDense: true,
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          Expanded(
            child: _apps == null
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                    ? Center(child: Text(l.splitTunnelNoMatchingApps))
                    : ListView.builder(
                        controller: scrollController,
                        itemCount: filtered.length,
                        itemBuilder: (_, index) {
                          final name = filtered[index];
                          final alreadyAdded = widget.existing.contains(name);
                          return ListTile(
                            leading: Icon(
                              alreadyAdded
                                  ? Icons.check_circle
                                  : Icons.terminal,
                              color: alreadyAdded
                                  ? Theme.of(context).colorScheme.primary
                                  : null,
                            ),
                            title: Text(name),
                            enabled: !alreadyAdded,
                            onTap: () => Navigator.of(context).pop(name),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
