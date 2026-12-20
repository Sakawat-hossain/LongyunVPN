import 'dart:ffi' show Abi;

import 'package:flutter_test/flutter_test.dart';
import 'package:longyunvpn/common/launch.dart';
import 'package:longyunvpn/common/request.dart';
import 'package:longyunvpn/common/utils.dart';
import 'package:longyunvpn/common/xboard.dart';
import 'package:longyunvpn/providers/action.dart';

void main() {
  final utils = Utils();

  group('compareVersions (SemVer 2.0.0)', () {
    test('strips a single leading v or V', () {
      expect(utils.compareVersions('v1.6.5', '1.6.5'), 0);
      expect(utils.compareVersions('V1.7.0', 'v1.6.5'), greaterThan(0));
    });

    test('orders pre-release versions per SemVer precedence', () {
      expect(utils.compareVersions('1.6.5-beta.1', '1.6.5-beta.2'), lessThan(0));
      expect(utils.compareVersions('1.6.5-beta.2', '1.6.5-beta.10'), lessThan(0));
      expect(utils.compareVersions('1.6.5-beta.10', '1.6.5-rc.1'), lessThan(0));
      expect(utils.compareVersions('1.6.5-rc.1', '1.6.5'), lessThan(0));
      expect(utils.compareVersions('1.6.5-1', '1.6.5-alpha'), lessThan(0));
    });

    test('handles non-numeric and single-sided build metadata safely', () {
      expect(utils.compareVersions('1.6.5+abc', '1.6.5'), 0);
      expect(utils.compareVersions('1.6.5+1', '1.6.5'), 0);
      expect(utils.compareVersions('1.6.5', '1.6.5+99'), 0);
      expect(utils.compareVersions('1.0.0+1', '1.0.0+2'), lessThan(0));
      expect(utils.compareVersions('1.0.0+git.a', '1.0.0+git.b'), 0);
    });

    test('throws FormatException for invalid tags', () {
      expect(() => utils.compareVersions('', '1.0.0'), throwsFormatException);
      expect(() => utils.compareVersions('v', '1.0.0'), throwsFormatException);
      expect(
        () => utils.compareVersions('latest', '1.0.0'),
        throwsFormatException,
      );
      expect(
        () => utils.compareVersions('1.x.0', '1.0.0'),
        throwsFormatException,
      );
    });
  });

  group('parseReleaseBody', () {
    test('extracts dash and asterisk bullets and strips HTML footer', () {
      const body = '''
## v1.6.5
- **Added** `TUN` mode guard ([PR #10](https://github.com/example/pr/10))
* Fixed updater retry cancel

<div align=center>
- Not a changelog item
</div>
<table><tr><td>- Also ignored</td></tr></table>
''';
      expect(utils.parseReleaseBody(body), [
        'Added TUN mode guard (PR #10)',
        'Fixed updater retry cancel',
      ]);
    });
  });

  group('isTrustedReleaseDownloadUrl', () {
    test('accepts HTTPS GitHub and githubusercontent hosts', () {
      expect(
        CommonAction.isTrustedReleaseDownloadUrl(
          'https://github.com/Sakawat-hossain/LongyunVPN/releases/download/v1.6.5/app.exe',
        ),
        isTrue,
      );
      expect(
        CommonAction.isTrustedReleaseDownloadUrl(
          'https://objects.githubusercontent.com/github-production-release-asset/12345',
        ),
        isTrue,
      );
    });

    test('rejects insecure, non-GitHub, and lookalike hosts', () {
      expect(
        CommonAction.isTrustedReleaseDownloadUrl('http://github.com/a/b'),
        isFalse,
      );
      expect(
        CommonAction.isTrustedReleaseDownloadUrl('file:///tmp/app.exe'),
        isFalse,
      );
      expect(
        CommonAction.isTrustedReleaseDownloadUrl('https://evil.com/app.exe'),
        isFalse,
      );
      expect(
        CommonAction.isTrustedReleaseDownloadUrl(
          'https://github.com.evil.com/app.exe',
        ),
        isFalse,
      );
      expect(
        CommonAction.isTrustedReleaseDownloadUrl(
          'https://evilgithubusercontent.com/app.exe',
        ),
        isFalse,
      );
    });
  });

  group('parseSha256Sums', () {
    const hashA =
        '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef';
    const hashB =
        'ABCDEF0123456789ABCDEF0123456789ABCDEF0123456789ABCDEF0123456789';

    test('matches plain and binary-mode entries case-insensitively', () {
      const content = '''
$hashA  LongyunVPN-1.6.5-windows-amd64-setup.exe
$hashB *dist/LongyunVPN-arm64-v8a.apk
short-hash  LongyunVPN-bad.apk
''';
      expect(
        CommonAction.parseSha256Sums(
          content,
          'LongyunVPN-1.6.5-windows-amd64-setup.exe',
        ),
        hashA,
      );
      expect(
        CommonAction.parseSha256Sums(content, 'LongyunVPN-arm64-v8a.apk'),
        hashB.toLowerCase(),
      );
      expect(CommonAction.parseSha256Sums(content, 'LongyunVPN-bad.apk'), isNull);
      expect(CommonAction.parseSha256Sums(content, 'missing.exe'), isNull);
    });
  });

  group('selectInstallerAsset', () {
    final windowsAssets = [
      {'name': 'LongyunVPN-1.6.5-windows-arm64-setup.exe'},
      {'name': 'LongyunVPN-1.6.5-windows-amd64-setup.exe'},
    ];

    test('Windows amd64 never falls back to arm64', () {
      final armOnly = [
        {'name': 'LongyunVPN-1.6.5-windows-arm64-setup.exe'},
      ];
      expect(
        CommonAction.selectInstallerAsset(
          armOnly,
          platform: 'windows',
          abi: Abi.windowsX64,
          environment: const {'PROCESSOR_ARCHITECTURE': 'AMD64'},
          isWindowsInstalledBuild: true,
        ),
        isNull,
      );
    });

    test('Windows arm64 prefers arm64 and falls back to amd64', () {
      expect(
        CommonAction.selectInstallerAsset(
          windowsAssets,
          platform: 'windows',
          abi: Abi.windowsArm64,
          environment: const {'PROCESSOR_ARCHITECTURE': 'ARM64'},
          isWindowsInstalledBuild: true,
        )?['name'],
        'LongyunVPN-1.6.5-windows-arm64-setup.exe',
      );
      final amdOnly = [
        {'name': 'LongyunVPN-1.6.5-windows-amd64-setup.exe'},
      ];
      expect(
        CommonAction.selectInstallerAsset(
          amdOnly,
          platform: 'windows',
          abi: Abi.windowsArm64,
          environment: const {'PROCESSOR_ARCHITECTURE': 'ARM64'},
          isWindowsInstalledBuild: true,
        )?['name'],
        'LongyunVPN-1.6.5-windows-amd64-setup.exe',
      );
    });

    test('Windows portable zip install returns null', () {
      expect(
        CommonAction.selectInstallerAsset(
          windowsAssets,
          platform: 'windows',
          abi: Abi.windowsX64,
          environment: const {'PROCESSOR_ARCHITECTURE': 'AMD64'},
          isWindowsInstalledBuild: false,
        ),
        isNull,
      );
    });

    test('Android checks supported ABIs in order and guards Play builds', () {
      final apkAssets = [
        {'name': 'LongyunVPN-armeabi-v7a.apk'},
        {'name': 'LongyunVPN-x86_64.apk'},
      ];
      expect(
        CommonAction.selectInstallerAsset(
          apkAssets,
          platform: 'android',
          isPlayStore: true,
          androidSupportedAbis: const ['armeabi-v7a'],
        ),
        isNull,
      );
      expect(
        CommonAction.selectInstallerAsset(
          apkAssets,
          platform: 'android',
          isPlayStore: false,
          androidSupportedAbis: const ['arm64-v8a', 'armeabi-v7a'],
        )?['name'],
        'LongyunVPN-armeabi-v7a.apk',
      );
      expect(
        CommonAction.selectInstallerAsset(
          [
            {'name': 'LongyunVPN-x86_64.apk'},
          ],
          platform: 'android',
          isPlayStore: false,
          androidSupportedAbis: const ['x86'],
        ),
        isNull,
      );
    });

    test('Linux AppImage matches ABI and requires writable directory', () {
      final linuxAssets = [
        {'name': 'LongyunVPN-1.6.5-linux-amd64.AppImage'},
        {'name': 'LongyunVPN-1.6.5-linux-arm64.AppImage'},
      ];
      expect(
        CommonAction.selectInstallerAsset(
          linuxAssets,
          platform: 'linux',
          abi: Abi.linuxX64,
          isLinuxAppImageWritable: true,
        )?['name'],
        'LongyunVPN-1.6.5-linux-amd64.AppImage',
      );
      expect(
        CommonAction.selectInstallerAsset(
          linuxAssets,
          platform: 'linux',
          abi: Abi.linuxArm64,
          isLinuxAppImageWritable: true,
        )?['name'],
        'LongyunVPN-1.6.5-linux-arm64.AppImage',
      );
      expect(
        CommonAction.selectInstallerAsset(
          linuxAssets,
          platform: 'linux',
          abi: Abi.linuxRiscv64,
          isLinuxAppImageWritable: true,
        ),
        isNull,
      );
      expect(
        CommonAction.selectInstallerAsset(
          linuxAssets,
          platform: 'linux',
          abi: Abi.linuxX64,
          isLinuxAppImageWritable: false,
        ),
        isNull,
      );
    });

    test('macOS matches arch-specific DMG', () {
      final macAssets = [
        {'name': 'LongyunVPN-1.6.5-macos-arm64.dmg'},
        {'name': 'LongyunVPN-1.6.5-macos-amd64.dmg'},
      ];
      expect(
        CommonAction.selectInstallerAsset(
          macAssets,
          platform: 'macos',
          abi: Abi.macosArm64,
        )?['name'],
        'LongyunVPN-1.6.5-macos-arm64.dmg',
      );
      expect(
        CommonAction.selectInstallerAsset(
          macAssets,
          platform: 'macos',
          abi: Abi.macosX64,
        )?['name'],
        'LongyunVPN-1.6.5-macos-amd64.dmg',
      );
    });
  });

  group('XboardAppVersion Linux support & invalid remote version', () {
    test('supports Linux fields and builds update payload', () {
      final info = XboardAppVersion.fromJson(const {
        'linux_version': 'v1.7.0',
        'linux_download_url': 'https://panel.example.com/linux.AppImage',
      });
      final linux = info.forCurrentPlatform(
        isWindows: false,
        isMacOS: false,
        isAndroid: false,
        isLinux: true,
      );
      expect(linux?.version, 'v1.7.0');
      expect(linux?.downloadUrl, 'https://panel.example.com/linux.AppImage');

      final payload = Request.buildXboardUpdatePayload(
        info,
        currentVersion: '1.6.5',
        isWindows: false,
        isMacOS: false,
        isAndroid: false,
        isLinux: true,
      );
      expect(payload?['tag_name'], 'v1.7.0');
      expect(payload?['assets'], isEmpty);
    });

    test('returns null on malformed remote version', () {
      const bad = XboardAppVersion(linuxVersion: 'not-a-semver');
      expect(
        Request.buildXboardUpdatePayload(
          bad,
          currentVersion: '1.6.5',
          isWindows: false,
          isMacOS: false,
          isAndroid: false,
          isLinux: true,
        ),
        isNull,
      );
    });
  });

  group('AutoLaunch AppImage & desktop entry quoting', () {
    test('prefers APPIMAGE env path on Linux', () {
      expect(
        resolveAutoLaunchPath(
          isLinux: true,
          environment: const {'APPIMAGE': '/home/alice/Apps/LongyunVPN.AppImage'},
          resolvedExecutable: '/tmp/.mount_xyz/LongyunVPN',
        ),
        '/home/alice/Apps/LongyunVPN.AppImage',
      );
      expect(
        resolveAutoLaunchPath(
          isLinux: true,
          environment: const {},
          resolvedExecutable: '/opt/longyunvpn/LongyunVPN',
        ),
        '/opt/longyunvpn/LongyunVPN',
      );
    });

    test('quotes paths containing spaces or reserved characters', () {
      final entry = buildLinuxDesktopEntry(
        appName: 'LongyunVPN',
        appPath: '/home/alice/My Apps/LongyunVPN.AppImage',
      );
      expect(
        entry,
        contains('Exec="/home/alice/My Apps/LongyunVPN.AppImage"'),
      );
    });
  });
}
