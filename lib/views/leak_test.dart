import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/common/leak_evidence.dart';
import 'package:longyunvpn/l10n/l10n.dart';
import 'package:longyunvpn/providers/providers.dart';
import 'package:longyunvpn/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ── Model ────────────────────────────────────────────────────────────────────

enum _CheckState { pending, running, pass, warn, fail }

class _CheckRow {
  final String title;
  final _CheckState state;
  final String? value;
  final String? detail;

  const _CheckRow(
    this.title, {
    this.state = _CheckState.pending,
    this.value,
    this.detail,
  });
}

// ── View ─────────────────────────────────────────────────────────────────────

class LeakTestView extends ConsumerStatefulWidget {
  const LeakTestView({super.key});

  @override
  ConsumerState<LeakTestView> createState() => _LeakTestViewState();
}

class _LeakTestViewState extends ConsumerState<LeakTestView> {
  bool _running = false;
  LeakVerdict _verdict = LeakVerdict.none;
  _CheckRow? _exitRow;
  _CheckRow? _realRow;
  _CheckRow? _ipv6Row;
  _CheckRow? _dnsRow;
  _CheckRow? _stunRow;

  int _generation = 0;

  // A result belongs to one connection and one routing configuration.
  void _invalidate() {
    if (!_running && _verdict == LeakVerdict.none) return;
    setState(() {
      _generation++;
      _running = false;
      _verdict = LeakVerdict.none;
      _exitRow = _realRow = _ipv6Row = _dnsRow = _stunRow = null;
    });
  }

  // Pair each direct request with the same endpoint via the local mixed
  // port. DIRECT bypasses the HTTP proxy only, so TUN can still capture it.
  Future<String?> _probeHttp({required bool ipv6, int? viaPort}) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 6)
      ..findProxy = (_) =>
          viaPort == null ? 'DIRECT' : 'PROXY localhost:$viaPort';
    try {
      final uri = Uri.https(ipv6 ? 'api6.ipify.org' : 'api.ipify.org', '/');
      final response = await client
          .getUrl(uri)
          .then((req) => req.close())
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != HttpStatus.ok) return null;
      final value = await utf8.decoder
          .bind(response)
          .join()
          .timeout(const Duration(seconds: 4));
      final address = InternetAddress.tryParse(value.trim());
      final family = ipv6 ? InternetAddressType.IPv6 : InternetAddressType.IPv4;
      return address?.type == family ? address?.address : null;
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }

  Future<void> _run() async {
    if (_running) return;
    final l = context.appLocalizations;
    if (!ref.read(isStartProvider) || ref.read(suspendProvider)) {
      _invalidate();
      setState(() => _verdict = LeakVerdict.notConnected);
      return;
    }
    if (system.isAndroid) {
      final allowed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          scrollable: true,
          title: Text(l.leakTestTitle),
          content: Text(l.probeNotice),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l.leakTestRun),
            ),
          ],
        ),
      );
      if (!mounted ||
          allowed != true ||
          !ref.read(isStartProvider) ||
          ref.read(suspendProvider)) {
        return;
      }
    }
    final generation = ++_generation;
    final config = ref.read(patchClashConfigProvider);
    final tun = system.isAndroid
        ? ref.read(vpnSettingProvider.select((s) => s.enable))
        : ref.read(realTunEnableProvider);
    final needsStrict = system.isWindows && tun && !config.tun.strictRoute;
    setState(() {
      _running = true;
      _verdict = LeakVerdict.none;
      _exitRow = _CheckRow(l.leakTestRowExitIp, state: _CheckState.running);
      _realRow = _CheckRow(l.leakTestRowRealIp, state: _CheckState.running);
      _ipv6Row = _CheckRow(l.leakTestRowIpv6, state: _CheckState.running);
      _dnsRow = _CheckRow(l.leakTestRowDns, state: _CheckState.running);
      _stunRow = _CheckRow(l.leakTestRowStun, state: _CheckState.running);
    });

    try {
      final (exit, direct, exit6, direct6, dns, stun) = await (
        _probeHttp(ipv6: false, viaPort: config.mixedPort),
        _probeHttp(ipv6: false),
        _probeHttp(ipv6: true, viaPort: config.mixedPort),
        _probeHttp(ipv6: true),
        _probeDnsLeak(),
        _probeUdpStunIp(),
      ).wait;
      if (!mounted || generation != _generation) return;
      final evidence = LeakEvidence(
        tun: tun,
        exit: exit,
        direct: direct,
        exit6: exit6,
        direct6: direct6,
        dns: dns.udp53ReflectIp,
        stun: stun,
        strictRequired: needsStrict,
      );
      final unknown = l.leakTestCouldNotDetermine;
      final httpMatch = evidence.http == ProbeResult.match;
      final proxyBypass = !tun && httpMatch;
      final httpOk = evidence.http != ProbeResult.unknown && tun == httpMatch;
      final dnsOk = evidence.dnsResult == ProbeResult.match && !needsStrict;
      final dnsDetail = [
        if (needsStrict) l.tunDnsWarning,
        if (dns.fakeIpActive) l.leakTestDnsTunCaptured,
        if (evidence.dnsResult == ProbeResult.different) l.leakTestMismatch,
        if (evidence.dnsResult == ProbeResult.match) l.leakTestDnsMatchExit,
      ].join(' ');
      setState(() {
        _running = false;
        _verdict = evidence.verdict;
        _exitRow = _CheckRow(
          l.leakTestRowExitIp,
          state: exit == null ? _CheckState.fail : _CheckState.pass,
          value: exit ?? unknown,
        );
        _realRow = _CheckRow(
          l.leakTestRowRealIp,
          state: proxyBypass
              ? _CheckState.fail
              : httpOk
              ? _CheckState.pass
              : _CheckState.warn,
          value: direct ?? unknown,
          detail: evidence.http == ProbeResult.unknown
              ? unknown
              : proxyBypass
              ? l.leakTestSameAsReal
              : httpMatch
              ? l.leakTestTunCapturesAll
              : tun
              ? l.leakTestMismatch
              : l.leakTestDiffersFromReal,
        );
        _ipv6Row = _CheckRow(
          l.leakTestRowIpv6,
          state: evidence.ipv6 == ProbeResult.match
              ? _CheckState.pass
              : _CheckState.warn,
          value: direct6 ?? l.leakTestIpv6None,
          detail: switch (evidence.ipv6) {
            ProbeResult.match => l.leakTestTunCapturesAll,
            ProbeResult.different => l.leakTestMismatch,
            ProbeResult.unknown => unknown,
          },
        );
        _dnsRow = _CheckRow(
          l.leakTestRowDns,
          state: dnsOk ? _CheckState.pass : _CheckState.warn,
          value: dns.udp53ReflectIp ?? unknown,
          detail: dnsDetail.isEmpty ? null : dnsDetail,
        );
        _stunRow = _CheckRow(
          l.leakTestRowStun,
          state: evidence.stunResult == ProbeResult.match
              ? _CheckState.pass
              : _CheckState.warn,
          value: stun ?? unknown,
          detail: switch (evidence.stunResult) {
            ProbeResult.match => l.leakTestStunTunneled,
            ProbeResult.different => l.leakTestMismatch,
            ProbeResult.unknown => null,
          },
        );
      });
    } catch (_) {
      if (!mounted || generation != _generation) return;
      _invalidate();
      setState(() => _verdict = LeakVerdict.error);
    }
  }

  Future<_DnsProbeResult> _probeDnsLeak() async {
    var fakeIpActive = false;
    try {
      final addrs = await InternetAddress.lookup(
        'google.com',
      ).timeout(const Duration(seconds: 3));
      if (addrs.isNotEmpty) {
        final first = addrs.first;
        final raw = first.rawAddress;
        if (first.type == InternetAddressType.IPv4 &&
            raw.length == 4 &&
            raw[0] == 198 &&
            (raw[1] == 18 || raw[1] == 19)) {
          fakeIpActive = true;
        }
      }
    } catch (_) {}

    final udpIp = await _probeGoogleDnsTxtOverUdp();
    return _DnsProbeResult(fakeIpActive: fakeIpActive, udp53ReflectIp: udpIp);
  }

  Future<String?> _probeGoogleDnsTxtOverUdp() async {
    RawDatagramSocket? socket;
    try {
      socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
      final query = buildDnsTxtQuery('o-o.myaddr.l.google.com', id: 0x4C59);
      socket.send(query, InternetAddress('8.8.8.8'), 53);
      final completer = Completer<String?>();
      final sub = socket.listen(
        (event) {
          if (event == RawSocketEvent.read) {
            final dg = socket?.receive();
            if (dg != null && !completer.isCompleted) {
              completer.complete(parseDnsTxtResponseIp(dg.data));
            }
          }
        },
        onError: (Object _) {
          if (!completer.isCompleted) completer.complete(null);
        },
      );
      try {
        return await completer.future.timeout(
          const Duration(seconds: 3),
          onTimeout: () => null,
        );
      } finally {
        await sub.cancel();
      }
    } catch (_) {
      return null;
    } finally {
      socket?.close();
    }
  }

  Future<String?> _probeUdpStunIp() async {
    RawDatagramSocket? socket;
    try {
      final addrs = await InternetAddress.lookup(
        'stun.l.google.com',
        type: InternetAddressType.IPv4,
      ).timeout(const Duration(seconds: 3));
      if (addrs.isEmpty) return null;
      socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
      final rng = Random();
      final txnId = Uint8List.fromList(
        List<int>.generate(12, (_) => rng.nextInt(256)),
      );
      final req = buildStunBindingRequest(txnId);
      socket.send(req, addrs.first, 19302);
      final completer = Completer<String?>();
      final sub = socket.listen(
        (event) {
          if (event == RawSocketEvent.read) {
            final dg = socket?.receive();
            if (dg != null && !completer.isCompleted) {
              completer.complete(parseStunMappedIpv4(dg.data, txnId));
            }
          }
        },
        onError: (Object _) {
          if (!completer.isCompleted) completer.complete(null);
        },
      );
      try {
        return await completer.future.timeout(
          const Duration(seconds: 3),
          onTimeout: () => null,
        );
      } finally {
        await sub.cancel();
      }
    } catch (_) {
      return null;
    } finally {
      socket?.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(isStartProvider, (_, _) => _invalidate());
    ref.listen(suspendProvider, (_, _) => _invalidate());
    ref.listen(realTunEnableProvider, (_, _) => _invalidate());
    ref.listen(selectedMapProvider, (_, _) => _invalidate());
    ref.listen(
      networkSettingProvider.select((s) => s.systemProxy),
      (_, _) => _invalidate(),
    );
    ref.listen(
      vpnSettingProvider.select((s) => s.enable),
      (_, _) => _invalidate(),
    );
    ref.listen(
      patchClashConfigProvider.select((s) => (s.mode, s.tun, s.mixedPort)),
      (_, _) => _invalidate(),
    );
    final l = context.appLocalizations;
    final theme = Theme.of(context);
    final rows = [
      _exitRow,
      _realRow,
      _ipv6Row,
      _stunRow,
      _dnsRow,
    ].whereType<_CheckRow>().toList();
    return CommonScaffold(
      title: l.leakTestTitle,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Text(l.leakTestIntro, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          if (_verdict != LeakVerdict.none)
            _VerdictBanner(verdict: _verdict, l: l),
          if (rows.isNotEmpty) ...[
            const SizedBox(height: 8),
            Card(
              elevation: 0,
              color: theme.colorScheme.surfaceContainerLow,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < rows.length; i++) ...[
                    _CheckRowTile(row: rows[i]),
                    if (i < rows.length - 1) const Divider(height: 0),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _running ? null : _run,
            icon: _running
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.security),
            label: Text(_running ? l.leakTestRunning : l.leakTestRun),
          ),
          const SizedBox(height: 16),
          Text(
            l.leakTestFootnote,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _VerdictBanner extends StatelessWidget {
  final LeakVerdict verdict;
  final AppLocalizations l;

  const _VerdictBanner({required this.verdict, required this.l});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (Color color, IconData icon, String text) = switch (verdict) {
      LeakVerdict.protected => (
        Colors.green,
        Icons.verified_user,
        l.leakTestVerdictProtected,
      ),
      LeakVerdict.leak => (
        theme.colorScheme.error,
        Icons.error,
        l.leakTestVerdictLeak,
      ),
      LeakVerdict.warn => (
        Colors.orange,
        Icons.warning_amber,
        l.leakTestVerdictWarn,
      ),
      LeakVerdict.error => (
        theme.colorScheme.error,
        Icons.cloud_off,
        l.leakTestVerdictError,
      ),
      LeakVerdict.notConnected => (
        theme.colorScheme.onSurfaceVariant,
        Icons.vpn_key_off,
        l.leakTestNotConnected,
      ),
      LeakVerdict.none => (theme.colorScheme.onSurfaceVariant, Icons.info, ''),
    };
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: color.withValues(alpha: 0.10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: color.withValues(alpha: 0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckRowTile extends StatelessWidget {
  final _CheckRow row;

  const _CheckRowTile({required this.row});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (Color color, Widget leading) = switch (row.state) {
      _CheckState.running => (
        theme.colorScheme.onSurfaceVariant,
        const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      _CheckState.pass => (Colors.green, const Icon(Icons.check_circle)),
      _CheckState.warn => (Colors.orange, const Icon(Icons.warning_amber)),
      _CheckState.fail => (theme.colorScheme.error, const Icon(Icons.error)),
      _CheckState.pending => (
        theme.colorScheme.onSurfaceVariant,
        const Icon(Icons.circle_outlined),
      ),
    };
    return ListTile(
      leading: IconTheme.merge(
        data: IconThemeData(color: color),
        child: leading,
      ),
      title: Text(row.title, style: theme.textTheme.bodyMedium),
      subtitle: row.detail != null
          ? Text(row.detail!, style: TextStyle(color: color))
          : null,
      trailing: row.value != null
          ? Text(
              row.value!,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            )
          : null,
    );
  }
}

class _DnsProbeResult {
  final bool fakeIpActive;
  final String? udp53ReflectIp;

  const _DnsProbeResult({required this.fakeIpActive, this.udp53ReflectIp});
}

Uint8List buildStunBindingRequest(Uint8List txnId) {
  final pkt = Uint8List(20);
  pkt[0] = 0x00;
  pkt[1] = 0x01; // Binding Request
  pkt[4] = 0x21;
  pkt[5] = 0x12;
  pkt[6] = 0xA4;
  pkt[7] = 0x42; // Magic Cookie
  for (var i = 0; i < 12 && i < txnId.length; i++) {
    pkt[8 + i] = txnId[i];
  }
  return pkt;
}

String? parseStunMappedIpv4(Uint8List packet, [Uint8List? expectedTxnId]) {
  if (packet.length < 20) return null;
  final msgType = (packet[0] << 8) | packet[1];
  if (msgType != 0x0101) return null;
  if (packet[4] != 0x21 ||
      packet[5] != 0x12 ||
      packet[6] != 0xA4 ||
      packet[7] != 0x42) {
    return null;
  }
  if (expectedTxnId != null && expectedTxnId.length == 12) {
    for (var i = 0; i < 12; i++) {
      if (packet[8 + i] != expectedTxnId[i]) return null;
    }
  }
  final msgLen = (packet[2] << 8) | packet[3];
  final end = min(20 + msgLen, packet.length);
  String? mappedFallback;
  var offset = 20;
  while (offset + 4 <= end) {
    final attrType = (packet[offset] << 8) | packet[offset + 1];
    final attrLen = (packet[offset + 2] << 8) | packet[offset + 3];
    final valStart = offset + 4;
    offset = valStart + ((attrLen + 3) & ~3);
    if (valStart + attrLen > end) break;
    if (attrLen >= 8 && packet[valStart + 1] == 0x01) {
      if (attrType == 0x0020) {
        return '${packet[valStart + 4] ^ 0x21}.'
            '${packet[valStart + 5] ^ 0x12}.'
            '${packet[valStart + 6] ^ 0xA4}.'
            '${packet[valStart + 7] ^ 0x42}';
      }
      if (attrType == 0x0001) {
        mappedFallback ??=
            '${packet[valStart + 4]}.'
            '${packet[valStart + 5]}.'
            '${packet[valStart + 6]}.'
            '${packet[valStart + 7]}';
      }
    }
  }
  return mappedFallback;
}

Uint8List buildDnsTxtQuery(String domain, {int id = 0x1234}) {
  final out = BytesBuilder();
  out.addByte((id >> 8) & 0xFF);
  out.addByte(id & 0xFF);
  out.add(const [0x01, 0x00]); // Standard query, recursion desired
  out.add(const [0x00, 0x01]); // QDCOUNT = 1
  out.add(const [0x00, 0x00, 0x00, 0x00, 0x00, 0x00]); // AN/NS/AR = 0
  for (final label in domain.split('.')) {
    if (label.isEmpty) continue;
    final bytes = ascii.encode(label);
    out.addByte(bytes.length & 0x3F);
    out.add(bytes);
  }
  out.addByte(0x00);
  out.add(const [0x00, 0x10]); // QTYPE = TXT (16)
  out.add(const [0x00, 0x01]); // QCLASS = IN (1)
  return out.toBytes();
}

int _skipDnsName(Uint8List packet, int offset) {
  var pos = offset;
  while (pos < packet.length) {
    final len = packet[pos];
    if (len == 0) return pos + 1;
    if ((len & 0xC0) == 0xC0) return pos + 2;
    pos += 1 + len;
  }
  return packet.length;
}

String? parseDnsTxtResponseIp(Uint8List packet) {
  if (packet.length < 12) return null;
  final qdCount = (packet[4] << 8) | packet[5];
  final anCount = (packet[6] << 8) | packet[7];
  if (anCount <= 0) return null;
  var pos = 12;
  for (var i = 0; i < qdCount && pos < packet.length; i++) {
    pos = _skipDnsName(packet, pos);
    pos += 4;
  }
  for (var i = 0; i < anCount && pos + 10 <= packet.length; i++) {
    pos = _skipDnsName(packet, pos);
    if (pos + 10 > packet.length) break;
    final type = (packet[pos] << 8) | packet[pos + 1];
    final rdLen = (packet[pos + 8] << 8) | packet[pos + 9];
    pos += 10;
    if (pos + rdLen > packet.length) break;
    if (type == 16 && rdLen > 1) {
      final txtLen = packet[pos];
      if (pos + 1 + txtLen <= pos + rdLen) {
        final rawTxt = utf8.decode(
          packet.sublist(pos + 1, pos + 1 + txtLen),
          allowMalformed: true,
        );
        final candidate = rawTxt.trim().replaceAll('"', '');
        final parsed = InternetAddress.tryParse(candidate);
        if (parsed != null) return parsed.address;
      }
    }
    pos += rdLen;
  }
  return null;
}
