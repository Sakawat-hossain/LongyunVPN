import 'dart:io';

import 'package:win32_registry/win32_registry.dart';

class Protocol {
  static Protocol? _instance;

  Protocol._internal();

  factory Protocol() {
    _instance ??= Protocol._internal();
    return _instance!;
  }

  void register(String scheme) {
    final String protocolRegKey = 'Software\\Classes\\$scheme';
    const RegistryValue protocolRegValue = RegistryValue.string('');
    const String protocolCmdRegKey = 'shell\\open\\command';
    final RegistryValue protocolCmdRegValue = RegistryValue.string(
      '"${Platform.resolvedExecutable}" "%1"',
    );
    // Both keys own a native HKEY and have to be closed, including when
    // createValue throws — nothing released them before, so every registration
    // leaked two handles for the life of the process.
    final regKey = CURRENT_USER.create(protocolRegKey);
    try {
      regKey.setValue('URL Protocol', protocolRegValue);
      final commandKey = regKey.create(protocolCmdRegKey);
      try {
        commandKey.setValue('', protocolCmdRegValue);
      } finally {
        commandKey.close();
      }
    } finally {
      regKey.close();
    }
  }
}

final protocol = Protocol();
