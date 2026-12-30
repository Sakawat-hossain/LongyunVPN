import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/enum/enum.dart';

class SingleInstanceLock {
  static SingleInstanceLock? _instance;
  RandomAccessFile? _accessFile;
  String? _lockFilePath;
  ServerSocket? _wakeupServer;
  String? _wakeupFilePath;
  String? _wakeupToken;

  SingleInstanceLock._internal();

  factory SingleInstanceLock() {
    _instance ??= SingleInstanceLock._internal();
    return _instance!;
  }

  static String _wakeupPathForLock(String lockFilePath) {
    if (lockFilePath.endsWith('.lock')) {
      return '${lockFilePath.substring(0, lockFilePath.length - 5)}.wakeup';
    }
    return '$lockFilePath.wakeup';
  }

  static Future<bool> _tryWakeExistingInstance(String wakeupFilePath) async {
    try {
      final file = File(wakeupFilePath);
      if (!file.existsSync()) return false;
      final content = (await file.readAsString()).trim();
      final sep = content.indexOf(':');
      if (sep <= 0 || sep + 1 >= content.length) return false;
      final port = int.tryParse(content.substring(0, sep));
      final token = content.substring(sep + 1);
      if (port == null || port <= 0 || port > 65535 || token.isEmpty) {
        return false;
      }
      final socket = await Socket.connect(
        InternetAddress.loopbackIPv4,
        port,
        timeout: const Duration(milliseconds: 500),
      );
      try {
        socket.write('$token\n');
        await socket.flush();
        final reply = await utf8.decoder
            .bind(socket)
            .first
            .timeout(const Duration(milliseconds: 500));
        return reply.trim() == 'OK';
      } finally {
        await socket.close().catchError((_) {});
        socket.destroy();
      }
    } catch (_) {
      return false;
    }
  }

  Future<void> _startWakeupServer(
    String wakeupFilePath,
    void Function()? onWakeup,
  ) async {
    if (onWakeup == null) return;
    try {
      final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final token = List.generate(
        16,
        (_) => Random.secure().nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join();
      _wakeupServer = server;
      _wakeupFilePath = wakeupFilePath;
      _wakeupToken = token;

      final file = File(wakeupFilePath);
      await file.writeAsString('${server.port}:$token', flush: true);
      if (!Platform.isWindows) {
        await Process.run('chmod', ['0600', wakeupFilePath]).catchError(
          (_) => ProcessResult(0, 1, '', ''),
        );
      }

      server.listen(
        (socket) async {
          try {
            final line = await utf8.decoder
                .bind(socket)
                .transform(const LineSplitter())
                .first
                .timeout(const Duration(milliseconds: 500));
            if (line.trim() == _wakeupToken) {
              socket.write('OK\n');
              await socket.flush();
              onWakeup();
            }
          } catch (_) {
            // Ignore malformed or timed-out probes.
          } finally {
            await socket.close().catchError((_) {});
            socket.destroy();
          }
        },
        onError: (_) {},
      );
    } catch (e) {
      commonPrint.log(
        'single-instance wakeup server unavailable: $e',
        logLevel: LogLevel.info,
      );
    }
  }

  /// Takes the single-instance lock, retrying for a few seconds during clean
  /// restart handovers while waking up any live primary instance immediately.
  Future<bool> acquire({
    void Function()? onWakeup,
    String? lockFilePathOverride,
  }) async {
    final lockFilePath = lockFilePathOverride ?? await appPath.lockFilePath;
    final wakeupFilePath = _wakeupPathForLock(lockFilePath);
    if (await _tryWakeExistingInstance(wakeupFilePath)) {
      return false;
    }
    if (_accessFile != null && _lockFilePath == lockFilePath) {
      return false;
    }
    final deadline = DateTime.now().add(const Duration(seconds: 6));
    while (true) {
      RandomAccessFile? candidateFile;
      try {
        final lockFile = File(lockFilePath);
        await lockFile.create(recursive: true);
        candidateFile = await lockFile.open(mode: FileMode.append);
        await candidateFile.lock();
        _accessFile = candidateFile;
        _lockFilePath = lockFilePath;
        await _startWakeupServer(wakeupFilePath, onWakeup);
        return true;
      } catch (e) {
        await candidateFile?.close().catchError((_) {});
        if (await _tryWakeExistingInstance(wakeupFilePath)) {
          return false;
        }
        if (DateTime.now().isAfter(deadline)) {
          final code = e is FileSystemException ? e.osError?.errorCode : null;
          throw StateError(
            'LongyunVPN could not open its startup lock. Close any other '
            'LongyunVPN window and check the app data folder permissions.'
            '${code == null ? '' : ' (OS $code)'}',
          );
        }
        await Future.delayed(const Duration(milliseconds: 250));
      }
    }
  }

  Future<void> release() async {
    final server = _wakeupServer;
    _wakeupServer = null;
    if (server != null) {
      await server.close().catchError((_) => server);
    }
    final wakeupPath = _wakeupFilePath;
    _wakeupFilePath = null;
    _wakeupToken = null;
    if (wakeupPath != null) {
      await File(wakeupPath).safeDelete();
    }
    final file = _accessFile;
    _accessFile = null;
    _lockFilePath = null;
    if (file == null) return;
    await file.unlock().catchError((_) => file);
    await file.close().catchError((_) {});
  }
}

final singleInstanceLock = SingleInstanceLock();
