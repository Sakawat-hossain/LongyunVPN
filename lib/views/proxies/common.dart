import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/core/core.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/models/models.dart';
import 'package:longyunvpn/providers/providers.dart';
import 'package:longyunvpn/state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Where the Node Status tab sits among the proxy tabs.
///
/// It used to lead, which put a diagnostics screen in front of the servers
/// people open this page to reach. It now follows the first
/// [_nodeStatusAfterGroups] groups, so the common case — pick a server — is the
/// first thing in view, and status is still close enough to find.
///
/// With fewer groups than that it lands last, which is the same thing: every
/// group still comes first.
const _nodeStatusAfterGroups = 3;

int nodeStatusTabIndex(int groupCount) =>
    groupCount < _nodeStatusAfterGroups ? groupCount : _nodeStatusAfterGroups;

/// Tab index showing the group at [groupIndex].
int tabIndexForGroup(int groupIndex, int groupCount) =>
    groupIndex < nodeStatusTabIndex(groupCount) ? groupIndex : groupIndex + 1;

/// Group index shown by [tabIndex], or null when that tab is Node Status or
/// falls outside the groups.
int? groupIndexForTab(int tabIndex, int groupCount) {
  final statusIndex = nodeStatusTabIndex(groupCount);
  if (tabIndex == statusIndex) return null;
  final groupIndex = tabIndex < statusIndex ? tabIndex : tabIndex - 1;
  if (groupIndex < 0 || groupIndex >= groupCount) return null;
  return groupIndex;
}

double get listHeaderHeight {
  final measure = globalState.measure;
  return 20 + measure.titleMediumHeight + 4 + measure.bodyMediumHeight + 2;
}

double getItemHeight(ProxyCardType proxyCardType) {
  final measure = globalState.measure;
  final baseHeight =
      16 + measure.bodyMediumHeight * 2 + measure.bodySmallHeight + 8 + 4;
  return switch (proxyCardType) {
    ProxyCardType.expand => baseHeight + measure.labelSmallHeight + 6,
    ProxyCardType.shrink => baseHeight,
    ProxyCardType.min => baseHeight - measure.bodyMediumHeight,
  };
}

List<Group> getCurrentGroups() {
  return globalState.rootRef.read(currentGroupsStateProvider).value;
}

List<Group> getGroups() {
  return globalState.rootRef.read(groupsProvider);
}

String? getCurrentGroupName() {
  return globalState.rootRef.read(
    currentProfileProvider.select((state) => state?.currentGroupName),
  );
}

void updateCurrentGroupName(String groupName) {
  globalState.rootRef
      .read(proxiesActionProvider.notifier)
      .updateCurrentGroupName(groupName);
}

void updateCurrentUnfoldSet(Set<String> value) {
  globalState.rootRef
      .read(proxiesActionProvider.notifier)
      .updateCurrentUnfoldSet(value);
}

int _delayTestGeneration = 0;
final _inFlight = <(String, String), Object>{};

void cancelDelayTests() {
  _delayTestGeneration++;
  _inFlight.clear();
}

Future<void> proxyDelayTest(Proxy proxy, [String? testUrl]) async {
  final ref = globalState.rootRef;
  final generation = _delayTestGeneration;
  final profileId = ref.read(currentProfileProvider)?.id;
  final groups = getGroups();
  final selectedMap = ref.read(
    currentProfileProvider.select((state) => state?.selectedMap ?? {}),
  );
  final state = computeRealSelectedProxyState(
    proxy.name,
    groups: groups,
    selectedMap: selectedMap,
  );
  final currentTestUrl = state.testUrl.takeFirstValid([
    ref.read(realTestUrlProvider(testUrl)),
  ]);
  if (state.proxyName.isEmpty) {
    return;
  }
  final key = (currentTestUrl, state.proxyName);
  final ticket = Object();
  _inFlight[key] = ticket;
  ref
      .read(proxiesActionProvider.notifier)
      .setDelay(Delay(url: currentTestUrl, name: state.proxyName, value: 0));
  Delay delay;
  try {
    delay = await coreController.getDelay(currentTestUrl, state.proxyName);
  } catch (e) {
    delay = Delay(
      url: currentTestUrl,
      name: state.proxyName,
      value: -1,
      message: e.toString(),
    );
  }
  if (_inFlight[key] != ticket) return;
  _inFlight.remove(key);
  if (generation != _delayTestGeneration ||
      ref.read(currentProfileProvider)?.id != profileId) {
    return;
  }
  final message = delay.message;
  if ((delay.value ?? -1) <= 0 && message != null && message.isNotEmpty) {
    commonPrint.log(
      'delay test ${state.proxyName} failed via $currentTestUrl: $message',
      logLevel: LogLevel.warning,
    );
  }
  ref.read(proxiesActionProvider.notifier).setDelay(delay);
}

Future<void> delayTest(List<Proxy> proxies, [String? testUrl]) async {
  cancelDelayTests();
  final gen = _delayTestGeneration;
  final pending = globalState.rootRef.read(delayDataSourceProvider.notifier);
  final cached = globalState.rootRef.read(delayDataSourceProvider);
  pending.value = {
    for (final entry in cached.entries)
      entry.key: Map<String, int?>.from(entry.value)
        ..removeWhere((_, value) => value == 0),
  };
  for (final batch in proxies.batch(maxConcurrentDelayTests)) {
    if (gen != _delayTestGeneration) return;
    await Future.wait(
      batch.map((proxy) async {
        try {
          await proxyDelayTest(proxy, testUrl);
        } catch (error) {
          // One unreadable result must not abandon the rest of the group.
          commonPrint.log(
            'delayTest ${proxy.name} error: $error',
            logLevel: LogLevel.warning,
          );
        }
      }),
    );
  }
  if (gen != _delayTestGeneration) return;
  globalState.rootRef.read(sortNumProvider.notifier).add();
}

/// Filters out the panel's informational pseudo-entries (remaining traffic,
/// plan expiry, reset countdown, subscription links, …) that V2Board/Xboard
/// inject into the proxy list alongside real servers.
///
/// These are not servers. Selecting one leaves the user with no working
/// connection and nothing explaining why — and they were being shown as
/// perfectly ordinary, tappable nodes.
///
/// Only entries positively recognised as info rows are dropped. Requiring a
/// traffic multiplier or a Latin country code instead would discard real nodes
/// named 香港01, 日本 IEPL 专线 or 🇭🇰 香港 01, which start with a CJK character
/// or a flag emoji — a stray info row showing through is cosmetic, hiding every
/// server is not.
bool isRealServerNode(String name) {
  const infoMarkers = [
    '剩余流量',
    '套餐到期',
    '距离下次',
    '重置',
    '到期',
    '过期',
    '官网',
    '订阅',
    'expire',
    'expir',
    'traffic',
    'reset',
    'remaining',
    'official',
    'subscribe',
  ];
  final lower = name.toLowerCase();
  for (final marker in infoMarkers) {
    if (lower.contains(marker.toLowerCase())) return false;
  }
  return true;
}

/// The real servers in [proxies], with the panel's info rows removed.
List<Proxy> realServerNodes(List<Proxy> proxies) =>
    proxies.where((proxy) => isRealServerNode(proxy.name)).toList();

/// Built-in pseudo proxies that must not be treated as real server nodes.
const _quickConnectExclude = {
  'DIRECT',
  'REJECT',
  'REJECT-DROP',
  'PASS',
  'COMPATIBLE',
  'GLOBAL',
};

/// Returns whether [name] is a Clash built-in pseudo proxy (`DIRECT`, `REJECT`,
/// etc.) rather than a selectable VPN server node.
bool isBuiltInProxyName(String name) =>
    _quickConnectExclude.contains(name.trim().toUpperCase());

/// The selectable server nodes in [proxies], excluding both panel info rows
/// and Clash built-in pseudo proxies (`DIRECT`, `REJECT`, `GLOBAL`, ...).
List<Proxy> selectableServerNodes(List<Proxy> proxies) => proxies
    .where(
      (proxy) =>
          isRealServerNode(proxy.name) && !isBuiltInProxyName(proxy.name),
    )
    .toList();

/// Resolves the target proxy name to keep Mihomo's `GLOBAL` selector pointed at
/// so switching to Global Mode (or desktop Split Tunnel `include`) never
/// silently falls back to `DIRECT`.
String? resolveGlobalTargetProxy({
  required List<Group> groups,
  required Map<String, String> selectedMap,
  String? preferredGroupName,
}) {
  final globalGroup = groups.getGroup(GroupName.GLOBAL.name);
  if (globalGroup == null) return null;
  final globalNames = globalGroup.all.map((p) => p.name).toSet();
  final byName = {for (final group in groups) group.name: group};
  final members = {
    for (final group in groups)
      group.name: {for (final entry in group.all) entry.name: entry},
  };
  // Check membership at every hop. A saved choice can outlive a refresh.
  String? leafOf(String name) {
    final visited = <String>{};
    while (visited.add(name)) {
      final group = byName[name];
      if (group == null) return name;
      final next = group.getCurrentSelectedName(selectedMap[name] ?? '');
      if (!members[name]!.containsKey(next)) return null;
      name = next;
    }
    return null;
  }

  bool usable(String name) {
    if (!globalNames.contains(name) || isBuiltInProxyName(name)) return false;
    final leaf = leafOf(name);
    if (leaf == null || isBuiltInProxyName(leaf) || !isRealServerNode(leaf)) {
      return false;
    }
    final proxy = members.values
        .map((m) => m[leaf])
        .whereType<Proxy>()
        .firstOrNull;
    if (proxy == null) return false;
    return !const {
      'direct',
      'reject',
      'rejectdrop',
      'pass',
      'compatible',
      'selector',
      'fallback',
      'urltest',
      'loadbalance',
      'relay',
    }.contains(proxy.type.toLowerCase().replaceAll('-', ''));
  }

  final currentGlobal = selectedMap[GroupName.GLOBAL.name]?.trim() ?? '';
  if (usable(currentGlobal)) {
    return currentGlobal;
  }

  Group? candidateGroup;
  if (preferredGroupName != null &&
      preferredGroupName.isNotEmpty &&
      preferredGroupName != GroupName.GLOBAL.name) {
    candidateGroup = groups.getGroup(preferredGroupName);
  }
  candidateGroup ??= groups
      .where((g) => g.name != GroupName.GLOBAL.name && g.hidden == false)
      .firstOrNull;

  if (candidateGroup != null) {
    final resolved = leafOf(candidateGroup.name);
    if (resolved != null && usable(resolved)) {
      return resolved;
    }
    if (usable(candidateGroup.name)) {
      return candidateGroup.name;
    }
  }

  return globalNames.where(usable).firstOrNull;
}

/// The name of the fastest proxy in [proxies] — the lowest *positive* delay per
/// [delayOf] — skipping [exclude]d names. Null when none has a usable latency.
/// Pure, so the selection logic can be unit-tested independently of the UI.
String? fastestProxyName(
  List<Proxy> proxies,
  int? Function(String name) delayOf, {
  Set<String> exclude = const {},
}) {
  String? best;
  var bestDelay = 0;
  for (final proxy in proxies) {
    if (exclude.contains(proxy.name)) continue;
    // The named exclusions above only cover Clash's own built-ins. A panel info
    // row that happens to answer a delay test would otherwise be picked as the
    // "fastest" node and connect the user to nothing.
    if (!isRealServerNode(proxy.name)) continue;
    final delay = delayOf(proxy.name);
    if (delay == null || delay <= 0) continue;
    if (best == null || delay < bestDelay) {
      best = proxy.name;
      bestDelay = delay;
    }
  }
  return best;
}

/// Tests every node in [group] and switches the group's selection to the
/// fastest responder. Returns the selected proxy name, or null if no node
/// responded. Only meaningful for a manually-selectable group.
Future<String?> quickSelectFastest(Group group) async {
  final servers = realServerNodes(group.all);
  await delayTest(servers, group.testUrl);
  final ref = globalState.rootRef;
  final fastest = fastestProxyName(
    servers,
    (name) => ref.read(delayProvider(proxyName: name, testUrl: group.testUrl)),
    exclude: _quickConnectExclude,
  );
  if (fastest != null) {
    final selected = await ref
        .read(proxiesActionProvider.notifier)
        .changeProxy(groupName: group.name, proxyName: fastest);
    if (!selected) return null;
  }
  return fastest;
}

double getScrollToSelectedOffset({
  required String groupName,
  required List<Proxy> proxies,
}) {
  final ref = globalState.rootRef;
  final columns = ref.read(proxiesColumnsProvider);
  final proxyCardType = ref.read(
    proxiesStyleSettingProvider.select((state) => state.cardType),
  );
  final selectedProxyName = ref.read(selectedProxyNameProvider(groupName));
  final findSelectedIndex = proxies.indexWhere(
    (proxy) => proxy.name == selectedProxyName,
  );
  final selectedIndex = findSelectedIndex != -1 ? findSelectedIndex : 0;
  final rows = (selectedIndex / columns).floor();
  return rows * getItemHeight(proxyCardType) + (rows - 1) * 8;
}

enum ProxyQuickFilter {
  all('All'),
  standardRate('≤1x Rate'),
  quic('QUIC'),
  vless('VLESS'),
  shadowsocks('SS-2022 / SS'),
  streaming('Streaming / AI');

  final String label;
  const ProxyQuickFilter(this.label);
}

final _trailingMultiplierRe = RegExp(
  r'(?:^|[\s\[\(\|·_-])(\d+(?:\.\d+)?)\s*[xX×](?:[\s\]\)\|·_-]|$)',
);
final _leadingMultiplierRe = RegExp(
  r'(?:^|[\s\[\(\|·_-])[xX×](\d+(?:\.\d+)?)(?:[\s\]\)\|·_-]|$)',
);

double? parseNodeMultiplierValue(String name) {
  final match =
      _trailingMultiplierRe.firstMatch(name) ??
      _leadingMultiplierRe.firstMatch(name);
  if (match == null) return null;
  return double.tryParse(match.group(1) ?? '');
}

String? parseNodeMultiplier(String name) {
  final val = parseNodeMultiplierValue(name);
  if (val == null || val <= 0) return null;
  if (val == val.roundToDouble()) {
    return '${val.toInt()}x';
  }
  return '${val}x';
}

String shortProtocolLabel(String type) {
  final t = type.trim().toLowerCase();
  if (t.isEmpty) return '';
  if (t == 'hysteria2' || t == 'hy2') return 'HY2';
  if (t == 'hysteria') return 'HY';
  if (t == 'shadowsocks' || t == 'ss') return 'SS';
  if (t == 'shadowsocksr' || t == 'ssr') return 'SSR';
  if (t == 'wireguard' || t == 'wg') return 'WG';
  if (t == 'vless') return 'VLESS';
  if (t == 'vmess') return 'VMESS';
  if (t == 'trojan') return 'TROJAN';
  if (t == 'tuic') return 'TUIC';
  if (t == 'socks5' || t == 'socks') return 'SOCKS5';
  if (t == 'anytls') return 'AnyTLS';
  return type.trim().toUpperCase();
}

String protocolBadgeLabel(Proxy proxy) {
  final type = proxy.type.trim().toLowerCase();
  final name = proxy.name.toLowerCase();
  if (type == 'vless' && name.contains('reality')) return 'REALITY';
  if ((type == 'shadowsocks' || type == 'ss') && name.contains('2022')) {
    return 'SS-2022';
  }
  return shortProtocolLabel(proxy.type);
}

bool matchesProxyQuickFilter(Proxy proxy, ProxyQuickFilter filter) {
  if (filter == ProxyQuickFilter.all) return true;
  final name = proxy.name.toLowerCase();
  final type = proxy.type.toLowerCase();
  switch (filter) {
    case ProxyQuickFilter.all:
      return true;
    case ProxyQuickFilter.standardRate:
      final mult = parseNodeMultiplierValue(proxy.name);
      return mult == null || mult <= 1.0;
    case ProxyQuickFilter.quic:
      return type.contains('hysteria') ||
          type.contains('tuic') ||
          type == 'hy2' ||
          name.contains('hy2') ||
          name.contains('hysteria') ||
          name.contains('salamander') ||
          name.contains('quic');
    case ProxyQuickFilter.vless:
      return type == 'vless' ||
          name.contains('vless') ||
          name.contains('reality');
    case ProxyQuickFilter.shadowsocks:
      return type == 'shadowsocks' ||
          type == 'ss' ||
          name.contains('ss-2022') ||
          name.contains('ss2022');
    case ProxyQuickFilter.streaming:
      const keywords = [
        'netflix',
        'disney',
        'gpt',
        'openai',
        'claude',
        'ai',
        'unlock',
        'stream',
        'youtube',
        'isp',
        'residential',
        '原生',
        '流媒体',
        '解锁',
        '家宽',
      ];
      return keywords.any((k) => name.contains(k));
  }
}
