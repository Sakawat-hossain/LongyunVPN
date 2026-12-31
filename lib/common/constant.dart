// ignore_for_file: constant_identifier_names

import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:collection/collection.dart';
import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/models/models.dart';
import 'package:flutter/material.dart';

const appName = 'LongyunVPN';

/// The brand as it is written for people to read - on the panel, in the
/// subscription name and in the desktop window's title bar.
///
/// [appName] stays the plain-ASCII identifier and is what everything
/// machine-facing keeps using: install paths, the Windows service, the core
/// binary, release filenames. Those must not acquire two CJK characters.
const appBrandName = '龙云 LongyunVPN';

/// The brand red, sampled from the app mark (assets/images/icon_1024.png).
///
/// Deliberately not part of the colour scheme: the scheme is seeded from the
/// user's chosen primary and changes with it, while this is the logo's own red
/// and has to stay put wherever the product is being identified rather than
/// themed.
const appBrandColor = Color(0xFFEC1B23);
const xboardBaseUrl = 'https://admin.jsssbd.com/api/v1';
const xboardPanelUrl = 'https://admin.jsssbd.com/';
// These are fixed company endpoints. A downloaded profile cannot add one.
const enableJapanBackup = bool.fromEnvironment(
  'LONGYUN_JP_BACKUP',
  defaultValue: true,
);
const japanApiUrl = 'https://api.solionvpn.com/api/v1';
const japanSubscriptionHost = 'sub02.solionvpn.com';

/// Optional comma-separated mirror API base URLs supplied at build time via
/// `--dart-define=XBOARD_MIRRORS=https://mirror1.example.com/api/v1,...`.
const _xboardMirrorsEnv = String.fromEnvironment('XBOARD_MIRRORS');

/// Ordered Xboard API base URLs tried sequentially on transport failures.
List<String> buildXboardBaseUrls([List<String> extraMirrors = const []]) {
  final candidates = <String>[
    xboardBaseUrl,
    ..._xboardMirrorsEnv
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty),
    ...extraMirrors.map((e) => e.trim()).where((e) => e.isNotEmpty),
  ];
  final seen = <String>{};
  return [
    for (final url in candidates)
      if (isValidPanelUrl(url) && seen.add(url.replaceAll(RegExp(r'/+$'), '')))
        url.replaceAll(RegExp(r'/+$'), ''),
  ];
}

// Mirrors come only from the release configuration, never a downloaded profile.
bool isValidPanelUrl(String value) {
  final uri = Uri.tryParse(value);
  return uri != null &&
      uri.scheme == 'https' &&
      uri.host.isNotEmpty &&
      uri.userInfo.isEmpty &&
      !uri.hasQuery &&
      !uri.hasFragment &&
      uri.path.replaceAll(RegExp(r'/+$'), '').endsWith('/api/v1');
}

/// The public marketing site, linked from Tools.
const appWebsiteUrl = 'https://longyunvpn.com';
const appPlaySupportUrl = 'https://longyunvpn.com/play/';
String get appPrivacyPolicyUrl => isPlayStoreDistribution
    ? '${appPlaySupportUrl}privacy/'
    : 'https://longyunvpn.com/privacy';
String get appTermsOfServiceUrl => isPlayStoreDistribution
    ? '${appPlaySupportUrl}terms/'
    : 'https://longyunvpn.com/terms';
String get appAccountDeletionUrl => isPlayStoreDistribution
    ? '${appPlaySupportUrl}delete-account/'
    : 'https://longyunvpn.com/delete-account';

const isPlayStoreBuild = bool.fromEnvironment(
  'PLAY_STORE',
  defaultValue: false,
);

/// Test-only hook to exercise Google Play vs direct distribution behaviour
/// without recompiling with `--dart-define=PLAY_STORE=true`.
@visibleForTesting
bool? debugPlayStoreDistributionOverride;

bool get isPlayStoreDistribution =>
    debugPlayStoreDistributionOverride ?? isPlayStoreBuild;

// Distribution controls purchases and support links. Both Android flavors
// use Google Play for updates, including APKs installed directly.
bool get usesGooglePlayUpdates => Platform.isAndroid || isPlayStoreDistribution;
bool get usesDesktopUpdater => system.isDesktop && !usesGooglePlayUpdates;

const appHelperService = 'LongyunVPNHelperService';
// The pre-rebrand Windows service name. Kept only so upgrades can stop and delete
// the old service (see Windows.registerService) — do not register anything under
// this name.
const legacyHelperService = 'FlClashHelperService';
const coreName = 'LongyunCore';
const browserUa =
    'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36';
// MethodChannel namespace shared with the Android side (Kotlin
// `Components.PACKAGE_NAME`). Must stay equal to it — it names the `…/app` and
// `…/tile` channels and the ComponentName class prefix for the quick-settings tile.
const packageName = 'com.longyunvpn.app';
String _buildUnixSocketPath() {
  final suffix = Random.secure().nextInt(0x7fffffff).toRadixString(16);
  final runtimeDir = Platform.environment['XDG_RUNTIME_DIR'];
  final user =
      (Platform.environment['USER'] ?? Platform.environment['LOGNAME'] ?? '')
          .replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '');
  final String baseDir;
  if (runtimeDir != null && runtimeDir.isNotEmpty) {
    final sep = runtimeDir.endsWith('/') ? '' : '/';
    baseDir = '$runtimeDir${sep}longyunvpn';
  } else {
    final tmp = Directory.systemTemp.path;
    final sep = tmp.endsWith('/') ? '' : '/';
    final dirName = user.isEmpty ? 'longyunvpn' : 'longyunvpn-$user';
    baseDir = '$tmp$sep$dirName';
  }
  return '$baseDir/LongyunSocket_$suffix.sock';
}

final unixSocketPath = _buildUnixSocketPath();
final windowsPipeName =
    '\\\\.\\pipe\\LongyunCore_${Random.secure().nextInt(0x7fffffff)}';
const maxTextScale = 1.4;
const minTextScale = 0.8;
final baseInfoEdgeInsets = EdgeInsets.symmetric(
  vertical: 16.mAp,
  horizontal: 16.mAp,
);
final listHeaderPadding = EdgeInsets.only(
  left: 16.mAp,
  right: 8.mAp,
  top: 24.mAp,
  bottom: 8.mAp,
);
const sheetAppBarHeight = 68.0;

const watchExecution = false;

final defaultTextScaleFactor =
    WidgetsBinding.instance.platformDispatcher.textScaleFactor;
const httpTimeoutDuration = Duration(milliseconds: 8000);

/// Delay-test concurrency, client side.
///
/// Must stay at or below the core's own delay-test concurrency (`mBatch` in
/// core/common.go, currently 50). Anything past that queues *inside* the core
/// behind a full wave of [httpTimeoutDuration] timeouts, which the client's own
/// timeout cannot wait out — so the surplus comes back as "timeout" for nodes
/// that are perfectly healthy.
const maxConcurrentDelayTests = 8;

const moreDuration = Duration(milliseconds: 100);
const animateDuration = Duration(milliseconds: 100);
const midDuration = Duration(milliseconds: 200);
const commonDuration = Duration(milliseconds: 300);
const defaultUpdateDuration = Duration(days: 1);
const MMDB = 'GEOIP.metadb';
const ASN = 'ASN.mmdb';
const GEOIP = 'GEOIP.dat';
const GEOSITE = 'GEOSITE.dat';
final double kHeaderHeight = system.isDesktop
    ? !system.isMacOS
          ? 40
          : 28
    : 0;
const profilesDirectoryName = 'profiles';
const localhost = '127.0.0.1';
const clashConfigKey = 'clash_config';
const configKey = 'config';
const double dialogCommonWidth = 300;
const repository = 'Sakawat-hossain/LongyunVPN';
const defaultExternalController = '127.0.0.1:9090';
const maxMobileWidth = 600;
const maxLaptopWidth = 840;
const defaultTestUrl = 'https://cp.cloudflare.com/generate_204';
final commonFilter = ImageFilter.blur(
  sigmaX: 5,
  sigmaY: 5,
  tileMode: TileMode.clamp,
);

const listEquality = ListEquality();
const navigationItemListEquality = ListEquality<NavigationItem>();
const trackerInfoListEquality = ListEquality<TrackerInfo>();
const stringListEquality = ListEquality<String>();
const intListEquality = ListEquality<int>();
const logListEquality = ListEquality<Log>();
const groupListEquality = ListEquality<Group>();
const ruleListEquality = ListEquality<Rule>();
const scriptListEquality = ListEquality<Script>();
const externalProviderListEquality = ListEquality<ExternalProvider>();
const packageListEquality = ListEquality<Package>();
const profileListEquality = ListEquality<Profile>();
const proxyGroupsEquality = ListEquality<ProxyGroup>();
const hotKeyActionListEquality = ListEquality<HotKeyAction>();
const stringAndStringMapEquality = MapEquality<String, String>();
const stringAndStringMapEntryListEquality =
    ListEquality<MapEntry<String, String>>();
const stringAndStringMapEntryIterableEquality =
    IterableEquality<MapEntry<String, String>>();
const stringAndObjectMapEntryIterableEquality =
    IterableEquality<MapEntry<String, Object?>>();
const delayMapEquality = MapEquality<String, Map<String, int?>>();
const stringSetEquality = SetEquality<String>();
const keyboardModifierListEquality = SetEquality<KeyboardModifier>();

const viewModeColumnsMap = {
  ViewMode.mobile: [2, 1],
  ViewMode.laptop: [3, 2],
  ViewMode.desktop: [4, 3],
};

const proxiesListStoreKey = PageStorageKey<String>('proxies_list');
const toolsStoreKey = PageStorageKey<String>('tools');
const profilesStoreKey = PageStorageKey<String>('profiles');

const defaultPrimaryColor = 0xFFEC1B23;

double getWidgetHeight(num lines) {
  final space = 14.mAp;
  return max(lines * (80.ap + space) - space, 0);
}

const maxLength = 1000;

const mainIsolate = 'LongyunMainIsolate';

const serviceIsolate = 'LongyunServiceIsolate';

const defaultPrimaryColors = [
  defaultPrimaryColor,
  0xFF16A34A,
  0xFF2563EB,
  0xFF4F46E5,
  0xFFD97706,
  0xFF7C3AED,
  0xFF475569,
];

const scriptTemplate = '''
const main = (config) => {
  return config;
}''';

const backupDatabaseName = 'database.sqlite';
const configJsonName = 'config.json';
