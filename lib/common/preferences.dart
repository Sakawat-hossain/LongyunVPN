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
  static const _davPasswordKey = 'davPassword';
  static const _seenNoticeIdsKey = 'seenNoticeIds';
  static const _macosOriginDnsKey = 'macosOriginDns';
  static const _macosOriginDnsMapKey = 'macosOriginDnsMap';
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

  // Keep the string and key in sync with AndroidServiceStateHost. Old
  // disclaimerAccepted values were for general terms and cannot grant this.
  static const vpnNoticeVersion = 'vpn-2026-12-v2';

  Future<bool> hasCurrentVpnNotice() async =>
      (await sharedPreferencesCompleter.future)?.get('vpnNoticeVersion') ==
      vpnNoticeVersion;

  Future<bool> recordVpnNotice(bool accepted) async {
    final prefs = await sharedPreferencesCompleter.future;
    if (prefs == null) return false;
    if (!accepted) {
      await prefs.remove('vpnNoticeVersion');
      return false;
    }
    return prefs.setString('vpnNoticeVersion', vpnNoticeVersion);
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

  Future<String?> getDavPassword() async {
    try {
      return await _secureStorage.read(key: _davPasswordKey);
    } catch (_) {
      return null;
    }
  }

  Future<void> setDavPassword(String? password) async {
    try {
      if (password == null || password.isEmpty) {
        await _secureStorage.delete(key: _davPasswordKey);
      } else {
        await _secureStorage.write(key: _davPasswordKey, value: password);
      }
    } catch (e) {
      commonPrint.log(
        'could not persist WebDAV password securely: $e',
        logLevel: LogLevel.error,
      );
    }
  }

  Future<Map<String, Object?>?> getConfigMap() async {
    try {
      final preferences = await sharedPreferencesCompleter.future;
      final configString = preferences?.getString(configKey);
      if (configString == null) return null;
      final Map<String, Object?>? configMap = json.decode(configString);
      if (configMap == null) return null;
      final rawDav = configMap['davProps'] ?? configMap['dav'];
      if (rawDav is Map) {
        final davMap = Map<String, Object?>.from(rawDav);
        final rawPwd = davMap['password']?.toString() ?? '';
        if (rawPwd.isNotEmpty) {
          await setDavPassword(rawPwd);
          final sanitizedMap = Map<String, Object?>.from(configMap);
          final sanitizedDav = Map<String, Object?>.from(davMap)
            ..['password'] = '';
          if (configMap.containsKey('davProps')) {
            sanitizedMap['davProps'] = sanitizedDav;
          } else {
            sanitizedMap['dav'] = sanitizedDav;
          }
          await preferences?.setString(configKey, json.encode(sanitizedMap));
        } else {
          final securePwd = await getDavPassword();
          if (securePwd != null && securePwd.isNotEmpty) {
            davMap['password'] = securePwd;
            if (configMap.containsKey('davProps')) {
              configMap['davProps'] = davMap;
            } else {
              configMap['dav'] = davMap;
            }
          }
        }
      }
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
    final davProps = config.davProps;
    if (davProps != null) {
      await setDavPassword(davProps.password);
    } else {
      await setDavPassword(null);
    }
    final sanitized = davProps != null && davProps.password.isNotEmpty
        ? config.copyWith(davProps: davProps.copyWith(password: ''))
        : config;
    return preferences?.setString(configKey, json.encode(sanitized)) ?? false;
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
    String? raw;
    try {
      raw = await _secureStorage.read(key: _xboardUserSnapshotKey);
    } catch (_) {}
    if (raw == null || raw.isEmpty) {
      final legacy = preferences?.getString(_xboardUserSnapshotKey);
      if (legacy != null && legacy.isNotEmpty) {
        try {
          await _secureStorage.write(
            key: _xboardUserSnapshotKey,
            value: legacy,
          );
          await preferences?.remove(_xboardUserSnapshotKey);
        } catch (_) {}
        raw = legacy;
      }
    }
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
    final encoded = json.encode(userInfo.toJson());
    try {
      await _secureStorage.write(key: _xboardUserSnapshotKey, value: encoded);
    } catch (e) {
      commonPrint.log(
        'could not persist user snapshot securely: $e',
        logLevel: LogLevel.error,
      );
    }
    final preferences = await sharedPreferencesCompleter.future;
    await preferences?.remove(_xboardUserSnapshotKey);
  }

  Future<XboardSubscribeInfo?> getXboardSubscribeSnapshot() async {
    final preferences = await sharedPreferencesCompleter.future;
    String? raw;
    try {
      raw = await _secureStorage.read(key: _xboardSubscribeSnapshotKey);
    } catch (_) {}
    if (raw == null || raw.isEmpty) {
      final legacy = preferences?.getString(_xboardSubscribeSnapshotKey);
      if (legacy != null && legacy.isNotEmpty) {
        try {
          await _secureStorage.write(
            key: _xboardSubscribeSnapshotKey,
            value: legacy,
          );
          await preferences?.remove(_xboardSubscribeSnapshotKey);
        } catch (_) {}
        raw = legacy;
      }
    }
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
    final encoded = json.encode(subscribeInfo.toJson());
    try {
      await _secureStorage.write(
        key: _xboardSubscribeSnapshotKey,
        value: encoded,
      );
    } catch (e) {
      commonPrint.log(
        'could not persist subscribe snapshot securely: $e',
        logLevel: LogLevel.error,
      );
    }
    final preferences = await sharedPreferencesCompleter.future;
    await preferences?.remove(_xboardSubscribeSnapshotKey);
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
    try {
      await _secureStorage.delete(key: _xboardUserSnapshotKey);
    } catch (_) {}
    try {
      await _secureStorage.delete(key: _xboardSubscribeSnapshotKey);
    } catch (_) {}
    final preferences = await sharedPreferencesCompleter.future;
    await preferences?.remove(_xboardUserSnapshotKey);
    await preferences?.remove(_xboardSubscribeSnapshotKey);
    await preferences?.remove(_xboardSnapshotSavedAtKey);
    await preferences?.remove(_xboardPendingTradeNoKey);
  }

  Future<Set<int>> getSeenNoticeIds() async {
    final preferences = await sharedPreferencesCompleter.future;
    final list = preferences?.getStringList(_seenNoticeIdsKey);
    if (list == null || list.isEmpty) return <int>{};
    return list.map(int.tryParse).whereType<int>().toSet();
  }

  Future<void> markNoticesSeen(Iterable<int> ids) async {
    final preferences = await sharedPreferencesCompleter.future;
    final merged = <int>{...await getSeenNoticeIds(), ...ids};
    if (merged.isEmpty) return;
    final sorted = merged.toList()..sort();
    final trimmed = sorted.length > 200
        ? sorted.sublist(sorted.length - 200)
        : sorted;
    await preferences?.setStringList(
      _seenNoticeIdsKey,
      trimmed.map((e) => e.toString()).toList(),
    );
  }

  Future<void> clearSeenNoticeIds() async {
    final preferences = await sharedPreferencesCompleter.future;
    await preferences?.remove(_seenNoticeIdsKey);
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

  Future<Map<String, List<String>>> getMacosOriginDnsMap({bool installed = false}) async {
    final preferences = await sharedPreferencesCompleter.future;
    final raw = preferences?.getString(installed ? 'macosInstalledDns' : _macosOriginDnsMapKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = json.decode(raw);
      if (decoded is! Map) return {};
      final result = <String, List<String>>{};
      for (final entry in decoded.entries) {
        if (entry.value is List) {
          result[entry.key.toString()] = (entry.value as List)
              .map((e) => e.toString())
              .toList();
        }
      }
      return result;
    } catch (_) {
      return {};
    }
  }

  Future<void> setMacosOriginDnsMap(Map<String, List<String>>? map, {bool installed = false}) async {
    final preferences = await sharedPreferencesCompleter.future;
    final key = installed ? 'macosInstalledDns' : _macosOriginDnsMapKey;
    if (map == null || map.isEmpty) {
      await preferences?.remove(key);
    } else {
      await preferences?.setString(key, json.encode(map));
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
