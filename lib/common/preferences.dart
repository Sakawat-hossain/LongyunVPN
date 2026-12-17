import 'dart:async';
import 'dart:convert';

import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/models/models.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'constant.dart';
import 'print.dart';
import 'xboard.dart';

class Preferences {
  static Preferences? _instance;
  Completer<SharedPreferences?> sharedPreferencesCompleter = Completer();

  // The Xboard session token is a full bearer credential, so it lives in the OS
  // keystore (Keychain / DPAPI-backed Credential Locker / Android Keystore /
  // libsecret) rather than plaintext SharedPreferences.
  static const _xboardTokenKey = 'xboardToken';
  static const _xboardUserSnapshotKey = 'xboardUserSnapshot';
  static const _xboardSubscribeSnapshotKey = 'xboardSubscribeSnapshot';
  static const _xboardSnapshotSavedAtKey = 'xboardSnapshotSavedAtMs';
  static const _xboardPendingTradeNoKey = 'xboardPendingTradeNo';
  static const _macosOriginDnsKey = 'macosOriginDns';
  // No AndroidOptions: the EncryptedSharedPreferences backend we used to ask
  // for is gone. Google deprecated Jetpack Security, so flutter_secure_storage
  // 10 replaced it with its own ciphers (AES-GCM, RSA-OAEP-SHA256), ignores the
  // old flag, and migrates existing entries to the new format the first time
  // they are read — so tokens written by earlier builds survive the upgrade and
  // nobody is silently logged out.
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  Future<bool> get isInit async =>
      await sharedPreferencesCompleter.future != null;

  Preferences._internal() {
    Future.sync(SharedPreferences.getInstance)
        .then((value) => sharedPreferencesCompleter.complete(value))
        .catchError((Object _) => sharedPreferencesCompleter.complete(null));
  }

  factory Preferences() {
    _instance ??= Preferences._internal();
    return _instance!;
  }

  Future<int> getVersion() async {
    final preferences = await sharedPreferencesCompleter.future;
    return preferences?.getInt('version') ?? 0;
  }

  Future<void> setVersion(int version) async {
    final preferences = await sharedPreferencesCompleter.future;
    await preferences?.setInt('version', version);
  }

  Future<void> saveShareState(SharedState shareState) async {
    final preferences = await sharedPreferencesCompleter.future;
    await preferences?.setString('sharedState', json.encode(shareState));
  }

  Future<Map<String, Object?>?> getConfigMap() async {
    try {
      final preferences = await sharedPreferencesCompleter.future;
      final configString = preferences?.getString(configKey);
      if (configString == null) return null;
      final Map<String, Object?>? configMap = json.decode(configString);
      return configMap;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, Object?>?> getClashConfigMap() async {
    try {
      final preferences = await sharedPreferencesCompleter.future;
      final clashConfigString = preferences?.getString(clashConfigKey);
      if (clashConfigString == null) return null;
      return json.decode(clashConfigString);
    } catch (_) {
      return null;
    }
  }

  Future<void> clearClashConfig() async {
    try {
      final preferences = await sharedPreferencesCompleter.future;
      await preferences?.remove(clashConfigKey);
      return;
    } catch (_) {
      return;
    }
  }

  Future<Config?> getConfig() async {
    final configMap = await getConfigMap();
    if (configMap == null) {
      return null;
    }
    return Config.fromJson(configMap);
  }

  Future<bool> saveConfig(Config config) async {
    final preferences = await sharedPreferencesCompleter.future;
    return preferences?.setString(configKey, json.encode(config)) ?? false;
  }

  Future<void> clearPreferences() async {
    final sharedPreferencesIns = await sharedPreferencesCompleter.future;
    await sharedPreferencesIns?.clear();
  }

  Future<String?> getXboardToken() async {
    try {
      // One-time migration: older builds kept the token in plaintext
      // SharedPreferences. If we find it there, move it into the keystore and
      // wipe the plaintext copy so returning users aren't logged out.
      final preferences = await sharedPreferencesCompleter.future;
      final legacy = preferences?.getString(_xboardTokenKey);
      if (legacy != null && legacy.isNotEmpty) {
        await _secureStorage.write(key: _xboardTokenKey, value: legacy);
        await preferences?.remove(_xboardTokenKey);
        return legacy;
      }
      return await _secureStorage.read(key: _xboardTokenKey);
    } catch (_) {
      // Keystore unavailable (e.g. no secret service on a headless Linux
      // session) — fail closed: report no token so the user simply logs in
      // again rather than crashing.
      return null;
    }
  }

  Future<void> setXboardToken(String token) async {
    try {
      await _secureStorage.write(key: _xboardTokenKey, value: token);
    } catch (e) {
      // A failed write is not visible until the next launch, when the token is
      // simply not there and the user is asked to sign in again with nothing
      // explaining why. getXboardToken fails closed deliberately; this one was
      // failing closed silently, which is a different thing.
      commonPrint.log(
        'could not persist the account token: $e',
        logLevel: LogLevel.error,
      );
    }
  }

  Future<void> clearXboardToken() async {
    try {
      await _secureStorage.delete(key: _xboardTokenKey);
    } catch (_) {}
    // Also drop any leftover plaintext copy from a pre-migration install.
    final preferences = await sharedPreferencesCompleter.future;
    await preferences?.remove(_xboardTokenKey);
  }

  Future<XboardUserInfo?> getXboardUserSnapshot() async {
    final preferences = await sharedPreferencesCompleter.future;
    final raw = preferences?.getString(_xboardUserSnapshotKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = json.decode(raw);
      if (decoded is Map<String, dynamic>) {
        return XboardUserInfo.fromJson(decoded);
      }
    } catch (_) {}
    return null;
  }

  Future<void> setXboardUserSnapshot(XboardUserInfo userInfo) async {
    final preferences = await sharedPreferencesCompleter.future;
    await preferences?.setString(
      _xboardUserSnapshotKey,
      json.encode(userInfo.toJson()),
    );
  }

  Future<XboardSubscribeInfo?> getXboardSubscribeSnapshot() async {
    final preferences = await sharedPreferencesCompleter.future;
    final raw = preferences?.getString(_xboardSubscribeSnapshotKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = json.decode(raw);
      if (decoded is Map<String, dynamic>) {
        return XboardSubscribeInfo.fromJson(decoded);
      }
    } catch (_) {}
    return null;
  }

  Future<void> setXboardSubscribeSnapshot(
    XboardSubscribeInfo subscribeInfo,
  ) async {
    final preferences = await sharedPreferencesCompleter.future;
    await preferences?.setString(
      _xboardSubscribeSnapshotKey,
      json.encode(subscribeInfo.toJson()),
    );
  }

  Future<int?> getXboardSnapshotSavedAtMs() async {
    final preferences = await sharedPreferencesCompleter.future;
    return preferences?.getInt(_xboardSnapshotSavedAtKey);
  }

  Future<void> setXboardSnapshotSavedAtMs(int ms) async {
    final preferences = await sharedPreferencesCompleter.future;
    await preferences?.setInt(_xboardSnapshotSavedAtKey, ms);
  }

  Future<String?> getXboardPendingTradeNo() async {
    final preferences = await sharedPreferencesCompleter.future;
    final raw = preferences?.getString(_xboardPendingTradeNoKey);
    return (raw == null || raw.isEmpty) ? null : raw;
  }

  Future<void> setXboardPendingTradeNo(String? tradeNo) async {
    final preferences = await sharedPreferencesCompleter.future;
    if (tradeNo == null || tradeNo.isEmpty) {
      await preferences?.remove(_xboardPendingTradeNoKey);
    } else {
      await preferences?.setString(_xboardPendingTradeNoKey, tradeNo);
    }
  }

  Future<void> clearXboardSessionSnapshots() async {
    final preferences = await sharedPreferencesCompleter.future;
    await preferences?.remove(_xboardUserSnapshotKey);
    await preferences?.remove(_xboardSubscribeSnapshotKey);
    await preferences?.remove(_xboardSnapshotSavedAtKey);
    await preferences?.remove(_xboardPendingTradeNoKey);
  }

  /// The release tag the user chose to skip in the update dialog. Automatic
  /// checks suppress this one version; manual checks still show it.
  Future<String?> getSkippedUpdateVersion() async {
    final preferences = await sharedPreferencesCompleter.future;
    return preferences?.getString('skippedUpdateVersion');
  }

  Future<void> setSkippedUpdateVersion(String version) async {
    final preferences = await sharedPreferencesCompleter.future;
    await preferences?.setString('skippedUpdateVersion', version);
  }

  Future<List<String>?> getMacosOriginDns() async {
    final preferences = await sharedPreferencesCompleter.future;
    return preferences?.getStringList(_macosOriginDnsKey);
  }

  Future<void> setMacosOriginDns(List<String>? dns) async {
    final preferences = await sharedPreferencesCompleter.future;
    if (dns == null) {
      await preferences?.remove(_macosOriginDnsKey);
    } else {
      await preferences?.setStringList(_macosOriginDnsKey, dns);
    }
  }

  Future<int> getLastGeoAutoUpdateMs() async {
    final preferences = await sharedPreferencesCompleter.future;
    return preferences?.getInt('lastGeoAutoUpdateMs') ?? 0;
  }

  Future<void> setLastGeoAutoUpdateMs(int ms) async {
    final preferences = await sharedPreferencesCompleter.future;
    await preferences?.setInt('lastGeoAutoUpdateMs', ms);
  }
}

final preferences = Preferences();
