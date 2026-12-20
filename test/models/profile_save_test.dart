import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/core/controller.dart';
import 'package:longyunvpn/core/interface.dart';
import 'package:longyunvpn/models/profile.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as p;

class _MockCoreHandlerInterface extends Mock implements CoreHandlerInterface {}

void main() {
  late Directory homeDir;
  late Directory externalTempDir;
  late _MockCoreHandlerInterface mockCore;
  late CoreController controller;

  setUp(() async {
    homeDir = await Directory.systemTemp.createTemp('longyun_home_');
    externalTempDir = await Directory.systemTemp.createTemp('longyun_ext_tmp_');
    mockCore = _MockCoreHandlerInterface();
    controller = CoreController.test(mockCore);

    setTestAppPath(AppPath.test(dataDir: homeDir, tempDir: externalTempDir));
    CoreController.setTestInstance(controller);

    addTearDown(() async {
      setTestAppPath(null);
      CoreController.resetInstance();
      if (await homeDir.exists()) {
        await homeDir.delete(recursive: true);
      }
      if (await externalTempDir.exists()) {
        await externalTempDir.delete(recursive: true);
      }
    });
  });

  test('appPath.coreTempFilePath resolves strictly inside homeDir', () async {
    final coreTempPath = await appPath.coreTempFilePath;
    expect(p.isWithin(homeDir.path, coreTempPath), isTrue);
    expect(p.isWithin(externalTempDir.path, coreTempPath), isFalse);
  });

  test(
    'Profile.saveFile stages inside homeDir, saves profile, and cleans up',
    () async {
      String? validatedPath;
      when(() => mockCore.validateConfig(any())).thenAnswer((invocation) async {
        validatedPath = invocation.positionalArguments.first as String;
        expect(p.isWithin(homeDir.path, validatedPath!), isTrue);
        expect(p.isWithin(externalTempDir.path, validatedPath!), isFalse);
        expect(await File(validatedPath!).exists(), isTrue);
        return '';
      });

      const profile = Profile(
        id: 42,
        label: 'Test',
        autoUpdateDuration: Duration(hours: 24),
      );
      final bytes = Uint8List.fromList(utf8.encode('port: 7890\n'));
      final saved = await profile.saveFile(bytes);

      expect(saved.lastUpdateDate, isNotNull);
      expect(validatedPath, isNotNull);
      expect(await File(validatedPath!).exists(), isFalse);

      final savedProfilePath = p.join(
        homeDir.path,
        profilesDirectoryName,
        '42.yaml',
      );
      expect(await File(savedProfilePath).readAsBytes(), bytes);
      verify(() => mockCore.validateConfig(validatedPath!)).called(1);
    },
  );

  test(
    'Profile.saveFile cleans up staging file when validateConfig fails',
    () async {
      String? validatedPath;
      when(() => mockCore.validateConfig(any())).thenAnswer((invocation) async {
        validatedPath = invocation.positionalArguments.first as String;
        expect(p.isWithin(homeDir.path, validatedPath!), isTrue);
        expect(await File(validatedPath!).exists(), isTrue);
        return 'invalid config';
      });

      const profile = Profile(
        id: 77,
        label: 'Bad',
        autoUpdateDuration: Duration(hours: 24),
      );
      final bytes = Uint8List.fromList(utf8.encode('bad: [yaml\n'));

      await expectLater(profile.saveFile(bytes), throwsA('invalid config'));
      expect(validatedPath, isNotNull);
      expect(await File(validatedPath!).exists(), isFalse);
    },
  );

  test(
    'Profile.saveFileWithPath stages external file inside homeDir and preserves source',
    () async {
      final externalFile = File(p.join(externalTempDir.path, 'imported.yaml'));
      final bytes = Uint8List.fromList(utf8.encode('port: 7891\n'));
      await externalFile.writeAsBytes(bytes);

      String? validatedPath;
      when(() => mockCore.validateConfig(any())).thenAnswer((invocation) async {
        validatedPath = invocation.positionalArguments.first as String;
        expect(p.isWithin(homeDir.path, validatedPath!), isTrue);
        expect(validatedPath, isNot(equals(externalFile.path)));
        expect(await File(validatedPath!).exists(), isTrue);
        return '';
      });

      const profile = Profile(
        id: 99,
        label: 'Imported',
        autoUpdateDuration: Duration(hours: 24),
      );
      final saved = await profile.saveFileWithPath(externalFile.path);

      expect(saved.lastUpdateDate, isNotNull);
      expect(validatedPath, isNotNull);
      expect(await File(validatedPath!).exists(), isFalse);
      expect(await externalFile.exists(), isTrue);
      expect(await externalFile.readAsBytes(), bytes);

      final savedProfilePath = p.join(
        homeDir.path,
        profilesDirectoryName,
        '99.yaml',
      );
      expect(await File(savedProfilePath).readAsBytes(), bytes);
      verify(() => mockCore.validateConfig(validatedPath!)).called(1);
    },
  );

  test(
    'CoreController.validateConfigWithData stages inside homeDir and cleans up on success and error',
    () async {
      String? successPath;
      when(() => mockCore.validateConfig(any())).thenAnswer((invocation) async {
        successPath = invocation.positionalArguments.first as String;
        expect(p.isWithin(homeDir.path, successPath!), isTrue);
        expect(await File(successPath!).exists(), isTrue);
        return '';
      });

      expect(await controller.validateConfigWithData('port: 7890\n'), '');
      expect(successPath, isNotNull);
      expect(await File(successPath!).exists(), isFalse);

      String? errorPath;
      when(() => mockCore.validateConfig(any())).thenAnswer((invocation) async {
        errorPath = invocation.positionalArguments.first as String;
        expect(p.isWithin(homeDir.path, errorPath!), isTrue);
        expect(await File(errorPath!).exists(), isTrue);
        throw StateError('boom');
      });

      await expectLater(
        controller.validateConfigWithData('port: 7890\n'),
        throwsA(isA<StateError>()),
      );
      expect(errorPath, isNotNull);
      expect(await File(errorPath!).exists(), isFalse);
    },
  );
}
