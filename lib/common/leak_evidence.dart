import 'dart:io';

enum ProbeResult { match, different, unknown }

enum LeakVerdict { none, protected, leak, warn, error, notConnected }

/// Compare addresses in the same family. An unanswered probe says nothing
/// about whether the firewall blocked it or the remote service timed out.
ProbeResult compareProbe(String? observed, String? reference) {
  final a = InternetAddress.tryParse(observed ?? '');
  final b = InternetAddress.tryParse(reference ?? '');
  if (a == null || b == null || a.type != b.type) return ProbeResult.unknown;
  return a == b ? ProbeResult.match : ProbeResult.different;
}

/// TUN can intercept the direct HTTP request. Only the expectation for this
/// pair depends on TUN. DNS and STUN always need independent evidence.
class LeakEvidence {
  LeakEvidence({
    required this.tun,
    required this.exit,
    required this.direct,
    required this.exit6,
    required this.direct6,
    required this.dns,
    required this.stun,
    required this.strictRequired,
  });

  final bool tun;
  final bool strictRequired;
  final String? exit;
  final String? direct;
  final String? exit6;
  final String? direct6;
  final String? dns;
  final String? stun;

  ProbeResult get http => compareProbe(direct, exit);
  ProbeResult get ipv6 => compareProbe(direct6, exit6);
  ProbeResult get dnsResult => compareProbe(dns, exit);
  ProbeResult get stunResult => compareProbe(stun, exit);

  LeakVerdict get verdict {
    if (exit == null) return LeakVerdict.error;
    if (!tun && http == ProbeResult.match) return LeakVerdict.leak;
    if (!tun ||
        strictRequired ||
        http != ProbeResult.match ||
        ipv6 != ProbeResult.match ||
        dnsResult != ProbeResult.match ||
        stunResult != ProbeResult.match) {
      return LeakVerdict.warn;
    }
    return LeakVerdict.protected;
  }
}
