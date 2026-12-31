import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

import 'constant.dart';
import 'http.dart';

class XboardApiException implements Exception {
  final String message;

  /// HTTP status when the panel actually answered; null when the request never
  /// reached it (DNS failure, timeout, socket error, TLS failure).
  final int? statusCode;

  /// True when the panel could not be reached, including a gateway error page.
  final bool isNetworkError;
  final String? transportReason;

  /// True when a non-idempotent request failed with an ambiguous transport
  /// error after it may have reached the server. Callers should reconcile
  /// panel state before letting the user resubmit.
  final bool isAmbiguousWrite;

  XboardApiException(
    this.message, {
    this.statusCode,
    this.isNetworkError = false,
    this.transportReason,
    this.isAmbiguousWrite = false,
  });

  /// The panel rejected our credentials/token — the session really is dead.
  bool get isAuthFailure =>
      !isNetworkError && (statusCode == 401 || statusCode == 403);

  @override
  String toString() => message;
}

num? _parseNum(Object? value) {
  if (value is num) return value;
  if (value is String) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    return num.tryParse(trimmed);
  }
  return null;
}

int? _parseInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    return int.tryParse(trimmed) ?? num.tryParse(trimmed)?.toInt();
  }
  return null;
}

double? _parseDouble(Object? value) => _parseNum(value)?.toDouble();

Map<String, dynamic>? _asMap(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return null;
}

List<dynamic> _asList(Object? value) => value is List ? value : const [];

bool _asBool(Object? value, {bool fallback = false}) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    final text = value.trim().toLowerCase();
    if (text == '1' || text == 'true') return true;
    if (text == '0' || text == 'false') return false;
  }
  return fallback;
}

String? _asString(Object? value) => value?.toString();

Object? _responseData(Response<dynamic> response) =>
    _asMap(response.data)?['data'];

class XboardUserInfo {
  final String email;
  final num balance;
  final num commissionBalance;
  final num transferEnable;
  final int? expiredAt;
  final int? planId;
  final int remindExpire;
  final int remindTraffic;

  XboardUserInfo({
    required this.email,
    required this.balance,
    this.commissionBalance = 0,
    required this.transferEnable,
    this.expiredAt,
    this.planId,
    this.remindExpire = 1,
    this.remindTraffic = 1,
  });

  factory XboardUserInfo.fromJson(Map<String, dynamic> json) {
    int readFlag(Object? raw, int fallback) {
      if (raw is bool) return raw ? 1 : 0;
      if (raw is num) return raw.toInt();
      return int.tryParse('${raw ?? ''}') ?? fallback;
    }

    return XboardUserInfo(
      email: _asString(json['email']) ?? '',
      balance: _parseNum(json['balance']) ?? 0,
      commissionBalance: _parseNum(json['commission_balance']) ?? 0,
      transferEnable: _parseNum(json['transfer_enable']) ?? 0,
      expiredAt: _parseInt(json['expired_at']),
      planId: _parseInt(json['plan_id']),
      remindExpire: readFlag(json['remind_expire'], 1),
      remindTraffic: readFlag(json['remind_traffic'], 1),
    );
  }

  Map<String, dynamic> toJson() => {
    'email': email,
    'balance': balance,
    'commission_balance': commissionBalance,
    'transfer_enable': transferEnable,
    'expired_at': expiredAt,
    'plan_id': planId,
    'remind_expire': remindExpire,
    'remind_traffic': remindTraffic,
  };
}

class XboardSubscribeInfo {
  final String subscribeUrl;
  final String? token;
  final num? u;
  final num? d;
  final num? transferEnable;
  final int? expiredAt;
  final Map<String, dynamic>? plan;

  /// The account's live device allowance, which the panel returns at the top
  /// level of getSubscribe. This is the number actually enforced and it can
  /// differ from the plan template's default, so it is read separately rather
  /// than dug out of [plan] — which is also absent from some responses, and
  /// then the device row had nothing to show at all.
  final int? deviceLimit;

  /// True when the response explicitly included `device_limit` (even as `null`,
  /// which means unlimited for this account rather than inheriting [plan]).
  final bool hasAccountDeviceLimit;

  /// Remaining days until next traffic reset (per panel UserService::getResetDay)
  /// and the UNIX timestamp of the next reset. Both are per-account and change
  /// as the subscription runs, so they come from the live response.
  final int? resetDay;
  final int? nextResetAt;

  XboardSubscribeInfo({
    required this.subscribeUrl,
    this.token,
    this.u,
    this.d,
    this.transferEnable,
    this.expiredAt,
    this.plan,
    this.deviceLimit,
    bool? hasAccountDeviceLimit,
    this.resetDay,
    this.nextResetAt,
  }) : hasAccountDeviceLimit = hasAccountDeviceLimit ?? (deviceLimit != null);

  /// Extracts a subscription token from a panel subscription URL such as
  /// `/api/v1/client/subscribe?token=...` or `/s/<token>`.
  static String? extractToken(String subscribeUrl) {
    final uri = Uri.tryParse(subscribeUrl.trim());
    if (uri == null) return null;
    final queryToken = uri.queryParameters['token']?.trim();
    if (queryToken != null && queryToken.isNotEmpty) return queryToken;
    for (final segment in uri.pathSegments.reversed) {
      final cleaned = segment.trim();
      if (cleaned.isNotEmpty) return cleaned;
    }
    return null;
  }

  String? get effectiveToken {
    final explicit = token?.trim();
    if (explicit != null && explicit.isNotEmpty) return explicit;
    return extractToken(subscribeUrl);
  }

  /// Device allowance to display: the account-level value when the panel
  /// explicitly supplied `device_limit` (where `null` means unlimited),
  /// otherwise the plan's default when `device_limit` was omitted.
  int? get effectiveDeviceLimit {
    if (deviceLimit != null) return deviceLimit;
    if (hasAccountDeviceLimit) return null;
    return _parseInt(plan?['device_limit']);
  }

  factory XboardSubscribeInfo.fromJson(Map<String, dynamic> json) {
    final subscribeUrl = _asString(json['subscribe_url']) ?? '';
    final rawToken = _asString(json['token'])?.trim();
    final hasDeviceLimitKey = json.containsKey('device_limit');
    return XboardSubscribeInfo(
      subscribeUrl: subscribeUrl,
      token: (rawToken != null && rawToken.isNotEmpty)
          ? rawToken
          : extractToken(subscribeUrl),
      u: _parseNum(json['u']),
      d: _parseNum(json['d']),
      transferEnable: _parseNum(json['transfer_enable']),
      expiredAt: _parseInt(json['expired_at']),
      plan: _asMap(json['plan']),
      deviceLimit: _parseInt(json['device_limit']),
      hasAccountDeviceLimit: hasDeviceLimitKey,
      resetDay: _parseInt(json['reset_day']),
      nextResetAt: _parseInt(json['next_reset_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'subscribe_url': subscribeUrl,
    if (token != null) 'token': token,
    'u': u,
    'd': d,
    'transfer_enable': transferEnable,
    'expired_at': expiredAt,
    'plan': plan,
    if (hasAccountDeviceLimit || deviceLimit != null)
      'device_limit': deviceLimit,
    'reset_day': resetDay,
    'next_reset_at': nextResetAt,
  };
}

/// Platform app release metadata returned by `GET /client/app/getVersion`.
class XboardAppVersion {
  final String? windowsVersion;
  final String? windowsDownloadUrl;
  final String? macosVersion;
  final String? macosDownloadUrl;
  final String? androidVersion;
  final String? androidDownloadUrl;
  final String? linuxVersion;
  final String? linuxDownloadUrl;
  final String? version;
  final String? downloadUrl;

  const XboardAppVersion({
    this.windowsVersion,
    this.windowsDownloadUrl,
    this.macosVersion,
    this.macosDownloadUrl,
    this.androidVersion,
    this.androidDownloadUrl,
    this.linuxVersion,
    this.linuxDownloadUrl,
    this.version,
    this.downloadUrl,
  });

  factory XboardAppVersion.fromJson(Map<String, dynamic> json) {
    String? readStr(String key) {
      final value = json[key]?.toString().trim();
      return (value == null || value.isEmpty) ? null : value;
    }

    return XboardAppVersion(
      windowsVersion: readStr('windows_version'),
      windowsDownloadUrl: readStr('windows_download_url'),
      macosVersion: readStr('macos_version'),
      macosDownloadUrl: readStr('macos_download_url'),
      androidVersion: readStr('android_version'),
      androidDownloadUrl: readStr('android_download_url'),
      linuxVersion: readStr('linux_version'),
      linuxDownloadUrl: readStr('linux_download_url'),
      version: readStr('version'),
      downloadUrl: readStr('download_url'),
    );
  }

  ({String version, String? downloadUrl})? forCurrentPlatform({
    bool? isWindows,
    bool? isMacOS,
    bool? isAndroid,
    bool? isLinux,
  }) {
    final win = isWindows ?? Platform.isWindows;
    final mac = isMacOS ?? Platform.isMacOS;
    final android = isAndroid ?? Platform.isAndroid;
    final linux = isLinux ?? Platform.isLinux;
    if (win) {
      final v = windowsVersion ?? version;
      if (v == null) return null;
      return (version: v, downloadUrl: windowsDownloadUrl ?? downloadUrl);
    }
    if (mac) {
      final v = macosVersion ?? version;
      if (v == null) return null;
      return (version: v, downloadUrl: macosDownloadUrl ?? downloadUrl);
    }
    if (android) {
      final v = androidVersion ?? version;
      if (v == null) return null;
      return (version: v, downloadUrl: androidDownloadUrl ?? downloadUrl);
    }
    if (linux) {
      final v = linuxVersion ?? version;
      if (v == null) return null;
      return (version: v, downloadUrl: linuxDownloadUrl ?? downloadUrl);
    }
    return null;
  }
}

/// A single feature row inside a plan's `content` (which the panel returns as
/// a JSON *string*, not an object — so it must be decoded separately).
class XboardPlanFeature {
  final String feature;
  final bool support;

  XboardPlanFeature({required this.feature, required this.support});

  factory XboardPlanFeature.fromJson(Map<String, dynamic> json) {
    return XboardPlanFeature(
      feature: _asString(json['feature']) ?? '',
      support: _asBool(json['support'], fallback: true),
    );
  }
}

/// The ordered set of purchasable period keys, matching the V2Board/Xboard
/// `*_price` columns. The key is exactly what `/user/order/save` expects in its
/// `period` field.
/// The `period` value that orders a traffic reset for the current plan.
const xboardResetPeriod = 'reset_price';

const xboardPeriods = <String, String>{
  'month_price': 'Monthly',
  'quarter_price': 'Quarterly',
  'half_year_price': 'Half-yearly',
  'year_price': 'Yearly',
  'two_year_price': '2 Years',
  'three_year_price': '3 Years',
  'onetime_price': 'One-time',
};

/// One row of the account's order history, from `GET /user/order/fetch`.
///
/// The panel runs `period` back through its legacy mapping before sending it,
/// so it arrives as the same `*_price` key the purchase flow sends up and
/// [xboardPeriods] already has a label for. `plan` is the eager-loaded plan,
/// present for orders whose plan still exists.
class XboardOrder {
  final String tradeNo;
  final String period;

  /// Total in cents (分), the same unit the plan prices use.
  final int totalAmount;

  /// 0 pending · 1 processing · 2 cancelled · 3 completed · 4 discounted.
  final int status;
  final int? createdAt;
  final int? paidAt;
  final String? planName;

  XboardOrder({
    required this.tradeNo,
    required this.period,
    required this.totalAmount,
    required this.status,
    this.createdAt,
    this.paidAt,
    this.planName,
  });

  /// Still awaiting payment, so it is the one state the user can act on.
  bool get isPayable => status == 0;

  factory XboardOrder.fromJson(Map<String, dynamic> json) {
    final plan = _asMap(json['plan']);
    return XboardOrder(
      tradeNo: _asString(json['trade_no']) ?? '',
      period: _asString(json['period']) ?? '',
      // Xboard is loose with numeric types here — an amount can arrive as an
      // int, a string, or null on a fully-discounted order — so none of these
      // are cast hard. One unexpected type would take the whole list down.
      totalAmount: _parseInt(json['total_amount']) ?? 0,
      status: _parseInt(json['status']) ?? 0,
      createdAt: _parseInt(json['created_at']),
      paidAt: _parseInt(json['paid_at']),
      planName: plan != null ? _asString(plan['name']) : null,
    );
  }
}

class XboardPlan {
  final int id;
  final String name;
  final List<String> tags;
  final List<XboardPlanFeature> features;

  /// Available period -> price in cents (分). Only non-null prices are kept.
  final Map<String, int> periodPrices;
  final num? transferEnable;
  final num? speedLimit;
  final int? deviceLimit;
  final bool sell;
  final bool renew;

  /// Price in cents (分) to reset/top-up traffic mid-cycle without renewing the
  /// whole plan. Null when the plan doesn't offer a reset. Ordered with
  /// `period: 'reset_price'` against the user's current plan id.
  final int? resetPrice;

  XboardPlan({
    required this.id,
    required this.name,
    required this.tags,
    required this.features,
    required this.periodPrices,
    this.transferEnable,
    this.speedLimit,
    this.deviceLimit,
    this.sell = true,
    this.renew = true,
    this.resetPrice,
  });

  factory XboardPlan.fromJson(Map<String, dynamic> json) {
    final periodPrices = <String, int>{};
    for (final key in xboardPeriods.keys) {
      final value = _parseInt(json[key]);
      if (value != null) {
        periodPrices[key] = value;
      }
    }
    var features = <XboardPlanFeature>[];
    final content = json['content'];
    if (content is String && content.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(content);
        features = _asList(decoded)
            .map(_asMap)
            .whereType<Map<String, dynamic>>()
            .map(XboardPlanFeature.fromJson)
            .toList();
      } catch (_) {
        // Malformed content — show the plan without feature rows rather than
        // failing the whole list.
      }
    }
    final renew = _asBool(json['renew'], fallback: true);
    final sell = _asBool(json['sell'], fallback: true);
    return XboardPlan(
      id: _parseInt(json['id']) ?? 0,
      name: _asString(json['name']) ?? '',
      tags: _asList(json['tags']).map((e) => e.toString()).toList(),
      features: features,
      periodPrices: periodPrices,
      transferEnable: _parseNum(json['transfer_enable']),
      speedLimit: _parseNum(json['speed_limit']),
      deviceLimit: _parseInt(json['device_limit']),
      sell: sell,
      renew: renew,
      resetPrice: _parseInt(json['reset_price']),
    );
  }
}

class XboardPaymentMethod {
  final int id;
  final String name;
  final String? icon;
  final int handlingFeeFixed;
  final double handlingFeePercent;

  XboardPaymentMethod({
    required this.id,
    required this.name,
    this.icon,
    this.handlingFeeFixed = 0,
    this.handlingFeePercent = 0,
  });

  bool get hasFee => handlingFeeFixed > 0 || handlingFeePercent > 0;

  factory XboardPaymentMethod.fromJson(Map<String, dynamic> json) {
    return XboardPaymentMethod(
      id: _parseInt(json['id']) ?? 0,
      name: _asString(json['name']) ?? '',
      icon: _asString(json['icon']),
      handlingFeeFixed: _parseInt(json['handling_fee_fixed']) ?? 0,
      handlingFeePercent: _parseDouble(json['handling_fee_percent']) ?? 0,
    );
  }
}

class XboardCheckoutResult {
  /// Panel checkout type: `-1` = free/balance paid, `0` = QR payload, `1` = redirect URL.
  final int type;
  final String? payload;
  final bool isPaid;

  const XboardCheckoutResult({
    required this.type,
    this.payload,
    this.isPaid = false,
  });

  bool get isQr =>
      !isPaid && type == 0 && payload != null && payload!.isNotEmpty;
  bool get isUrl =>
      !isPaid && type == 1 && payload != null && payload!.isNotEmpty;
  bool get isUnknown => !isPaid && !isQr && !isUrl;
}

class XboardCommConfig {
  final bool isEmailVerify;
  final bool isInviteForce;
  final List<String> emailWhitelistSuffix;
  final bool isCaptcha;
  final String? captchaType;
  final String? turnstileSiteKey;
  final String? recaptchaSiteKey;
  final String? recaptchaV3SiteKey;
  final String? tosUrl;

  XboardCommConfig({
    required this.isEmailVerify,
    required this.isInviteForce,
    required this.emailWhitelistSuffix,
    required this.isCaptcha,
    this.captchaType,
    this.turnstileSiteKey,
    this.recaptchaSiteKey,
    this.recaptchaV3SiteKey,
    this.tosUrl,
  });

  /// Returns the panel-configured public sitekey for the active captcha type.
  String? get activeCaptchaSiteKey => switch (captchaType) {
    'turnstile' => turnstileSiteKey,
    'recaptcha-v3' => recaptchaV3SiteKey,
    _ => recaptchaSiteKey,
  };

  /// The HTTP form field name expected by Xboard's `CaptchaService`.
  String get captchaRequestField => switch (captchaType) {
    'turnstile' => 'turnstile_token',
    'recaptcha-v3' => 'recaptcha_v3_token',
    _ => 'recaptcha_data',
  };

  /// Xboard is loose about types here: a flag can arrive as 1, "1" or true,
  /// and a list that is switched off arrives as the number 0 rather than an
  /// empty array. A hard cast on any of them takes the whole config down, and
  /// the config is what tells signup whether a verification code is required —
  /// so one unexpected type made registration impossible rather than degraded.
  static bool _flag(Object? value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final text = value.trim().toLowerCase();
      return text == '1' || text == 'true';
    }
    return false;
  }

  /// Suffix list, however the panel chose to express it.
  ///
  /// `email_whitelist_suffix` is an array when the whitelist is on and the
  /// number 0 when it is off. Anything that is not a list carries no suffixes,
  /// and must not be read as one: treating 0 as data would produce a whitelist
  /// of ["0"] and reject every address that does not end in a zero.
  static List<String> _suffixes(Object? value) {
    if (value is List) {
      return value
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }
    if (value is String) {
      return value
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }
    return const [];
  }

  static String? _str(Object? value) {
    final s = value?.toString().trim();
    return (s == null || s.isEmpty) ? null : s;
  }

  factory XboardCommConfig.fromJson(Map<String, dynamic> json) {
    return XboardCommConfig(
      isEmailVerify: _flag(json['is_email_verify']),
      isInviteForce: _flag(json['is_invite_force']),
      emailWhitelistSuffix: _suffixes(json['email_whitelist_suffix']),
      isCaptcha: _flag(json['is_captcha']),
      captchaType: _str(json['captcha_type']),
      turnstileSiteKey: _str(json['turnstile_site_key']),
      recaptchaSiteKey: _str(json['recaptcha_site_key']),
      recaptchaV3SiteKey: _str(json['recaptcha_v3_site_key']),
      tosUrl: _str(json['tos_url']),
    );
  }
}

class XboardCoupon {
  final int? id;
  final String code;
  final String name;
  final int type; // 1 = fixed fen discount, 2 = percent off
  final num value;
  final List<String> limitPlanIds;
  final List<String> limitPeriod;

  const XboardCoupon({
    this.id,
    required this.code,
    required this.name,
    required this.type,
    required this.value,
    this.limitPlanIds = const [],
    this.limitPeriod = const [],
  });

  int discountFenFor(int basePriceFen) {
    if (basePriceFen <= 0) return 0;
    if (type == 1) return value.round().clamp(0, basePriceFen);
    if (type == 2) {
      return (basePriceFen * (value / 100)).round().clamp(0, basePriceFen);
    }
    return 0;
  }

  factory XboardCoupon.fromJson(Map<String, dynamic> json) {
    return XboardCoupon(
      id: _parseInt(json['id']),
      code: json['code']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      type: _parseInt(json['type']) ?? 1,
      value: _parseNum(json['value']) ?? 0,
      limitPlanIds: _asList(
        json['limit_plan_ids'],
      ).map((e) => e.toString()).toList(),
      limitPeriod: _asList(
        json['limit_period'],
      ).map((e) => e.toString()).toList(),
    );
  }
}

class XboardGiftCardCheck {
  final String templateName;
  final String templateTypeName;
  final Map<String, dynamic> rewardPreview;
  final bool canRedeem;
  final String? reason;

  const XboardGiftCardCheck({
    required this.templateName,
    required this.templateTypeName,
    required this.rewardPreview,
    required this.canRedeem,
    this.reason,
  });

  factory XboardGiftCardCheck.fromJson(Map<String, dynamic> json) {
    final codeInfo = _asMap(json['code_info']) ?? const {};
    final template = _asMap(codeInfo['template']) ?? const {};
    return XboardGiftCardCheck(
      templateName:
          _asString(template['name']) ??
          _asString(codeInfo['template_name']) ??
          '',
      templateTypeName: _asString(template['type_name']) ?? '',
      rewardPreview: _asMap(json['reward_preview']) ?? const {},
      canRedeem: _asBool(json['can_redeem']),
      reason: _asString(json['reason']),
    );
  }
}

class XboardGiftCardUsage {
  final int id;
  final String code;
  final String templateName;
  final String templateTypeName;
  final Map<String, dynamic> rewardsGiven;
  final String? createdAt;

  const XboardGiftCardUsage({
    required this.id,
    required this.code,
    required this.templateName,
    required this.templateTypeName,
    required this.rewardsGiven,
    this.createdAt,
  });

  factory XboardGiftCardUsage.fromJson(Map<String, dynamic> json) {
    return XboardGiftCardUsage(
      id: _parseInt(json['id']) ?? 0,
      code: _asString(json['code']) ?? '',
      templateName: _asString(json['template_name']) ?? '',
      templateTypeName: _asString(json['template_type_name']) ?? '',
      rewardsGiven: _asMap(json['rewards_given']) ?? const {},
      createdAt: _asString(json['created_at']),
    );
  }
}

class XboardActiveSession {
  final String id;
  final String name;
  final String? lastUsedAt;
  final String? createdAt;
  final String? expiresAt;

  const XboardActiveSession({
    required this.id,
    required this.name,
    this.lastUsedAt,
    this.createdAt,
    this.expiresAt,
  });

  factory XboardActiveSession.fromJson(Map<String, dynamic> json) {
    return XboardActiveSession(
      id: (json['id'] ?? '').toString(),
      name: json['name']?.toString() ?? '',
      lastUsedAt: json['last_used_at']?.toString(),
      createdAt: json['created_at']?.toString(),
      expiresAt: json['expires_at']?.toString(),
    );
  }
}

class XboardTicketMessage {
  final int id;
  final String message;
  final bool isMe;
  final int createdAt;

  const XboardTicketMessage({
    required this.id,
    required this.message,
    required this.isMe,
    required this.createdAt,
  });

  factory XboardTicketMessage.fromJson(Map<String, dynamic> json) {
    return XboardTicketMessage(
      id: _parseInt(json['id']) ?? 0,
      message: json['message']?.toString() ?? '',
      isMe: json['is_me'] == true || json['is_me'] == 1,
      createdAt: _parseInt(json['created_at']) ?? 0,
    );
  }
}

class XboardTicket {
  final int id;
  final String subject;
  final int level; // 0 low, 1 medium, 2 high
  final int status; // 0 open, 1 closed
  final int replyStatus;
  final int createdAt;
  final int updatedAt;
  final List<XboardTicketMessage> messages;

  const XboardTicket({
    required this.id,
    required this.subject,
    required this.level,
    required this.status,
    required this.replyStatus,
    required this.createdAt,
    required this.updatedAt,
    this.messages = const [],
  });

  bool get isClosed => status == 1;

  factory XboardTicket.fromJson(Map<String, dynamic> json) {
    final messages = _asList(json['message'])
        .map(_asMap)
        .whereType<Map<String, dynamic>>()
        .map(XboardTicketMessage.fromJson)
        .toList();
    return XboardTicket(
      id: _parseInt(json['id']) ?? 0,
      subject: _asString(json['subject']) ?? '',
      level: _parseInt(json['level']) ?? 0,
      status: _parseInt(json['status']) ?? 0,
      replyStatus: _parseInt(json['reply_status']) ?? 0,
      createdAt: _parseInt(json['created_at']) ?? 0,
      updatedAt: _parseInt(json['updated_at']) ?? 0,
      messages: messages,
    );
  }
}

class XboardNotice {
  final int id;
  final String title;
  final String content;
  final String? imgUrl;
  final List<String> tags;
  final int updatedAt;
  final int createdAt;

  const XboardNotice({
    required this.id,
    required this.title,
    required this.content,
    this.imgUrl,
    this.tags = const [],
    this.updatedAt = 0,
    this.createdAt = 0,
  });

  factory XboardNotice.fromJson(Map<String, dynamic> json) {
    final rawTags = json['tags'];
    final tags = rawTags is List
        ? rawTags.map((e) => e.toString()).toList()
        : const <String>[];
    return XboardNotice(
      id: _parseInt(json['id']) ?? 0,
      title: json['title']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      imgUrl: json['img_url']?.toString(),
      tags: tags,
      updatedAt: _parseInt(json['updated_at']) ?? 0,
      createdAt: _parseInt(json['created_at']) ?? 0,
    );
  }
}

class XboardTrafficLog {
  final int u;
  final int d;
  final int recordAt;
  final num serverRate;

  const XboardTrafficLog({
    required this.u,
    required this.d,
    required this.recordAt,
    this.serverRate = 1,
  });

  int get totalBytes => u + d;

  factory XboardTrafficLog.fromJson(Map<String, dynamic> json) {
    return XboardTrafficLog(
      u: _parseInt(json['u']) ?? 0,
      d: _parseInt(json['d']) ?? 0,
      recordAt: _parseInt(json['record_at']) ?? 0,
      serverRate: _parseNum(json['server_rate']) ?? 1,
    );
  }
}

class XboardInviteCode {
  final String code;
  final int pv;
  final int status;
  final int createdAt;

  const XboardInviteCode({
    required this.code,
    required this.pv,
    required this.status,
    required this.createdAt,
  });

  factory XboardInviteCode.fromJson(Map<String, dynamic> json) {
    return XboardInviteCode(
      code: json['code']?.toString() ?? '',
      pv: _parseInt(json['pv']) ?? 0,
      status: _parseInt(json['status']) ?? 0,
      createdAt: _parseInt(json['created_at']) ?? 0,
    );
  }
}

class XboardCommissionLog {
  final int id;
  final num orderAmount;
  final String tradeNo;
  final num getAmount;
  final int createdAt;

  const XboardCommissionLog({
    required this.id,
    required this.orderAmount,
    required this.tradeNo,
    required this.getAmount,
    required this.createdAt,
  });

  factory XboardCommissionLog.fromJson(Map<String, dynamic> json) {
    return XboardCommissionLog(
      id: _parseInt(json['id']) ?? 0,
      orderAmount: _parseNum(json['order_amount']) ?? 0,
      tradeNo: json['trade_no']?.toString() ?? '',
      getAmount: _parseNum(json['get_amount']) ?? 0,
      createdAt: _parseInt(json['created_at']) ?? 0,
    );
  }
}

class XboardInviteSummary {
  final List<XboardInviteCode> codes;
  final int registeredCount;
  final int validCommissionFen;
  final int pendingCommissionFen;
  final int commissionRate;
  final int availableCommissionFen;

  const XboardInviteSummary({
    required this.codes,
    required this.registeredCount,
    required this.validCommissionFen,
    required this.pendingCommissionFen,
    required this.commissionRate,
    required this.availableCommissionFen,
  });

  factory XboardInviteSummary.fromJson(Map<String, dynamic> json) {
    final codesList = _asList(json['codes'])
        .map(_asMap)
        .whereType<Map<String, dynamic>>()
        .map(XboardInviteCode.fromJson)
        .toList();
    final stat = _asList(json['stat']);
    int statAt(int i) => i < stat.length ? (_parseInt(stat[i]) ?? 0) : 0;
    return XboardInviteSummary(
      codes: codesList,
      registeredCount: statAt(0),
      validCommissionFen: statAt(1),
      pendingCommissionFen: statAt(2),
      commissionRate: statAt(3),
      availableCommissionFen: statAt(4),
    );
  }
}

class XboardAccountStat {
  final int pendingOrders;
  final int openTickets;
  final int invitedUsers;

  const XboardAccountStat({
    required this.pendingOrders,
    required this.openTickets,
    required this.invitedUsers,
  });

  factory XboardAccountStat.fromList(List<dynamic> data) {
    int at(int i) => i < data.length ? (_parseInt(data[i]) ?? 0) : 0;
    return XboardAccountStat(
      pendingOrders: at(0),
      openTickets: at(1),
      invitedUsers: at(2),
    );
  }
}

class XboardApi {
  final Dio _dio;
  final Dio _proxyDio;
  final List<String> _baseUrls;
  final String Function(Uri uri) _proxyResolver;
  String _activeBaseUrl;
  bool _preferProxy = false;
  String? _token;
  Future<void> Function()? onUnauthorized;
  bool _notifyingUnauthorized = false;

  // Dio's timeouts default to null - wait forever. Every account call went out
  // unbounded, and the one that mattered was session restore at launch: the
  // app shows nothing but a spinner until it answers, so a panel that accepted
  // the connection and never replied (or a route that silently drops packets)
  // held the whole app on that spinner with no error and no way past it.
  static const _connectTimeout = Duration(seconds: 15);
  static const _receiveTimeout = Duration(seconds: 30);
  static const _sendTimeout = Duration(seconds: 30);

  static String _defaultProxyResolver(Uri uri) {
    try {
      return LongyunHttpOverrides.handleFindProxy(uri);
    } catch (_) {
      // Unit tests often exercise XboardApi without bootstrapping globalState.
      return 'DIRECT';
    }
  }

  static List<String> _normalizeBaseUrls(List<String>? candidates) {
    final normalized = <String>[];
    final seen = <String>{};
    // Only add the gateway to the API client. It is not a browser checkout
    // return URL and cannot be configured by an imported subscription.
    final urls =
        candidates ??
        buildXboardBaseUrls(const [if (enableJapanBackup) japanApiUrl]);
    for (final raw in urls) {
      final clean = raw.trim().replaceAll(RegExp(r'/+$'), '');
      if (clean.isNotEmpty && seen.add(clean)) {
        normalized.add(clean);
      }
    }
    if (normalized.isEmpty) {
      normalized.add(xboardBaseUrl);
    }
    return normalized;
  }

  XboardApi({List<String>? baseUrls, String Function(Uri uri)? proxyResolver})
    : this._internal(
        _normalizeBaseUrls(baseUrls),
        proxyResolver ?? _defaultProxyResolver,
      );

  XboardApi._internal(List<String> normalizedBaseUrls, this._proxyResolver)
    : _baseUrls = normalizedBaseUrls,
      _activeBaseUrl = normalizedBaseUrls.first,
      _dio = Dio(
        BaseOptions(
          baseUrl: normalizedBaseUrls.first,
          connectTimeout: _connectTimeout,
          receiveTimeout: _receiveTimeout,
          sendTimeout: _sendTimeout,
        ),
      ),
      _proxyDio = Dio(
        BaseOptions(
          baseUrl: normalizedBaseUrls.first,
          connectTimeout: _connectTimeout,
          receiveTimeout: _receiveTimeout,
          sendTimeout: _sendTimeout,
        ),
      ) {
    // The app installs a global HttpOverrides that tunnels every HttpClient
    // through the clash mixed-port once the VPN is started. Our panel API
    // (login, subscription, plans, orders) tries DIRECT first so account flows
    // survive flaky nodes, then fails over across configured mirrors and the
    // local proxy if direct panel access is blocked.
    _dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final client = HttpClient();
        client.findProxy = (_) => 'DIRECT';
        return client;
      },
    );
    _proxyDio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final client = HttpClient();
        client.findProxy = _proxyResolver;
        return client;
      },
    );
    final authInterceptor = InterceptorsWrapper(
      onRequest: (options, handler) {
        if (options.uri.host == Uri.parse(japanApiUrl).host) {
          options.followRedirects = false;
        }
        if (_token != null) {
          options.headers['Authorization'] = _token;
        }
        handler.next(options);
      },
    );
    _dio.interceptors.add(authInterceptor);
    _proxyDio.interceptors.add(authInterceptor);
  }

  void setToken(String? token) {
    _token = token;
  }

  /// Exposed so a test can assert every panel call is bounded.
  @visibleForTesting
  BaseOptions get options => _dio.options;

  @visibleForTesting
  List<String> get baseUrls => List.unmodifiable(_baseUrls);

  @visibleForTesting
  String get activeBaseUrl => _activeBaseUrl;

  @visibleForTesting
  HttpClientAdapter get httpClientAdapterForTesting => _dio.httpClientAdapter;

  @visibleForTesting
  set httpClientAdapterForTesting(HttpClientAdapter adapter) =>
      _dio.httpClientAdapter = adapter;

  @visibleForTesting
  HttpClientAdapter get proxyHttpClientAdapterForTesting =>
      _proxyDio.httpClientAdapter;

  @visibleForTesting
  set proxyHttpClientAdapterForTesting(HttpClientAdapter adapter) =>
      _proxyDio.httpClientAdapter = adapter;

  List<String> _orderedBaseUrls() => [
    _activeBaseUrl,
    for (final url in _baseUrls)
      if (url != _activeBaseUrl) url,
  ];

  String _targetFor(Dio client, String baseUrl, String path) {
    if (baseUrl == client.options.baseUrl && !path.startsWith('http')) {
      return path;
    }
    return path.startsWith('http') ? path : '$baseUrl$path';
  }

  bool _isTransportError(Object error) =>
      error is DioException &&
      error.response == null &&
      error.error is! TlsException &&
      error.type != DioExceptionType.badCertificate &&
      error.type != DioExceptionType.cancel;

  bool _isPreTransmissionError(Object error) =>
      error is DioException &&
      error.response == null &&
      error.error is! TlsException &&
      (error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.connectionTimeout);

  // A web gateway's HTML denial is not evidence of a revoked session.
  // Still reject the request without retrying it or accepting any HTML data.
  bool _isGatewayDenial(DioException error) {
    final response = error.response;
    if (response == null || response.statusCode != 403) return false;
    final body = response.data;
    return body is String &&
        (response.headers[Headers.contentTypeHeader]?.any(
                  (value) =>
                      value.split(';').first.trim().toLowerCase() ==
                      'text/html',
                ) ==
                true ||
            RegExp(
              r'^\s*<(?:!doctype\s+html|html)\b',
              caseSensitive: false,
            ).hasMatch(body));
  }

  bool _temporaryReadFailure(Object error) =>
      error is DioException &&
      error.type == DioExceptionType.badResponse &&
      error.requestOptions.method == 'GET' &&
      const {502, 503, 504}.contains(error.response?.statusCode);

  void _maybeNotifyUnauthorized(Object error, String path) {
    if (error is! DioException) return;
    final status = error.response?.statusCode;
    if (status != 401 && status != 403) return;
    if (_isGatewayDenial(error)) return;
    final currentToken = _token;
    if (currentToken == null || currentToken.isEmpty) return;
    if (path.startsWith('/passport/auth/')) return;
    if (error.requestOptions.headers['Authorization'] != currentToken) return;
    final cb = onUnauthorized;
    if (cb == null || _notifyingUnauthorized) return;
    _notifyingUnauthorized = true;
    Future<void>(() async {
      try {
        await cb();
      } catch (_) {
      } finally {
        _notifyingUnauthorized = false;
      }
    });
  }

  Future<Response<dynamic>> _execute(
    String path,
    Future<Response<dynamic>> Function(Dio client, String target) call, {
    bool retryable = false,
    bool failoverOnConnectError = false,
  }) async {
    if (!retryable && failoverOnConnectError) {
      final mirrors = _orderedBaseUrls();
      Object? lastError;

      for (final baseUrl in mirrors) {
        try {
          final response = await call(_dio, _targetFor(_dio, baseUrl, path));
          _activeBaseUrl = baseUrl;
          _preferProxy = false;
          return response;
        } catch (e) {
          lastError = e;
          if (_isPreTransmissionError(e)) continue;
          if (_isTransportError(e)) {
            if (path == '/passport/auth/login') {
              throw _wrapLoginError(e);
            }
            throw XboardApiException(
              'Connection interrupted while submitting the request. Please refresh and check the latest status before trying again.',
              isNetworkError: true,
              isAmbiguousWrite: true,
            );
          }
          _maybeNotifyUnauthorized(e, path);
          rethrow;
        }
      }

      for (final baseUrl in mirrors) {
        final uri = Uri.tryParse('$baseUrl$path');
        if (uri == null || _proxyResolver(uri) == 'DIRECT') continue;
        try {
          final response = await call(
            _proxyDio,
            _targetFor(_proxyDio, baseUrl, path),
          );
          _activeBaseUrl = baseUrl;
          _preferProxy = true;
          return response;
        } catch (e) {
          lastError = e;
          if (_isPreTransmissionError(e)) continue;
          if (_isTransportError(e)) {
            if (path == '/passport/auth/login') {
              throw _wrapLoginError(e);
            }
            throw XboardApiException(
              'Connection interrupted while submitting the request. Please refresh and check the latest status before trying again.',
              isNetworkError: true,
              isAmbiguousWrite: true,
            );
          }
          _maybeNotifyUnauthorized(e, path);
          rethrow;
        }
      }

      throw lastError!;
    }

    if (!retryable) {
      final baseUrl = _activeBaseUrl;
      final uri = Uri.tryParse('$baseUrl$path');
      final useProxy =
          _preferProxy && uri != null && _proxyResolver(uri) != 'DIRECT';
      final client = useProxy ? _proxyDio : _dio;
      try {
        return await call(client, _targetFor(client, baseUrl, path));
      } catch (e) {
        if (_isTransportError(e)) {
          throw XboardApiException(
            'Connection interrupted while submitting the request. Please refresh and check the latest status before trying again.',
            isNetworkError: true,
            isAmbiguousWrite: true,
          );
        }
        _maybeNotifyUnauthorized(e, path);
        rethrow;
      }
    }

    final mirrors = _orderedBaseUrls();
    Object? lastError;
    final answered = <String>{};

    for (final baseUrl in mirrors) {
      try {
        final response = await call(_dio, _targetFor(_dio, baseUrl, path));
        _activeBaseUrl = baseUrl;
        _preferProxy = false;
        return response;
      } catch (e) {
        lastError = e;
        if (_temporaryReadFailure(e)) {
          answered.add(baseUrl);
          continue;
        }
        if (!_isTransportError(e)) {
          _maybeNotifyUnauthorized(e, path);
          rethrow;
        }
      }
    }

    for (final baseUrl in mirrors) {
      if (answered.contains(baseUrl)) continue;
      final uri = Uri.tryParse('$baseUrl$path');
      if (uri == null || _proxyResolver(uri) == 'DIRECT') continue;
      try {
        final response = await call(
          _proxyDio,
          _targetFor(_proxyDio, baseUrl, path),
        );
        _activeBaseUrl = baseUrl;
        _preferProxy = true;
        return response;
      } catch (e) {
        lastError = e;
        if (!_isTransportError(e) && !_temporaryReadFailure(e)) {
          _maybeNotifyUnauthorized(e, path);
          rethrow;
        }
      }
    }

    throw lastError!;
  }

  /// Wraps a raw error, preserving whether it was a panel rejection (has a
  /// status code) or a transport failure (no response at all).
  XboardApiException _toApiException(Object error) {
    if (error is XboardApiException) return error;
    if (error is DioException) {
      if (_isGatewayDenial(error)) {
        return XboardApiException(
          'The gateway returned a web page. Please try again later.',
          statusCode: error.response?.statusCode,
          isNetworkError: true,
          transportReason: 'gateway returned a web page',
        );
      }
      return XboardApiException(
        _extractErrorMessage(error),
        statusCode: error.response?.statusCode,
        isNetworkError: error.response == null,
        transportReason: error.response == null ? _networkReason(error) : null,
      );
    }
    return XboardApiException(_extractErrorMessage(error));
  }

  XboardApiException _wrapLoginError(Object error) => XboardApiException(
    'Sign-in interrupted. Please try again.',
    isNetworkError: true,
    isAmbiguousWrite: true,
    transportReason: error is DioException
        ? _networkReason(error)
        : 'connection interrupted',
  );

  // Fixed categories only. A transport exception may contain a URL, token,
  // platform path, or the full body of a request.
  String _networkReason(DioException error) {
    if (error.error is HandshakeException ||
        error.type == DioExceptionType.badCertificate) {
      return 'TLS verification failed';
    }
    if (error.error is SocketException) {
      final socket = error.error as SocketException;
      if (socket.message.toLowerCase().contains('host lookup') ||
          const {11001, 11002, -2, -3, 8}.contains(socket.osError?.errorCode)) {
        return 'DNS lookup failed';
      }
    }
    return switch (error.type) {
      DioExceptionType.connectionTimeout => 'connection timed out',
      DioExceptionType.receiveTimeout => 'response timed out',
      DioExceptionType.sendTimeout => 'request timed out',
      DioExceptionType.cancel => 'request canceled',
      _ => 'connection failed',
    };
  }

  String _extractErrorMessage(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['message'] is String) {
        return data['message'] as String;
      }
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout ||
          error.type == DioExceptionType.connectionError) {
        return 'Network error. Please check your connection.';
      }
      return 'Request failed (${error.response?.statusCode ?? 'unknown'}).';
    }
    return error.toString();
  }

  Future<String> login(String email, String password) async {
    final token = await authenticate(email, password);
    setToken(token);
    return token;
  }

  /// The caller can validate that the login still belongs to this session
  /// before installing the result as the active account token.
  Future<String> authenticate(String email, String password) async {
    try {
      final response = await _execute(
        '/passport/auth/login',
        (client, target) =>
            client.post(target, data: {'email': email, 'password': password}),
        failoverOnConnectError: true,
      );
      final data = _asMap(_responseData(response));
      if (data == null) {
        throw XboardApiException('Unexpected server response.');
      }
      // `auth_data` is the full Authorization header value (already includes
      // the "Bearer " prefix) — `token` is a separate opaque identifier not
      // used for authenticating subsequent requests.
      final authData = _asString(data['auth_data']);
      if (authData == null || authData.isEmpty) {
        throw XboardApiException('Login response did not include auth_data.');
      }
      return authData;
    } catch (e) {
      if (e is XboardApiException) rethrow;
      throw _toApiException(e);
    }
  }

  Future<void> register(
    String email,
    String password, {
    String? emailCode,
    String? inviteCode,
    String captchaField = 'recaptcha_data',
    String? captchaToken,
  }) async {
    try {
      await _execute(
        '/passport/auth/register',
        (client, target) => client.post(
          target,
          data: {
            'email': email,
            'password': password,
            if (emailCode != null && emailCode.isNotEmpty)
              'email_code': emailCode,
            if (inviteCode != null && inviteCode.isNotEmpty)
              'invite_code': inviteCode,
            if (captchaToken != null && captchaToken.isNotEmpty)
              captchaField: captchaToken,
          },
        ),
      );
    } catch (e) {
      throw _toApiException(e);
    }
  }

  Future<XboardCommConfig> getCommConfig() async {
    try {
      final response = await _execute(
        '/guest/comm/config',
        (client, target) => client.get(target),
        retryable: true,
      );
      final data = _asMap(_responseData(response));
      if (data == null) {
        throw XboardApiException('Unexpected server response.');
      }
      return XboardCommConfig.fromJson(data);
    } catch (e) {
      throw _toApiException(e);
    }
  }

  /// Sets a new password using a code mailed to [email].
  ///
  /// The code comes from the same `sendEmailVerifyCode` the sign-up form uses —
  /// the panel's endpoint takes only an address and does not distinguish what
  /// the code is for, so nothing extra is needed to reuse it here.
  ///
  /// The panel enforces a minimum of eight characters on [password]; the form
  /// checks that first so the user is not made to wait for a code and then told
  /// by the server.
  Future<void> resetPassword({
    required String email,
    required String emailCode,
    required String password,
    String captchaField = 'recaptcha_data',
    String? captchaToken,
  }) async {
    try {
      await _execute(
        '/passport/auth/forget',
        (client, target) => client.post(
          target,
          data: {
            'email': email,
            'email_code': emailCode,
            'password': password,
            if (captchaToken != null && captchaToken.isNotEmpty)
              captchaField: captchaToken,
          },
        ),
      );
    } catch (e) {
      throw _toApiException(e);
    }
  }

  Future<void> sendEmailVerifyCode(
    String email, {
    String captchaField = 'recaptcha_data',
    String? captchaToken,
  }) async {
    try {
      await _execute(
        '/passport/comm/sendEmailVerify',
        (client, target) => client.post(
          target,
          data: {
            'email': email,
            if (captchaToken != null && captchaToken.isNotEmpty)
              captchaField: captchaToken,
          },
        ),
      );
    } catch (e) {
      throw _toApiException(e);
    }
  }

  Future<XboardUserInfo> getUserInfo() async {
    try {
      final response = await _execute(
        '/user/info',
        (client, target) => client.get(target),
        retryable: true,
      );
      final data = _asMap(_responseData(response));
      if (data == null) {
        throw XboardApiException('Unexpected server response.');
      }
      return XboardUserInfo.fromJson(data);
    } catch (e) {
      throw _toApiException(e);
    }
  }

  Future<XboardSubscribeInfo> getSubscribe() async {
    try {
      final response = await _execute(
        '/user/getSubscribe',
        (client, target) => client.get(target),
        retryable: true,
      );
      final data = _asMap(_responseData(response));
      if (data == null) {
        throw XboardApiException('Unexpected server response.');
      }
      return XboardSubscribeInfo.fromJson(data);
    } catch (e) {
      throw _toApiException(e);
    }
  }

  /// Fetches the latest client version metadata advertised by Xboard's
  /// `GET /client/app/getVersion?token=<subscribeToken>`.
  Future<XboardAppVersion?> getAppVersion({String? subscribeToken}) async {
    final token = subscribeToken?.trim();
    if (token == null || token.isEmpty) return null;
    try {
      final response = await _execute(
        '/client/app/getVersion',
        (client, target) =>
            client.get(target, queryParameters: {'token': token}),
        retryable: true,
      );
      final data = _asMap(_responseData(response));
      if (data != null) {
        return XboardAppVersion.fromJson(data);
      }
      return null;
    } catch (e) {
      throw _toApiException(e);
    }
  }

  /// Regenerates the account's subscription credentials and returns the new
  /// subscribe URL.
  ///
  /// This is destructive account-wide: the panel regenerates both the
  /// subscription token *and* the account uuid, and that uuid is the password /
  /// uuid every node in the config authenticates with. So the old link stops
  /// working **and** every device that still holds the old credentials loses
  /// connectivity until it re-imports.
  Future<String> resetSubscribeUrl() async {
    try {
      final response = await _execute(
        '/user/resetSecurity',
        (client, target) => client.get(target),
      );
      final data = _responseData(response);
      if (data is String && data.isNotEmpty) return data;
      throw XboardApiException('Reset did not return a subscription URL.');
    } catch (e) {
      throw _toApiException(e);
    }
  }

  /// Fetches available plans from `/user/plan/fetch` when authenticated (so
  /// user-visible/grandfathered current plans can also be resolved via
  /// `?id=`), falling back to `/guest/plan/fetch` when unauthenticated.
  Future<List<XboardPlan>> getPlans({int? currentPlanId}) async {
    try {
      final endpoint = _token != null && _token!.isNotEmpty
          ? '/user/plan/fetch'
          : '/guest/plan/fetch';
      final response = await _execute(
        endpoint,
        (client, target) => client.get(target),
        retryable: true,
      );
      final plans = _asList(_responseData(response))
          .map(_asMap)
          .whereType<Map<String, dynamic>>()
          .map(XboardPlan.fromJson)
          .toList();
      if (_token != null &&
          _token!.isNotEmpty &&
          currentPlanId != null &&
          !plans.any((p) => p.id == currentPlanId)) {
        try {
          final currentRes = await _execute(
            '/user/plan/fetch',
            (client, target) =>
                client.get(target, queryParameters: {'id': currentPlanId}),
            retryable: true,
          );
          final currentData = _asMap(_responseData(currentRes));
          if (currentData != null) {
            plans.add(XboardPlan.fromJson(currentData));
          }
        } catch (_) {
          // Non-fatal: the user's legacy plan may no longer be fetchable.
        }
      }
      return plans;
    } catch (e) {
      throw _toApiException(e);
    }
  }

  /// The payment methods configured on the panel (e.g. Alipay, WeChat via
  /// EPay). Requires auth.
  Future<List<XboardPaymentMethod>> getPaymentMethods() async {
    try {
      final response = await _execute(
        '/user/order/getPaymentMethod',
        (client, target) => client.get(target),
        retryable: true,
      );
      return _asList(_responseData(response))
          .map(_asMap)
          .whereType<Map<String, dynamic>>()
          .map(XboardPaymentMethod.fromJson)
          .toList();
    } catch (e) {
      throw _toApiException(e);
    }
  }

  /// Creates a pending order and returns its `trade_no`. An optional
  /// [couponCode] is validated and applied by the panel at this step.
  Future<String> saveOrder({
    required int planId,
    required String period,
    String? couponCode,
  }) async {
    try {
      final response = await _execute(
        '/user/order/save',
        (client, target) => client.post(
          target,
          data: {
            'plan_id': planId,
            'period': period,
            if (couponCode != null && couponCode.isNotEmpty)
              'coupon_code': couponCode,
          },
        ),
      );
      final data = _responseData(response);
      if (data is String) return data;
      throw XboardApiException('Unexpected order response.');
    } catch (e) {
      if (e is XboardApiException) rethrow;
      throw _toApiException(e);
    }
  }

  /// Checks out an order against a payment method.
  ///
  /// Xboard returns:
  /// - `type: -1, data: true` when already settled via balance/coupon
  /// - `type: 0, data: "<qr payload>"` for native QR / wallet schemes
  /// - `type: 1, data: "https://..."` for redirect URLs
  Future<XboardCheckoutResult> checkoutOrder({
    required String tradeNo,
    required int method,
  }) async {
    try {
      final response = await _execute(
        '/user/order/checkout',
        (client, target) =>
            client.post(target, data: {'trade_no': tradeNo, 'method': method}),
      );
      final body = _asMap(response.data);
      final type = body != null ? _parseInt(body['type']) : null;
      final data = body != null ? body['data'] : null;
      if (type == -1 && data == true) {
        return const XboardCheckoutResult(type: -1, isPaid: true);
      }
      if ((type == 0 || type == 1) &&
          data is String &&
          data.trim().isNotEmpty) {
        return XboardCheckoutResult(type: type!, payload: data.trim());
      }
      return XboardCheckoutResult(type: type ?? -2);
    } catch (e) {
      throw _toApiException(e);
    }
  }

  /// The account's orders, newest first. Empty for an account that has never
  /// ordered — which is not an error.
  Future<List<XboardOrder>> getOrders() async {
    try {
      final response = await _execute(
        '/user/order/fetch',
        (client, target) => client.get(target),
        retryable: true,
      );
      return _asList(_responseData(response))
          .map(_asMap)
          .whereType<Map<String, dynamic>>()
          .map(XboardOrder.fromJson)
          .toList();
    } catch (e) {
      throw _toApiException(e);
    }
  }

  /// Cancels an unpaid order.
  Future<void> cancelOrder(String tradeNo) async {
    try {
      await _execute(
        '/user/order/cancel',
        (client, target) => client.post(target, data: {'trade_no': tradeNo}),
      );
    } catch (e) {
      throw _toApiException(e);
    }
  }

  /// Order status (V2Board/Xboard): 0 pending, 1 processing, 2 cancelled,
  /// 3 completed, 4 discounted. Returns -1 if it can't be read.
  Future<int> getOrderStatus(String tradeNo) async {
    try {
      final response = await _execute(
        '/user/order/check',
        (client, target) =>
            client.get(target, queryParameters: {'trade_no': tradeNo}),
        retryable: true,
      );
      return _parseInt(_responseData(response)) ?? -1;
    } catch (e) {
      throw _toApiException(e);
    }
  }

  Future<XboardCoupon> checkCoupon({
    required String code,
    required int planId,
    required String period,
  }) async {
    try {
      final response = await _execute(
        '/user/coupon/check',
        (client, target) => client.post(
          target,
          data: {'code': code, 'plan_id': planId, 'period': period},
        ),
        retryable: true,
      );
      final data = _asMap(_responseData(response));
      if (data == null) {
        throw XboardApiException('Unexpected server response.');
      }
      return XboardCoupon.fromJson(data);
    } catch (e) {
      throw _toApiException(e);
    }
  }

  Future<XboardGiftCardCheck> checkGiftCard(String code) async {
    try {
      final response = await _execute(
        '/user/gift-card/check',
        (client, target) => client.post(target, data: {'code': code}),
        retryable: true,
      );
      final data = _asMap(_responseData(response));
      if (data == null) {
        throw XboardApiException('Unexpected server response.');
      }
      return XboardGiftCardCheck.fromJson(data);
    } catch (e) {
      throw _toApiException(e);
    }
  }

  Future<String> redeemGiftCard(String code) async {
    try {
      final response = await _execute(
        '/user/gift-card/redeem',
        (client, target) => client.post(target, data: {'code': code}),
      );
      final data = _asMap(_responseData(response));
      final message = data != null ? _asString(data['message']) : null;
      if (message != null && message.isNotEmpty) {
        return message;
      }
      return 'Redeemed successfully';
    } catch (e) {
      throw _toApiException(e);
    }
  }

  Future<List<XboardGiftCardUsage>> getGiftCardHistory() async {
    try {
      final response = await _execute(
        '/user/gift-card/history',
        (client, target) => client.get(target),
        retryable: true,
      );
      return _asList(_responseData(response))
          .map(_asMap)
          .whereType<Map<String, dynamic>>()
          .map(XboardGiftCardUsage.fromJson)
          .toList();
    } catch (e) {
      throw _toApiException(e);
    }
  }

  Future<List<XboardActiveSession>> getActiveSessions() async {
    try {
      final response = await _execute(
        '/user/getActiveSession',
        (client, target) => client.get(target),
        retryable: true,
      );
      return _asList(_responseData(response))
          .map(_asMap)
          .whereType<Map<String, dynamic>>()
          .map(XboardActiveSession.fromJson)
          .toList();
    } catch (e) {
      throw _toApiException(e);
    }
  }

  Future<void> removeActiveSession(String sessionId) async {
    try {
      await _execute(
        '/user/removeActiveSession',
        (client, target) =>
            client.post(target, data: {'session_id': sessionId}),
      );
    } catch (e) {
      throw _toApiException(e);
    }
  }

  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      await _execute(
        '/user/changePassword',
        (client, target) => client.post(
          target,
          data: {'old_password': oldPassword, 'new_password': newPassword},
        ),
      );
    } catch (e) {
      throw _toApiException(e);
    }
  }

  Future<void> updateReminderPreferences({
    bool? remindExpire,
    bool? remindTraffic,
  }) async {
    try {
      await _execute(
        '/user/update',
        (client, target) => client.post(
          target,
          data: {
            if (remindExpire != null) 'remind_expire': remindExpire ? 1 : 0,
            if (remindTraffic != null) 'remind_traffic': remindTraffic ? 1 : 0,
          },
        ),
      );
    } catch (e) {
      throw _toApiException(e);
    }
  }

  Future<void> transferCommission(int amountFen) async {
    try {
      await _execute(
        '/user/transfer',
        (client, target) =>
            client.post(target, data: {'transfer_amount': amountFen}),
      );
    } catch (e) {
      throw _toApiException(e);
    }
  }

  Future<String> getQuickLoginUrl({String? redirect}) async {
    try {
      final response = await _execute(
        '/user/getQuickLoginUrl',
        (client, target) => client.post(
          target,
          data: {
            if (redirect != null && redirect.isNotEmpty) 'redirect': redirect,
          },
        ),
      );
      final data = _responseData(response);
      if (data is String && data.isNotEmpty) return data;
      throw XboardApiException('Quick login URL not available.');
    } catch (e) {
      if (e is XboardApiException) rethrow;
      throw _toApiException(e);
    }
  }

  Future<XboardAccountStat> getAccountStat() async {
    try {
      final response = await _execute(
        '/user/getStat',
        (client, target) => client.get(target),
        retryable: true,
      );
      final data = _responseData(response);
      if (data is List) return XboardAccountStat.fromList(data);
      return const XboardAccountStat(
        pendingOrders: 0,
        openTickets: 0,
        invitedUsers: 0,
      );
    } catch (e) {
      throw _toApiException(e);
    }
  }

  Future<List<XboardNotice>> getNotices({int current = 1}) async {
    try {
      final response = await _execute(
        '/user/notice/fetch',
        (client, target) =>
            client.get(target, queryParameters: {'current': current}),
        retryable: true,
      );
      return _asList(_responseData(response))
          .map(_asMap)
          .whereType<Map<String, dynamic>>()
          .map(XboardNotice.fromJson)
          .toList();
    } catch (e) {
      throw _toApiException(e);
    }
  }

  Future<List<XboardTicket>> getTickets() async {
    try {
      final response = await _execute(
        '/user/ticket/fetch',
        (client, target) => client.get(target),
        retryable: true,
      );
      return _asList(_responseData(response))
          .map(_asMap)
          .whereType<Map<String, dynamic>>()
          .map(XboardTicket.fromJson)
          .toList();
    } catch (e) {
      throw _toApiException(e);
    }
  }

  Future<XboardTicket> getTicketDetail(int id) async {
    try {
      final response = await _execute(
        '/user/ticket/fetch',
        (client, target) => client.get(target, queryParameters: {'id': id}),
        retryable: true,
      );
      final data = _asMap(_responseData(response));
      if (data == null) {
        throw XboardApiException('Unexpected server response.');
      }
      return XboardTicket.fromJson(data);
    } catch (e) {
      throw _toApiException(e);
    }
  }

  Future<void> createTicket({
    required String subject,
    required int level,
    required String message,
  }) async {
    try {
      await _execute(
        '/user/ticket/save',
        (client, target) => client.post(
          target,
          data: {'subject': subject, 'level': level, 'message': message},
        ),
      );
    } catch (e) {
      throw _toApiException(e);
    }
  }

  Future<void> replyTicket({required int id, required String message}) async {
    try {
      await _execute(
        '/user/ticket/reply',
        (client, target) =>
            client.post(target, data: {'id': id, 'message': message}),
      );
    } catch (e) {
      throw _toApiException(e);
    }
  }

  Future<void> closeTicket(int id) async {
    try {
      await _execute(
        '/user/ticket/close',
        (client, target) => client.post(target, data: {'id': id}),
      );
    } catch (e) {
      throw _toApiException(e);
    }
  }

  Future<List<XboardTrafficLog>> getTrafficLogs() async {
    try {
      final response = await _execute(
        '/user/stat/getTrafficLog',
        (client, target) => client.get(target),
        retryable: true,
      );
      return _asList(_responseData(response))
          .map(_asMap)
          .whereType<Map<String, dynamic>>()
          .map(XboardTrafficLog.fromJson)
          .toList();
    } catch (e) {
      throw _toApiException(e);
    }
  }

  Future<XboardInviteSummary> getInviteSummary() async {
    try {
      final response = await _execute(
        '/user/invite/fetch',
        (client, target) => client.get(target),
        retryable: true,
      );
      final data = _asMap(_responseData(response));
      if (data == null) {
        throw XboardApiException('Unexpected server response.');
      }
      return XboardInviteSummary.fromJson(data);
    } catch (e) {
      throw _toApiException(e);
    }
  }

  Future<void> createInviteCode() async {
    try {
      await _execute(
        '/user/invite/save',
        (client, target) => client.get(target),
      );
    } catch (e) {
      throw _toApiException(e);
    }
  }

  Future<List<XboardCommissionLog>> getInviteDetails({
    int current = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await _execute(
        '/user/invite/details',
        (client, target) => client.get(
          target,
          queryParameters: {'current': current, 'page_size': pageSize},
        ),
        retryable: true,
      );
      return _asList(_responseData(response))
          .map(_asMap)
          .whereType<Map<String, dynamic>>()
          .map(XboardCommissionLog.fromJson)
          .toList();
    } catch (e) {
      throw _toApiException(e);
    }
  }
}

final xboardApi = XboardApi();
