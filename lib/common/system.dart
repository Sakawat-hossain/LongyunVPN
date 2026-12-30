import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:ffi/ffi.dart';
import 'package:flutter/foundation.dart';
import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/plugins/app.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart';

class System {
  static System? _instance;

  System._internal();

  factory System() {
    _instance ??= System._internal();
    return _instance!;
  }

  bool get isDesktop => isWindows || isMacOS || isLinux;

  bool get isWindows => Platform.isWindows;

  bool get isMacOS => Platform.isMacOS;

  bool get isAndroid => Platform.isAndroid;

  bool get isLinux => Platform.isLinux;

  /// Whether macOS is running this app from a translocated copy - see
  /// [isTranslocatedPath].
  bool get isTranslocated =>
      isMacOS && isTranslocatedPath(Platform.resolvedExecutable);

  Future<int> get version async {
    final deviceInfo = await DeviceInfoPlugin().deviceInfo;
    return switch (Platform.operatingSystem) {
      'macos' => (deviceInfo as MacOsDeviceInfo).majorVersion,
      'android' => (deviceInfo as AndroidDeviceInfo).version.sdkInt,
      'windows' => (deviceInfo as WindowsDeviceInfo).majorVersion,
      String() => 0,
    };
  }

  Future<bool> checkIsAdmin() async {
    final corePath = appPath.corePath;
    if (system.isWindows) {
      final result = await windows?.checkService();
      return result == WindowsHelperServiceStatus.running;
    } else if (system.isMacOS) {
      final result = await Process.run('stat', ['-f', '%Su:%Sg %Sp', corePath]);
      final output = result.stdout.toString().trim();
      if (output.startsWith('root:admin') && output.contains('rws')) {
        return true;
      }
      return false;
    } else if (Platform.isLinux) {
      try {
        final capResult = await Process.run('getcap', [corePath]);
        final capOutput = capResult.stdout.toString();
        if (capResult.exitCode == 0 &&
            capOutput.contains('cap_net_admin') &&
            capOutput.contains('cap_net_bind_service')) {
          return true;
        }
      } catch (_) {}
      return false;
    }
    return true;
  }

  static String _shellEscape(String value) {
    return "'${value.replaceAll("'", "'\\''")}'";
  }

  static String _appleScriptStringEscape(String value) {
    return value.replaceAll('\\', '\\\\').replaceAll('"', '\\"');
  }

  /// Stages `LongyunCore` from a read-only Linux AppImage mount into a stable
  /// per-user path so POSIX capabilities (`setcap`) persist across launches.
  Future<bool> ensureStagedLinuxCore() async {
    if (!Platform.isLinux) return true;
    final targetPath = appPath.corePath;
    final bundledPath = appPath.bundledCorePath;
    if (targetPath == bundledPath) return true;
    try {
      final bundledFile = File(bundledPath);
      if (!bundledFile.existsSync()) return false;
      final targetFile = File(targetPath);
      final bundledDigest = await sha256.bind(bundledFile.openRead()).first;
      if (targetFile.existsSync()) {
        final existingDigest = await sha256.bind(targetFile.openRead()).first;
        if (existingDigest == bundledDigest) {
          return true;
        }
      }
      await targetFile.parent.create(recursive: true);
      final tmpFile = File('$targetPath.$pid.tmp');
      await bundledFile.copy(tmpFile.path);
      final chmod = await Process.run('chmod', ['0755', tmpFile.path]);
      if (chmod.exitCode != 0) {
        await tmpFile.safeDelete();
        return false;
      }
      await tmpFile.rename(targetPath);
      return true;
    } catch (e) {
      commonPrint.log(
        'ensureStagedLinuxCore failed: $e',
        logLevel: LogLevel.warning,
      );
      return false;
    }
  }

  Future<AuthorizeCode> authorizeCore() async {
    if (system.isAndroid) {
      return AuthorizeCode.error;
    }
    final isAdmin = await checkIsAdmin();
    if (isAdmin) {
      return AuthorizeCode.none;
    }

    if (system.isWindows) {
      final result = await windows?.registerService();
      if (result == true) {
        return AuthorizeCode.success;
      }
      return AuthorizeCode.error;
    }

    if (system.isMacOS) {
      final escapedPath = _shellEscape(appPath.corePath);
      final shell = 'chown root:admin $escapedPath && chmod +sx $escapedPath';
      final escapedShell = _appleScriptStringEscape(shell);
      final arguments = [
        '-e',
        'do shell script "$escapedShell" with administrator privileges',
      ];
      final result = await Process.run('osascript', arguments);
      if (result.exitCode != 0) {
        return AuthorizeCode.error;
      }
      return AuthorizeCode.success;
    } else if (Platform.isLinux) {
      // Elevate via pkexec (polkit) with POSIX capabilities ONLY — never fall
      // back to SUID-root.
      if (!await ensureStagedLinuxCore()) {
        return AuthorizeCode.error;
      }
      try {
        final result = await Process.run('pkexec', [
          'setcap',
          'cap_net_admin,cap_net_bind_service+ep',
          appPath.corePath,
        ]);
        if (result.exitCode != 0) {
          return AuthorizeCode.error;
        }
        return AuthorizeCode.success;
      } on ProcessException {
        return AuthorizeCode.error;
      }
    }
    return AuthorizeCode.error;
  }

  Future<void> back() async {
    await app?.moveTaskToBack();
    await window?.hide();
  }

  Future<void> exit() async {
    if (system.isAndroid) {
      await SystemNavigator.pop();
    }
    await window?.close();
    window?.forceExit();
  }
}

final system = System();

class Windows {
  static Windows? _instance;
  late DynamicLibrary _shell32;

  Windows._internal() {
    _shell32 = DynamicLibrary.open('shell32.dll');
  }

  factory Windows() {
    _instance ??= Windows._internal();
    return _instance!;
  }

  int runasResult(String command, String arguments) {
    final commandPtr = command.toNativeUtf16();
    final argumentsPtr = arguments.toNativeUtf16();
    final operationPtr = 'runas'.toNativeUtf16();

    final shellExecute = _shell32
        .lookupFunction<
          Int32 Function(
            Pointer<Utf16> hwnd,
            Pointer<Utf16> lpOperation,
            Pointer<Utf16> lpFile,
            Pointer<Utf16> lpParameters,
            Pointer<Utf16> lpDirectory,
            Int32 nShowCmd,
          ),
          int Function(
            Pointer<Utf16> hwnd,
            Pointer<Utf16> lpOperation,
            Pointer<Utf16> lpFile,
            Pointer<Utf16> lpParameters,
            Pointer<Utf16> lpDirectory,
            int nShowCmd,
          )
        >('ShellExecuteW');

    final result = shellExecute(
      nullptr,
      operationPtr,
      commandPtr,
      argumentsPtr,
      nullptr,
      1,
    );

    calloc.free(commandPtr);
    calloc.free(argumentsPtr);
    calloc.free(operationPtr);

    commonPrint.log(
      'windows runas: $command $arguments resultCode:$result',
      logLevel: LogLevel.warning,
    );

    return result;
  }

  bool runas(String command, String arguments) {
    return runasResult(command, arguments) > 32;
  }

  // Future<void> _killProcess(int port) async {
  //   final result = await Process.run('netstat', ['-ano']);
  //   final lines = result.stdout.toString().trim().split('\n');
  //   for (final line in lines) {
  //     if (!line.contains(':$port') || !line.contains('LISTENING')) {
  //       continue;
  //     }
  //     final parts = line.trim().split(RegExp(r'\s+'));
  //     final pid = int.tryParse(parts.last);
  //     if (pid != null) {
  //      await Process.run('taskkill', ['/PID', pid.toString(), '/F']);
  //     }
  //   }
  // }

  /// Builds a PowerShell script that replaces any stale helper service and
  /// registers [helperPath] with a properly quoted `BinaryPathName`.
  ///
  /// Returns null if [helperPath] is empty or contains characters unsafe in a
  /// Windows service image path.
  @visibleForTesting
  static String? buildRegisterServicePowerShell(String helperPath) {
    final trimmed = helperPath.trim();
    if (trimmed.isEmpty ||
        trimmed.contains('"') ||
        trimmed.contains('\r') ||
        trimmed.contains('\n') ||
        trimmed.contains('\x00')) {
      return null;
    }
    final psQuoted = trimmed.replaceAll("'", "''");
    return '''
\$ErrorActionPreference = 'Continue'
\$helper = '$psQuoted'
foreach (\$svcName in @('$legacyHelperService', '$appHelperService')) {
  sc.exe stop \$svcName | Out-Null
  for (\$i = 0; \$i -lt 10; \$i++) {
    \$q = sc.exe query \$svcName 2>&1 | Out-String
    if (\$LASTEXITCODE -eq 1060 -or \$q -match 'STOPPED') { break }
    Start-Sleep -Milliseconds 300
  }
  sc.exe delete \$svcName | Out-Null
}
Stop-Process -Name '$legacyHelperService' -Force -ErrorAction SilentlyContinue
Stop-Process -Name '$appHelperService' -Force -ErrorAction SilentlyContinue
\$ErrorActionPreference = 'Stop'
New-Service -Name '$appHelperService' -BinaryPathName ('"' + \$helper + '"') -StartupType Automatic | Out-Null
Start-Service -Name '$appHelperService'
''';
  }

  static String _encodePowerShellCommand(String script) {
    final units = script.codeUnits;
    final bytes = Uint8List(units.length * 2);
    final bd = ByteData.sublistView(bytes);
    for (var i = 0; i < units.length; i++) {
      bd.setUint16(i * 2, units[i], Endian.little);
    }
    return base64Encode(bytes);
  }

  Future<WindowsHelperServiceStatus> checkService() async {
    final qcResult = await Process.run('sc', ['qc', appHelperService]);
    if (qcResult.exitCode != 0) {
      return WindowsHelperServiceStatus.none;
    }
    final qcOutput = qcResult.stdout.toString();
    final match = RegExp(
      r'BINARY_PATH_NAME\s*:\s*(.+)',
      caseSensitive: false,
    ).firstMatch(qcOutput);
    if (match == null) {
      return WindowsHelperServiceStatus.presence;
    }
    var registeredPath = match.group(1)!.trim();
    if (registeredPath.startsWith('"') &&
        registeredPath.endsWith('"') &&
        registeredPath.length >= 2) {
      registeredPath = registeredPath.substring(1, registeredPath.length - 1);
    }
    if (normalize(registeredPath).toLowerCase() !=
        normalize(appPath.helperPath).toLowerCase()) {
      return WindowsHelperServiceStatus.presence;
    }
    final result = await Process.run('sc', ['query', appHelperService]);
    if (result.exitCode != 0) {
      return WindowsHelperServiceStatus.none;
    }
    final output = result.stdout.toString();
    // sc localizes state names. The numeric service state 4 is invariant.
    if (isRunningService(output) && await request.pingHelper()) {
      return WindowsHelperServiceStatus.running;
    }
    return WindowsHelperServiceStatus.presence;
  }

  static bool isRunningService(String output) =>
      RegExp(r'^\s*[^:\r\n]+:\s*4\s+\S+', multiLine: true).hasMatch(output);

  Future<bool> registerService() async {
    var status = await checkService();
    if (status == WindowsHelperServiceStatus.presence) {
      // An upgraded helper can take a moment to answer its authenticated ping.
      await Future<void>.delayed(const Duration(milliseconds: 800));
      status = await checkService();
    }

    if (status == WindowsHelperServiceStatus.running) {
      return true;
    }

    final helperPath = appPath.helperPath;
    if (!File(helperPath).existsSync()) {
      commonPrint.log(
        'registerService: helper binary missing at $helperPath',
        logLevel: LogLevel.warning,
      );
      return false;
    }

    final script = buildRegisterServicePowerShell(helperPath);
    if (script == null) {
      commonPrint.log(
        'registerService: invalid helper path',
        logLevel: LogLevel.warning,
      );
      return false;
    }
    final encoded = _encodePowerShellCommand(script);
    final res = runas(
      'powershell.exe',
      '-NoProfile -NonInteractive -WindowStyle Hidden -EncodedCommand $encoded',
    );

    await Future.delayed(const Duration(milliseconds: 300));
    final retryStatus = await retry(
      task: checkService,
      maxAttempts: 5,
      retryIf: (status) => status != WindowsHelperServiceStatus.running,
      delay: const Duration(seconds: 1),
    );
    return res && retryStatus == WindowsHelperServiceStatus.running;
  }
}

final windows = system.isWindows ? Windows() : null;

class MacOS {
  static MacOS? _instance;

  List<String>? originDns;
  String? _activeDnsServiceName;
  Future<void> _dnsUpdateChain = Future.value();

  MacOS._internal();

  factory MacOS() {
    _instance ??= MacOS._internal();
    return _instance!;
  }

  Future<String?> get defaultServiceName async {
    final result = await Process.run('route', ['-n', 'get', 'default']);
    final output = result.stdout.toString();
    final deviceLine = output
        .split('\n')
        .firstWhere((s) => s.contains('interface:'), orElse: () => '');
    final lineSplits = deviceLine.trim().split(RegExp(r'\s+'));
    if (lineSplits.length != 2) {
      return null;
    }
    final device = lineSplits[1];
    final serviceResult = await Process.run('networksetup', [
      '-listnetworkserviceorder',
    ]);
    final serviceResultOutput = serviceResult.stdout.toString();
    final currentService = serviceResultOutput
        .split('\n\n')
        .firstWhere((s) => s.contains('Device: $device)'), orElse: () => '');
    if (currentService.isEmpty) {
      return null;
    }
    final currentServiceNameLine = currentService
        .split('\n')
        .firstWhere(
          (line) => RegExp(r'^\(\d+\).*').hasMatch(line.trim()),
          orElse: () => '',
        )
        .trim();
    if (currentServiceNameLine.isEmpty) {
      return null;
    }
    final serviceName = currentServiceNameLine.replaceFirst(
      RegExp(r'^\(\d+\)\s*'),
      '',
    );
    return serviceName.isEmpty ? null : serviceName;
  }

  Future<List<String>?> _getDnsForService(String serviceName) async {
    final result = await Process.run('networksetup', [
      '-getdnsservers',
      serviceName,
    ]);
    if (result.exitCode != 0) {
      return null;
    }
    final output = result.stdout.toString().trim();
    if (output.startsWith("There aren't any DNS Servers set on")) {
      return [];
    }
    final servers = output
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (servers.any((s) => InternetAddress.tryParse(s) == null)) return null;
    return servers;
  }

  Future<List<String>?> get systemDns async {
    final deviceServiceName = await defaultServiceName;
    if (deviceServiceName == null) {
      return null;
    }
    final dns = await _getDnsForService(deviceServiceName);
    if (dns != null) {
      originDns = dns;
    }
    return dns;
  }

  static String deriveTunDnsServer(String? fakeIpRange) {
    const fallback = '198.18.0.2';
    if (fakeIpRange == null || fakeIpRange.trim().isEmpty) return fallback;
    final ipPart = fakeIpRange.split('/').first.trim();
    final octets = ipPart.split('.');
    if (octets.length != 4) return fallback;
    final a = int.tryParse(octets[0]);
    final b = int.tryParse(octets[1]);
    final c = int.tryParse(octets[2]);
    final d = int.tryParse(octets[3]);
    if (a == null || b == null || c == null || d == null) return fallback;
    if (a < 0 ||
        a > 255 ||
        b < 0 ||
        b > 255 ||
        c < 0 ||
        c > 255 ||
        d < 0 ||
        d >= 254) {
      return fallback;
    }
    return '$a.$b.$c.${d + 1}';
  }

  Future<void> updateDns(bool restore, {String? fakeIpRange}) {
    final tunDnsServer = deriveTunDnsServer(fakeIpRange);
    final next = _dnsUpdateChain
        .then((_) => _updateDnsImpl(restore, tunDnsServer))
        .catchError((_) {});
    _dnsUpdateChain = next;
    return next;
  }

  Future<void> _updateDnsImpl(bool restore, String tunDnsServer) async {
    final savedMap = await preferences.getMacosOriginDnsMap();
    final installed = await preferences.getMacosOriginDnsMap(installed: true);
    if (restore) {
      final targets = <String, List<String>>{...savedMap};
      if (targets.isEmpty) {
        final legacyDns = originDns ?? await preferences.getMacosOriginDns();
        final svc = _activeDnsServiceName ?? await defaultServiceName;
        if (svc != null && legacyDns != null) {
          targets[svc] = legacyDns;
        }
      }
      final remaining = Map<String, List<String>>.from(targets);
      for (final entry in targets.entries) {
        final current = await _getDnsForService(entry.key);
        if (current == null) continue;
        if (!ownsDns(current, installed[entry.key] ?? [tunDnsServer])) {
          // A manual change after connect belongs to the user.
          remaining.remove(entry.key);
          installed.remove(entry.key);
          continue;
        }
        final res = await Process.run('networksetup', [
          '-setdnsservers',
          entry.key,
          if (entry.value.isNotEmpty) ...entry.value,
          if (entry.value.isEmpty) 'Empty',
        ]);
        if (res.exitCode == 0) {
          remaining.remove(entry.key);
          installed.remove(entry.key);
          if (_activeDnsServiceName == entry.key) {
            _activeDnsServiceName = null;
          }
        } else {
          commonPrint.log(
            'macOS DNS restore failed for ${entry.key} (exit=${res.exitCode})',
            logLevel: LogLevel.warning,
          );
        }
      }
      await preferences.setMacosOriginDnsMap(remaining);
      await preferences.setMacosOriginDnsMap(installed, installed: true);
      if (remaining.isEmpty) {
        originDns = null;
        _activeDnsServiceName = null;
        await preferences.setMacosOriginDns(null);
      }
      return;
    }

    final serviceName = await defaultServiceName;
    if (serviceName == null) {
      return;
    }
    final original = await _getDnsForService(serviceName);
    if (original == null) {
      return;
    }
    if (original.length == 1 && original.first == tunDnsServer) {
      _activeDnsServiceName = serviceName;
      return;
    }
    _activeDnsServiceName = serviceName;
    final previous = installed[serviceName];
    if (previous != null && !ownsDns(original, previous)) {
      // A handover callback must not undo manual DNS changes made since
      // connect. Drop ownership until the next explicit connection.
      return;
    }
    final snapshot = previous != null
        ? savedMap[serviceName] ?? original
        : original;
    originDns = snapshot;
    final nextMap = Map<String, List<String>>.from(savedMap)
      ..[serviceName] = snapshot;
    await preferences.setMacosOriginDnsMap(nextMap);
    await preferences.setMacosOriginDnsMap({
      ...installed,
      serviceName: [tunDnsServer],
    }, installed: true);
    // Replace router DNS with the TUN virtual DNS address so queries cannot
    // leak directly to the LAN router ahead of the tunnel.
    final setRes = await Process.run('networksetup', [
      '-setdnsservers',
      serviceName,
      tunDnsServer,
    ]);
    if (setRes.exitCode != 0) {
      commonPrint.log(
        'macOS DNS override failed for $serviceName (exit=${setRes.exitCode})',
        logLevel: LogLevel.warning,
      );
      await preferences.setMacosOriginDnsMap(savedMap);
      await preferences.setMacosOriginDnsMap(installed, installed: true);
    }
  }

  static bool ownsDns(List<String> current, List<String> installed) =>
      installed.length == 1 && listEquals(current, installed);
}

final macOS = system.isMacOS ? MacOS() : null;

/// App Translocation: a downloaded app opened without first being moved - from
/// Downloads, or straight off the disk image - is run by Gatekeeper from a
/// randomised, read-only copy under `.../AppTranslocation/<uuid>/d/`.
///
/// Two things break there. Authorising TUN changes the owner and mode of the
/// bundled core, which a read-only mount refuses. And a login item registered
/// at that path points at nothing after the next restart.
///
/// The fix is the user's to make - move the app - so this only detects it. The
/// quarantine flag that causes it is deliberately left alone: removing it from
/// inside the app would be bypassing Gatekeeper's check of the download.
bool isTranslocatedPath(String executablePath) =>
    executablePath.contains('/AppTranslocation/');
