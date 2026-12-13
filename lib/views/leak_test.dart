import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/l10n/l10n.dart';
import 'package:longyunvpn/models/models.dart';
import 'package:longyunvpn/providers/providers.dart';
import 'package:longyunvpn/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ── Model ────────────────────────────────────────────────────────────────────

enum _CheckState { pending, running, pass, warn, fail }

enum _Verdict { none, protected, leak, warn, error, notConnected }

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
  _Verdict _verdict = _Verdict.none;
  _CheckRow? _exitRow;
  _CheckRow? _realRow;
  _CheckRow? _ipv6Row;
  _CheckRow? _dnsRow;
  _CheckRow? _stunRow;

  /// A Dio that always bypasses the proxy, so it reports the machine's real
  /// (untunneled) address. Mirrors the DIRECT client the panel API uses.
  Dio _directDio() {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 8),
        receiveTimeout: const Duration(seconds: 8),
      ),
    );
    dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final client = HttpClient();
        client.findProxy = (_) => 'DIRECT';
        return client;
      },
    );
    return dio;
  }

  Future<IpInfo?> _directIpv4() async {
    final sources = <String, IpInfo Function(Map<String, dynamic>)>{
      'https://api.ip.sb/geoip': IpInfo.fromIpSbJson,
      'https://ipwho.is': IpInfo.fromIpWhoIsJson,
    };
    for (final entry in sources.entries) {
      try {
        final res = await _directDio()
            .get<Map<String, dynamic>>(
              entry.key,
              options: Options(responseType: ResponseType.json),
            )
            .timeout(const Duration(seconds: 8));
        final data = res.data;
        if (data != null) return entry.value(data);
      } catch (_) {
        // Try the next source.
      }
    }
    return null;
  }

  /// Attempts a request that can only succeed over IPv6. A non-null result means
  /// the device has a publicly reachable IPv6 address that an IPv4-only tunnel
  /// would not be covering — a potential leak.
  Future<String?> _directIpv6() async {
    try {
      final res = await _directDio()
          .get<String>(
            'https://api6.ipify.org',
            options: Options(responseType: ResponseType.plain),
          )
          .timeout(const Duration(seconds: 6));
      final ip = (res.data ?? '').trim();
      if (ip.contains(':')) return ip;
    } catch (_) {
      // No IPv6 connectivity — that's the good outcome here.
    }
    return null;
  }

  Future<void> _run() async {
    if (_running) return;
    final l = context.appLocalizations;
    final isConnected = ref.read(isStartProvider);
    if (!isConnected) {
      setState(() {
        _verdict = _Verdict.notConnected;
        _exitRow = null;
        _realRow = null;
        _ipv6Row = null;
        _dnsRow = null;
        _stunRow = null;
      });
      return;
    }

    final tunActive =
        system.isAndroid ||
        ref.read(realTunEnableProvider) ||
        ref.read(patchClashConfigProvider.select((s) => s.tun.enable));

    setState(() {
      _running = true;
      _verdict = _Verdict.none;
      _exitRow = _CheckRow(l.leakTestRowExitIp, state: _CheckState.running);
      _realRow = _CheckRow(l.leakTestRowRealIp, state: _CheckState.running);
      _ipv6Row = _CheckRow(l.leakTestRowIpv6, state: _CheckState.running);
      _dnsRow = _CheckRow(l.leakTestRowDns, state: _CheckState.running);
      _stunRow = _CheckRow(l.leakTestRowStun, state: _CheckState.running);
    });

    // Exit IP is fetched through the app's proxy-aware client; direct probes
    // bypass the HTTP proxy (though OS TUN/Android VpnService captures them too).
    final results = await Future.wait([
      request.checkIp().then((r) => r.isError ? null : r.data),
      _directIpv4(),
      _directIpv6(),
      _probeDnsLeak(),
      _probeUdpStunIp(),
    ]);
    if (!mounted) return;

    final exit = results[0] as IpInfo?;
    final real = results[1] as IpInfo?;
    final ipv6 = results[2] as String?;
    final dnsProbe = results[3] as _DnsProbeResult;
    final stunIp = results[4] as String?;

    final exitRow = exit != null
        ? _CheckRow(
            l.leakTestRowExitIp,
            state: _CheckState.pass,
            value: _fmt(exit),
          )
        : _CheckRow(
            l.leakTestRowExitIp,
            state: _CheckState.fail,
            value: l.leakTestCouldNotDetermine,
          );

    final matchesThroughTun =
        tunActive && exit != null && real != null && exit.ip == real.ip;
    final ipv4Leak =
        !tunActive && exit != null && real != null && exit.ip == real.ip;
    final realRow = real != null
        ? _CheckRow(
            l.leakTestRowRealIp,
            state: ipv4Leak ? _CheckState.fail : _CheckState.pass,
            value: _fmt(real),
            detail: matchesThroughTun
                ? l.leakTestTunCapturesAll
                : (exit != null
                      ? (ipv4Leak
                            ? l.leakTestSameAsReal
                            : l.leakTestDiffersFromReal)
                      : null),
          )
        : _CheckRow(
            l.leakTestRowRealIp,
            state: _CheckState.warn,
            value: l.leakTestCouldNotDetermine,
          );

    final ipv6Row = ipv6 != null
        ? _CheckRow(
            l.leakTestRowIpv6,
            state: _CheckState.warn,
            value: ipv6,
            detail: l.leakTestIpv6Exposed,
          )
        : _CheckRow(
            l.leakTestRowIpv6,
            state: _CheckState.pass,
            value: l.leakTestIpv6None,
          );

    final bool dnsLeak = !tunActive &&
        !dnsProbe.fakeIpActive &&
        dnsProbe.udp53ReflectIp != null &&
        real != null &&
        dnsProbe.udp53ReflectIp == real.ip &&
        dnsProbe.udp53ReflectIp != exit?.ip;
    final _CheckRow dnsRow;
    if (dnsProbe.fakeIpActive) {
      dnsRow = _CheckRow(
        l.leakTestRowDns,
        state: _CheckState.pass,
        value: dnsProbe.systemLookupIp ?? '198.18.0.0/15',
        detail: l.leakTestDnsTunCaptured,
      );
    } else if (dnsLeak) {
      dnsRow = _CheckRow(
        l.leakTestRowDns,
        state: _CheckState.warn,
        value: dnsProbe.udp53ReflectIp,
        detail: l.leakTestDnsBypassWarn,
      );
    } else {
      dnsRow = _CheckRow(
        l.leakTestRowDns,
        state: _CheckState.pass,
        value: dnsProbe.udp53ReflectIp ?? l.leakTestUdp53Blocked,
        detail: l.leakTestDnsMatchExit,
      );
    }

    final bool stunLeaking = !tunActive &&
        stunIp != null &&
        exit != null &&
        stunIp != exit.ip &&
        (real == null || stunIp == real.ip);
    final _CheckRow stunRow;
    if (stunIp == null) {
      stunRow = _CheckRow(
        l.leakTestRowStun,
        state: _CheckState.pass,
        value: l.leakTestUdpStunClosed,
        detail: l.leakTestStunBlocked,
      );
    } else if (stunLeaking) {
      stunRow = _CheckRow(
        l.leakTestRowStun,
        state: _CheckState.warn,
        value: stunIp,
        detail: l.leakTestStunLeak,
      );
    } else {
      stunRow = _CheckRow(
        l.leakTestRowStun,
        state: _CheckState.pass,
        value: stunIp,
        detail: l.leakTestStunTunneled,
      );
    }

    final _Verdict verdict;
    if (exit == null && real == null) {
      verdict = _Verdict.error;
    } else if (ipv4Leak) {
      verdict = _Verdict.leak;
    } else if (exit == null || ipv6 != null || dnsLeak || stunLeaking) {
      verdict = _Verdict.warn;
    } else {
      verdict = _Verdict.protected;
    }

    setState(() {
      _running = false;
      _verdict = verdict;
      _exitRow = exitRow;
      _realRow = realRow;
      _ipv6Row = ipv6Row;
      _dnsRow = dnsRow;
      _stunRow = stunRow;
    });
  }

  Future<_DnsProbeResult> _probeDnsLeak() async {
    var fakeIpActive = false;
    String? systemIp;
    try {
      final addrs = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 3));
      if (addrs.isNotEmpty) {
        final first = addrs.first;
        systemIp = first.address;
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
    return _DnsProbeResult(
      fakeIpActive: fakeIpActive,
      systemLookupIp: systemIp,
      udp53ReflectIp: udpIp,
    );
  }

  Future<String?> _probeGoogleDnsTxtOverUdp() async {
    RawDatagramSocket? socket;
    try {
      socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
      final query = buildDnsTxtQuery('o-o.myaddr.l.google.com', id: 0x4C59);
      socket.send(query, InternetAddress('8.8.8.8'), 53);
      final completer = Completer<String?>();
      final sub = socket.listen((event) {
        if (event == RawSocketEvent.read) {
          final dg = socket?.receive();
          if (dg != null && !completer.isCompleted) {
            completer.complete(parseDnsTxtResponseIp(dg.data));
          }
        }
      });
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
      final sub = socket.listen((event) {
        if (event == RawSocketEvent.read) {
          final dg = socket?.receive();
          if (dg != null && !completer.isCompleted) {
            completer.complete(parseStunMappedIpv4(dg.data, txnId));
          }
        }
      });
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

  String _fmt(IpInfo info) {
    final cc = info.countryCode;
    return cc.isNotEmpty ? '${info.ip}  ·  $cc' : info.ip;
  }

  @override
  Widget build(BuildContext context) {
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
          if (_verdict != _Verdict.none) _VerdictBanner(verdict: _verdict, l: l),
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
  final _Verdict verdict;
  final AppLocalizations l;

  const _VerdictBanner({required this.verdict, required this.l});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (Color color, IconData icon, String text) = switch (verdict) {
      _Verdict.protected => (
          Colors.green,
          Icons.verified_user,
          l.leakTestVerdictProtected,
        ),
      _Verdict.leak => (
          theme.colorScheme.error,
          Icons.error,
          l.leakTestVerdictLeak,
        ),
      _Verdict.warn => (
          Colors.orange,
          Icons.warning_amber,
          l.leakTestVerdictWarn,
        ),
      _Verdict.error => (
          theme.colorScheme.error,
          Icons.cloud_off,
          l.leakTestVerdictError,
        ),
      _Verdict.notConnected => (
          theme.colorScheme.onSurfaceVariant,
          Icons.vpn_key_off,
          l.leakTestNotConnected,
        ),
      _Verdict.none => (theme.colorScheme.onSurfaceVariant, Icons.info, ''),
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
  final String? systemLookupIp;
  final String? udp53ReflectIp;

  const _DnsProbeResult({
    required this.fakeIpActive,
    this.systemLookupIp,
    this.udp53ReflectIp,
  });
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
        mappedFallback ??= '${packet[valStart + 4]}.'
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
