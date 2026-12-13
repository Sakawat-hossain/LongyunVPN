import 'dart:io';

import 'package:longyunvpn/common/task.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  group('resolveSafeArchiveEntryPath (Zip-Slip protection)', () {
    final restoreDir = p.join(Directory.systemTemp.path, 'longyun_restore_test');

    test('allows normal relative paths inside restore directory', () {
      expect(
        resolveSafeArchiveEntryPath(restoreDir, 'config.json'),
        p.normalize(p.join(restoreDir, 'config.json')),
      );
      expect(
        resolveSafeArchiveEntryPath(restoreDir, 'profiles/1.yaml'),
        p.normalize(p.join(restoreDir, 'profiles', '1.yaml')),
      );
    });

    test('rejects parent-directory traversal with POSIX and Windows separators', () {
      expect(resolveSafeArchiveEntryPath(restoreDir, '../evil.txt'), isNull);
      expect(resolveSafeArchiveEntryPath(restoreDir, 'a/../../evil.txt'), isNull);
      expect(resolveSafeArchiveEntryPath(restoreDir, r'..\evil.txt'), isNull);
      expect(resolveSafeArchiveEntryPath(restoreDir, r'sub\..\..\evil.txt'), isNull);
      expect(resolveSafeArchiveEntryPath(restoreDir, '..'), isNull);
    });

    test('rejects absolute paths, drive letters, and empty names', () {
      expect(resolveSafeArchiveEntryPath(restoreDir, ''), isNull);
      expect(resolveSafeArchiveEntryPath(restoreDir, '/etc/passwd'), isNull);
      expect(resolveSafeArchiveEntryPath(restoreDir, r'\Windows\win.ini'), isNull);
      expect(resolveSafeArchiveEntryPath(restoreDir, r'C:\evil.txt'), isNull);
      expect(resolveSafeArchiveEntryPath(restoreDir, 'C:/evil.txt'), isNull);
      expect(resolveSafeArchiveEntryPath(restoreDir, 'C:evil.txt'), isNull);
    });
  });
}
