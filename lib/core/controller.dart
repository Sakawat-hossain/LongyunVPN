import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/core/core.dart';
import 'package:longyunvpn/core/interface.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/models/models.dart';
import 'package:longyunvpn/state.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart';
import 'package:path/path.dart';

class CoreController {
  static CoreController? _instance;
  late CoreHandlerInterface _interface;

  CoreController._internal() {
    if (system.isAndroid) {
      _interface = coreLib!;
    } else {
      _interface = coreService!;
    }
  }

  @visibleForTesting
  CoreController.test(this._interface);

  @visibleForTesting
  static void resetInstance() {
    _instance = null;
  }

  @visibleForTesting
  static void setTestInstance(CoreController? instance) {
    _instance = instance;
  }

  factory CoreController() {
    _instance ??= CoreController._internal();
    return _instance!;
  }

  bool get isCompleted => _interface.completer.isCompleted;

  Future<String> preload() {
    return _interface.preload();
  }

  static const _geoManifestFileName = 'geo_manifest.json';
  static const _geoAutoUpdateInterval = Duration(days: 7);

  static String _safePackageVersion() {
    try {
      return globalState.packageInfo.version;
    } catch (_) {
      return '0.0.0';
    }
  }

  static Future<Map<String, dynamic>> _readGeoManifest(File manifestFile) async {
    try {
      if (!await manifestFile.exists()) return <String, dynamic>{};
      final raw = await manifestFile.readAsString();
      final decoded = json.decode(raw);
      if (decoded is Map<String, dynamic>) {
        return Map<String, dynamic>.from(decoded);
      }
    } catch (_) {}
    return <String, dynamic>{};
  }

  static Future<void> _writeGeoManifest(
    File manifestFile,
    Map<String, dynamic> manifest,
  ) async {
    final tmpFile = File('${manifestFile.path}.tmp');
    await tmpFile.writeAsString(json.encode(manifest), flush: true);
    await tmpFile.rename(manifestFile.path);
  }

  /// Ensures bundled Geo databases exist in [homeDirPath], atomically
  /// replacing older bundled copies when the app version / bundled asset hash
  /// advances while preserving newer remote updates unless missing.
  static Future<void> initGeo({
    String? homePathOverride,
    Future<ByteData> Function(String assetKey)? loadAsset,
    String? bundledVersion,
  }) async {
    final homePath = homePathOverride ?? await appPath.homeDirPath;
    final homeDir = Directory(homePath);
    if (!await homeDir.exists()) {
      await homeDir.create(recursive: true);
    }
    final assetLoader = loadAsset ?? rootBundle.load;
    final appVersion = bundledVersion ?? _safePackageVersion();
    final manifestFile = File(join(homePath, _geoManifestFileName));
    final manifest = await _readGeoManifest(manifestFile);
    var manifestDirty = false;

    const geoFileNameList = [MMDB, GEOIP, GEOSITE, ASN];
    try {
      for (final geoFileName in geoFileNameList) {
        final geoFile = File(join(homePath, geoFileName));
        final exists = await geoFile.exists();
        final rawEntry = manifest[geoFileName];
        final entry = rawEntry is Map<String, dynamic>
            ? rawEntry
            : rawEntry is Map
            ? Map<String, dynamic>.from(rawEntry)
            : null;
        final recordedVersion = entry?['appVersion']?.toString();
        final recordedSha = entry?['assetSha256']?.toString();
        final isRemote = entry?['source'] == 'remote';

        if (exists && recordedVersion == appVersion && recordedSha != null) {
          continue;
        }

        final data = await assetLoader('assets/data/$geoFileName');
        final bytes = data.buffer.asUint8List(
          data.offsetInBytes,
          data.lengthInBytes,
        );
        final assetSha = sha256.convert(bytes).toString();

        final shouldWrite =
            !exists || (!isRemote && recordedSha != assetSha);
        if (shouldWrite) {
          final tmpFile = File(join(homePath, '$geoFileName.tmp'));
          await tmpFile.writeAsBytes(bytes, flush: true);
          await tmpFile.rename(geoFile.path);
          manifest[geoFileName] = {
            'appVersion': appVersion,
            'assetSha256': assetSha,
            'source': 'bundled',
            'updatedAtMs': DateTime.now().millisecondsSinceEpoch,
          };
          manifestDirty = true;
        } else if (recordedVersion != appVersion || recordedSha != assetSha) {
          manifest[geoFileName] = {
            ...?entry,
            'appVersion': appVersion,
            'assetSha256': assetSha,
          };
          manifestDirty = true;
        }
      }
      if (manifestDirty) {
        await _writeGeoManifest(manifestFile, manifest);
      }
    } catch (e) {
      commonPrint.log(
        'Failed to initialize geo data: $e',
        logLevel: LogLevel.error,
      );
      rethrow;
    }
  }

  Future<bool> init(int version) async {
    await initGeo();
    final homeDirPath = await appPath.homeDirPath;
    return _interface.init(InitParams(homeDir: homeDirPath, version: version));
  }

  Future<void> shutdown(bool isUser) async {
    await _interface.shutdown(isUser);
  }

  FutureOr<bool> get isInit => _interface.isInit;

  Future<String> validateConfig(String path) async {
    final res = await _interface.validateConfig(path);
    return res;
  }

  Future<String> validateConfigWithData(String data) async {
    final path = await appPath.coreTempFilePath;
    final file = File(path);
    try {
      await file.safeWriteAsString(data);
      return await _interface.validateConfig(path);
    } finally {
      await file.safeDelete();
    }
  }

  Future<String> updateConfig(UpdateParams updateParams) async {
    return _interface.updateConfig(updateParams);
  }

  Future<String> setupConfig({
    required SetupParams params,
    required SetupState setupState,
    VoidCallback? preloadInvoke,
  }) async {
    final res = _interface.setupConfig(params);
    if (preloadInvoke != null) {
      preloadInvoke();
    }
    return res;
  }

  Future<List<Group>> getProxiesGroups({
    required ProxiesSortType sortType,
    required DelayMap delayMap,
    required Map<String, String> selectedMap,
    required String defaultTestUrl,
  }) async {
    final proxiesData = await _interface.getProxies();
    return toGroupsTask(
      ComputeGroupsState(
        proxiesData: proxiesData,
        sortType: sortType,
        delayMap: delayMap,
        selectedMap: selectedMap,
        defaultTestUrl: defaultTestUrl,
      ),
    );
  }

  FutureOr<String> changeProxy(ChangeProxyParams changeProxyParams) async {
    return await _interface.changeProxy(changeProxyParams);
  }

  Future<List<TrackerInfo>> getConnections() async {
    final res = await _interface.getConnections();
    final connectionsData = json.decode(res) as Map;
    final connectionsRaw = connectionsData['connections'] as List? ?? [];
    return connectionsRaw.map((e) => TrackerInfo.fromJson(e)).toList();
  }

  Future<void> closeConnection(String id) async {
    await _interface.closeConnection(id);
  }

  Future<void> closeConnections() async {
    await _interface.closeConnections();
  }

  Future<void> resetConnections() async {
    await _interface.resetConnections();
  }

  Future<List<ExternalProvider>> getExternalProviders() async {
    final externalProvidersRawString = await _interface.getExternalProviders();
    if (externalProvidersRawString.isEmpty) {
      return [];
    }
    final externalProviders =
        (await externalProvidersRawString.commonToJSON<List<dynamic>>())
            .map((item) => ExternalProvider.fromJson(item))
            .toList();
    return externalProviders;
  }

  Future<ExternalProvider?> getExternalProvider(
    String externalProviderName,
  ) async {
    final externalProvidersRawString = await _interface.getExternalProvider(
      externalProviderName,
    );
    if (externalProvidersRawString.isEmpty) {
      return null;
    }
    return ExternalProvider.fromJson(json.decode(externalProvidersRawString));
  }

  Future<String> updateGeoData(
    UpdateGeoDataParams params, {
    String? etag,
    String? homePathOverride,
  }) async {
    final res = await _interface.updateGeoData(params);
    if (res.isEmpty) {
      await _recordRemoteGeoUpdate(
        params.geoName,
        etag: etag,
        homePathOverride: homePathOverride,
      );
    }
    return res;
  }

  Future<void> _recordRemoteGeoUpdate(
    String geoName, {
    String? etag,
    String? homePathOverride,
  }) async {
    try {
      final homePath = homePathOverride ?? await appPath.homeDirPath;
      final manifestFile = File(join(homePath, _geoManifestFileName));
      final manifest = await _readGeoManifest(manifestFile);
      final existing = manifest[geoName];
      final existingMap = existing is Map
          ? Map<String, dynamic>.from(existing)
          : <String, dynamic>{};
      manifest[geoName] = {
        ...existingMap,
        'appVersion': _safePackageVersion(),
        'source': 'remote',
        'updatedAtMs': DateTime.now().millisecondsSinceEpoch,
        if (etag != null && etag.isNotEmpty) 'etag': etag,
      };
      await _writeGeoManifest(manifestFile, manifest);
    } catch (_) {}
  }

  /// Performs a weekly Wi-Fi/Ethernet conditional Geo database check using HTTP
  /// ETag (`If-None-Match`) so unmetered connections keep Geo data current
  /// without re-downloading unchanged files or consuming cellular data.
  Future<void> maybeAutoUpdateGeoData({
    required GeoXUrl geoXUrl,
    String? homePathOverride,
    DateTime Function()? now,
    Future<List<ConnectivityResult>> Function()? checkConnectivity,
    Future<({bool shouldDownload, String? etag})> Function(
      String url,
      String? currentEtag,
    )? checkRemoteEtag,
  }) async {
    try {
      final currentNow = (now ?? DateTime.now)().millisecondsSinceEpoch;
      final lastCheckMs = await preferences.getLastGeoAutoUpdateMs();
      if (currentNow - lastCheckMs < _geoAutoUpdateInterval.inMilliseconds) {
        return;
      }

      final connectivityResults =
          await (checkConnectivity ?? Connectivity().checkConnectivity)();
      final isUnmetered =
          connectivityResults.contains(ConnectivityResult.wifi) ||
          connectivityResults.contains(ConnectivityResult.ethernet);
      if (!isUnmetered) return;

      await preferences.setLastGeoAutoUpdateMs(currentNow);
      final homePath = homePathOverride ?? await appPath.homeDirPath;
      final manifestFile = File(join(homePath, _geoManifestFileName));
      final manifest = await _readGeoManifest(manifestFile);

      final probe =
          checkRemoteEtag ??
          (String url, String? currentEtag) async {
            try {
              final response = await request.dio.head(
                url,
                options: Options(
                  headers: {
                    if (currentEtag != null && currentEtag.isNotEmpty)
                      HttpHeaders.ifNoneMatchHeader: currentEtag,
                  },
                  sendTimeout: const Duration(seconds: 5),
                  receiveTimeout: const Duration(seconds: 5),
                  validateStatus: (_) => true,
                ),
              );
              final status = response.statusCode ?? 0;
              if (status == HttpStatus.notModified) {
                return (shouldDownload: false, etag: currentEtag);
              }
              final nextEtag = response.headers.value(HttpHeaders.etagHeader);
              return (shouldDownload: true, etag: nextEtag);
            } catch (_) {
              return (shouldDownload: true, etag: currentEtag);
            }
          };

      final items = <(String type, String fileName, String url)>[
        ('GEOIP', GEOIP, geoXUrl.geoip),
        ('GEOSITE', GEOSITE, geoXUrl.geosite),
        ('MMDB', MMDB, geoXUrl.mmdb),
        ('ASN', ASN, geoXUrl.asn),
      ];

      for (final (type, fileName, url) in items) {
        final rawEntry = manifest[fileName];
        final currentEtag = rawEntry is Map ? rawEntry['etag']?.toString() : null;
        final check = await probe(url, currentEtag);
        if (!check.shouldDownload) continue;
        final msg = await updateGeoData(
          UpdateGeoDataParams(geoName: fileName, geoType: type),
          etag: check.etag,
          homePathOverride: homePath,
        );
        if (msg.isNotEmpty) {
          commonPrint.log(
            'Geo auto-update ($type) skipped/failed: $msg',
            logLevel: LogLevel.info,
          );
        }
      }
    } catch (e) {
      commonPrint.log(
        'maybeAutoUpdateGeoData error: $e',
        logLevel: LogLevel.info,
      );
    }
  }

  Future<String> sideLoadExternalProvider({
    required String providerName,
    required String data,
  }) {
    return _interface.sideLoadExternalProvider(
      providerName: providerName,
      data: data,
    );
  }

  Future<String> updateExternalProvider({required String providerName}) async {
    return _interface.updateExternalProvider(providerName);
  }

  Future<bool> startListener() async {
    return _interface.startListener();
  }

  Future<bool> stopListener() async {
    return _interface.stopListener();
  }

  Future<Delay> getDelay(String url, String proxyName) async {
    final data = await _interface.asyncTestDelay(url, proxyName);
    if (data.isEmpty) {
      return Delay(
        url: url,
        name: proxyName,
        value: -1,
        message: 'empty delay response',
      );
    }
    try {
      return Delay.fromJson(json.decode(data));
    } catch (e) {
      commonPrint.log(
        'getDelay invalid JSON for $proxyName: $e',
        logLevel: LogLevel.warning,
      );
      return Delay(
        url: url,
        name: proxyName,
        value: -1,
        message: 'invalid delay response',
      );
    }
  }

  Future<Map<String, dynamic>> getConfig(int id) async {
    final profilePath = await appPath.getProfilePath(id.toString());
    final res = await _interface.getConfig(profilePath);
    if (res.isSuccess) {
      final data = Map<String, dynamic>.from(res.data);
      data['rules'] = data['rule'];
      data.remove('rule');
      return data;
    } else {
      throw res.message;
    }
  }

  Future<Traffic> getTraffic(bool onlyStatisticsProxy) async {
    final trafficString = await _interface.getTraffic(onlyStatisticsProxy);
    if (trafficString.isEmpty) {
      return const Traffic();
    }
    return Traffic.fromJson(json.decode(trafficString));
  }

  Future<IpInfo?> getCountryCode(String ip) async {
    final countryCode = await _interface.getCountryCode(ip);
    if (countryCode.isEmpty) {
      return null;
    }
    return IpInfo(ip: ip, countryCode: countryCode);
  }

  Future<Traffic> getTotalTraffic(bool onlyStatisticsProxy) async {
    final totalTrafficString = await _interface.getTotalTraffic(
      onlyStatisticsProxy,
    );
    if (totalTrafficString.isEmpty) {
      return const Traffic();
    }
    return Traffic.fromJson(json.decode(totalTrafficString));
  }

  Future<Map<String, Traffic>> getNodeTraffic() async {
    final raw = await _interface.getNodeTraffic();
    if (raw.isEmpty) return const {};
    try {
      final decoded = json.decode(raw);
      if (decoded is! Map) return const {};
      return <String, Traffic>{
        for (final entry in decoded.entries)
          if (entry.value is Map<String, dynamic>)
            entry.key.toString(): Traffic.fromJson(
              entry.value as Map<String, dynamic>,
            ),
      };
    } catch (_) {
      return const {};
    }
  }

  Future<NodeUnlockReport> probeNodeUnlock(String proxyName) async {
    final raw = await _interface.probeNodeUnlock(proxyName);
    if (raw.isEmpty) {
      return NodeUnlockReport(proxyName: proxyName);
    }
    try {
      final decoded = json.decode(raw);
      if (decoded is Map<String, dynamic>) {
        return NodeUnlockReport.fromJson(decoded);
      }
      if (decoded is Map) {
        return NodeUnlockReport.fromJson(Map<String, dynamic>.from(decoded));
      }
    } catch (_) {}
    return NodeUnlockReport(
      proxyName: proxyName,
      error: 'Invalid probe response',
    );
  }

  Future<int> getMemory() async {
    final value = await _interface.getMemory();
    if (value.isEmpty) {
      return 0;
    }
    return int.parse(value);
  }

  void resetTraffic() {
    _interface.resetTraffic();
  }

  void startLog() {
    _interface.startLog();
  }

  void stopLog() {
    _interface.stopLog();
  }

  void startRequests() {
    _interface.startRequests();
  }

  void stopRequests() {
    _interface.stopRequests();
  }

  Future<void> requestGc() async {
    await _interface.forceGc();
  }

  Future<void> destroy() async {
    await _interface.destroy();
  }

  Future<String> deleteFile(String path) async {
    return _interface.deleteFile(path);
  }
}

CoreController get coreController => CoreController();

enum UnlockServiceStatus {
  unlocked,
  partial,
  blocked,
  error;

  static UnlockServiceStatus fromWire(String? raw) {
    switch ((raw ?? '').trim().toLowerCase()) {
      case 'unlocked':
        return UnlockServiceStatus.unlocked;
      case 'partial':
        return UnlockServiceStatus.partial;
      case 'blocked':
        return UnlockServiceStatus.blocked;
      default:
        return UnlockServiceStatus.error;
    }
  }
}

class UnlockServiceResult {
  final String key;
  final String name;
  final UnlockServiceStatus status;
  final String? region;
  final String? detail;
  final int? latencyMs;

  const UnlockServiceResult({
    required this.key,
    required this.name,
    required this.status,
    this.region,
    this.detail,
    this.latencyMs,
  });

  factory UnlockServiceResult.fromJson(Map<String, dynamic> json) {
    return UnlockServiceResult(
      key: (json['key'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      status: UnlockServiceStatus.fromWire(json['status']?.toString()),
      region: (json['region'] as String?)?.trim().isNotEmpty == true
          ? (json['region'] as String).trim()
          : null,
      detail: (json['detail'] as String?)?.trim().isNotEmpty == true
          ? (json['detail'] as String).trim()
          : null,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
    );
  }
}

class NodeUnlockReport {
  final String proxyName;
  final int checkedAtMs;
  final String? error;
  final List<UnlockServiceResult> services;

  const NodeUnlockReport({
    required this.proxyName,
    this.checkedAtMs = 0,
    this.error,
    this.services = const [],
  });

  factory NodeUnlockReport.fromJson(Map<String, dynamic> json) {
    final rawServices = json['services'];
    final services = rawServices is List
        ? rawServices
            .whereType<Map>()
            .map((e) => UnlockServiceResult.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : const <UnlockServiceResult>[];
    return NodeUnlockReport(
      proxyName: (json['proxyName'] ?? '').toString(),
      checkedAtMs: (json['checkedAt'] as num?)?.toInt() ?? 0,
      error: (json['error'] as String?)?.trim().isNotEmpty == true
          ? (json['error'] as String).trim()
          : null,
      services: services,
    );
  }
}
