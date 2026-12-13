import 'dart:io';

import 'package:package_info_plus/package_info_plus.dart';

import 'common.dart';

extension PackageInfoExtension on PackageInfo {
  String get ua => [
        'ClashMeta/v1.19.30',
        'FlClash/v0.8.9',
        '$appName/v$version',
        'Platform/${Platform.operatingSystem}',
      ].join(' ');
}
