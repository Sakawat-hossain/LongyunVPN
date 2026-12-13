import 'dart:convert';
import 'dart:io';

import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/models/models.dart';
import 'package:longyunvpn/providers/providers.dart';
import 'package:longyunvpn/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ── Localization ─────────────────────────────────────────────────────────────
//
// Kept in-file (like the leak test) so the view needs no Flutter-Intl codegen
// pass. Keyed by language code; falls back to English.

class _Strings {
  final String title;
  final String menuDesc;
  final String intro;
  final String modeOff;
  final String modeExclude;
  final String modeInclude;
  final String modeOffDesc;
  final String modeExcludeDesc;
  final String modeIncludeDesc;
  final String appsHeader;
  final String add;
  final String cancel;
  final String addTitle;
  final String addHint;
  final String emptyList;
  final String footnote;

  const _Strings({
    required this.title,
    required this.menuDesc,
    required this.intro,
    required this.modeOff,
    required this.modeExclude,
    required this.modeInclude,
    required this.modeOffDesc,
    required this.modeExcludeDesc,
    required this.modeIncludeDesc,
    required this.appsHeader,
    required this.add,
    required this.cancel,
    required this.addTitle,
    required this.addHint,
    required this.emptyList,
    required this.footnote,
  });
}

const _en = _Strings(
  title: 'Split tunnel',
  menuDesc: 'Choose which apps use the VPN',
  intro:
      'Route specific apps around the VPN, or send only specific apps through '
      'it. Matches by process name and applies on desktop.',
  modeOff: 'Off',
  modeExclude: 'Exclude selected apps',
  modeInclude: 'Only selected apps',
  modeOffDesc: 'All traffic goes through the VPN.',
  modeExcludeDesc: 'Listed apps bypass the VPN; everything else is tunneled.',
  modeIncludeDesc: 'Only listed apps are tunneled; everything else goes direct.',
  appsHeader: 'Apps',
  add: 'Add',
  cancel: 'Cancel',
  addTitle: 'Add a process',
  addHint: 'Process name, e.g. chrome.exe',
  emptyList: 'No apps added yet.',
  footnote:
      'Enter the exact process/executable name the system reports (for example '
      '“chrome.exe” on Windows, “Telegram” on macOS/Linux).',
);

const _zh = _Strings(
  title: '分应用代理',
  menuDesc: '选择哪些应用走 VPN',
  intro: '让特定应用绕过 VPN，或仅让特定应用走 VPN。按进程名匹配，仅在桌面端生效。',
  modeOff: '关闭',
  modeExclude: '排除所选应用',
  modeInclude: '仅所选应用',
  modeOffDesc: '所有流量都走 VPN。',
  modeExcludeDesc: '列表中的应用绕过 VPN，其余流量走 VPN。',
  modeIncludeDesc: '仅列表中的应用走 VPN，其余流量直连。',
  appsHeader: '应用',
  add: '添加',
  cancel: '取消',
  addTitle: '添加进程',
  addHint: '进程名，例如 chrome.exe',
  emptyList: '尚未添加应用。',
  footnote: '请输入系统显示的准确进程/可执行文件名（例如 Windows 上的 “chrome.exe”，macOS/Linux 上的 “Telegram”）。',
);

const _ja = _Strings(
  title: 'アプリ別トンネル',
  menuDesc: 'どのアプリが VPN を使うか選択',
  intro: '特定のアプリを VPN から除外したり、特定のアプリだけを VPN 経由にできます。プロセス名で判定し、デスクトップで有効です。',
  modeOff: 'オフ',
  modeExclude: '選択したアプリを除外',
  modeInclude: '選択したアプリのみ',
  modeOffDesc: 'すべての通信が VPN を経由します。',
  modeExcludeDesc: '一覧のアプリは VPN を迂回し、その他は VPN 経由になります。',
  modeIncludeDesc: '一覧のアプリのみ VPN 経由になり、その他は直接接続します。',
  appsHeader: 'アプリ',
  add: '追加',
  cancel: 'キャンセル',
  addTitle: 'プロセスを追加',
  addHint: 'プロセス名（例：chrome.exe）',
  emptyList: 'まだアプリが追加されていません。',
  footnote: 'システムが表示する正確なプロセス／実行ファイル名を入力してください（例：Windows は「chrome.exe」、macOS/Linux は「Telegram」）。',
);

const _ru = _Strings(
  title: 'Раздельный туннель',
  menuDesc: 'Выберите, какие приложения используют VPN',
  intro:
      'Пропускайте отдельные приложения мимо VPN или направляйте через него '
      'только выбранные. Сопоставление по имени процесса, работает на десктопе.',
  modeOff: 'Выкл.',
  modeExclude: 'Исключить выбранные',
  modeInclude: 'Только выбранные',
  modeOffDesc: 'Весь трафик идёт через VPN.',
  modeExcludeDesc: 'Приложения из списка идут мимо VPN, остальное — через VPN.',
  modeIncludeDesc: 'Через VPN идут только приложения из списка, остальное — напрямую.',
  appsHeader: 'Приложения',
  add: 'Добавить',
  cancel: 'Отмена',
  addTitle: 'Добавить процесс',
  addHint: 'Имя процесса, напр. chrome.exe',
  emptyList: 'Приложения ещё не добавлены.',
  footnote:
      'Введите точное имя процесса/исполняемого файла, как его сообщает система '
      '(например, «chrome.exe» в Windows, «Telegram» в macOS/Linux).',
);

_Strings _stringsFor(BuildContext context) {
  switch (Localizations.localeOf(context).languageCode) {
    case 'zh':
      return _zh;
    case 'ja':
      return _ja;
    case 'ru':
      return _ru;
    default:
      return _en;
  }
}

/// Localized label/subtitle for the Tools menu entry.
String splitTunnelTitle(BuildContext context) => _stringsFor(context).title;

String splitTunnelMenuDesc(BuildContext context) =>
    _stringsFor(context).menuDesc;

// ── View ─────────────────────────────────────────────────────────────────────

class SplitTunnelView extends ConsumerWidget {
  const SplitTunnelView({super.key});

  void _setMode(WidgetRef ref, SplitTunnelMode mode) {
    ref
        .read(patchClashConfigProvider.notifier)
        .update((state) => state.copyWith.splitTunnel(mode: mode));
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
    final s = _stringsFor(context);
    final controller = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.addTitle),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: s.addHint),
          onSubmitted: (v) => Navigator.of(context).pop(v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(s.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: Text(s.add),
          ),
        ],
      ),
    );
    // The dialog owns this controller and nothing else references it once the
    // route is gone, so release it here rather than leaking one per open.
    controller.dispose();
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
    final s = _stringsFor(context);
    final theme = Theme.of(context);
    final props = ref.watch(
      patchClashConfigProvider.select((state) => state.splitTunnel),
    );
    final mode = props.mode;
    final list = props.processList;

    return CommonScaffold(
      title: s.title,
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
            child: Text(s.intro, style: theme.textTheme.bodyMedium),
          ),
          _ModeTile(
            label: s.modeOff,
            description: s.modeOffDesc,
            selected: mode == SplitTunnelMode.off,
            onTap: () => _setMode(ref, SplitTunnelMode.off),
          ),
          _ModeTile(
            label: s.modeExclude,
            description: s.modeExcludeDesc,
            selected: mode == SplitTunnelMode.exclude,
            onTap: () => _setMode(ref, SplitTunnelMode.exclude),
          ),
          _ModeTile(
            label: s.modeInclude,
            description: s.modeIncludeDesc,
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
                      s.appsHeader,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                  if (system.isDesktop)
                    TextButton.icon(
                      icon: const Icon(Icons.apps, size: 18),
                      label: const Text('Pick running app'),
                      onPressed: () => _pickRunningApp(context, ref, list),
                    ),
                ],
              ),
            ),
            if (list.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Text(
                  s.emptyList,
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
              s.footnote,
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
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Filter running processes…',
                isDense: true,
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          Expanded(
            child: _apps == null
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                    ? const Center(child: Text('No matching running apps'))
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
