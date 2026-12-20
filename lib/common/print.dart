import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/models/models.dart';
import 'package:longyunvpn/providers/app.dart';
import 'package:longyunvpn/state.dart';
import 'package:flutter/foundation.dart';

final _pemPrivateKeyPattern = RegExp(
  r'-----BEGIN [A-Z ]*PRIVATE KEY-----[\s\S]*?-----END [A-Z ]*PRIVATE KEY-----',
  caseSensitive: false,
);
final _authorizationHeaderPattern = RegExp(
  r'Authorization:\s*(?:Bearer\s+)?[^\s,;"\x27\]]+',
  caseSensitive: false,
);
final _bearerTokenPattern = RegExp(
  r'Bearer\s+[A-Za-z0-9\-._~+/]+=*',
  caseSensitive: false,
);
final _sensitiveQueryParamPattern = RegExp(
  r'([?&])(token|auth_data|auth|access_token|password|passwd|pwd|secret|api_key|apikey|signature|sig)=[^&\s"\x27]+',
  caseSensitive: false,
);
final _shortSubscribePathPattern = RegExp(
  r'(https?://[^\s/]+/s/)[A-Za-z0-9_-]{6,}',
  caseSensitive: false,
);
final _jsonSecretFieldPattern = RegExp(
  r'"(password|old_password|new_password|auth_data|token|access_token|secret|davPassword)"\s*:\s*"[^"]*"',
  caseSensitive: false,
);

/// Redacts bearer credentials, query/path tokens, passwords, and private keys
/// from log strings before they are emitted or stored in the in-app log buffer.
String redactSensitiveLog(String text) {
  if (text.isEmpty) return text;
  var safe = text.replaceAll(_pemPrivateKeyPattern, '[REDACTED PRIVATE KEY]');
  safe = safe.replaceAll(_authorizationHeaderPattern, 'Authorization: [REDACTED]');
  safe = safe.replaceAll(_bearerTokenPattern, 'Bearer [REDACTED]');
  safe = safe.replaceAllMapped(
    _sensitiveQueryParamPattern,
    (m) => '${m[1]}${m[2]}=[REDACTED]',
  );
  safe = safe.replaceAllMapped(
    _shortSubscribePathPattern,
    (m) => '${m[1]}[REDACTED]',
  );
  safe = safe.replaceAllMapped(
    _jsonSecretFieldPattern,
    (m) => '"${m[1]}":"[REDACTED]"',
  );
  return safe;
}

class CommonPrint {
  static CommonPrint? _instance;

  CommonPrint._internal();

  factory CommonPrint() {
    _instance ??= CommonPrint._internal();
    return _instance!;
  }

  void log(String? text, {LogLevel logLevel = LogLevel.info}) {
    final safeText = redactSensitiveLog(text ?? '');
    final payload = '[APP] $safeText';
    // Only echo to the platform console in debug builds. debugPrint is NOT
    // stripped in release, so leaving it on would write app logs (which can
    // include URLs/PII) to logcat. The in-app log viewer below still records
    // them on the user's own device.
    if (kDebugMode) {
      debugPrint(payload);
    }
    if (!globalState.isAttach) {
      return;
    }
    globalState.rootRef
        .read(logsProvider.notifier)
        .add(Log.app(payload).copyWith(logLevel: logLevel));
  }
}

final commonPrint = CommonPrint();
