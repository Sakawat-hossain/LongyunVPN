import 'dart:io';

/// Validates a listening/proxy port number.
bool isValidPort(int port, {bool allowZero = false}) {
  if (allowZero && port == 0) return true;
  return port >= 1024 && port <= 65535;
}

/// Validates a `host:port` endpoint string (IPv4, `[IPv6]`, or hostname).
bool isValidHostPort(String input) {
  final trimmed = input.trim();
  if (trimmed.isEmpty || RegExp(r'\s').hasMatch(trimmed)) return false;

  String host;
  String portStr;
  if (trimmed.startsWith('[')) {
    final closeBracket = trimmed.indexOf(']');
    if (closeBracket <= 1 || closeBracket + 1 >= trimmed.length) return false;
    if (trimmed[closeBracket + 1] != ':') return false;
    host = trimmed.substring(1, closeBracket);
    portStr = trimmed.substring(closeBracket + 2);
    if (InternetAddress.tryParse(host)?.type != InternetAddressType.IPv6) {
      return false;
    }
  } else {
    final colon = trimmed.lastIndexOf(':');
    if (colon <= 0 || colon == trimmed.length - 1) return false;
    host = trimmed.substring(0, colon);
    portStr = trimmed.substring(colon + 1);
    if (host.contains(':')) return false;
    if (!isValidIpOrDomain(host)) return false;
  }

  final port = int.tryParse(portStr);
  return port != null && port >= 1 && port <= 65535;
}

/// Validates an IPv4 or IPv6 CIDR block (e.g. `198.18.0.1/16`, `fc00::/7`).
bool isValidCidr(String input) {
  final trimmed = input.trim();
  final slash = trimmed.indexOf('/');
  if (slash <= 0 || slash == trimmed.length - 1) return false;
  if (trimmed.indexOf('/', slash + 1) != -1) return false;

  final ipPart = trimmed.substring(0, slash);
  final prefixPart = trimmed.substring(slash + 1);
  final ip = InternetAddress.tryParse(ipPart);
  if (ip == null) return false;
  final prefix = int.tryParse(prefixPart);
  if (prefix == null) return false;

  final maxPrefix = ip.type == InternetAddressType.IPv4 ? 32 : 128;
  return prefix >= 0 && prefix <= maxPrefix;
}

final _domainPattern = RegExp(
  r'^(?:\*\.)?(?:[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?\.)*[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?$',
);

/// Validates an IPv4/IPv6 literal or a domain/wildcard hostname.
bool isValidIpOrDomain(String input) {
  final trimmed = input.trim();
  if (trimmed.isEmpty || RegExp(r'\s').hasMatch(trimmed)) return false;
  if (InternetAddress.tryParse(trimmed) != null) return true;
  if (trimmed == '+') return true;
  final normalized = trimmed.startsWith('+. ')
      ? trimmed.substring(3)
      : (trimmed.startsWith('+') ? trimmed.substring(1) : trimmed);
  final cleanHost = normalized.startsWith('.')
      ? normalized.substring(1)
      : normalized;
  return _domainPattern.hasMatch(cleanHost);
}

final _dnsSchemes = {
  'udp',
  'tcp',
  'tls',
  'https',
  'quic',
  'h3',
  'dhcp',
  'rcode',
};

/// Validates a Clash/Mihomo DNS upstream entry.
bool isValidDnsServer(String input) {
  final trimmed = input.trim();
  if (trimmed.isEmpty || RegExp(r'\s').hasMatch(trimmed)) return false;
  if (trimmed == 'system') return true;
  if (trimmed.contains('://')) {
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !_dnsSchemes.contains(uri.scheme.toLowerCase())) {
      return false;
    }
    return uri.host.isNotEmpty || uri.scheme.toLowerCase() == 'rcode';
  }
  final hostOnly = trimmed.split('#').first.trim();
  if (InternetAddress.tryParse(hostOnly) != null) return true;
  return isValidHostPort(hostOnly);
}

final _processNamePattern = RegExp(r'^[A-Za-z0-9._\-\s()+]+$');

/// Validates a desktop process name (no path separators, commas, or control chars).
bool isValidProcessName(String input) {
  final trimmed = input.trim();
  if (trimmed.isEmpty || trimmed.contains('/') || trimmed.contains('\\')) {
    return false;
  }
  return _processNamePattern.hasMatch(trimmed);
}
