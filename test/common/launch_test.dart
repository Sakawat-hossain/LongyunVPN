import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:longyunvpn/common/launch.dart';
import 'package:path/path.dart' as p;

void main() {
  group('buildLinuxDesktopEntry', () {
    test('formats desktop entry without args', () {
      final entry = buildLinuxDesktopEntry(
        appName: 'LongyunVPN',
        appPath: '/opt/longyunvpn/LongyunVPN',
      );
      expect(entry, contains('[Desktop Entry]'));
      expect(entry, contains('Type=Application'));
      expect(entry, contains('Name=LongyunVPN'));
      expect(entry, contains('Comment=LongyunVPN startup script'));
      expect(entry, contains('Exec=/opt/longyunvpn/LongyunVPN'));
      expect(entry, contains('StartupNotify=false'));
      expect(entry, contains('Terminal=false'));
    });

    test('appends args to Exec when provided', () {
      final entry = buildLinuxDesktopEntry(
        appName: 'LongyunVPN',
        appPath: '/opt/longyunvpn/LongyunVPN',
        args: const ['--hidden', '--minimized'],
      );
      expect(
        entry,
        contains('Exec=/opt/longyunvpn/LongyunVPN --hidden --minimized'),
      );
    });
  });

  group('resolveLinuxAutostartPath', () {
    test('prefers XDG_CONFIG_HOME when set', () {
      final path = resolveLinuxAutostartPath(
        appName: 'LongyunVPN',
        environment: {
          'HOME': '/home/alice',
          'XDG_CONFIG_HOME': '/custom/config',
        },
      );
      expect(
        path,
        p.join('/custom/config', 'autostart', 'LongyunVPN.desktop'),
      );
    });

    test('falls back to HOME/.config when XDG_CONFIG_HOME is missing or empty', () {
      final missing = resolveLinuxAutostartPath(
        appName: 'LongyunVPN',
        environment: {'HOME': '/home/alice'},
      );
      final empty = resolveLinuxAutostartPath(
        appName: 'LongyunVPN',
        environment: {'HOME': '/home/alice', 'XDG_CONFIG_HOME': ''},
      );
      final expected = p.join(
        '/home/alice',
        '.config',
        'autostart',
        'LongyunVPN.desktop',
      );
      expect(missing, expected);
      expect(empty, expected);
    });
  });

  group('isWindowsStartupApproved', () {
    test('treats null, empty, and even first byte as approved', () {
      expect(isWindowsStartupApproved(null), isTrue);
      expect(isWindowsStartupApproved(Uint8List(0)), isTrue);
      expect(isWindowsStartupApproved(Uint8List.fromList([0, 0, 0])), isTrue);
      expect(isWindowsStartupApproved(Uint8List.fromList([2, 0, 0])), isTrue);
    });

    test('treats odd first byte as disabled', () {
      expect(isWindowsStartupApproved(Uint8List.fromList([1, 0, 0])), isFalse);
      expect(isWindowsStartupApproved(Uint8List.fromList([3, 0, 0])), isFalse);
    });
  });
}
