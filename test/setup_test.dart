import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import '../setup.dart' as setup;

void main() {
  group('setup.dart', () {
    test('parses -v as verbose mode', () {
      final results = setup.createSetupArgParser().parse(['android', '-v']);

      expect(results['verbose'], isTrue);
      expect(results.rest, ['android']);
    });

    test('omits verbose from flutter build args by default', () {
      final args = setup.createFlutterBuildArgs(
        platform: 'android',
        verbose: false,
      );

      // Bare (no '--'): these are joined into
      // --flutter-build-args=a,b,c and flutter_distributor adds the dashes.
      expect(args, [
        'dart-define-from-file=env.json',
        'flavor=direct',
        'split-per-abi',
      ]);
    });

    test('adds verbose to flutter build args with -v', () {
      final args = setup.createFlutterBuildArgs(
        platform: 'android',
        verbose: true,
      );

      expect(args, [
        'verbose',
        'dart-define-from-file=env.json',
        'flavor=direct',
        'split-per-abi',
      ]);
    });

    test('omits split-per-abi when targeting Google Play aab', () {
      final results = setup.createSetupArgParser().parse([
        'android',
        '--flavor',
        'play',
      ]);
      expect(results['flavor'], 'play');

      final args = setup.createFlutterBuildArgs(
        platform: 'android',
        verbose: false,
        flavor: 'play',
        targets: 'aab',
      );
      expect(args, ['dart-define-from-file=env.json', 'flavor=play']);
    });

    group('normalizeDirectAndroidApkNames', () {
      late Directory tempDir;

      setUp(() {
        tempDir = Directory.systemTemp.createTempSync('setup_apk_test_');
        addTearDown(() {
          if (tempDir.existsSync()) {
            tempDir.deleteSync(recursive: true);
          }
        });
      });

      test('renames direct-flavor APKs to canonical ABI names', () {
        final names = [
          'LongyunVPN-arm64-v8a-direct.apk',
          'LongyunVPN-armeabi-v7a-direct.apk',
          'LongyunVPN-x86_64-direct.apk',
        ];
        for (final name in names) {
          File(p.join(tempDir.path, name)).writeAsStringSync(name);
        }

        setup.normalizeDirectAndroidApkNames(tempDir);

        expect(
          File(p.join(tempDir.path, 'LongyunVPN-arm64-v8a.apk')).existsSync(),
          isTrue,
        );
        expect(
          File(
            p.join(tempDir.path, 'LongyunVPN-armeabi-v7a.apk'),
          ).existsSync(),
          isTrue,
        );
        expect(
          File(p.join(tempDir.path, 'LongyunVPN-x86_64.apk')).existsSync(),
          isTrue,
        );
        for (final name in names) {
          expect(File(p.join(tempDir.path, name)).existsSync(), isFalse);
        }
      });

      test('overwrites existing canonical APK cleanly', () {
        final existing = File(p.join(tempDir.path, 'LongyunVPN-arm64-v8a.apk'))
          ..writeAsStringSync('old');
        final direct = File(
          p.join(tempDir.path, 'LongyunVPN-arm64-v8a-direct.apk'),
        )..writeAsStringSync('new');

        setup.normalizeDirectAndroidApkNames(tempDir);

        expect(direct.existsSync(), isFalse);
        expect(existing.existsSync(), isTrue);
        expect(existing.readAsStringSync(), 'new');
      });

      test('leaves non-direct artifacts untouched', () {
        final untouched = [
          'LongyunVPN.aab',
          'LongyunVPN-1.6.5-windows-amd64.zip',
          'LongyunVPN-arm64-v8a.apk',
        ];
        for (final name in untouched) {
          File(p.join(tempDir.path, name)).writeAsStringSync(name);
        }

        setup.normalizeDirectAndroidApkNames(tempDir);

        for (final name in untouched) {
          final file = File(p.join(tempDir.path, name));
          expect(file.existsSync(), isTrue);
          expect(file.readAsStringSync(), name);
        }
      });
    });
  });
}
