import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/database/database.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/models/models.dart';
import 'package:longyunvpn/providers/state.dart'
    show resolveEffectiveFindProcessMode;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' hide windows;
import 'package:path/path.dart' as path_pkg show windows;

Future<T> decodeJSONTask<T>(String data) async {
  return compute<String, T>(_decodeJSON, data);
}

Future<T> _decodeJSON<T>(String content) async {
  return json.decode(content);
}

Future<String> encodeJSONTask<T>(T data) async {
  return compute<T, String>(_encodeJSON, data);
}

Future<String> _encodeJSON<T>(T content) async {
  return json.encode(content);
}

Future<String> encodeYamlTask<T>(T data) async {
  return compute<T, String>(_encodeYaml, data);
}

Future<String> _encodeYaml<T>(T content) async {
  return yaml.encode(content);
}

Future<String> encodeMD5Task(String data) async {
  return compute<String, String>(_encodeMD5, data);
}

Future<String> _encodeMD5<T>(String content) async {
  return content.toMd5();
}

Future<List<Group>> toGroupsTask(ComputeGroupsState data) async {
  return compute<ComputeGroupsState, List<Group>>(_toGroupsTask, data);
}

Future<List<Group>> _toGroupsTask(ComputeGroupsState state) async {
  final proxiesData = state.proxiesData;
  final all = proxiesData.all;
  final sortType = state.sortType;
  final delayMap = state.delayMap;
  final selectedMap = state.selectedMap;
  final defaultTestUrl = state.defaultTestUrl;
  final proxies = proxiesData.proxies;
  if (proxies.isEmpty) return [];
  final groupsRaw = all
      .where((name) {
        final proxy = proxies[name] ?? {};
        return GroupTypeExtension.valueList.contains(proxy['type']);
      })
      .map((groupName) {
        final group = proxies[groupName];
        group['all'] = ((group['all'] ?? []) as List)
            .map((name) => proxies[name])
            .where((proxy) => proxy != null)
            .toList();
        return group;
      })
      .toList();
  final groups = groupsRaw.map((e) => Group.fromJson(e)).toList();
  return computeSort(
    groups: groups,
    sortType: sortType,
    delayMap: delayMap,
    selectedMap: selectedMap,
    defaultTestUrl: defaultTestUrl,
  );
}

Future<VM2<String, String>> makeRealProfileTask(
  MakeRealProfileState data,
) async {
  return compute<MakeRealProfileState, VM2<String, String>>(
    _makeRealProfileTask,
    data,
  );
}

Future<VM2<String, String>> _makeRealProfileTask(
  MakeRealProfileState data,
) async {
  final rawConfig = Map.from(data.rawConfig);
  final realPatchConfig = data.realPatchConfig;
  final profilesPath = data.profilesPath;
  final profileId = data.profileId;
  final overrideDns = data.overrideDns;
  final addedRules = data.addedRules;
  final appendSystemDns = data.appendSystemDns;
  final defaultUA = data.defaultUA;
  String getProvidersFilePathInner(String type, String url) {
    return join(
      profilesPath,
      'providers',
      profileId.toString(),
      type,
      url.toMd5(),
    );
  }

  rawConfig['external-controller'] = realPatchConfig.externalController.value;
  rawConfig['external-ui'] = '';
  rawConfig['interface-name'] = '';
  rawConfig['external-ui-url'] = '';
  rawConfig['tcp-concurrent'] = realPatchConfig.tcpConcurrent;
  rawConfig['unified-delay'] = realPatchConfig.unifiedDelay;
  rawConfig['ipv6'] = realPatchConfig.ipv6;
  rawConfig['log-level'] = realPatchConfig.logLevel.name;
  rawConfig['port'] = 0;
  rawConfig['socks-port'] = 0;
  rawConfig['keep-alive-interval'] = realPatchConfig.keepAliveInterval;
  // How long a TCP connection may sit idle before the first keep-alive probe.
  // The core leaves this at 0 (OS default, often 2h), so an idle-but-alive
  // connection can be silently dropped by a NAT/CGNAT/router timeout and only
  // fails when the user next uses it — one of the ways a tunnel "feels"
  // unstable. Probing after 15 minutes keeps NAT mappings warm without
  // meaningful traffic. Note the core force-disables TCP keep-alive on Android
  // to protect battery, so this only affects desktop.
  // Treat 0 as "unset", not as a value. The config arrives from the core as a
  // fully-populated Go struct, so absent keys come back as zero rather than
  // null — `??=` therefore never fired here and the setting stayed at 0 (the OS
  // default, often 2h). A profile that deliberately sets an idle time keeps it.
  final idle = rawConfig['keep-alive-idle'];
  if (idle == null || idle == 0) {
    rawConfig['keep-alive-idle'] = 60;
  }
  rawConfig['mixed-port'] = realPatchConfig.mixedPort;
  rawConfig['port'] = realPatchConfig.port;
  rawConfig['socks-port'] = realPatchConfig.socksPort;
  rawConfig['redir-port'] = realPatchConfig.redirPort;
  rawConfig['tproxy-port'] = realPatchConfig.tproxyPort;
  // 'always' resolves the owning process for *every* connection. On desktop
  // that is pure overhead — the per-connection process display it enables is
  // Android-only — and on Windows it means a TCP-table scan per connection,
  // which drags throughput under load. Cap it at 'strict' on desktop (matching
  // Clash Verge Rev); process rules still work. This also corrects installs
  // that persisted the old 'always' default before it was changed to 'strict'.
  final isDesktop = Platform.isWindows || Platform.isLinux || Platform.isMacOS;
  final findProcessMode = resolveEffectiveFindProcessMode(
    configured: realPatchConfig.findProcessMode,
    splitTunnel: realPatchConfig.splitTunnel,
    isDesktop: isDesktop,
  );
  rawConfig['find-process-mode'] = findProcessMode.name;
  rawConfig['allow-lan'] = realPatchConfig.allowLan;
  rawConfig['mode'] = realPatchConfig.mode.name;
  if (rawConfig['tun'] == null) {
    rawConfig['tun'] = {};
  }
  rawConfig['tun']['enable'] = realPatchConfig.tun.enable;
  rawConfig['tun']['device'] = realPatchConfig.tun.device;
  rawConfig['tun']['dns-hijack'] = realPatchConfig.tun.dnsHijack;
  rawConfig['tun']['stack'] = realPatchConfig.tun.stack.name;
  rawConfig['tun']['route-address'] = realPatchConfig.tun.routeAddress;
  rawConfig['tun']['auto-route'] = realPatchConfig.tun.autoRoute;
  rawConfig['tun']['auto-detect-interface'] =
      realPatchConfig.tun.autoDetectInterface;
  if (realPatchConfig.tun.routeExcludeAddress.isNotEmpty) {
    rawConfig['tun']['route-exclude-address'] =
        realPatchConfig.tun.routeExcludeAddress;
  }
  rawConfig['tun']['strict-route'] = realPatchConfig.tun.strictRoute;
  applyLinuxTunOffloadDefaults(
    rawConfig['tun'] as Map,
    isLinux: Platform.isLinux,
  );
  // TUN MTU is left to the core, which uses 9000.
  //
  // This used to be pinned to 1400 on the reasoning that 1500 exceeds what a
  // tunnel can carry once outer-protocol overhead is added. That reasoning
  // applies to the *physical* path, not to the TUN device: the MTU here is only
  // the size the OS hands the tunnel, and the core re-packetises to the real
  // path MTU afterwards. A large TUN MTU is what makes throughput good, because
  // the same traffic crosses the interface in roughly six times fewer packets —
  // which is exactly why the core defaults to 9000. Forcing 1400 was measurable
  // as "it used to be fast, now it isn't". A profile that sets its own mtu is
  // still respected, because nothing here overwrites it.
  rawConfig['geodata-loader'] = realPatchConfig.geodataLoader.name;
  applyDefaultSnifferIfDisabled(rawConfig);
  if (rawConfig['profile'] == null) {
    rawConfig['profile'] = {};
  }
  if (rawConfig['proxy-providers'] != null) {
    final proxyProviders = rawConfig['proxy-providers'] as Map;
    for (final key in proxyProviders.keys) {
      final proxyProvider = proxyProviders[key];
      if (proxyProvider['type'] != 'http') {
        continue;
      }
      if (proxyProvider['url'] != null) {
        proxyProvider['path'] = getProvidersFilePathInner(
          'proxies',
          proxyProvider['url'],
        );
      }
    }
  }
  if (rawConfig['rule-providers'] != null) {
    final ruleProviders = rawConfig['rule-providers'] as Map;
    for (final key in ruleProviders.keys) {
      final ruleProvider = ruleProviders[key];
      if (ruleProvider['type'] != 'http') {
        continue;
      }
      if (ruleProvider['url'] != null) {
        ruleProvider['path'] = getProvidersFilePathInner(
          'rules',
          ruleProvider['url'],
        );
      }
    }
  }
  rawConfig['profile']['store-selected'] = false;
  rawConfig['geox-url'] = _migrateGeoXUrl(realPatchConfig.geoXUrl).toJson();
  // Keep the geo databases current by themselves. They were only refreshed when
  // someone opened Tools > Resources and tapped update, which in practice means
  // never — and a stale GEOIP quietly breaks rules that depend on it (the
  // profile's `GEOIP,CN,DIRECT` starts tunnelling Chinese traffic abroad, and
  // the DNS fallback-filter's geoip check misjudges too). Daily is plenty: the
  // files change slowly and each check is conditional on the hash.
  //
  // Desktop only. On Android the core lives in a separate, memory-constrained
  // :remote process, and the updater kicks off an immediate bulk download of
  // geoip/geosite/ASN/mmdb — tens of megabytes — as soon as it decides the
  // files are a day old, on every config apply. That is a lot to ask of the
  // process that also has to answer the app, and losing it takes the proxy
  // list with it. Phones can refresh from Tools > Resources on demand.
  if (!system.isAndroid) {
    // Dart's unmetered ETag-based CoreController.maybeAutoUpdateGeoData() is
    // the single desktop geo auto-updater; disable Go's duplicate 24h ticker
    // to prevent concurrent writes and Windows mmap rename conflicts.
    rawConfig['geo-auto-update'] = false;
  }
  rawConfig['global-ua'] = realPatchConfig.globalUa ?? defaultUA;
  if (rawConfig['hosts'] == null) {
    rawConfig['hosts'] = {};
  }
  for (final host in realPatchConfig.hosts.entries) {
    rawConfig['hosts'][host.key] = host.value.splitByMultipleSeparators;
  }
  if (rawConfig['dns'] == null) {
    rawConfig['dns'] = {};
  }
  final isEnableDns = rawConfig['dns']['enable'] == true;
  const systemDns = 'system://';
  if (overrideDns || !isEnableDns) {
    final dns = realPatchConfig.dns;
    rawConfig['dns'] = dns.toJson();
    rawConfig['dns']['nameserver-policy'] = {};
    for (final entry in dns.nameserverPolicy.entries) {
      rawConfig['dns']['nameserver-policy'][entry.key] =
          entry.value.splitByMultipleSeparators;
    }
  } else if (!realPatchConfig.ipv6 && rawConfig['dns'] is Map) {
    rawConfig['dns']['ipv6'] = false;
  }
  if (appendSystemDns || !isEnableDns) {
    // Route local/DIRECT lookups only via direct-nameserver rather than mixing
    // system:// into the primary nameserver list (which leaks foreign DNS).
    final List<String> directNameserver = List<String>.from(
      rawConfig['dns']['direct-nameserver'] ?? [],
    );
    if (!directNameserver.contains(systemDns)) {
      rawConfig['dns']['direct-nameserver'] = [...directNameserver, systemDns];
    }
  }
  _mergeEssentialFakeIpFilters(rawConfig['dns']);
  List<String> rules = [];
  if (data.rules.isEmpty) {
    if (rawConfig['rules'] != null) {
      rules = List<String>.from(rawConfig['rules']);
    }
    if (addedRules.isNotEmpty) {
      final hasMatchPlaceholder = addedRules.any(
        (item) => item.ruleTarget?.toUpperCase() == 'MATCH',
      );
      String? replacementTarget;

      if (hasMatchPlaceholder) {
        for (int i = rules.length - 1; i >= 0; i--) {
          final parsed = Rule.parse(rules[i]);
          if (parsed.ruleAction == RuleAction.MATCH) {
            final target = parsed.ruleTarget;
            if (target != null && target.isNotEmpty) {
              replacementTarget = target;
              break;
            }
          }
        }
      }
      final List<String> finalAddedRules;

      if (replacementTarget?.isNotEmpty == true) {
        finalAddedRules = [];
        for (int i = 0; i < addedRules.length; i++) {
          final parsed = addedRules[i];
          if (parsed.ruleTarget?.toUpperCase() == 'MATCH') {
            finalAddedRules.add(
              parsed.copyWith(ruleTarget: replacementTarget).rawValue,
            );
          } else {
            finalAddedRules.add(addedRules[i].rawValue);
          }
        }
      } else {
        finalAddedRules = addedRules.map((e) => e.rawValue).toList();
      }
      rules = [...finalAddedRules, ...rules];
    }
  } else {
    rules = data.rules.map((item) => item.rawValue).toList();
  }
  if (data.proxyGroups.isNotEmpty) {
    rawConfig['proxy-groups'] = [
      for (final group in data.proxyGroups)
        Map<String, dynamic>.from(group.toJson())..removeWhere(
          (key, value) =>
              value == null ||
              key == 'id' ||
              key == 'profileId' ||
              key == 'order',
        ),
    ];
  }
  applyProtocolAndFailoverDefaults(rawConfig);
  final splitTunnel = realPatchConfig.splitTunnel;
  final splitProcesses = splitTunnel.processList
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty)
      .toList();
  final hasSplitTunnel =
      isDesktop &&
      splitTunnel.mode != SplitTunnelMode.off &&
      splitProcesses.isNotEmpty;
  if (hasSplitTunnel) {
    if (splitTunnel.mode == SplitTunnelMode.exclude) {
      // Excluded apps bypass the VPN completely, so keep their direct QUIC
      // ahead of blockQuicRule.
      rules = applyBlockQuicRule(rules, enabled: realPatchConfig.blockQuic);
      final excludeRules = [
        for (final name in splitProcesses) 'PROCESS-NAME,$name,DIRECT',
      ];
      rules = [...excludeRules, ...rules];
    } else {
      // Included apps use GLOBAL, so prepend blockQuicRule ahead of them so
      // their proxied QUIC (UDP/443) is rejected too.
      final includeRules = [
        for (final name in splitProcesses) 'PROCESS-NAME,$name,GLOBAL',
        'MATCH,DIRECT',
      ];
      rules = applyBlockQuicRule([
        ...includeRules,
        ...rules,
      ], enabled: realPatchConfig.blockQuic);
    }
    if (rawConfig['find-process-mode'] == FindProcessMode.off.name) {
      rawConfig['find-process-mode'] = FindProcessMode.strict.name;
    }
  } else {
    rules = applyBlockQuicRule(rules, enabled: realPatchConfig.blockQuic);
  }
  rawConfig['rules'] = rules;
  final yaml = await _encodeYaml(Map<String, dynamic>.from(rawConfig));
  return VM2(yaml, yaml.toMd5());
}

/// Ensures TLS/HTTP/QUIC sniffing is enabled when the profile/core returned the
/// Go zero-value disabled stub (`{enable: false, sniff: {}}`). Preserves any
/// profile that explicitly configured sniffer entries.
void applyDefaultSnifferIfDisabled(Map<dynamic, dynamic> rawConfig) {
  final existing = rawConfig['sniffer'];
  final existingSniff = existing is Map ? existing['sniff'] : null;
  final hasExplicitConfig =
      existing is Map &&
      (existing['enable'] == true ||
          (existingSniff is Map && existingSniff.isNotEmpty));
  if (!hasExplicitConfig) {
    rawConfig['sniffer'] = {
      'enable': true,
      'override-destination': true,
      'parse-pure-ip': true,
      'force-dns-mapping': true,
      'skip-domain': ['Mijia Cloud', '+.push.apple.com', 'dlg.io.mi.com'],
      'sniff': {
        'HTTP': {
          'ports': ['80', '8080-8880'],
          'override-destination': true,
        },
        'TLS': {
          'ports': ['443', '8443'],
        },
        'QUIC': {
          'ports': ['443', '8443'],
        },
      },
    };
  }
  final sniffer = rawConfig['sniffer'];
  if (sniffer is Map && sniffer['sniff'] is Map) {
    final normalizedSniff = <String, dynamic>{};
    for (final entry in (sniffer['sniff'] as Map).entries) {
      final key = entry.key.toString();
      final value = entry.value;
      if (value is Map && value['ports'] is List) {
        normalizedSniff[key] = <String, dynamic>{
          ...Map<String, dynamic>.from(value),
          'ports': (value['ports'] as List)
              .map((item) => item.toString())
              .toList(),
        };
      } else {
        normalizedSniff[key] = value;
      }
    }
    rawConfig['sniffer'] = <String, dynamic>{
      ...Map<String, dynamic>.from(sniffer),
      'sniff': normalizedSniff,
    };
  }
}

void _mergeEssentialFakeIpFilters(dynamic dnsConfig) {
  if (dnsConfig is! Map) return;
  if (dnsConfig['enable'] != true) return;
  if (dnsConfig['enhanced-mode'] != 'fake-ip') return;
  final filterMode =
      dnsConfig['fake-ip-filter-mode']?.toString().toLowerCase() ?? 'blacklist';
  if (filterMode == 'whitelist') {
    // In whitelist mode, adding entries to fake-ip-filter would force captive
    // portals and local domains INTO Fake-IP instead of bypassing it.
    return;
  }
  if (filterMode == 'rule') {
    const essentialRules = [
      'DOMAIN,dns.msftncsi.com,real-ip',
      'DOMAIN-SUFFIX,msftncsi.com,real-ip',
      'DOMAIN-SUFFIX,msftconnecttest.com,real-ip',
      'DOMAIN,captive.apple.com,real-ip',
      'DOMAIN,connectivitycheck.gstatic.com,real-ip',
      'DOMAIN-SUFFIX,local,real-ip',
      'DOMAIN-SUFFIX,arpa,real-ip',
      'DOMAIN-SUFFIX,pool.ntp.org,real-ip',
      'DOMAIN-WILDCARD,+.stun.*.*,real-ip',
      'DOMAIN-WILDCARD,+.stun.*.*.*,real-ip',
    ];
    final current = List<String>.from(
      (dnsConfig['fake-ip-filter'] as List?)?.map((e) => e.toString()) ??
          const [],
    );
    final seen = current.map((e) => e.toLowerCase()).toSet();
    final missing = [
      for (final rule in essentialRules)
        if (seen.add(rule.toLowerCase())) rule,
    ];
    if (missing.isNotEmpty) {
      final matchIndex = current.indexWhere(
        (e) => e.trimLeft().toUpperCase().startsWith('MATCH,'),
      );
      if (matchIndex >= 0) {
        current.insertAll(matchIndex, missing);
      } else {
        current.addAll(missing);
      }
      dnsConfig['fake-ip-filter'] = current;
    }
    return;
  }
  const essentials = [
    'dns.msftncsi.com',
    '+.msftncsi.com',
    '+.msftconnecttest.com',
    'captive.apple.com',
    'connectivitycheck.gstatic.com',
    '+.local',
    '+.arpa',
    '+.pool.ntp.org',
    '+.stun.*.*',
    '+.stun.*.*.*',
  ];
  final current = List<String>.from(
    (dnsConfig['fake-ip-filter'] as List?)?.map((e) => e.toString()) ??
        const [],
  );
  final seen = current.map((e) => e.toLowerCase()).toSet();
  var changed = false;
  for (final item in essentials) {
    if (seen.add(item.toLowerCase())) {
      current.add(item);
      changed = true;
    }
  }
  if (changed) {
    dnsConfig['fake-ip-filter'] = current;
  }
}

/// Enables TUN GSO offload on Linux desktop where sing-tun opens `/dev/net/tun`
/// with `IFF_VNET_HDR` and falls back with a warning if unsupported.
void applyLinuxTunOffloadDefaults(
  Map<dynamic, dynamic> tunConfig, {
  required bool isLinux,
}) {
  if (!isLinux) return;
  tunConfig['gso'] = true;
  final gsoMaxSize = tunConfig['gso-max-size'];
  if (gsoMaxSize == null || gsoMaxSize == 0) {
    tunConfig['gso-max-size'] = 65536;
  }
}

/// Rejects QUIC (UDP/443) rule target so browsers fall back to TCP/HTTP2 over TUN.
const blockQuicRule = 'AND,((NETWORK,UDP),(DST-PORT,443)),REJECT';

/// Prepends [blockQuicRule] when [enabled] is true unless a matching rule already exists.
List<String> applyBlockQuicRule(List<String> rules, {required bool enabled}) {
  if (!enabled) return rules;
  final alreadyPresent = rules.any((rule) {
    final normalized = rule.replaceAll(RegExp(r'\s+'), '').toUpperCase();
    return normalized == 'AND,((NETWORK,UDP),(DST-PORT,443)),REJECT' ||
        normalized == 'AND,((NETWORK,UDP),(DST-PORT,443)),REJECT-DROP' ||
        normalized == 'AND,((DST-PORT,443),(NETWORK,UDP)),REJECT' ||
        normalized == 'AND,((DST-PORT,443),(NETWORK,UDP)),REJECT-DROP';
  });
  if (alreadyPresent) return rules;
  return [blockQuicRule, ...rules];
}

/// Moves untouched geo URLs off GitHub Releases onto the jsDelivr mirror.
///
/// The default used to point at github.com, which is exactly the host that is
/// throttled or blocked for the users who most need these files. Changing the
/// default only helps fresh installs — everyone else has the old value
/// persisted — so rewrite it here as well.
///
/// Only values still equal to the old default are replaced, so a URL the user
/// (or their profile) deliberately set is never overwritten.
GeoXUrl _migrateGeoXUrl(GeoXUrl current) {
  const oldPrefix =
      'https://github.com/MetaCubeX/meta-rules-dat/releases/download/latest/';
  const newPrefix =
      'https://cdn.jsdelivr.net/gh/MetaCubeX/meta-rules-dat@release/';
  String swap(String url) =>
      url.startsWith(oldPrefix) ? url.replaceFirst(oldPrefix, newPrefix) : url;
  return current.copyWith(
    mmdb: swap(current.mmdb),
    asn: swap(current.asn),
    geoip: swap(current.geoip),
    geosite: swap(current.geosite),
  );
}

const _builtInProxyNames = {
  'DIRECT',
  'REJECT',
  'REJECT-DROP',
  'PASS',
  'COMPATIBLE',
  'GLOBAL',
};

bool _isRealServerNodeName(String name) {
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
    if (lower.contains(marker)) return false;
  }
  return true;
}

/// Applies protocol hardening defaults (uTLS fingerprint for VLESS-REALITY,
/// Cloudflare NTP for SS-2022 timestamp skew, smart-failover group defaults)
/// to [rawConfig] before handing the generated YAML to Mihomo.
void applyProtocolAndFailoverDefaults(Map<dynamic, dynamic> rawConfig) {
  final fp = rawConfig['global-client-fingerprint'];
  if (fp == null || (fp is String && fp.trim().isEmpty)) {
    rawConfig['global-client-fingerprint'] = 'chrome';
  }
  final ntp = rawConfig['ntp'];
  final hasExplicitNtp =
      ntp is Map &&
      (ntp['enable'] == true ||
          (ntp['server']?.toString().trim().isNotEmpty ?? false));
  if (!hasExplicitNtp) {
    rawConfig['ntp'] = {
      'enable': true,
      'server': 'time.cloudflare.com',
      'port': 123,
      'interval': 30,
      'write-to-system': false,
    };
  }
  _injectSmartFailoverGroupIfNeeded(rawConfig);
  _applyGroupHealthCheckDefaults(rawConfig['proxy-groups']);
}

void _injectSmartFailoverGroupIfNeeded(Map<dynamic, dynamic> rawConfig) {
  final rawGroups = rawConfig['proxy-groups'];
  if (rawGroups is! List || rawGroups.isEmpty) return;

  final hasAutoGroup = rawGroups.any(
    (g) => g is Map && (g['type'] == 'fallback' || g['type'] == 'url-test'),
  );
  if (hasAutoGroup) return;

  final rawProxies = rawConfig['proxies'];
  if (rawProxies is! List) return;

  final realServerNames = <String>[];
  for (final proxy in rawProxies) {
    if (proxy is! Map) continue;
    if (const {
      'direct',
      'reject',
      'pass',
      'compatible',
    }.contains(proxy['type']?.toString().toLowerCase())) {
      continue;
    }
    final name = proxy['name']?.toString().trim() ?? '';
    if (name.isEmpty ||
        _builtInProxyNames.contains(name.toUpperCase()) ||
        !_isRealServerNodeName(name)) {
      continue;
    }
    realServerNames.add(name);
  }
  if (realServerNames.length < 2) return;

  Map<dynamic, dynamic>? firstSelectGroup;
  for (final group in rawGroups) {
    if (group is Map && group['type'] == 'select' && group['proxies'] is List) {
      firstSelectGroup = group;
      break;
    }
  }
  if (firstSelectGroup == null) return;

  // An automatic group must never expand the chosen selector's membership.
  // Keep manual order and skip provider-only and single-node selectors.
  final allowed = realServerNames.toSet();
  final members = (firstSelectGroup['proxies'] as List)
      .whereType<String>()
      .where(allowed.contains)
      .toSet()
      .toList();
  if (members.length < 2) return;
  const failoverName = 'Smart Failover';
  if (allowed.contains(failoverName) ||
      rawGroups.any((g) => g is Map && g['name'] == failoverName)) {
    return;
  }
  final updatedSelectProxies = List<dynamic>.from(
    firstSelectGroup['proxies'] as List,
  );
  if (!updatedSelectProxies.contains(failoverName)) {
    updatedSelectProxies.add(failoverName);
    firstSelectGroup['proxies'] = updatedSelectProxies;
  }

  final updatedGroups = List<dynamic>.from(rawGroups)
    ..add(<String, dynamic>{
      'name': failoverName,
      'type': 'fallback',
      'proxies': members,
      'url': defaultTestUrl,
      'interval': 180,
      'timeout': 5000,
      'max-failed-times': 3,
      'lazy': true,
    });
  rawConfig['proxy-groups'] = updatedGroups;
}

/// Fills in health-check defaults on automatic proxy groups.
///
/// The core already health-checks every group that isn't `select`/`relay`, but
/// subscriptions frequently ship `url-test`/`fallback` groups without an
/// `interval`, so a node that has gone bad keeps being used until something
/// forces a re-test. That is a large part of why a tunnel "works but keeps
/// dropping" on a flaky server.
///
/// Only missing keys are filled, so an explicit value from the profile always
/// wins, and `select`/`relay` groups are left completely alone (the user's
/// manual choice must not be second-guessed, and the core rejects health-check
/// options there).
void _applyGroupHealthCheckDefaults(dynamic proxyGroups) {
  if (proxyGroups is! List) return;
  for (final group in proxyGroups) {
    if (group is! Map) continue;
    final type = group['type'];
    if (type != 'url-test' && type != 'fallback' && type != 'load-balance') {
      continue;
    }
    group['interval'] ??= 180;
    group['timeout'] ??= 5000;
    group['max-failed-times'] ??= 3;
    // Don't switch away for trivial latency noise (url-test only); without a
    // tolerance the group can flap between two similar nodes, which is itself
    // a source of unstable throughput.
    if (type == 'url-test') {
      group['tolerance'] ??= 50;
    }
    // `lazy` is left at the core's default (true), which only health-checks a
    // group while it is actually in use.
  }
}

Future<List<String>> shakingProfileTask(
  VM2<Iterable<int>, Iterable<int>> data,
) async {
  return compute<
    VM3<Iterable<int>, Iterable<int>, RootIsolateToken>,
    List<String>
  >(_shakingProfileTask, VM3(data.a, data.b, RootIsolateToken.instance!));
}

Future<List<String>> _shakingProfileTask(
  VM3<Iterable<int>, Iterable<int>, RootIsolateToken> data,
) async {
  final profileIds = data.a;
  final scriptIds = data.b;
  final token = data.c;
  BackgroundIsolateBinaryMessenger.ensureInitialized(token);
  final profilesDir = Directory(await appPath.profilesPath);
  final scriptsDir = Directory(await appPath.scriptsDirPath);
  final providersDir = Directory(await appPath.getProvidersRootPath());
  final List<String> targets = [];
  void scanDirectory(
    Directory dir,
    Iterable<int> baseNames, {
    bool skipProvidersFolder = false,
  }) {
    if (!dir.existsSync()) return;
    final entities = dir.listSync(recursive: false, followLinks: false);

    for (final entity in entities) {
      if (entity is File) {
        final id = basenameWithoutExtension(entity.path);
        if (!baseNames.contains(int.tryParse(id))) {
          targets.add(entity.path);
        }
      } else if (skipProvidersFolder && entity is Directory) {
        if (basename(entity.path) == 'providers') {
          continue;
        }
      }
    }
  }

  scanDirectory(profilesDir, profileIds, skipProvidersFolder: true);
  scanDirectory(providersDir, profileIds);
  scanDirectory(scriptsDir, scriptIds);
  return targets;
}

Future<String> encodeLogsTask(List<Log> data) async {
  return compute<List<Log>, String>(_encodeLogsTask, data);
}

Future<String> _encodeLogsTask(List<Log> data) async {
  final logsRaw = data.map((item) => item.toString());
  final logsRawString = logsRaw.join('\n');
  return logsRawString;
}

Future<MigrationData> oldToNowTask(Map<String, Object?> data) async {
  final homeDir = await appPath.homeDirPath;
  return compute<VM3<Map<String, Object?>, String, String>, MigrationData>(
    _oldToNowTask,
    VM3(data, homeDir, homeDir),
  );
}

Future<MigrationData> _oldToNowTask(
  VM3<Map<String, Object?>, String, String> data,
) async {
  final configMap = data.a;
  final sourcePath = data.b;
  final targetPath = data.c;

  final accessControlMap = configMap['accessControl'];
  final isAccessControl = configMap['isAccessControl'];
  if (accessControlMap != null) {
    (accessControlMap as Map)['enable'] = isAccessControl;
    if (configMap['vpnProps'] != null) {
      final vpnPropsRaw = configMap['vpnProps'] as Map;
      vpnPropsRaw['accessControl'] = accessControlMap;
    }
  }
  if (configMap['vpnProps'] != null) {
    final vpnPropsRaw = configMap['vpnProps'] as Map;
    vpnPropsRaw['accessControlProps'] = vpnPropsRaw['accessControl'];
  }
  configMap['davProps'] = configMap['dav'];
  final appSettingProps =
      configMap['appSetting'] as Map<String, dynamic>? ?? {};
  appSettingProps['restoreStrategy'] = appSettingProps['recoveryStrategy'];
  configMap['appSettingProps'] = appSettingProps;
  configMap['proxiesStyleProps'] = configMap['proxiesStyle'];
  configMap['proxiesStyleProps'] = configMap['proxiesStyle'];
  // final overwriteMap = configMap['overwrite'] as Map? ?? {};
  // configMap['overwriteType'] = overwriteMap['type'];
  // configMap['scriptId'] = overwriteMap['scriptOverwrite'];
  List rawScripts = configMap['scripts'] as List<dynamic>? ?? [];
  if (rawScripts.isEmpty) {
    final scriptPropsJson = configMap['scriptProps'] as Map<String, dynamic>?;
    if (scriptPropsJson != null) {
      rawScripts = scriptPropsJson['scripts'] as List<dynamic>? ?? [];
    }
  }
  final Map<String, int> idMap = {};
  final List<Script> scripts = [];
  for (final rawScript in rawScripts) {
    final id = rawScript['id'] as String?;
    final content = rawScript['content'] as String?;
    final label = rawScript['label'] as String?;
    if (id == null || content == null || label == null) {
      continue;
    }
    final newId = idMap.updateCacheValue(rawScript['id'], () => snowflake.id);
    final path = _getScriptPath(targetPath, newId.toString());
    final file = File(path);
    await file.safeWriteAsString(content);
    scripts.add(
      Script(id: newId, label: label, lastUpdateTime: DateTime.now()),
    );
  }
  final List rawRules = configMap['rules'] as List<dynamic>? ?? [];
  final List<Rule> rules = [];
  final List<ProfileRuleLink> links = [];
  for (final rawRule in rawRules) {
    final id = idMap.updateCacheValue(rawRule['id'], () => snowflake.id);
    rawRule['id'] = id;
    final value = rawRule['value'] ?? '';
    rules.add(Rule.parse(value, id: id));
    links.add(ProfileRuleLink(ruleId: id));
  }
  final List rawProfiles = configMap['profiles'] as List<dynamic>? ?? [];
  final List<Profile> profiles = [];
  for (final rawProfile in rawProfiles) {
    final rawId = rawProfile['id'] as String?;
    if (rawId == null) {
      continue;
    }
    final profileId = idMap.updateCacheValue(rawId, () => snowflake.id);
    rawProfile['id'] = profileId;
    final overwrite = rawProfile['overwrite'] as Map?;
    if (overwrite != null) {
      final standardOverwrite = overwrite['standardOverwrite'] as Map?;
      if (standardOverwrite != null) {
        final addedRules = standardOverwrite['addedRules'] as List? ?? [];
        for (final addRule in addedRules) {
          final id = idMap.updateCacheValue(addRule['id'], () => snowflake.id);
          final value = addRule['value'] ?? '';
          rules.add(Rule.parse(value, id: id));
          links.add(
            ProfileRuleLink(
              profileId: profileId,
              ruleId: id,
              scene: RuleScene.added,
            ),
          );
        }
        final disabledRuleIds = standardOverwrite['disabledRuleIds'] as List?;
        if (disabledRuleIds != null) {
          for (final disabledRuleId in disabledRuleIds) {
            final newDisabledRuleId = idMap[disabledRuleId];
            if (newDisabledRuleId != null) {
              links.add(
                ProfileRuleLink(
                  profileId: profileId,
                  ruleId: newDisabledRuleId,
                  scene: RuleScene.disabled,
                ),
              );
            }
          }
        }
      }
      final scriptOverwrite = overwrite['scriptOverwrite'] as Map?;
      if (scriptOverwrite != null) {
        final scriptId = scriptOverwrite['scriptId'] as String?;
        rawProfile['scriptId'] = scriptId != null ? idMap[scriptId] : null;
      }
      rawProfile['overwriteType'] = overwrite['type'];
    }

    final sourceFile = File(_getProfilePath(sourcePath, rawId));
    final targetFilePath = _getProfilePath(targetPath, profileId.toString());
    await sourceFile.safeCopy(targetFilePath);
    profiles.add(Profile.fromJson(rawProfile));
  }
  final currentProfileId = configMap['currentProfileId'];
  configMap['currentProfileId'] = currentProfileId != null
      ? idMap[currentProfileId]
      : null;
  return MigrationData(
    configMap: configMap,
    profiles: profiles,
    rules: rules,
    scripts: scripts,
    links: links,
  );
}

Future<String> backupTask(
  Map<String, dynamic> configMap,
  Iterable<String> fileNames,
) async {
  return compute<
    VM3<Map<String, dynamic>, Iterable<String>, RootIsolateToken>,
    String
  >(_backupTask, VM3(configMap, fileNames, RootIsolateToken.instance!));
}

Future<String> _backupTask<T>(
  VM3<Map<String, dynamic>, Iterable<String>, RootIsolateToken> args,
) async {
  final configMap = args.a;
  final fileNames = args.b;
  final token = args.c;
  BackgroundIsolateBinaryMessenger.ensureInitialized(token);
  final dbPath = await appPath.databasePath;
  final configStr = json.encode(configMap);
  final profilesDir = Directory(await appPath.profilesPath);
  final scriptsDir = Directory(await appPath.scriptsDirPath);
  final tempZipFilePath = await appPath.tempFilePath;
  final tempDBFile = File(await appPath.tempFilePath);
  final tempConfigFile = File(await appPath.tempFilePath);
  final dbFile = File(dbPath);
  if (await dbFile.exists()) {
    await dbFile.copy(tempDBFile.path);
  }
  final encoder = ZipFileEncoder();
  encoder.create(tempZipFilePath);
  await tempConfigFile.writeAsString(configStr);
  await encoder.addFile(tempDBFile, backupDatabaseName);
  await encoder.addFile(tempConfigFile, configJsonName);
  if (await profilesDir.exists()) {
    await encoder.addDirectory(
      profilesDir,
      filter: (file, _) {
        if (!fileNames.contains(basename(file.path))) {
          return ZipFileOperation.skip;
        }
        return ZipFileOperation.include;
      },
    );
  }
  if (await scriptsDir.exists()) {
    await encoder.addDirectory(
      scriptsDir,
      filter: (file, _) {
        if (!fileNames.contains(basename(file.path))) {
          return ZipFileOperation.skip;
        }
        return ZipFileOperation.include;
      },
    );
  }
  encoder.close();
  await tempConfigFile.safeDelete();
  await tempDBFile.safeDelete();
  return tempZipFilePath;
}

Future<MigrationData> restoreTask() async {
  return compute<RootIsolateToken, MigrationData>(
    _restoreTask,
    RootIsolateToken.instance!,
  );
}

String? resolveSafeArchiveEntryPath(String restoreDir, String entryName) {
  final normalizedRestoreDir = normalize(restoreDir);
  final cleanName = entryName.replaceAll('\\', '/');
  if (cleanName.isEmpty ||
      cleanName.startsWith('/') ||
      RegExp(r'^[a-zA-Z]:').hasMatch(cleanName) ||
      posix.isAbsolute(cleanName) ||
      path_pkg.windows.isAbsolute(cleanName) ||
      path_pkg.windows.rootPrefix(cleanName).isNotEmpty ||
      isAbsolute(cleanName)) {
    return null;
  }
  final segments = cleanName.split('/');
  if (segments.any((s) => s == '..')) {
    return null;
  }
  final outPath = normalize(joinAll([normalizedRestoreDir, ...segments]));
  if (!isWithin(normalizedRestoreDir, outPath)) {
    return null;
  }
  return outPath;
}

Future<MigrationData> _restoreTask(RootIsolateToken token) async {
  BackgroundIsolateBinaryMessenger.ensureInitialized(token);
  final backupFilePath = await appPath.backupFilePath;
  final restoreDirPath = await appPath.restoreDirPath;
  final homeDirPath = await appPath.homeDirPath;
  final zipDecoder = ZipDecoder();
  final input = InputFileStream(backupFilePath);
  final archive = zipDecoder.decodeStream(input);
  final normalizedRestoreDir = normalize(restoreDirPath);
  final dir = Directory(normalizedRestoreDir);
  await dir.create(recursive: true);
  for (final file in archive.files) {
    if (!file.isFile) continue;
    final outPath = resolveSafeArchiveEntryPath(
      normalizedRestoreDir,
      file.name,
    );
    if (outPath == null) {
      throw currentAppLocalizations.invalidBackupFile;
    }
    await File(outPath).parent.create(recursive: true);
    final outputStream = OutputFileStream(outPath);
    file.writeContent(outputStream);
    await outputStream.close();
  }
  await input.close();
  final restoreConfigFile = File(join(restoreDirPath, configJsonName));
  if (!await restoreConfigFile.exists()) {
    throw currentAppLocalizations.invalidBackupFile;
  }
  final restoreConfigMap =
      json.decode(await restoreConfigFile.readAsString())
          as Map<String, Object?>?;
  final version = restoreConfigMap?['version'] ?? 0;
  MigrationData migrationData = MigrationData(configMap: restoreConfigMap);
  if (version == 0 && restoreConfigMap != null) {
    migrationData = await _oldToNowTask(
      VM3(restoreConfigMap, restoreDirPath, homeDirPath),
    );
    return migrationData;
  }
  final backupDatabaseFile = File(join(restoreDirPath, backupDatabaseName));
  if (!await backupDatabaseFile.exists()) {
    return migrationData;
  }
  final database = Database(
    driftDatabase(
      name: 'database',
      native: DriftNativeOptions(
        databaseDirectory: () async => Directory(restoreDirPath),
      ),
    ),
  );
  final results = await Future.wait([
    database.profilesDao.query().get(),
    database.scriptsDao.query().get(),
    database.rules.all().map((item) => item.toRule()).get(),
    database.profileRuleLinks.all().map((item) => item.toLink()).get(),
    database.proxyGroups.all().map((item) => item.toProxyGroup()).get(),
  ]);
  final profiles = results[0].cast<Profile>();
  final scripts = results[1].cast<Script>();
  final profilesMigration = profiles.map(
    (item) => VM2(
      _getProfilePath(restoreDirPath, item.id.toString()),
      _getProfilePath(homeDirPath, item.id.toString()),
    ),
  );
  final scriptsMigration = scripts.map(
    (item) => VM2(
      _getScriptPath(restoreDirPath, item.id.toString()),
      _getScriptPath(homeDirPath, item.id.toString()),
    ),
  );
  await _copyWithMapList([...profilesMigration, ...scriptsMigration]);
  migrationData = migrationData.copyWith(
    profiles: profiles,
    scripts: scripts,
    rules: results[2].cast<Rule>(),
    links: results[3].cast<ProfileRuleLink>(),
    proxyGroups: results[4].cast<ProxyGroup>(),
  );
  await database.close();
  return migrationData;
}

Future<void> _copyWithMapList(List<VM2<String, String>> copyMapList) async {
  await Future.wait(
    copyMapList.map((item) => File(item.a).safeCopy(item.b)).toList(),
  );
}

String _getScriptPath(String root, String fileName) {
  return join(root, 'scripts', '$fileName.js');
}

String _getProfilePath(String root, String fileName) {
  return join(root, 'profiles', '$fileName.yaml');
}

Future<List<T>> mapListTask<T, S>(List<S> results, T Function(S) mapper) async {
  return compute<VM2<List<S>, T Function(S)>, List<T>>(
    _mapListTask,
    VM2(results, mapper),
  );
}

Future<List<T>> _mapListTask<T, S>(VM2<List<S>, T Function(S)> vm2) async {
  final results = vm2.a;
  final mapper = vm2.b;
  return results.map((item) => mapper(item)).toList();
}
