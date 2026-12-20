import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/core/core.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/models/core.dart';
import 'package:longyunvpn/state.dart';
import 'package:path/path.dart' as p;

import 'interface.dart';
import 'transport.dart';

class CoreService extends CoreHandlerInterface {
  static CoreService? _instance;

  late final IPCCoreTransport _transport;

  Completer<bool> _shutdownCompleter = Completer();

  final Map<String, Completer> _callbackCompleterMap = {};

  late final Future<void> _serverReady;
  bool _shuttingDown = false;

  Process? _process;

  factory CoreService() {
    _instance ??= CoreService._internal();
    return _instance!;
  }

  CoreService._internal() {
    _transport = IPCCoreTransport(
      address: system.isWindows ? windowsPipeName : unixSocketPath,
    );
    _serverReady = _initServer();
  }

  Future<void> handleResult(ActionResult result) async {
    final completer = _callbackCompleterMap.remove(result.id);
    final data = await parasResult(result);
    if (result.id?.isEmpty == true) {
      coreEventManager.sendEvent(CoreEvent.fromJson(result.data));
    }
    if (completer?.isCompleted == true) {
      return;
    }
    completer?.complete(data);
  }

  Future<void> _initServer() async {
    await _transport.init();

    _transport.onDisconnect = () {
      if (!_shuttingDown) {
        _handleInvokeCrashEvent();
      }
      if (!_shutdownCompleter.isCompleted) {
        _shutdownCompleter.complete(true);
      }
    };

    _transport.dataStream
        .transform(uint8ListToListIntConverter)
        .transform(utf8.decoder)
        .asyncMap((data) async {
          try {
            final dataJson = await data.trim().commonToJSON<dynamic>();
            await handleResult(ActionResult.fromJson(dataJson));
          } catch (e) {
            commonPrint.log(
              'Failed to parse transport data: $e',
              logLevel: LogLevel.error,
            );
          }
        })
        .listen(
          null,
          onError: (error) {
            commonPrint.log(
              'Transport data stream error: $error',
              logLevel: LogLevel.error,
            );
          },
        );
  }

  void _handleInvokeCrashEvent() {
    coreEventManager.sendEvent(
      const CoreEvent(type: CoreEventType.crash, data: 'core done'),
    );
  }

  /// How long to wait for a started core to dial back in over the transport.
  /// Bounded so a core that launches but never connects fails with a reason
  /// rather than leaving preload awaiting a completer forever.
  static const _connectTimeout = Duration(seconds: 15);

  Future<bool> _verifyCoreBinaryIntegrity(String corePath) async {
    if (kDebugMode) return true;
    try {
      final file = File(corePath);
      if (!file.existsSync()) return false;
      if (globalState.coreSHA256.isNotEmpty) {
        final digest = await sha256.bind(file.openRead()).first;
        if (digest.toString().toLowerCase() !=
            globalState.coreSHA256.toLowerCase()) {
          commonPrint.log(
            'core SHA-256 mismatch for $corePath',
            logLevel: LogLevel.error,
          );
          return false;
        }
      }
      if (Platform.isMacOS) {
        final resolvedCore = file.resolveSymbolicLinksSync();
        final resolvedBinDir = Directory(
          appPath.executableDirPath,
        ).resolveSymbolicLinksSync();
        final rel = p.relative(resolvedCore, from: resolvedBinDir);
        if (rel.startsWith('..') || p.isAbsolute(rel)) {
          commonPrint.log(
            'core path escapes app bundle: $resolvedCore',
            logLevel: LogLevel.error,
          );
          return false;
        }
        final selfSign = await Process.run('codesign', [
          '--verify',
          Platform.resolvedExecutable,
        ]);
        if (selfSign.exitCode == 0) {
          final coreSign = await Process.run('codesign', [
            '--verify',
            '--strict',
            resolvedCore,
          ]);
          if (coreSign.exitCode != 0) {
            commonPrint.log(
              'core codesign verification failed',
              logLevel: LogLevel.error,
            );
            return false;
          }
        }
      }
      return true;
    } catch (e) {
      commonPrint.log(
        'core integrity check error: $e',
        logLevel: LogLevel.error,
      );
      return false;
    }
  }

  /// Starts the core process and waits for it to connect.
  ///
  /// Returns an empty string on success and a human-readable reason on failure,
  /// which is the contract [preload] and `connectCore` already work to.
  Future<String> start() async {
    await _serverReady;
    if (_process != null) {
      await shutdown(false);
    }
    _shuttingDown = false;
    if (Platform.isLinux) {
      await system.ensureStagedLinuxCore();
    }
    if (system.isWindows && await system.checkIsAdmin()) {
      final helperResp = await request.startCoreByHelperResult(
        _transport.address,
      );
      if (helperResp != null && helperResp.ok && helperResp.data.isEmpty) {
        return _awaitConnection();
      }
      if (helperResp != null &&
          !helperResp.ok &&
          helperResp.error.toLowerCase().contains('digest')) {
        const message = 'core binary digest verification failed';
        commonPrint.log(message, logLevel: LogLevel.error);
        _handleInvokeCrashEvent();
        return message;
      }
    }
    if (!await _verifyCoreBinaryIntegrity(appPath.corePath)) {
      const message = 'core binary integrity verification failed';
      commonPrint.log(message, logLevel: LogLevel.error);
      _handleInvokeCrashEvent();
      return message;
    }
    try {
      _process = await Process.start(appPath.corePath, [_transport.address]);
    } catch (e) {
      final message = 'core process failed to start: $e';
      commonPrint.log(message, logLevel: LogLevel.error);
      _handleInvokeCrashEvent();
      return message;
    }
    final process = _process!;
    process.stdout.listen((_) {});
    process.stderr.listen((e) {
      final error = utf8.decode(e);
      if (error.isNotEmpty) {
        commonPrint.log(error, logLevel: LogLevel.warning);
      }
    });
    unawaited(
      process.exitCode.then((code) {
        if (!identical(_process, process)) return;
        commonPrint.log(
          'core process ended unexpectedly with exit code $code',
          logLevel: LogLevel.error,
        );
      }),
    );
    return _awaitConnection(process);
  }

  Future<String> _awaitConnection([Process? process]) async {
    final connectFuture = _transport.connectionCompleter.future.then<String?>(
      (_) => '',
    );
    final futures = <Future<String?>>[connectFuture];
    if (process != null) {
      futures.add(
        process.exitCode.then<String?>((code) {
          if (_transport.connectionCompleter.isCompleted) {
            return '';
          }
          return 'core process exited before connecting (code $code)';
        }),
      );
    }
    try {
      final outcome = await Future.any(futures).timeout(_connectTimeout);
      if (outcome == null || outcome.isEmpty) {
        return '';
      }
      commonPrint.log(outcome, logLevel: LogLevel.error);
      _handleInvokeCrashEvent();
      return outcome;
    } on TimeoutException {
      const message = 'core started but never connected';
      commonPrint.log(message, logLevel: LogLevel.error);
      _handleInvokeCrashEvent();
      return message;
    }
  }

  @override
  FutureOr<bool> destroy() async {
    await shutdown(false);
    await _transport.close();
    return true;
  }

  Future<void> sendMessage(String message) async {
    await _transport.connectionCompleter.future;
    await _transport.send(message);
  }

  @override
  Future<bool> shutdown(bool isUser) async {
    _shuttingDown = true;
    _shutdownCompleter = Completer();
    if (_transport.connectionCompleter.isCompleted) {
      try {
        await invoke<bool>(
          method: ActionMethod.shutdown,
          timeout: const Duration(milliseconds: 1500),
        );
      } catch (e) {
        commonPrint.log(
          'Graceful core shutdown failed: $e',
          logLevel: LogLevel.warning,
        );
      }
    }
    if (system.isWindows) {
      await request.stopCoreByHelper();
    }
    _transport.disconnected();
    _process?.kill();
    _process = null;
    _clearCompleter();
    if (isUser) {
      return _shutdownCompleter.future.timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          if (!_shutdownCompleter.isCompleted) {
            _shutdownCompleter.complete(true);
          }
          return true;
        },
      );
    } else {
      return true;
    }
  }

  void _clearCompleter() {
    for (final completer in _callbackCompleterMap.values) {
      completer.safeCompleter(null);
    }
    _callbackCompleterMap.clear();
  }

  @override
  Future<String> preload() async {
    return start();
  }

  @override
  Future<T?> invoke<T>({
    required ActionMethod method,
    dynamic data,
    Duration? timeout,
  }) async {
    final id = '${method.name}#${utils.id}';
    final completer = Completer<T?>();
    _callbackCompleterMap[id] = completer;
    sendMessage(json.encode(Action(id: id, method: method, data: data)))
        .catchError((e) {
          commonPrint.log(
            'Failed to send IPC action $id: $e',
            logLevel: LogLevel.warning,
          );
          _callbackCompleterMap.remove(id);
          completer.safeCompleter(null);
        });
    return completer.future.withTimeout(
      timeout: timeout,
      onLast: () {
        final completer = _callbackCompleterMap[id];
        completer?.safeCompleter(null);
        _callbackCompleterMap.remove(id);
      },
      tag: id,
      onTimeout: () => null,
    );
  }

  @override
  Completer get completer => _transport.connectionCompleter;
}

final coreService = system.isDesktop ? CoreService() : null;
