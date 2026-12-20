import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:longyunvpn/common/launch.dart';
import 'package:longyunvpn/common/lock.dart';
import 'package:longyunvpn/common/system.dart';
import 'package:longyunvpn/common/tray.dart';
import 'package:path/path.dart' as p;

void main() {
  group('Tray.buildCopyEnvCommand', () {
    test('produces valid PowerShell syntax on Windows', () {
      final cmd = Tray.buildCopyEnvCommand(7890, isWindows: true);
      expect(cmd, contains(r'$env:http_proxy="http://127.0.0.1:7890"'));
      expect(cmd, contains(r'$env:https_proxy="http://127.0.0.1:7890"'));
      expect(cmd, contains(r'$env:all_proxy="http://127.0.0.1:7890"'));
      expect(cmd, isNot(startsWith('set ')));
    });

    test('produces POSIX export syntax on macOS/Linux', () {
      final cmd = Tray.buildCopyEnvCommand(7890, isWindows: false);
      expect(
        cmd,
        'export http_proxy=http://127.0.0.1:7890 '
        'https_proxy=http://127.0.0.1:7890 '
        'all_proxy=http://127.0.0.1:7890',
      );
    });
  });

  group('Windows.buildRegisterServicePowerShell', () {
    test('quotes BinaryPathName and escapes single quotes', () {
      final script = Windows.buildRegisterServicePowerShell(
        r"C:\Program Files\Longyun's VPN\LongyunVPNHelperService.exe",
      );
      expect(script, isNotNull);
      expect(
        script,
        contains(
          r"$helper = 'C:\Program Files\Longyun''s VPN\LongyunVPNHelperService.exe'",
        ),
      );
      expect(script, contains(r"-BinaryPathName ('" '"' r"' + $helper + '" '"' r"')"));
      expect(script, contains('New-Service'));
      expect(script, contains('Start-Service'));
    });

    test('rejects empty or injection-prone paths', () {
      expect(Windows.buildRegisterServicePowerShell(''), isNull);
      expect(Windows.buildRegisterServicePowerShell('C:\\bad"path.exe'), isNull);
      expect(Windows.buildRegisterServicePowerShell('C:\\bad\npath.exe'), isNull);
      expect(Windows.buildRegisterServicePowerShell('C:\\bad\rpath.exe'), isNull);
      expect(Windows.buildRegisterServicePowerShell('C:\\bad\x00path.exe'), isNull);
    });
  });

  group('quoteWindowsAutoLaunchPath', () {
    test('wraps unquoted paths containing spaces and avoids double-quoting', () {
      expect(
        quoteWindowsAutoLaunchPath(r'C:\Program Files\LongyunVPN\LongyunVPN.exe'),
        r'"C:\Program Files\LongyunVPN\LongyunVPN.exe"',
      );
      expect(
        quoteWindowsAutoLaunchPath(r'"C:\Program Files\LongyunVPN\LongyunVPN.exe"'),
        r'"C:\Program Files\LongyunVPN\LongyunVPN.exe"',
      );
      expect(quoteWindowsAutoLaunchPath(''), '');
    });
  });

  group('SingleInstanceLock wakeup IPC', () {
    test('second caller wakes primary instance and returns false immediately', () async {
      final tempDir = await Directory.systemTemp.createTemp('longyun_lock_test_');
      addTearDown(() async {
        if (tempDir.existsSync()) {
          await tempDir.delete(recursive: true);
        }
      });
      final lockPath = p.join(tempDir.path, 'LongyunVPN.lock');
      final wakePath = p.join(tempDir.path, 'LongyunVPN.wakeup');
      final woke = Completer<void>();

      final acquired = await singleInstanceLock.acquire(
        lockFilePathOverride: lockPath,
        onWakeup: () {
          if (!woke.isCompleted) woke.complete();
        },
      );
      addTearDown(() => singleInstanceLock.release());
      expect(acquired, isTrue);
      expect(File(wakePath).existsSync(), isTrue);

      final sw = Stopwatch()..start();
      final second = await singleInstanceLock.acquire(
        lockFilePathOverride: lockPath,
      );
      sw.stop();
      expect(second, isFalse);
      expect(sw.elapsedMilliseconds, lessThan(2000));
      await woke.future.timeout(const Duration(seconds: 2));

      await singleInstanceLock.release();
      expect(File(wakePath).existsSync(), isFalse);
    });
  });
}
