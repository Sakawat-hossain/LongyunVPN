import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:longyunvpn/common/app_localizations.dart';
import 'package:longyunvpn/common/qr_encoder.dart';
import 'package:longyunvpn/common/xboard.dart';
import 'package:longyunvpn/core/controller.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/l10n/l10n_en.dart';
import 'package:longyunvpn/l10n/l10n_zh.dart';
import 'package:longyunvpn/models/clash_config.dart';
import 'package:longyunvpn/views/account_center.dart';
import 'package:longyunvpn/views/leak_test.dart';
import 'package:longyunvpn/views/proxies/common.dart';
import 'package:longyunvpn/views/split_tunnel.dart';

void main() {
  group('QrMatrix ISO 18004 encoder', () {
    test('encodes URL into valid Version 1/2 finder patterns', () {
      final matrix = QrMatrix.encode('https://longyun.app');
      expect(matrix, isNotNull);
      final n = matrix!.size;
      expect(n >= 21 && (n - 17) % 4 == 0, isTrue);

      // Verify all three 7x7 finder pattern outer rings and 3x3 cores.
      for (final (top, left) in [(0, 0), (0, n - 7), (n - 7, 0)]) {
        for (var dr = 0; dr < 7; dr++) {
          for (var dc = 0; dc < 7; dc++) {
            final isBorder = dr == 0 || dr == 6 || dc == 0 || dc == 6;
            final isCore = dr >= 2 && dr <= 4 && dc >= 2 && dc <= 4;
            expect(matrix.modules[top + dr][left + dc], isBorder || isCore);
          }
        }
      }
      // Dark module at (4*V + 9, 8) == (n - 8, 8).
      expect(matrix.modules[n - 8][8], isTrue);
    });

    test('supports Version 1 through Version 10 and returns null past 271B', () {
      expect(QrMatrix.encode('hi')?.size, 21);
      expect(QrMatrix.encode('x' * 200), isNotNull);
      expect(QrMatrix.encode('x' * 271), isNotNull);
      expect(QrMatrix.encode('x' * 272), isNull);
    });
  });

  group('Xboard models & helpers', () {
    test('XboardCoupon computes fixed and percent discounts safely', () {
      const fixed = XboardCoupon(
        code: 'SAVE5',
        name: '5 Yuan Off',
        type: 1,
        value: 500,
      );
      expect(fixed.discountFenFor(2000), 500);
      expect(fixed.discountFenFor(300), 300);
      expect(fixed.discountFenFor(0), 0);

      const percent = XboardCoupon(
        code: 'OFF25',
        name: '25% Off',
        type: 2,
        value: 25,
      );
      expect(percent.discountFenFor(1000), 250);
    });

    test('XboardCommConfig selects active siteKey and request field', () {
      final turnstile = XboardCommConfig(
        isEmailVerify: true,
        isInviteForce: false,
        emailWhitelistSuffix: const [],
        isCaptcha: true,
        captchaType: 'turnstile',
        turnstileSiteKey: '0x4AAAAAAATEST',
      );
      expect(turnstile.activeCaptchaSiteKey, '0x4AAAAAAATEST');
      expect(turnstile.captchaRequestField, 'turnstile_token');

      final v3 = XboardCommConfig(
        isEmailVerify: false,
        isInviteForce: false,
        emailWhitelistSuffix: const [],
        isCaptcha: true,
        captchaType: 'recaptcha-v3',
        recaptchaV3SiteKey: '6Lc_v3_test',
      );
      expect(v3.activeCaptchaSiteKey, '6Lc_v3_test');
      expect(v3.captchaRequestField, 'recaptcha_v3_token');

      final v2 = XboardCommConfig(
        isEmailVerify: false,
        isInviteForce: false,
        emailWhitelistSuffix: const [],
        isCaptcha: true,
        captchaType: 'recaptcha',
        recaptchaSiteKey: '6Lc_v2_test',
      );
      expect(v2.activeCaptchaSiteKey, '6Lc_v2_test');
      expect(v2.captchaRequestField, 'recaptcha_data');
    });

    test('XboardInviteSummary parses stat array and invite codes', () {
      final summary = XboardInviteSummary.fromJson({
        'codes': [
          {
            'code': 'LY888',
            'status': 0,
            'pv': 12,
            'created_at': 1700000000,
          },
        ],
        'stat': [5, 1200, 300, 15, 900],
      });
      expect(summary.codes, hasLength(1));
      expect(summary.codes.first.code, 'LY888');
      expect(summary.registeredCount, 5);
      expect(summary.validCommissionFen, 1200);
      expect(summary.pendingCommissionFen, 300);
      expect(summary.commissionRate, 15);
      expect(summary.availableCommissionFen, 900);
    });

    test('stripNoticeHtml removes tags and preserves readable line breaks', () {
      const raw =
          '<p>Maintenance&nbsp;Notice</p><br/><div>Server &amp; Core</div>';
      expect(
        stripNoticeHtml(raw),
        'Maintenance Notice\n\nServer & Core',
      );
    });
  });

  group('Proxy badge parsing, quick filters & unlock report', () {
    test('parseNodeMultiplier extracts multipliers cleanly', () {
      expect(parseNodeMultiplier('🇭🇰 HK 01 [1.5x] Netflix'), '1.5x');
      expect(parseNodeMultiplier('🇯🇵 JP 02 (2x)'), '2x');
      expect(parseNodeMultiplier('🇸🇬 SG 03 0.5x'), '0.5x');
      expect(parseNodeMultiplier('🇺🇸 US 04 x2'), '2x');
      expect(parseNodeMultiplier('🇩🇪 DE Standard'), isNull);
    });

    test('shortProtocolLabel and matchesProxyQuickFilter behave accurately', () {
      expect(shortProtocolLabel('Hysteria2'), 'HY2');
      expect(shortProtocolLabel('Shadowsocks'), 'SS');

      const hkStreaming = Proxy(
        name: '🇭🇰 HK 01 [1.5x] Netflix AI',
        type: 'Vmess',
      );
      const usQuic = Proxy(name: '🇺🇸 US 02', type: 'Hysteria2');
      const jpVless = Proxy(name: '🇯🇵 JP Reality 1x', type: 'VLESS');

      expect(matchesProxyQuickFilter(hkStreaming, ProxyQuickFilter.streaming), isTrue);
      expect(
        matchesProxyQuickFilter(hkStreaming, ProxyQuickFilter.standardRate),
        isFalse,
      );
      expect(matchesProxyQuickFilter(usQuic, ProxyQuickFilter.quic), isTrue);
      expect(
        matchesProxyQuickFilter(usQuic, ProxyQuickFilter.standardRate),
        isTrue,
      );
      expect(matchesProxyQuickFilter(jpVless, ProxyQuickFilter.vless), isTrue);
      expect(
        matchesProxyQuickFilter(jpVless, ProxyQuickFilter.standardRate),
        isTrue,
      );
    });

    test('NodeUnlockReport.fromJson decodes all statuses', () {
      final report = NodeUnlockReport.fromJson({
        'proxyName': '🇯🇵 Tokyo 01',
        'checkedAt': 1700000000000,
        'services': [
          {
            'key': 'chatgpt',
            'name': 'ChatGPT',
            'status': 'unlocked',
            'region': 'JP',
            'detail': 'Web & API',
            'latencyMs': 240,
          },
          {
            'key': 'netflix',
            'name': 'Netflix',
            'status': 'partial',
            'detail': 'Originals Only',
          },
          {
            'key': 'disney',
            'name': 'Disney+',
            'status': 'blocked',
          },
          {
            'key': 'youtube',
            'name': 'YouTube',
            'status': 'weird',
          },
        ],
      });
      expect(report.proxyName, '🇯🇵 Tokyo 01');
      expect(report.services[0].status, UnlockServiceStatus.unlocked);
      expect(report.services[0].region, 'JP');
      expect(report.services[1].status, UnlockServiceStatus.partial);
      expect(report.services[2].status, UnlockServiceStatus.blocked);
      expect(report.services[3].status, UnlockServiceStatus.error);
    });
  });

  group('Out-of-band leak probe & desktop process parsers', () {
    test('RFC 5389 STUN builder and XOR-MAPPED-ADDRESS IPv4 decoder', () {
      final txnId = Uint8List.fromList(List<int>.generate(12, (i) => i + 1));
      final req = buildStunBindingRequest(txnId);
      expect(req.length, 20);
      expect(req[0], 0x00);
      expect(req[1], 0x01);

      // Craft a 32-byte STUN Binding Success Response for IP 198.51.100.42
      // XOR with magic cookie 0x21 0x12 0xA4 0x42:
      final resp = Uint8List(32);
      resp[0] = 0x01;
      resp[1] = 0x01; // Binding Success
      resp[2] = 0x00;
      resp[3] = 12; // Attr length 12
      resp[4] = 0x21;
      resp[5] = 0x12;
      resp[6] = 0xA4;
      resp[7] = 0x42;
      resp.setRange(8, 20, txnId);
      // Attribute 0x0020 (XOR-MAPPED-ADDRESS), len = 8
      resp[20] = 0x00;
      resp[21] = 0x20;
      resp[22] = 0x00;
      resp[23] = 0x08;
      resp[25] = 0x01; // IPv4
      resp[28] = 198 ^ 0x21;
      resp[29] = 51 ^ 0x12;
      resp[30] = 100 ^ 0xA4;
      resp[31] = 42 ^ 0x42;

      expect(parseStunMappedIpv4(resp, txnId), '198.51.100.42');
      final wrongTxn = Uint8List(12);
      expect(parseStunMappedIpv4(resp, wrongTxn), isNull);
    });

    test('RFC 1035 DNS TXT query and response IP parser', () {
      final query = buildDnsTxtQuery('o-o.myaddr.l.google.com', id: 0x1234);
      expect(query[0], 0x12);
      expect(query[1], 0x34);

      // Construct a minimal DNS response with 1 TXT answer containing "203.0.113.42"
      final txtBytes = '203.0.113.42'.codeUnits;
      final out = BytesBuilder()
        ..add(const [0x12, 0x34, 0x81, 0x80]) // ID, response flags
        ..add(const [0x00, 0x00, 0x00, 0x01]) // QD=0, AN=1
        ..add(const [0x00, 0x00, 0x00, 0x00]) // NS=0, AR=0
        ..addByte(0x00) // Root name for answer
        ..add(const [0x00, 0x10]) // TYPE = TXT
        ..add(const [0x00, 0x01]) // CLASS = IN
        ..add(const [0x00, 0x00, 0x00, 0x3C]) // TTL
        ..addByte(0x00)
        ..addByte(txtBytes.length + 1) // RDLENGTH
        ..addByte(txtBytes.length) // TXT length byte
        ..add(txtBytes);

      expect(parseDnsTxtResponseIp(out.toBytes()), '203.0.113.42');
    });

    test('parseTasklistCsvProcesses & parsePsProcessNames deduplicate and sort', () {
      const tasklist = '''
"System Idle Process","0","Services","0","8 K"
"svchost.exe","920","Services","0","12,000 K"
"chrome.exe","4120","Console","1","250,000 K"
"Chrome.exe","4199","Console","1","100,000 K"
"Telegram.exe","5200","Console","1","90,000 K"
''';
      expect(
        parseTasklistCsvProcesses(tasklist),
        ['chrome.exe', 'Telegram.exe'],
      );

      const psOut = '''
/Applications/Telegram.app/Contents/MacOS/Telegram
firefox
Firefox
''';
      expect(parsePsProcessNames(psOut), ['firefox', 'Telegram']);
    });

    test('localizedMessageByKey covers all enum & locale keys without intl_utils', () {
      final en = AppLocalizationsEn();
      final zh = AppLocalizationsZh();
      for (final m in Mode.values) {
        expect(localizedMessageByKey(en, m.name), isNot(m.name));
        expect(localizedMessageByKey(zh, m.name), isNot(m.name));
      }
      for (final r in RestoreStrategy.values) {
        final key = 'restoreStrategy_${r.name}';
        expect(localizedMessageByKey(en, key), isNot(key));
      }
      for (final h in HotAction.values) {
        final key = 'action_${h.name}';
        expect(localizedMessageByKey(en, key), isNot(key));
      }
      for (final v in DynamicSchemeVariant.values) {
        final key = '${v.name}Scheme';
        expect(localizedMessageByKey(en, key), isNot(key));
      }
      for (final r in RouteMode.values) {
        final key = 'routeMode_${r.name}';
        expect(localizedMessageByKey(en, key), isNot(key));
      }
      for (final p in ProxiesType.values) {
        expect(localizedMessageByKey(en, p.name), isNot(p.name));
      }
      for (final c in ProxyCardType.values) {
        expect(localizedMessageByKey(en, c.name), isNot(c.name));
      }
      for (final page in PageLabel.values) {
        expect(localizedMessageByKey(en, page.name), isNot(page.name));
      }
      for (final desc in ['logsDesc', 'resourcesDesc', 'requestsDesc', 'connectionsDesc']) {
        expect(localizedMessageByKey(en, desc), isNot(desc));
      }
      expect(localizedMessageByKey(en, 'zh_CN'), 'Simplified Chinese');
    });
  });
}
