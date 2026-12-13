import 'dart:convert';
import 'dart:typed_data';

import 'package:longyunvpn/common/utils.dart';
import 'package:longyunvpn/models/profile.dart';
import 'package:test/test.dart';

void main() {
  group('validateRawConfigBytes', () {
    test('rejects empty configuration bytes', () {
      expect(
        () => validateRawConfigBytes(Uint8List(0)),
        throwsA(isA<String>()),
      );
    });

    test('rejects HTML error pages regardless of casing or leading BOM', () {
      for (final html in [
        '<!DOCTYPE html><html><body>502 Bad Gateway</body></html>',
        '  <!doctype html><head></head>',
        '\uFEFF\n<HTML><body>Access Denied</body></HTML>',
      ]) {
        expect(
          () => validateRawConfigBytes(
            Uint8List.fromList(utf8.encode(html)),
          ),
          throwsA(isA<String>()),
          reason: 'Expected HTML payload to be rejected: $html',
        );
      }
    });

    test('accepts non-empty YAML configuration bytes', () {
      expect(
        () => validateRawConfigBytes(
          Uint8List.fromList(utf8.encode('proxies:\n  - name: demo\n')),
        ),
        returnsNormally,
      );
    });
  });

  group('SubscriptionInfo.formHString and Content-Disposition parsing', () {
    test('tolerates trailing semicolon and malformed pairs without RangeError', () {
      final info = SubscriptionInfo.formHString(
        'upload=100; download=200; total=1000; expire=1800000000; malformed; ',
      );
      expect(info.upload, 100);
      expect(info.download, 200);
      expect(info.total, 1000);
      expect(info.expire, 1800000000);
    });

    test('getFileNameForDisposition tolerates malformed percent encoding', () {
      expect(
        utils.getFileNameForDisposition("attachment; filename*=utf-8''100%ZZbad"),
        '100%ZZbad',
      );
      expect(
        utils.getFileNameForDisposition('attachment; filename*=utf-8\'\'plan%20A.yaml'),
        'plan A.yaml',
      );
    });
  });
}
