import 'dart:ffi';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:ffi/ffi.dart';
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
      final result = await Process.run('stat', ['-c', '%U:%G %A', corePath]);
      final output = result.stdout.toString().trim();
      if (output.startsWith('root:') && output.contains('rws')) {
        return true;
      }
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
      // Elevate via pkexec (polkit): the system's own authentication agent
      // prompts for the password, so the app never sees it or places it on a
      // command line. The previous `echo $pw | sudo -S …` exposed the password
      // in the shell's argv (readable via /proc by other local users).
      // Prefer POSIX capabilities (`setcap`) so LongyunCore isn't SUID-root;
      // fall back to group-restricted SUID (`04750`) if setcap isn't available.
      final escapedCorePath = _shellEscape(appPath.corePath);
      try {
        // Resolve the unprivileged user's numeric GID before entering pkexec,
        // because `$(id -gn)` inside pkexec evaluates as root.
        final gidResult = await Process.run('id', ['-g']);
        final callerGid = gidResult.stdout.toString().trim();
        final fallbackChmod = RegExp(r'^\d+$').hasMatch(callerGid)
            ? '(chown root:$callerGid $escapedCorePath && chmod 4750 $escapedCorePath)'
            : '(chown root:root $escapedCorePath && chmod 4755 $escapedCorePath)';
        final result = await Process.run('pkexec', [
          'sh',
          '-c',
          'setcap cap_net_admin,cap_net_bind_service+ep $escapedCorePath 2>/dev/null || '
              '$fallbackChmod',
        ]);
        if (result.exitCode != 0) {
          return AuthorizeCode.error;
        }
        return AuthorizeCode.success;
      } on ProcessException {
        // pkexec/polkit not installed on this system.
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

  bool runas(String command, String arguments) {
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

    if (result <= 32) {
      return false;
    }
    return true;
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

  Future<WindowsHelperServiceStatus> checkService() async {
    // final qcResult = await Process.run('sc', ['qc', appHelperService]);
    // final qcOutput = qcResult.stdout.toString();
    // if (qcResult.exitCode != 0 || !qcOutput.contains(appPath.helperPath)) {
    //   return WindowsHelperServiceStatus.none;
    // }
    final result = await Process.run('sc', ['query', appHelperService]);
    if (result.exitCode != 0) {
      return WindowsHelperServiceStatus.none;
    }
    final output = result.stdout.toString();
    if (output.contains('RUNNING') && await request.pingHelper()) {
      return WindowsHelperServiceStatus.running;
    }
    return WindowsHelperServiceStatus.presence;
  }

  Future<bool> registerService() async {
    final status = await checkService();

    if (status == WindowsHelperServiceStatus.running) {
      return true;
    }

    final command = [
      '/c',
      // Upgrade path: always remove any pre-rebrand FlClash-named service left by
      // an older install so it doesn't linger as a dead service. `&` (not `&&`)
      // so a missing legacy service doesn't abort the rest of the chain.
      'taskkill',
      '/F',
      '/IM',
      '$legacyHelperService.exe',
      '&',
      'sc',
      'stop',
      legacyHelperService,
      '&',
      'sc',
      'delete',
      legacyHelperService,
      '&',
      if (status == WindowsHelperServiceStatus.presence) ...[
        'taskkill',
        '/F',
        '/IM',
        '$appHelperService.exe',
        '&',
        'sc',
        'delete',
        appHelperService,
        '&',
      ],
      'sc',
      'create',
      appHelperService,
      'binPath= "${appPath.helperPath}"',
      'start= auto',
      '&&',
      'sc',
      'start',
      appHelperService,
    ].join(' ');

    final res = runas('cmd.exe', command);

    await Future.delayed(const Duration(milliseconds: 300));
    final retryStatus = await retry(
      task: checkService,
      maxAttempts: 5,
      retryIf: (status) => status != WindowsHelperServiceStatus.running,
      delay: const Duration(seconds: 1),
    );
    return res && retryStatus == WindowsHelperServiceStatus.running;
  }

  Future<bool> registerTask(String appName) async {
    final taskXml =
        '''
<?xml version="1.0" encoding="UTF-16"?>
<Task version="1.3" xmlns="http://schemas.microsoft.com/windows/2004/02/mit/task">
  <Principals>
    <Principal id="Author">
      <LogonType>InteractiveToken</LogonType>
      <RunLevel>HighestAvailable</RunLevel>
    </Principal>
  </Principals>
  <Triggers>
    <LogonTrigger/>
  </Triggers>
  <Settings>
    <MultipleInstancesPolicy>Parallel</MultipleInstancesPolicy>
    <DisallowStartIfOnBatteries>false</DisallowStartIfOnBatteries>
    <StopIfGoingOnBatteries>false</StopIfGoingOnBatteries>
    <AllowHardTerminate>false</AllowHardTerminate>
    <StartWhenAvailable>false</StartWhenAvailable>
    <RunOnlyIfNetworkAvailable>false</RunOnlyIfNetworkAvailable>
    <IdleSettings>
      <StopOnIdleEnd>false</StopOnIdleEnd>
      <RestartOnIdle>false</RestartOnIdle>
    </IdleSettings>
    <AllowStartOnDemand>true</AllowStartOnDemand>
    <Enabled>true</Enabled>
    <Hidden>false</Hidden>
    <RunOnlyIfIdle>false</RunOnlyIfIdle>
    <WakeToRun>false</WakeToRun>
    <ExecutionTimeLimit>PT72H</ExecutionTimeLimit>
    <Priority>7</Priority>
  </Settings>
  <Actions Context="Author">
    <Exec>
      <Command>"${Platform.resolvedExecutable}"</Command>
    </Exec>
  </Actions>
</Task>''';
    final taskPath = join(await appPath.tempPath, 'task.xml');
    await File(taskPath).create(recursive: true);
    await File(
      taskPath,
    ).writeAsBytes(taskXml.encodeUtf16LeWithBom, flush: true);
    final commandLine = [
      '/Create',
      '/TN',
      appName,
      '/XML',
      '%s',
      '/F',
    ].join(' ');
    return runas('schtasks', commandLine.replaceFirst('%s', taskPath));
  }
}

final windows = system.isWindows ? Windows() : null;

class MacOS {
  static MacOS? _instance;

  List<String>? originDns;
  String? _activeDnsServiceName;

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
        .firstWhere((s) => s.contains('Device: $device'), orElse: () => '');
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

  Future<List<String>?> get systemDns async {
    final deviceServiceName = await defaultServiceName;
    if (deviceServiceName == null) {
      return null;
    }
    final result = await Process.run('networksetup', [
      '-getdnsservers',
      deviceServiceName,
    ]);
    final output = result.stdout.toString().trim();
    if (output.startsWith("There aren't any DNS Servers set on")) {
      originDns = [];
    } else {
      originDns = output
          .split('\n')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }
    return originDns;
  }

  Future<void> updateDns(bool restore) async {
    final serviceName = restore
        ? (_activeDnsServiceName ?? await defaultServiceName)
        : await defaultServiceName;
    if (serviceName == null) {
      return;
    }
    const tunDnsServer = '198.18.0.2';
    List<String>? nextDns;
    if (restore) {
      nextDns = originDns ?? await preferences.getMacosOriginDns();
      if (nextDns == null) {
        final current = await systemDns;
        if (current != null && current.contains(tunDnsServer)) {
          nextDns = current.where((d) => d != tunDnsServer).toList();
        }
      }
      await preferences.setMacosOriginDns(null);
      _activeDnsServiceName = null;
    } else {
      final original = await systemDns;
      if (original == null) {
        return;
      }
      if (original.length == 1 && original.first == tunDnsServer) {
        _activeDnsServiceName = serviceName;
        return;
      }
      _activeDnsServiceName = serviceName;
      await preferences.setMacosOriginDns(original);
      // Replace router DNS with the TUN virtual DNS address so queries cannot
      // leak directly to the LAN router ahead of the tunnel.
      nextDns = [tunDnsServer];
    }
    if (nextDns == null) {
      return;
    }
    await Process.run('networksetup', [
      '-setdnsservers',
      serviceName,
      if (nextDns.isNotEmpty) ...nextDns,
      if (nextDns.isEmpty) 'Empty',
    ]);
  }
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
