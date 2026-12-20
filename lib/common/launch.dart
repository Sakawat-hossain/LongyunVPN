import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:win32_registry/win32_registry.dart';

import 'constant.dart';
import 'system.dart';

const _windowsRunKeyPath = r'Software\Microsoft\Windows\CurrentVersion\Run';
const _windowsStartupApprovedKeyPath =
    r'Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run';
const _startupApprovedBytesLength = 12;

String _quoteDesktopExecArg(String arg) {
  final needsQuoting = RegExp(r'''[\s"'\\`$]''').hasMatch(arg);
  if (!needsQuoting) return arg;
  final escaped = arg
      .replaceAll(r'\', r'\\')
      .replaceAll('"', r'\"')
      .replaceAll('`', r'\`')
      .replaceAll(r'$', r'\$');
  return '"$escaped"';
}

@visibleForTesting
String resolveAutoLaunchPath({
  Map<String, String>? environment,
  String? resolvedExecutable,
  bool? isLinux,
}) {
  if (isLinux ?? Platform.isLinux) {
    final appImage = (environment ?? Platform.environment)['APPIMAGE']?.trim();
    if (appImage != null && appImage.isNotEmpty) {
      return appImage;
    }
  }
  return resolvedExecutable ?? Platform.resolvedExecutable;
}

@visibleForTesting
String buildLinuxDesktopEntry({
  required String appName,
  required String appPath,
  List<String> args = const [],
}) {
  final quotedPath = _quoteDesktopExecArg(appPath);
  final exec = args.isEmpty
      ? quotedPath
      : '$quotedPath ${args.map(_quoteDesktopExecArg).join(' ')}';
  return '''
[Desktop Entry]
Type=Application
Name=$appName
Comment=$appName startup script
Exec=$exec
StartupNotify=false
Terminal=false
''';
}

@visibleForTesting
String resolveLinuxAutostartPath({
  required String appName,
  Map<String, String>? environment,
}) {
  final env = environment ?? Platform.environment;
  final xdgConfigHome = env['XDG_CONFIG_HOME'];
  final baseConfigDir = (xdgConfigHome != null && xdgConfigHome.isNotEmpty)
      ? xdgConfigHome
      : p.join(env['HOME'] ?? '', '.config');
  return p.join(baseConfigDir, 'autostart', '$appName.desktop');
}

const kSilentLaunchArg = '--silent';

@visibleForTesting
String buildWindowsAutoLaunchCommand(
  String path, {
  List<String> args = const [],
}) {
  final quoted = quoteWindowsAutoLaunchPath(path);
  if (args.isEmpty) return quoted;
  return '$quoted ${args.join(' ')}';
}

@visibleForTesting
String quoteWindowsAutoLaunchPath(String path) {
  final trimmed = path.trim();
  if (trimmed.isEmpty) return trimmed;
  if (trimmed.startsWith('"') && trimmed.endsWith('"') && trimmed.length >= 2) {
    return trimmed;
  }
  return '"$trimmed"';
}

@visibleForTesting
bool isWindowsStartupApproved(Uint8List? value) {
  // Odd first byte prevents Windows from auto-starting the entry;
  // absent, empty, or even first byte allows it.
  if (value == null || value.isEmpty) {
    return true;
  }
  return value[0].isEven;
}

class AutoLaunch {
  static AutoLaunch? _instance;
  static const MethodChannel _macOsChannel = MethodChannel('launch_at_startup');

  final String _appName;
  final String _appPath;

  AutoLaunch._internal()
    : _appName = appName,
      _appPath = resolveAutoLaunchPath();

  factory AutoLaunch() {
    _instance ??= AutoLaunch._internal();
    return _instance!;
  }

  File get _linuxDesktopFile =>
      File(resolveLinuxAutostartPath(appName: _appName));

  Future<bool> get isEnable async {
    if (Platform.isMacOS) {
      return await _macOsChannel.invokeMethod<bool>(
            'launchAtStartupIsEnabled',
          ) ??
          false;
    }
    if (Platform.isWindows) {
      return _isWindowsEnabled();
    }
    if (Platform.isLinux) {
      return _linuxDesktopFile.existsSync();
    }
    return false;
  }

  Future<bool> enable() async {
    try {
      if (Platform.isMacOS) {
        if (!await isEnable) {
          await _macOsChannel.invokeMethod('launchAtStartupSetEnabled', {
            'setEnabledValue': true,
          });
        }
        return true;
      }
      if (Platform.isWindows) {
        return _enableWindows();
      }
      if (Platform.isLinux) {
        final file = _linuxDesktopFile;
        if (!file.parent.existsSync()) {
          file.parent.createSync(recursive: true);
        }
        file.writeAsStringSync(
          buildLinuxDesktopEntry(
            appName: _appName,
            appPath: _appPath,
            args: const [kSilentLaunchArg],
          ),
        );
        return true;
      }
    } catch (_) {
      return false;
    }
    return false;
  }

  Future<bool> disable() async {
    try {
      if (Platform.isMacOS) {
        if (await isEnable) {
          await _macOsChannel.invokeMethod('launchAtStartupSetEnabled', {
            'setEnabledValue': false,
          });
        }
        return true;
      }
      if (Platform.isWindows) {
        return _disableWindows();
      }
      if (Platform.isLinux) {
        final file = _linuxDesktopFile;
        if (file.existsSync()) {
          file.deleteSync();
        }
        return true;
      }
    } catch (_) {
      return false;
    }
    return false;
  }

  Future<bool> updateStatus(bool isAutoLaunch) async {
    if (kDebugMode) {
      return true;
    }
    if (await isEnable == isAutoLaunch) return true;
    if (isAutoLaunch == true) {
      return enable();
    } else {
      return disable();
    }
  }

  bool _isWindowsEnabled() {
    final String? value;
    try {
      final runKey = CURRENT_USER.open(
        _windowsRunKeyPath,
        config: const RegistryOpenConfig(access: RegistryAccess.read),
      );
      try {
        value = runKey.getString(_appName);
      } finally {
        runKey.close();
      }
    } catch (_) {
      return false;
    }
    final quoted = quoteWindowsAutoLaunchPath(_appPath);
    final withSilent = buildWindowsAutoLaunchCommand(
      _appPath,
      args: const [kSilentLaunchArg],
    );
    if (value != withSilent && value != quoted && value != _appPath) {
      return false;
    }
    try {
      final approvedKey = CURRENT_USER.open(
        _windowsStartupApprovedKeyPath,
        config: const RegistryOpenConfig(access: RegistryAccess.read),
      );
      try {
        return isWindowsStartupApproved(approvedKey.getBinary(_appName));
      } finally {
        approvedKey.close();
      }
    } catch (_) {
      return true;
    }
  }

  bool _enableWindows() {
    try {
      final runKey = CURRENT_USER.create(_windowsRunKeyPath);
      try {
        runKey.setValue(
          _appName,
          RegistryValue.string(
            buildWindowsAutoLaunchCommand(
              _appPath,
              args: const [kSilentLaunchArg],
            ),
          ),
        );
      } finally {
        runKey.close();
      }
      final approvedKey = CURRENT_USER.create(_windowsStartupApprovedKeyPath);
      try {
        final bytes = Uint8List(_startupApprovedBytesLength);
        // "2" as the first byte marks the startup entry as enabled in Task Manager.
        bytes[0] = 2;
        approvedKey.setValue(_appName, RegistryValue.binary(bytes));
      } finally {
        approvedKey.close();
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  bool _disableWindows() {
    _removeValueIfPresent(_windowsRunKeyPath, _appName);
    _removeValueIfPresent(_windowsStartupApprovedKeyPath, _appName);
    return true;
  }

  void _removeValueIfPresent(String keyPath, String name) {
    try {
      final key = CURRENT_USER.open(
        keyPath,
        config: const RegistryOpenConfig(access: RegistryAccess.readWrite),
      );
      try {
        if (key.getValue(name) != null) {
          key.removeValue(name);
        }
      } finally {
        key.close();
      }
    } catch (_) {}
  }
}

final autoLaunch = system.isDesktop ? AutoLaunch() : null;
