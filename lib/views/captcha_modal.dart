import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/views/in_app_browser.dart';

bool get _supportsEmbeddedCaptcha =>
    Platform.isAndroid ||
    Platform.isIOS ||
    Platform.isMacOS ||
    Platform.isWindows;

/// Displays an interactive Cloudflare Turnstile or Google reCAPTCHA challenge
/// rendered against [xboardBaseUrl] so the token validates against the panel's
/// configured domain, returning the solved token or `null` if cancelled.
Future<String?> showCaptchaChallengeDialog(
  BuildContext context, {
  required XboardCommConfig config,
}) async {
  final siteKey = config.activeCaptchaSiteKey?.trim() ?? '';
  if (!config.isCaptcha || siteKey.isEmpty) {
    return null;
  }
  if (!_supportsEmbeddedCaptcha) {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Verification required'),
        content: const Text(
          'Human verification (CAPTCHA) is enabled on the panel, and this platform '
          'does not support the embedded challenge widget. Please complete registration '
          'or password reset on the web panel.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    return null;
  }

  return showDialog<String>(
    context: context,
    barrierDismissible: true,
    builder: (_) => _CaptchaChallengeDialog(
      captchaType: config.captchaType ?? 'recaptcha',
      siteKey: siteKey,
    ),
  );
}

class _CaptchaChallengeDialog extends StatefulWidget {
  final String captchaType;
  final String siteKey;

  const _CaptchaChallengeDialog({
    required this.captchaType,
    required this.siteKey,
  });

  @override
  State<_CaptchaChallengeDialog> createState() =>
      _CaptchaChallengeDialogState();
}

class _CaptchaChallengeDialogState extends State<_CaptchaChallengeDialog> {
  String? _error;
  WebViewEnvironment? _webViewEnv;
  bool _envReady = !Platform.isWindows;
  bool _envFailed = false;

  @override
  void initState() {
    super.initState();
    if (!_envReady) {
      ensureSharedWebViewEnvironment().then((env) {
        if (!mounted) return;
        setState(() {
          _webViewEnv = env;
          _envReady = true;
          _envFailed = isWebViewEnvironmentFailed || env == null;
        });
      });
    }
  }

  String _surfaceHex(Color color) {
    String ch(double v) =>
        (v * 255).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
    return '#${ch(color.r)}${ch(color.g)}${ch(color.b)}';
  }

  String _buildHtml(Color bgColor) {
    final bgHex = _surfaceHex(bgColor);
    final escapedKey = const HtmlEscape().convert(widget.siteKey);
    final type = widget.captchaType.toLowerCase();
    final String body;
    final String script;

    if (type == 'turnstile') {
      script =
          '<script src="https://challenges.cloudflare.com/turnstile/v0/api.js" async defer></script>';
      body = '''
        <div class="cf-turnstile"
             data-sitekey="$escapedKey"
             data-theme="auto"
             data-callback="onCaptchaSuccess"
             data-error-callback="onCaptchaError"></div>
      ''';
    } else if (type == 'recaptcha-v3') {
      script =
          '<script src="https://www.google.com/recaptcha/api.js?render=$escapedKey"></script>';
      body = '''
        <p id="status" style="font-family:sans-serif;font-size:14px;">Verifying…</p>
        <script>
          function runV3() {
            if (window.grecaptcha) {
              grecaptcha.ready(function() {
                grecaptcha.execute("$escapedKey", {action: "submit"})
                  .then(onCaptchaSuccess)
                  .catch(function() { onCaptchaError("reCAPTCHA v3 failed"); });
              });
            } else {
              setTimeout(runV3, 250);
            }
          }
          window.addEventListener("load", runV3);
        </script>
      ''';
    } else {
      script =
          '<script src="https://www.google.com/recaptcha/api.js" async defer></script>';
      body = '''
        <div class="g-recaptcha"
             data-sitekey="$escapedKey"
             data-callback="onCaptchaSuccess"
             data-error-callback="onCaptchaError"></div>
      ''';
    }

    return '''
<!DOCTYPE html>
<html>
<head>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <style>
    html, body {
      margin: 0;
      padding: 0;
      width: 100%;
      height: 100%;
      display: flex;
      align-items: center;
      justify-content: center;
      background: $bgHex;
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
    }
  </style>
  <script>
    function onCaptchaSuccess(token) {
      if (window.flutter_inappwebview && token) {
        window.flutter_inappwebview.callHandler("onCaptchaToken", token);
      }
    }
    function onCaptchaError(err) {
      if (window.flutter_inappwebview) {
        window.flutter_inappwebview.callHandler("onCaptchaError", String(err || "Challenge failed"));
      }
    }
  </script>
  $script
</head>
<body>
  $body
</body>
</html>
''';
  }

  @override
  Widget build(BuildContext context) {
    final uri = Uri.tryParse(xboardPanelUrl);
    final baseOrigin = uri != null && uri.hasScheme && uri.host.isNotEmpty
        ? '${uri.scheme}://${uri.host}/'
        : xboardBaseUrl;

    return AlertDialog(
      title: const Text('Security Verification'),
      contentPadding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      content: SizedBox(
        width: 340,
        height: 240,
        child: Column(
          children: [
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  _error!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: 12,
                  ),
                ),
              ),
            Expanded(
              child: !_envReady
                  ? const Center(child: CircularProgressIndicator())
                  : _envFailed
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          'Microsoft Edge WebView2 Runtime is unavailable on this '
                          'device. Please complete verification on the web panel.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    )
                  : InAppWebView(
                      webViewEnvironment: _webViewEnv,
                      initialData: InAppWebViewInitialData(
                        data: _buildHtml(Theme.of(context).colorScheme.surface),
                        baseUrl: WebUri(baseOrigin),
                      ),
                      initialSettings: InAppWebViewSettings(
                        javaScriptEnabled: true,
                      ),
                      onWebViewCreated: (controller) {
                  controller.addJavaScriptHandler(
                    handlerName: 'onCaptchaToken',
                    callback: (args) {
                      final token = args.isNotEmpty
                          ? args.first?.toString().trim() ?? ''
                          : '';
                      if (token.isNotEmpty && mounted) {
                        Navigator.of(context).pop(token);
                      }
                    },
                  );
                  controller.addJavaScriptHandler(
                    handlerName: 'onCaptchaError',
                    callback: (args) {
                      if (!mounted) return;
                      setState(() {
                        _error = args.isNotEmpty
                            ? '${args.first}'
                            : 'Verification failed, please try again.';
                      });
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.appLocalizations.cancel),
        ),
      ],
    );
  }
}
