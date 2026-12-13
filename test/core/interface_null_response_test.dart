import 'dart:async';

import 'package:longyunvpn/core/interface.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/models/models.dart';
import 'package:test/test.dart';

class _NullCoreHandler extends CoreHandlerInterface {
  final Completer<void> _ready = Completer<void>()..complete();

  @override
  Completer get completer => _ready;

  @override
  FutureOr<bool> destroy() => true;

  @override
  Future<bool> shutdown(bool isUser) async => true;

  @override
  Future<T?> invoke<T>({
    required ActionMethod method,
    dynamic data,
    Duration? timeout,
  }) async => null;

  @override
  Future<String> preload() async => '';
}

void main() {
  group('CoreHandlerInterface null/timeout handling (1A.6)', () {
    late _NullCoreHandler handler;

    setUp(() {
      handler = _NullCoreHandler();
    });

    test('validateConfig returns error instead of empty string on null', () async {
      expect(await handler.validateConfig('/tmp/c.yaml'), 'Core unavailable');
    });

    test('getConfig returns Result.error on null', () async {
      final result = await handler.getConfig('/tmp/c.yaml');
      expect(result.type, ResultType.error);
      expect(result.message, 'Core unavailable');
    });

    test('setupConfig returns error instead of empty string on null', () async {
      final result = await handler.setupConfig(
        const SetupParams(selectedMap: {}, testUrl: 'https://example.com'),
      );
      expect(result, 'Core unavailable');
    });

    test('changeProxy returns error instead of empty string on null', () async {
      final result = await handler.changeProxy(
        const ChangeProxyParams(groupName: 'Proxy', proxyName: 'Auto'),
      );
      expect(result, 'Core unavailable');
    });
  });
}
