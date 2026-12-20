import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:win32/win32.dart';

const _helperPipeName = r'\\.\pipe\LongyunVPNHelper';
const _maxHelperFrameLen = 64 * 1024;
const _securitySqosAnonymous = 0x00100000; // SECURITY_SQOS_PRESENT | SECURITY_ANONYMOUS

typedef _WaitNamedPipeNative = Int32 Function(Pointer<Utf16>, Uint32);
typedef _WaitNamedPipeDart = int Function(Pointer<Utf16>, int);

typedef _CancelIoExNative = Int32 Function(IntPtr, Pointer<OVERLAPPED>);
typedef _CancelIoExDart = int Function(int, Pointer<OVERLAPPED>);

final _kernel32 = DynamicLibrary.open('kernel32.dll');
final _waitNamedPipeW = _kernel32
    .lookupFunction<_WaitNamedPipeNative, _WaitNamedPipeDart>('WaitNamedPipeW');
final _cancelIoEx = _kernel32
    .lookupFunction<_CancelIoExNative, _CancelIoExDart>('CancelIoEx');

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
    return Isolate.run(
      () => _sendBlocking(payload, timeoutMs),
    ).timeout(
      Duration(milliseconds: timeoutMs + 1500),
      onTimeout: () => null,
    );
  }

  static HelperPipeResponse? _sendBlocking(String jsonPayload, int timeoutMs) {
    final pipePtr = _helperPipeName.toNativeUtf16();
    final pipeName = PCWSTR(pipePtr);
    final deadline = DateTime.now().add(Duration(milliseconds: timeoutMs));
    var handle = INVALID_HANDLE_VALUE;
    try {
      final pipeFlags = FILE_FLAG_OVERLAPPED | _securitySqosAnonymous;
      var openResult = CreateFile(
        pipeName,
        GENERIC_READ | GENERIC_WRITE,
        FILE_SHARE_NONE,
        nullptr,
        OPEN_EXISTING,
        pipeFlags,
        null,
      );
      handle = openResult.value;
      if (handle == INVALID_HANDLE_VALUE) {
        if (openResult.error == ERROR_PIPE_BUSY) {
          final remaining = _remainingMs(deadline);
          if (remaining <= 0 || _waitNamedPipeW(pipePtr, remaining) == 0) {
            return null;
          }
          openResult = CreateFile(
            pipeName,
            GENERIC_READ | GENERIC_WRITE,
            FILE_SHARE_NONE,
            nullptr,
            OPEN_EXISTING,
            pipeFlags,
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

      if (!_writeExact(handle, frame, deadline)) return null;

      final lenBytes = _readExact(handle, 4, deadline);
      if (lenBytes == null) return null;
      final respLen = ByteData.sublistView(lenBytes).getUint32(0, Endian.little);
      if (respLen == 0 || respLen > _maxHelperFrameLen) return null;

      final respBytes = _readExact(handle, respLen, deadline);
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

  static int _remainingMs(DateTime deadline) {
    final diff = deadline.difference(DateTime.now()).inMilliseconds;
    return diff > 0 ? diff : 0;
  }

  static bool _writeExact(HANDLE handle, Uint8List data, DateTime deadline) {
    final buf = calloc<Uint8>(data.length);
    final written = calloc<Uint32>();
    final overlapped = calloc<OVERLAPPED>();
    final eventResult = CreateEvent(null, true, false, null);
    final event = eventResult.value;
    if (event == INVALID_HANDLE_VALUE) {
      calloc.free(buf);
      calloc.free(written);
      calloc.free(overlapped);
      return false;
    }
    try {
      buf.asTypedList(data.length).setAll(0, data);
      var offset = 0;
      while (offset < data.length) {
        overlapped.ref.hEvent = event;
        ResetEvent(event);
        written.value = 0;
        final res = WriteFile(
          handle,
          buf + offset,
          data.length - offset,
          written,
          overlapped,
        );
        if (!res.value) {
          if (res.error != ERROR_IO_PENDING) return false;
          final remaining = _remainingMs(deadline);
          if (remaining <= 0 ||
              WaitForSingleObject(event, remaining).value != WAIT_OBJECT_0) {
            _cancelIoEx(handle.address, overlapped);
            return false;
          }
          final ovRes = GetOverlappedResult(handle, overlapped, written, false);
          if (!ovRes.value) return false;
        }
        if (written.value == 0) return false;
        offset += written.value;
      }
      return true;
    } finally {
      CloseHandle(event);
      calloc.free(overlapped);
      calloc.free(buf);
      calloc.free(written);
    }
  }

  static Uint8List? _readExact(HANDLE handle, int length, DateTime deadline) {
    final buf = calloc<Uint8>(length);
    final read = calloc<Uint32>();
    final overlapped = calloc<OVERLAPPED>();
    final eventResult = CreateEvent(null, true, false, null);
    final event = eventResult.value;
    if (event == INVALID_HANDLE_VALUE) {
      calloc.free(buf);
      calloc.free(read);
      calloc.free(overlapped);
      return null;
    }
    try {
      var offset = 0;
      while (offset < length) {
        overlapped.ref.hEvent = event;
        ResetEvent(event);
        read.value = 0;
        final res = ReadFile(
          handle,
          buf + offset,
          length - offset,
          read,
          overlapped,
        );
        if (!res.value) {
          if (res.error != ERROR_IO_PENDING) return null;
          final remaining = _remainingMs(deadline);
          if (remaining <= 0 ||
              WaitForSingleObject(event, remaining).value != WAIT_OBJECT_0) {
            _cancelIoEx(handle.address, overlapped);
            return null;
          }
          final ovRes = GetOverlappedResult(handle, overlapped, read, false);
          if (!ovRes.value) return null;
        }
        if (read.value == 0) return null;
        offset += read.value;
      }
      return Uint8List.fromList(buf.asTypedList(length));
    } finally {
      CloseHandle(event);
      calloc.free(overlapped);
      calloc.free(buf);
      calloc.free(read);
    }
  }
}
