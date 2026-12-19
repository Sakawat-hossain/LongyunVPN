import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:win32/win32.dart';

const _helperPipeName = r'\\.\pipe\LongyunVPNHelper';
const _maxHelperFrameLen = 64 * 1024;

typedef _WaitNamedPipeNative = Int32 Function(Pointer<Utf16>, Uint32);
typedef _WaitNamedPipeDart = int Function(Pointer<Utf16>, int);

final _waitNamedPipeW = DynamicLibrary.open('kernel32.dll')
    .lookupFunction<_WaitNamedPipeNative, _WaitNamedPipeDart>('WaitNamedPipeW');

class HelperPipeResponse {
  final bool ok;
  final String data;
  final String error;

  const HelperPipeResponse({
    required this.ok,
    required this.data,
    required this.error,
  });

  factory HelperPipeResponse.fromJson(Map<String, dynamic> json) {
    return HelperPipeResponse(
      ok: json['ok'] == true,
      data: json['data'] as String? ?? '',
      error: json['error'] as String? ?? '',
    );
  }
}

/// Communicates with `LongyunVPNHelperService` over its ACL-protected
/// Windows Named Pipe (`\\.\pipe\LongyunVPNHelper`) instead of localhost TCP.
class HelperPipeClient {
  static Future<HelperPipeResponse?> call({
    required String action,
    required String token,
    String arg = '',
    Duration timeout = const Duration(milliseconds: 2000),
  }) async {
    if (!Platform.isWindows) return null;
    final payload = json.encode({
      'action': action,
      'token': token,
      if (arg.isNotEmpty) 'arg': arg,
    });
    final timeoutMs = timeout.inMilliseconds.clamp(100, 10000);
    return Isolate.run(() => _sendBlocking(payload, timeoutMs));
  }

  static HelperPipeResponse? _sendBlocking(String jsonPayload, int timeoutMs) {
    final pipePtr = _helperPipeName.toNativeUtf16();
    final pipeName = PCWSTR(pipePtr);
    var handle = INVALID_HANDLE_VALUE;
    try {
      var openResult = CreateFile(
        pipeName,
        GENERIC_READ | GENERIC_WRITE,
        FILE_SHARE_NONE,
        nullptr,
        OPEN_EXISTING,
        FILE_ATTRIBUTE_NORMAL,
        null,
      );
      handle = openResult.value;
      if (handle == INVALID_HANDLE_VALUE) {
        if (openResult.error == ERROR_PIPE_BUSY) {
          if (_waitNamedPipeW(pipePtr, timeoutMs) == 0) {
            return null;
          }
          openResult = CreateFile(
            pipeName,
            GENERIC_READ | GENERIC_WRITE,
            FILE_SHARE_NONE,
            nullptr,
            OPEN_EXISTING,
            FILE_ATTRIBUTE_NORMAL,
            null,
          );
          handle = openResult.value;
        }
        if (handle == INVALID_HANDLE_VALUE) {
          return null;
        }
      }

      final reqBytes = utf8.encode(jsonPayload);
      if (reqBytes.length > _maxHelperFrameLen) return null;

      final frame = Uint8List(4 + reqBytes.length);
      ByteData.sublistView(frame).setUint32(0, reqBytes.length, Endian.little);
      frame.setRange(4, frame.length, reqBytes);

      if (!_writeExact(handle, frame)) return null;

      final lenBytes = _readExact(handle, 4);
      if (lenBytes == null) return null;
      final respLen = ByteData.sublistView(lenBytes).getUint32(0, Endian.little);
      if (respLen == 0 || respLen > _maxHelperFrameLen) return null;

      final respBytes = _readExact(handle, respLen);
      if (respBytes == null) return null;

      final decoded = json.decode(utf8.decode(respBytes));
      if (decoded is! Map<String, dynamic>) return null;
      return HelperPipeResponse.fromJson(decoded);
    } catch (_) {
      return null;
    } finally {
      calloc.free(pipePtr);
      if (handle != INVALID_HANDLE_VALUE) {
        CloseHandle(handle);
      }
    }
  }

  static bool _writeExact(HANDLE handle, Uint8List data) {
    final buf = calloc<Uint8>(data.length);
    final written = calloc<Uint32>();
    try {
      buf.asTypedList(data.length).setAll(0, data);
      var offset = 0;
      while (offset < data.length) {
        final res = WriteFile(
          handle,
          buf + offset,
          data.length - offset,
          written,
          nullptr,
        );
        if (!res.value || written.value == 0) return false;
        offset += written.value;
      }
      return true;
    } finally {
      calloc.free(buf);
      calloc.free(written);
    }
  }

  static Uint8List? _readExact(HANDLE handle, int length) {
    final buf = calloc<Uint8>(length);
    final read = calloc<Uint32>();
    try {
      var offset = 0;
      while (offset < length) {
        final res = ReadFile(
          handle,
          buf + offset,
          length - offset,
          read,
          nullptr,
        );
        if (!res.value || read.value == 0) return null;
        offset += read.value;
      }
      return Uint8List.fromList(buf.asTypedList(length));
    } finally {
      calloc.free(buf);
      calloc.free(read);
    }
  }
}
