import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/core/controller.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'clash_config.dart';

part 'generated/profile.freezed.dart';
part 'generated/profile.g.dart';

// Store only an opaque validator and digests. Never reuse a 304 across
// profiles, account changes or a file edited since the last validation.
final _validators =
    <int, ({String source, String tag, DateTime modified, int size})>{};

@freezed
abstract class SubscriptionInfo with _$SubscriptionInfo {
  const factory SubscriptionInfo({
    @Default(0) int upload,
    @Default(0) int download,
    @Default(0) int total,
    @Default(0) int expire,
  }) = _SubscriptionInfo;

  factory SubscriptionInfo.fromJson(Map<String, Object?> json) =>
      _$SubscriptionInfoFromJson(json);

  factory SubscriptionInfo.formHString(String? info) {
    if (info == null || info.trim().isEmpty) return const SubscriptionInfo();
    final list = info.split(';');
    final Map<String, int?> map = {};
    for (final i in list) {
      final trimmed = i.trim();
      if (trimmed.isEmpty) continue;
      final eqIndex = trimmed.indexOf('=');
      if (eqIndex <= 0) continue;
      final key = trimmed.substring(0, eqIndex).trim().toLowerCase();
      final value = trimmed.substring(eqIndex + 1).trim();
      map[key] = num.tryParse(value)?.toInt();
    }
    return SubscriptionInfo(
      upload: map['upload'] ?? 0,
      download: map['download'] ?? 0,
      total: map['total'] ?? 0,
      expire: map['expire'] ?? 0,
    );
  }
}

@freezed
abstract class Profile with _$Profile {
  const factory Profile({
    required int id,
    @Default('') String label,
    String? currentGroupName,
    @Default('') String url,
    DateTime? lastUpdateDate,
    required Duration autoUpdateDuration,
    SubscriptionInfo? subscriptionInfo,
    @Default(true) bool autoUpdate,
    @Default({}) Map<String, String> selectedMap,
    @Default({}) Set<String> unfoldSet,
    @Default(OverwriteType.standard) OverwriteType overwriteType,
    int? scriptId,
    int? order,
  }) = _Profile;

  factory Profile.fromJson(Map<String, Object?> json) =>
      _$ProfileFromJson(json);

  factory Profile.normal({String? label, String url = ''}) {
    final id = snowflake.id;
    return Profile(
      label: label ?? '',
      url: url,
      id: id,
      autoUpdateDuration: defaultUpdateDuration,
    );
  }
}

@freezed
abstract class ProfileRuleLink with _$ProfileRuleLink {
  const factory ProfileRuleLink({
    int? profileId,
    required int ruleId,
    RuleScene? scene,
    String? order,
  }) = _ProfileRuleLink;
}

extension ProfileRuleLinkExt on ProfileRuleLink {
  String get key {
    final splits = <String?>[
      profileId?.toString(),
      ruleId.toString(),
      scene?.name,
    ];
    return splits.where((item) => item != null).join('_');
  }
}

// @freezed
// abstract class Overwrite with _$Overwrite {
//   const factory Overwrite({
//     @Default(OverwriteType.standard) OverwriteType type,
//     @Default(StandardOverwrite()) StandardOverwrite standardOverwrite,
//     @Default(ScriptOverwrite()) ScriptOverwrite scriptOverwrite,
//   }) = _Overwrite;
//
//   factory Overwrite.fromJson(Map<String, Object?> json) =>
//       _$OverwriteFromJson(json);
// }

@freezed
abstract class StandardOverwrite with _$StandardOverwrite {
  const factory StandardOverwrite({
    @Default([]) List<Rule> addedRules,
    @Default([]) List<int> disabledRuleIds,
  }) = _StandardOverwrite;

  factory StandardOverwrite.fromJson(Map<String, Object?> json) =>
      _$StandardOverwriteFromJson(json);
}

@freezed
abstract class ScriptOverwrite with _$ScriptOverwrite {
  const factory ScriptOverwrite({int? scriptId}) = _ScriptOverwrite;

  factory ScriptOverwrite.fromJson(Map<String, Object?> json) =>
      _$ScriptOverwriteFromJson(json);
}

extension ProfilesExt on List<Profile> {
  Profile? getProfile(int? profileId) {
    final index = indexWhere((profile) => profile.id == profileId);
    return index == -1 ? null : this[index];
  }

  String _getLabel(String label, int id) {
    final realLabel = label.takeFirstValid([id.toString()]);
    final hasDup =
        indexWhere(
          (element) => element.label == realLabel && element.id != id,
        ) !=
        -1;
    if (hasDup) {
      return _getLabel(utils.getOverwriteLabel(realLabel), id);
    } else {
      return label;
    }
  }

  Profile optimizeLabel(Profile profile) {
    return profile.copyWith(label: _getLabel(profile.label, profile.id));
  }
}

extension ProfileExtension on Profile {
  ProfileType get type =>
      url.isEmpty == true ? ProfileType.file : ProfileType.url;

  bool get realAutoUpdate => url.isEmpty == true ? false : autoUpdate;

  String get realLabel => label.takeFirstValid([id.toString()]);

  String get fileName => '$id.yaml';

  String get updatingKey => 'profile_$id';

  Future<Profile?> checkAndUpdateAndCopy() async {
    final mFile = await _getFile(false);
    final isExists = await mFile.exists();
    if (isExists || url.isEmpty) {
      return null;
    }
    return update();
  }

  Future<File> _getFile([bool autoCreate = true]) async {
    final path = await appPath.getProfilePath(id.toString());
    final file = File(path);
    final isExists = await file.exists();
    if (!isExists && autoCreate) {
      return file.create(recursive: true);
    }
    return file;
    // final oldPath = await appPath.getProfilePath(id);
    // final newPath = await appPath.getProfilePath(fileName);
    // final oldFile = oldPath == newPath ? null : File(oldPath);
    // final oldIsExists = await oldFile?.exists() ?? false;
    // if (oldIsExists) {
    //   return await oldFile!.rename(newPath);
    // }
    // final file = File(newPath);
    // final isExists = await file.exists();
    // if (!isExists && autoCreate) {
    //   return await file.create(recursive: true);
    // }
    // return file;
  }

  Future<File> get file async {
    return _getFile();
  }

  Future<Profile> update({bool Function()? canSave}) async {
    if (isPlayStoreDistribution &&
        Uri.tryParse(url)?.isScheme('https') != true) {
      throw const FormatException('A secure subscription URL is required.');
    }
    final existing = await _getFile(false);
    final before = await existing.stat();
    final validator = _validators[id];
    final source = url.toMd5();
    final canReuse =
        validator != null &&
        validator.source == source &&
        before.type == FileSystemEntityType.file &&
        before.modified == validator.modified &&
        before.size == validator.size;
    var response = await request.getFileResponseForUrl(
      url,
      etag: canReuse ? validator.tag : null,
    );
    if (response.statusCode == 304) {
      final now = await existing.stat();
      if (now.type == FileSystemEntityType.file &&
          before.modified == now.modified &&
          before.size == now.size) {
        final info = response.headers.value('subscription-userinfo');
        return copyWith(
          lastUpdateDate: DateTime.now(),
          subscriptionInfo: info == null
              ? subscriptionInfo
              : SubscriptionInfo.formHString(info),
        );
      }
      response = await request.getFileResponseForUrl(url);
    }
    final disposition = response.headers.value('content-disposition');
    final userinfo = response.headers.value('subscription-userinfo');
    final saved = await copyWith(
      label: label.takeFirstValid([
        utils.getFileNameForDisposition(disposition),
        id.toString(),
      ]),
      subscriptionInfo: SubscriptionInfo.formHString(userinfo),
    ).saveFile(response.data ?? Uint8List.fromList([]), canSave: canSave);
    _validators.remove(id);
    final tag = response.headers.value('etag');
    if (tag != null && tag.isNotEmpty && tag.length <= 512) {
      final stat = await existing.stat();
      if (_validators.length >= 64) _validators.remove(_validators.keys.first);
      _validators[id] = (
        source: source,
        tag: tag,
        modified: stat.modified,
        size: stat.size,
      );
    }
    return saved;
  }

  Future<Profile> saveFile(Uint8List bytes, {bool Function()? canSave}) async {
    validateRawConfigBytes(bytes);
    final path = await appPath.coreTempFilePath;
    final tempFile = File(path);
    try {
      await tempFile.safeWriteAsBytes(bytes);
      final message = await coreController.validateConfig(path);
      if (message.isNotEmpty) {
        throw message;
      }
      final mFile = await _getFile(false);
      await mFile.parent.create(recursive: true);
      if (canSave != null && !canSave()) {
        throw StateError('Subscription request superseded');
      }
      await tempFile.rename(mFile.path);
      _validators.remove(id);
      return copyWith(lastUpdateDate: DateTime.now());
    } finally {
      await tempFile.safeDelete();
    }
  }

  Future<Profile> saveFileWithPath(String path) async {
    final bytes = await File(path).readAsBytes();
    return saveFile(bytes);
  }
}

void validateRawConfigBytes(Uint8List bytes) {
  if (bytes.isEmpty) {
    throw 'Profile content is empty';
  }
  final previewLen = bytes.length > 512 ? 512 : bytes.length;
  final preview = utf8
      .decode(bytes.sublist(0, previewLen), allowMalformed: true)
      .trimLeft()
      .toLowerCase();
  if (preview.startsWith('<!doctype') || preview.startsWith('<html')) {
    throw 'Invalid profile: received an HTML page instead of configuration';
  }
}
