import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class Utils {
  static Utils? _instance;

  Utils._internal();

  factory Utils() {
    _instance ??= Utils._internal();
    return _instance!;
  }

  Color? getDelayColor(int? delay) {
    if (delay == null) return null;
    if (delay < 0) return Colors.red;
    if (delay < 600) return Colors.green;
    return const Color(0xFFC57F0A);
  }

  String get id {
    final timestamp = DateTime.now().microsecondsSinceEpoch;
    final random = Random();
    final randomStr = String.fromCharCodes(
      List.generate(8, (_) => random.nextInt(26) + 97),
    );
    return '$timestamp$randomStr';
  }

  String getDateStringLast2(int value) {
    final valueRaw = '0$value';
    return valueRaw.substring(valueRaw.length - 2);
  }

  String generateRandomString({int minLength = 10, int maxLength = 100}) {
    const latinChars =
        'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random();

    final int length = minLength + random.nextInt(maxLength - minLength + 1);

    String result = '';
    for (int i = 0; i < length; i++) {
      if (random.nextBool()) {
        result += String.fromCharCode(
          0x4E00 + random.nextInt(0x9FA5 - 0x4E00 + 1),
        );
      } else {
        result += latinChars[random.nextInt(latinChars.length)];
      }
    }

    return result;
  }

  String get uuidV4 {
    final Random random = Random();
    final bytes = List.generate(16, (_) => random.nextInt(256));

    bytes[6] = (bytes[6] & 0x0F) | 0x40;
    bytes[8] = (bytes[8] & 0x3F) | 0x80;

    final hex = bytes
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();

    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20, 32)}';
  }

  String getTimeDifference(DateTime dateTime) {
    final currentDateTime = DateTime.now();
    final rawDiff = currentDateTime.difference(dateTime);
    final difference = rawDiff.isNegative ? Duration.zero : rawDiff;
    final inHours = difference.inHours;
    final inMinutes = difference.inMinutes;
    final inSeconds = difference.inSeconds;

    return '${getDateStringLast2(inHours)}:${getDateStringLast2(inMinutes)}:${getDateStringLast2(inSeconds)}';
  }

  String getTimeText(int? timeStamp) {
    if (timeStamp == null || timeStamp <= 0) {
      return '00:00:00';
    }
    final diff = timeStamp / 1000;
    final inHours = (diff / 3600).floor();
    if (inHours > 99) {
      return '99:59:59';
    }
    final inMinutes = (diff / 60 % 60).floor();
    final inSeconds = (diff % 60).floor();

    return '${getDateStringLast2(inHours)}:${getDateStringLast2(inMinutes)}:${getDateStringLast2(inSeconds)}';
  }

  Locale? getLocaleForString(String? localString) {
    if (localString == null) return null;
    final localSplit = localString.split('_');
    if (localSplit.length == 1) {
      return Locale(localSplit[0]);
    }
    if (localSplit.length == 2) {
      return Locale(localSplit[0], localSplit[1]);
    }
    if (localSplit.length == 3) {
      return Locale.fromSubtags(
        languageCode: localSplit[0],
        scriptCode: localSplit[1],
        countryCode: localSplit[2],
      );
    }
    return null;
  }

  int sortByChar(String a, String b) {
    if (a.isEmpty && b.isEmpty) {
      return 0;
    }
    if (a.isEmpty) {
      return -1;
    }
    if (b.isEmpty) {
      return 1;
    }
    final charA = a[0];
    final charB = b[0];

    if (charA == charB) {
      return sortByChar(a.substring(1), b.substring(1));
    } else {
      return charA.compareToLower(charB);
    }
  }

  String getOverwriteLabel(String label) {
    final reg = RegExp(r'\((\d+)\)$');
    final matches = reg.allMatches(label);
    if (matches.isNotEmpty) {
      final match = matches.last;
      final number = int.parse(match[1] ?? '0') + 1;
      return label.replaceFirst(reg, '($number)', label.length - 3 - 1);
    } else {
      return '$label(1)';
    }
  }

  String get traySuffix {
    final suffix = system.isWindows ? 'ico' : 'png';
    return 'assets/images/icon/status_2.$suffix';
  }

  int compareVersions(String version1, String version2) {
    final v1 = _ParsedVersion.parse(version1);
    final v2 = _ParsedVersion.parse(version2);
    final maxCoreLen = max(v1.core.length, v2.core.length);
    for (var i = 0; i < maxCoreLen; i++) {
      final a = i < v1.core.length ? v1.core[i] : 0;
      final b = i < v2.core.length ? v2.core[i] : 0;
      if (a != b) return a.compareTo(b);
    }
    if (v1.preRelease.isEmpty && v2.preRelease.isNotEmpty) return 1;
    if (v1.preRelease.isNotEmpty && v2.preRelease.isEmpty) return -1;
    final maxPreLen = max(v1.preRelease.length, v2.preRelease.length);
    for (var i = 0; i < maxPreLen; i++) {
      if (i >= v1.preRelease.length) return -1;
      if (i >= v2.preRelease.length) return 1;
      final p1 = v1.preRelease[i];
      final p2 = v2.preRelease[i];
      if (p1 == p2) continue;
      final n1 = int.tryParse(p1);
      final n2 = int.tryParse(p2);
      if (n1 != null && n2 != null) return n1.compareTo(n2);
      if (n1 != null) return -1;
      if (n2 != null) return 1;
      return p1.compareTo(p2);
    }
    final b1 = v1.build == null ? null : int.tryParse(v1.build!);
    final b2 = v2.build == null ? null : int.tryParse(v2.build!);
    if (b1 != null && b2 != null) {
      return b1.compareTo(b2);
    }
    return 0;
  }

  // String getPinyin(String value) {
  //   return value.isNotEmpty
  //       ? PinyinHelper.getFirstWordPinyin(value.substring(0, 1))
  //       : '';
  // }

  String? getFileNameForDisposition(String? disposition) {
    if (disposition == null || disposition.trim().isEmpty) return null;
    try {
      final parseValue = HeaderValue.parse(disposition);
      final parameters = parseValue.parameters;
      final fileNamePointKey = parameters.keys.firstWhere(
        (key) => key.toLowerCase() == 'filename*',
        orElse: () => '',
      );
      if (fileNamePointKey.isNotEmpty) {
        final raw = parameters[fileNamePointKey] ?? '';
        final markerIndex = raw.indexOf("''");
        if (markerIndex >= 0 && markerIndex + 2 < raw.length) {
          final encoded = raw.substring(markerIndex + 2);
          try {
            return Uri.decodeComponent(encoded);
          } catch (_) {
            return encoded;
          }
        }
      }
      final fileNameKey = parameters.keys.firstWhere(
        (key) => key.toLowerCase() == 'filename',
        orElse: () => '',
      );
      if (fileNameKey.isEmpty) return null;
      return parameters[fileNameKey];
    } catch (_) {
      return null;
    }
  }

  FlutterView getScreen() {
    return WidgetsBinding.instance.platformDispatcher.views.first;
  }

  List<String> parseReleaseBody(String? body) {
    if (body == null || body.trim().isEmpty) return [];
    final htmlBoundary = RegExp(
      r'^\s*<(?:div|table)\b',
      caseSensitive: false,
      multiLine: true,
    ).firstMatch(body);
    final section = htmlBoundary == null
        ? body
        : body.substring(0, htmlBoundary.start);
    final bulletRegex = RegExp(r'^\s*[-*]\s+(.+)$', multiLine: true);
    final linkRegex = RegExp(r'\[([^\]]+)\]\([^\)]+\)');
    final boldItalicRegex = RegExp(r'(\*\*|__)(.*?)\1');
    final inlineCodeRegex = RegExp(r'`([^`]+)`');
    final whitespaceRegex = RegExp(r'\s+');
    return bulletRegex
        .allMatches(section)
        .map((match) {
          var line = match.group(1) ?? '';
          line = line.replaceAllMapped(linkRegex, (m) => m.group(1) ?? '');
          line = line.replaceAllMapped(
            boldItalicRegex,
            (m) => m.group(2) ?? '',
          );
          line = line.replaceAllMapped(
            inlineCodeRegex,
            (m) => m.group(1) ?? '',
          );
          return line.replaceAll(whitespaceRegex, ' ').trim();
        })
        .where((item) => item.isNotEmpty)
        .toList();
  }

  ViewMode getViewMode(double viewWidth) {
    if (viewWidth <= maxMobileWidth) return ViewMode.mobile;
    if (viewWidth <= maxLaptopWidth) return ViewMode.laptop;
    return ViewMode.desktop;
  }

  int getProxiesColumns(double viewWidth, ProxiesLayout proxiesLayout) {
    final columns = max((viewWidth / 250).ceil(), 2);
    return switch (proxiesLayout) {
      ProxiesLayout.tight => columns + 1,
      ProxiesLayout.standard => columns,
      ProxiesLayout.loose => columns - 1,
    };
  }

  int getProfilesColumns(double viewWidth) {
    return max((viewWidth / 280).floor(), 1);
  }

  final _indexPrimary = [50, 100, 200, 300, 400, 500, 600, 700, 800, 850, 900];

  MaterialColor _createPrimarySwatch(Color color) {
    final Map<int, Color> swatch = <int, Color>{};
    final int a = color.alpha8bit;
    final int r = color.red8bit;
    final int g = color.green8bit;
    final int b = color.blue8bit;
    for (final int strength in _indexPrimary) {
      final double ds = 0.5 - strength / 1000;
      swatch[strength] = Color.fromARGB(
        a,
        r + ((ds < 0 ? r : (255 - r)) * ds).round(),
        g + ((ds < 0 ? g : (255 - g)) * ds).round(),
        b + ((ds < 0 ? b : (255 - b)) * ds).round(),
      );
    }
    swatch[50] = swatch[50]!.lighten(18);
    swatch[100] = swatch[100]!.lighten(16);
    swatch[200] = swatch[200]!.lighten(14);
    swatch[300] = swatch[300]!.lighten(10);
    swatch[400] = swatch[400]!.lighten(6);
    swatch[700] = swatch[700]!.darken(2);
    swatch[800] = swatch[800]!.darken(3);
    swatch[900] = swatch[900]!.darken(4);
    return MaterialColor(color.value32bit, swatch);
  }

  List<Color> getMaterialColorShades(Color color) {
    final swatch = _createPrimarySwatch(color);
    return <Color>[
      if (swatch[50] != null) swatch[50]!,
      if (swatch[100] != null) swatch[100]!,
      if (swatch[200] != null) swatch[200]!,
      if (swatch[300] != null) swatch[300]!,
      if (swatch[400] != null) swatch[400]!,
      if (swatch[500] != null) swatch[500]!,
      if (swatch[600] != null) swatch[600]!,
      if (swatch[700] != null) swatch[700]!,
      if (swatch[800] != null) swatch[800]!,
      if (swatch[850] != null) swatch[850]!,
      if (swatch[900] != null) swatch[900]!,
    ];
  }

  String getBackupFileName() {
    return '${appName}_backup_${DateTime.now().show}.zip';
  }

  String get logFile {
    return '${appName}_${DateTime.now().show}.log';
  }

  Future<String?> getLocalIpAddress() async {
    final List<NetworkInterface> interfaces =
        await NetworkInterface.list(includeLoopback: false)
          ..sort((a, b) {
            if (a.isWifi && !b.isWifi) return -1;
            if (!a.isWifi && b.isWifi) return 1;
            if (a.includesIPv4 && !b.includesIPv4) return -1;
            if (!a.includesIPv4 && b.includesIPv4) return 1;
            return 0;
          });
    for (final interface in interfaces) {
      final addresses = interface.addresses;
      if (addresses.isEmpty) {
        continue;
      }
      addresses.sort((a, b) {
        if (a.isIPv4 && !b.isIPv4) return -1;
        if (!a.isIPv4 && b.isIPv4) return 1;
        return 0;
      });
      return addresses.first.address;
    }
    return '';
  }

  SingleActivator controlSingleActivator(LogicalKeyboardKey trigger) {
    final control = system.isMacOS ? false : true;
    return SingleActivator(trigger, control: control, meta: !control);
  }

  FutureOr<T> handleWatch<T>({
    required Function function,
    required void Function() onStart,
    required void Function(T data, int elapsedMilliseconds) onEnd,
  }) async {
    if (kDebugMode && watchExecution) {
      onStart();
      final stopwatch = Stopwatch()..start();
      final res = await function();
      stopwatch.stop();
      onEnd(res, stopwatch.elapsedMilliseconds);
      return res;
    }
    return await function();
  }

  int fastHash(String string) {
    var hash = 0xcbf29ce484222325;

    var i = 0;
    while (i < string.length) {
      final codeUnit = string.codeUnitAt(i++);
      hash ^= codeUnit >> 8;
      hash *= 0x100000001b3;
      hash ^= codeUnit & 0xFF;
      hash *= 0x100000001b3;
    }

    return hash;
  }
}

class _ParsedVersion {
  final List<int> core;
  final List<String> preRelease;
  final String? build;

  const _ParsedVersion({
    required this.core,
    required this.preRelease,
    required this.build,
  });

  factory _ParsedVersion.parse(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      throw FormatException('Invalid version: $raw');
    }
    final withoutPrefix = trimmed.replaceFirst(RegExp(r'^[vV]'), '');
    if (withoutPrefix.isEmpty) {
      throw FormatException('Invalid version: $raw');
    }
    final plusIdx = withoutPrefix.indexOf('+');
    final coreAndPre = plusIdx >= 0
        ? withoutPrefix.substring(0, plusIdx)
        : withoutPrefix;
    final build = plusIdx >= 0 ? withoutPrefix.substring(plusIdx + 1) : null;

    final dashIdx = coreAndPre.indexOf('-');
    final coreStr = dashIdx >= 0 ? coreAndPre.substring(0, dashIdx) : coreAndPre;
    final preStr = dashIdx >= 0 ? coreAndPre.substring(dashIdx + 1) : null;

    if (coreStr.isEmpty) {
      throw FormatException('Invalid version: $raw');
    }
    final coreParts = <int>[];
    for (final segment in coreStr.split('.')) {
      final parsed = int.tryParse(segment);
      if (parsed == null || parsed < 0) {
        throw FormatException('Invalid version: $raw');
      }
      coreParts.add(parsed);
    }
    if (coreParts.isEmpty) {
      throw FormatException('Invalid version: $raw');
    }
    final preParts = (preStr == null || preStr.isEmpty)
        ? const <String>[]
        : preStr.split('.').where((s) => s.isNotEmpty).toList();
    return _ParsedVersion(
      core: coreParts,
      preRelease: preParts,
      build: (build != null && build.isNotEmpty) ? build : null,
    );
  }
}

final utils = Utils();
