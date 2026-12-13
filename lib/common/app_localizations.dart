import 'package:flutter/material.dart';
import 'package:longyunvpn/l10n/l10n.dart';
import 'package:longyunvpn/l10n/l10n_en.dart';

AppLocalizations _currentAppLocalizations = AppLocalizationsEn();

/// Active [AppLocalizations] snapshot for non-widget services and actions.
AppLocalizations get currentAppLocalizations => _currentAppLocalizations;

/// Updates [currentAppLocalizations] whenever Flutter's localization delegate
/// loads a new [Locale].
class TrackingAppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const TrackingAppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      AppLocalizations.delegate.isSupported(locale);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    final loaded = await AppLocalizations.delegate.load(locale);
    _currentAppLocalizations = loaded;
    return loaded;
  }

  @override
  bool shouldReload(covariant TrackingAppLocalizationsDelegate old) => false;
}

const trackingAppLocalizationsDelegate = TrackingAppLocalizationsDelegate();

/// Compile-time type-safe replacement for legacy `Intl.message(dynamicKey)`
/// lookups across enum titles, tool descriptions, schemes, hotkeys & locales.
String localizedMessageByKey(AppLocalizations l, String key) {
  return switch (key) {
    'rule' => l.rule,
    'global' => l.global,
    'direct' => l.direct,
    'dashboard' => l.dashboard,
    'proxies' => l.proxies,
    'premium' => l.premium,
    'profile' => l.profile,
    'profiles' => l.profiles,
    'tools' => l.tools,
    'settings' => l.settings,
    'logs' => l.logs,
    'requests' => l.requests,
    'resources' => l.resources,
    'connections' => l.connections,
    'logsDesc' => l.logsDesc,
    'resourcesDesc' => l.resourcesDesc,
    'requestsDesc' => l.requestsDesc,
    'connectionsDesc' => l.connectionsDesc,
    'restoreStrategy_override' => l.restoreStrategy_override,
    'restoreStrategy_compatible' => l.restoreStrategy_compatible,
    'action_start' => l.action_start,
    'action_view' => l.action_view,
    'action_mode' => l.action_mode,
    'action_proxy' => l.action_proxy,
    'action_tun' => l.action_tun,
    'tonalSpotScheme' => l.tonalSpotScheme,
    'fidelityScheme' => l.fidelityScheme,
    'monochromeScheme' => l.monochromeScheme,
    'neutralScheme' => l.neutralScheme,
    'vibrantScheme' => l.vibrantScheme,
    'expressiveScheme' => l.expressiveScheme,
    'contentScheme' => l.contentScheme,
    'rainbowScheme' => l.rainbowScheme,
    'fruitSaladScheme' => l.fruitSaladScheme,
    'en' => l.en,
    'ja' => l.ja,
    'ko' => l.ko,
    'ru' => l.ru,
    'vi' => l.vi,
    'bn' => l.bn,
    'zh' || 'zh_CN' => l.zh_CN,
    'zh_TW' => l.zh_TW,
    'defaultText' => l.defaultText,
    'routeMode_bypassPrivate' => l.routeMode_bypassPrivate,
    'routeMode_config' => l.routeMode_config,
    'tab' => l.tab,
    'list' => l.list,
    'expand' => l.expand,
    'shrink' => l.shrink,
    'min' => l.min,
    _ => key,
  };
}
