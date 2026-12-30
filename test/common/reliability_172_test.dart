import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:longyunvpn/common/constant.dart';
import 'package:longyunvpn/common/lock.dart';
import 'package:longyunvpn/common/request.dart';
import 'package:longyunvpn/common/system.dart';
import 'package:longyunvpn/common/xboard.dart';
import 'package:longyunvpn/manager/proxy_manager.dart';

class _LoginTransport implements HttpClientAdapter {
  _LoginTransport(this.failure);
  final DioExceptionType failure;
  final calls = <String>[];
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? body,
    Future<void>? cancel,
  ) async {
    calls.add(options.uri.host);
    if (calls.length == 1) {
      throw DioException(requestOptions: options, type: failure);
    }
    return ResponseBody.fromString(
      '{"data":{"auth_data":"test"}}',
      200,
      headers: {
        'content-type': ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('a transient system proxy failure retries one time', () async {
    var count = 0;
    final result = await applyProxyChange(
      apply: () async => ++count > 1,
      isCurrent: () => true,
      enable: true,
      retryOnce: true,
    );
    expect(result, isNull);
    expect(count, 2);
  });
  test('a superseded proxy operation never retries', () async {
    var count = 0;
    final result = await applyProxyChange(
      apply: () async => ++count > 1,
      isCurrent: () => false,
      enable: true,
      retryOnce: true,
    );
    expect(result, isNull);
    expect(count, 1);
  });
  test('an unusable lock folder is an error, not a second instance', () async {
    final tmp = await Directory.systemTemp.createTemp('longyun172');
    final file = File('${tmp.path}/collision');
    try {
      await file.writeAsString('test');
      await expectLater(
        singleInstanceLock.acquire(
          lockFilePathOverride: '${file.path}/LongyunVPN.lock',
        ),
        throwsA(isA<StateError>()),
      );
    } finally {
      await singleInstanceLock.release();
      if (await file.exists()) await file.delete();
      await tmp.delete();
    }
  });

  test('the subscription limit is enforced on decoded chunks', () async {
    final payload = Uint8List(Request.maxProfileBytes);
    expect(
      await Request.readProfileBytes(Stream.value(payload)),
      hasLength(payload.length),
    );
    await expectLater(
      Request.readProfileBytes(Stream.fromIterable([payload, Uint8List(1)])),
      throwsFormatException,
    );
  });
  test('macOS restores only its own DNS setting', () {
    expect(MacOS.ownsDns(['198.18.0.2'], ['198.18.0.2']), isTrue);
    expect(MacOS.ownsDns(['1.1.1.1'], ['198.18.0.2']), isFalse);
    expect(MacOS.ownsDns([], []), isFalse);
  });
  test('Windows reads numeric state on localized installations', () {
    expect(Windows.isRunningService('  STATE : 4  RUNNING'), isTrue);
    expect(Windows.isRunningService('  状态 : 4  正在运行'), isTrue);
    expect(Windows.isRunningService('  STATE : 1  STOPPED'), isFalse);
  });
  test('mirror configuration rejects non-HTTPS and embedded credentials', () {
    expect(isValidPanelUrl('https://backup.invalid/api/v1'), isTrue);
    expect(isValidPanelUrl('http://backup.invalid/api/v1'), isFalse);
    expect(isValidPanelUrl('https://user@backup.invalid/api/v1'), isFalse);
    expect(isValidPanelUrl('https://backup.invalid/api/v1?x=1'), isFalse);
  });
  for (final failure in [
    DioExceptionType.connectionTimeout,
    DioExceptionType.receiveTimeout,
  ]) {
    test('sign-in with simulated $failure', () async {
      final transport = _LoginTransport(failure);
      final api = XboardApi(
        baseUrls: [
          'https://primary.invalid/api/v1',
          'https://backup.invalid/api/v1',
        ],
        proxyResolver: (_) => 'DIRECT',
      )..httpClientAdapterForTesting = transport;
      final request = api.authenticate('test@example.invalid', 'dummy');
      if (failure == DioExceptionType.connectionTimeout) {
        expect(await request, 'test');
        expect(transport.calls, ['primary.invalid', 'backup.invalid']);
      } else {
        await expectLater(
          request,
          throwsA(
            isA<XboardApiException>().having(
              (e) => e.transportReason,
              'reason',
              'response timed out',
            ),
          ),
        );
        expect(transport.calls, ['primary.invalid']);
      }
    });
  }
}
