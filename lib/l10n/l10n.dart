import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'l10n_bn.dart';
import 'l10n_en.dart';
import 'l10n_ja.dart';
import 'l10n_ko.dart';
import 'l10n_ru.dart';
import 'l10n_vi.dart';
import 'l10n_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/l10n.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('bn'),
    Locale('ja'),
    Locale('ko'),
    Locale('ru'),
    Locale('vi'),
    Locale('zh'),
    Locale('zh', 'CN'),
    Locale('zh', 'TW'),
  ];

  /// No description provided for @androidVpnTitle.
  ///
  /// In en, this message translates to:
  /// **'VPN privacy notice'**
  String get androidVpnTitle;

  /// No description provided for @androidTunnelNotice.
  ///
  /// In en, this message translates to:
  /// **'LongyunVPN uses Android’s VpnService to send selected apps’ traffic and destination addresses through an encrypted tunnel to your chosen VPN server. Excluded apps and direct routes use your regular network.\n\nWe temporarily use your IP address to enforce device limits and prevent abuse. We count uploaded and downloaded bytes toward your data allowance.\n\nTo show your connection location, we share your network or VPN IP address with ipwho.is during each IP check. You can disconnect at any time.'**
  String get androidTunnelNotice;

  /// No description provided for @declineVpn.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get declineVpn;

  /// No description provided for @allowVpn.
  ///
  /// In en, this message translates to:
  /// **'Allow VPN'**
  String get allowVpn;

  /// No description provided for @appListNotice.
  ///
  /// In en, this message translates to:
  /// **'To choose which apps use the VPN, LongyunVPN reads the apps with launcher icons on your device. The list is processed locally for routing.'**
  String get appListNotice;

  /// No description provided for @showApps.
  ///
  /// In en, this message translates to:
  /// **'Show apps'**
  String get showApps;

  /// No description provided for @probeNotice.
  ///
  /// In en, this message translates to:
  /// **'This test contacts ipify and Google DNS and STUN services. Depending on routing, they may see your regular IP address or your VPN exit address.'**
  String get probeNotice;

  /// No description provided for @rule.
  ///
  /// In en, this message translates to:
  /// **'Rule'**
  String get rule;

  /// No description provided for @global.
  ///
  /// In en, this message translates to:
  /// **'Global'**
  String get global;

  /// No description provided for @direct.
  ///
  /// In en, this message translates to:
  /// **'Direct'**
  String get direct;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @proxies.
  ///
  /// In en, this message translates to:
  /// **'Servers'**
  String get proxies;

  /// No description provided for @premium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get premium;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @profiles.
  ///
  /// In en, this message translates to:
  /// **'Profiles'**
  String get profiles;

  /// No description provided for @tools.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get tools;

  /// No description provided for @logs.
  ///
  /// In en, this message translates to:
  /// **'Logs'**
  String get logs;

  /// No description provided for @logsDesc.
  ///
  /// In en, this message translates to:
  /// **'Log capture records'**
  String get logsDesc;

  /// No description provided for @resources.
  ///
  /// In en, this message translates to:
  /// **'Resources'**
  String get resources;

  /// No description provided for @resourcesDesc.
  ///
  /// In en, this message translates to:
  /// **'External resource related info'**
  String get resourcesDesc;

  /// No description provided for @trafficUsage.
  ///
  /// In en, this message translates to:
  /// **'Traffic usage'**
  String get trafficUsage;

  /// No description provided for @networkSpeed.
  ///
  /// In en, this message translates to:
  /// **'Network speed'**
  String get networkSpeed;

  /// No description provided for @outboundMode.
  ///
  /// In en, this message translates to:
  /// **'Outbound mode'**
  String get outboundMode;

  /// No description provided for @networkDetection.
  ///
  /// In en, this message translates to:
  /// **'Network detection'**
  String get networkDetection;

  /// No description provided for @upload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get upload;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @nullProfileDesc.
  ///
  /// In en, this message translates to:
  /// **'No profile, Please add a profile'**
  String get nullProfileDesc;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @defaultText.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaultText;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @en.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get en;

  /// No description provided for @ja.
  ///
  /// In en, this message translates to:
  /// **'Japanese'**
  String get ja;

  /// No description provided for @ru.
  ///
  /// In en, this message translates to:
  /// **'Russian'**
  String get ru;

  /// No description provided for @zh_CN.
  ///
  /// In en, this message translates to:
  /// **'Simplified Chinese'**
  String get zh_CN;

  /// No description provided for @zh_TW.
  ///
  /// In en, this message translates to:
  /// **'Traditional Chinese'**
  String get zh_TW;

  /// No description provided for @ko.
  ///
  /// In en, this message translates to:
  /// **'Korean'**
  String get ko;

  /// No description provided for @vi.
  ///
  /// In en, this message translates to:
  /// **'Vietnamese'**
  String get vi;

  /// No description provided for @bn.
  ///
  /// In en, this message translates to:
  /// **'Bengali'**
  String get bn;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeDesc.
  ///
  /// In en, this message translates to:
  /// **'Set dark mode,adjust the color'**
  String get themeDesc;

  /// No description provided for @overrideConfig.
  ///
  /// In en, this message translates to:
  /// **'Override'**
  String get overrideConfig;

  /// No description provided for @allowLan.
  ///
  /// In en, this message translates to:
  /// **'Allow LAN'**
  String get allowLan;

  /// No description provided for @allowLanDesc.
  ///
  /// In en, this message translates to:
  /// **'Allow access proxy through the LAN'**
  String get allowLanDesc;

  /// No description provided for @tun.
  ///
  /// In en, this message translates to:
  /// **'TUN'**
  String get tun;

  /// No description provided for @tunDesc.
  ///
  /// In en, this message translates to:
  /// **'only effective in administrator mode'**
  String get tunDesc;

  /// No description provided for @minimizeOnExit.
  ///
  /// In en, this message translates to:
  /// **'Minimize on exit'**
  String get minimizeOnExit;

  /// No description provided for @minimizeOnExitDesc.
  ///
  /// In en, this message translates to:
  /// **'Modify the default system exit event'**
  String get minimizeOnExitDesc;

  /// No description provided for @autoLaunch.
  ///
  /// In en, this message translates to:
  /// **'Auto launch'**
  String get autoLaunch;

  /// No description provided for @autoLaunchDesc.
  ///
  /// In en, this message translates to:
  /// **'Follow the system self startup'**
  String get autoLaunchDesc;

  /// No description provided for @silentLaunch.
  ///
  /// In en, this message translates to:
  /// **'Silent Launch'**
  String get silentLaunch;

  /// No description provided for @silentLaunchDesc.
  ///
  /// In en, this message translates to:
  /// **'Start in the background'**
  String get silentLaunchDesc;

  /// No description provided for @autoRun.
  ///
  /// In en, this message translates to:
  /// **'Auto Run'**
  String get autoRun;

  /// No description provided for @autoRunDesc.
  ///
  /// In en, this message translates to:
  /// **'Automatically connect when the application opens'**
  String get autoRunDesc;

  /// No description provided for @logcat.
  ///
  /// In en, this message translates to:
  /// **'Logcat'**
  String get logcat;

  /// No description provided for @logcatDesc.
  ///
  /// In en, this message translates to:
  /// **'Disabling will hide the log entry'**
  String get logcatDesc;

  /// No description provided for @autoCheckUpdate.
  ///
  /// In en, this message translates to:
  /// **'Auto check updates'**
  String get autoCheckUpdate;

  /// No description provided for @autoCheckUpdateDesc.
  ///
  /// In en, this message translates to:
  /// **'Auto check for updates when the app starts'**
  String get autoCheckUpdateDesc;

  /// No description provided for @accessControl.
  ///
  /// In en, this message translates to:
  /// **'Access Control'**
  String get accessControl;

  /// No description provided for @accessControlDesc.
  ///
  /// In en, this message translates to:
  /// **'Configure application access proxy'**
  String get accessControlDesc;

  /// No description provided for @application.
  ///
  /// In en, this message translates to:
  /// **'Application'**
  String get application;

  /// No description provided for @applicationDesc.
  ///
  /// In en, this message translates to:
  /// **'Modify application related settings'**
  String get applicationDesc;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @seconds.
  ///
  /// In en, this message translates to:
  /// **'Seconds'**
  String get seconds;

  /// No description provided for @qrcode.
  ///
  /// In en, this message translates to:
  /// **'QR code'**
  String get qrcode;

  /// No description provided for @qrcodeDesc.
  ///
  /// In en, this message translates to:
  /// **'Scan QR code to obtain profile'**
  String get qrcodeDesc;

  /// No description provided for @url.
  ///
  /// In en, this message translates to:
  /// **'URL'**
  String get url;

  /// No description provided for @urlDesc.
  ///
  /// In en, this message translates to:
  /// **'Obtain profile through URL'**
  String get urlDesc;

  /// No description provided for @file.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get file;

  /// No description provided for @fileDesc.
  ///
  /// In en, this message translates to:
  /// **'Directly upload profile'**
  String get fileDesc;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @profileNameNullValidationDesc.
  ///
  /// In en, this message translates to:
  /// **'Please input the profile name'**
  String get profileNameNullValidationDesc;

  /// No description provided for @profileUrlNullValidationDesc.
  ///
  /// In en, this message translates to:
  /// **'Please input the profile URL'**
  String get profileUrlNullValidationDesc;

  /// No description provided for @profileUrlInvalidValidationDesc.
  ///
  /// In en, this message translates to:
  /// **'Please input a valid profile URL'**
  String get profileUrlInvalidValidationDesc;

  /// No description provided for @autoUpdate.
  ///
  /// In en, this message translates to:
  /// **'Auto update'**
  String get autoUpdate;

  /// No description provided for @autoUpdateInterval.
  ///
  /// In en, this message translates to:
  /// **'Auto update interval (minutes)'**
  String get autoUpdateInterval;

  /// No description provided for @profileAutoUpdateIntervalNullValidationDesc.
  ///
  /// In en, this message translates to:
  /// **'Please enter the auto update interval time'**
  String get profileAutoUpdateIntervalNullValidationDesc;

  /// No description provided for @profileAutoUpdateIntervalInvalidValidationDesc.
  ///
  /// In en, this message translates to:
  /// **'Please input a valid interval time format'**
  String get profileAutoUpdateIntervalInvalidValidationDesc;

  /// No description provided for @themeMode.
  ///
  /// In en, this message translates to:
  /// **'Theme mode'**
  String get themeMode;

  /// No description provided for @themeColor.
  ///
  /// In en, this message translates to:
  /// **'Theme color'**
  String get themeColor;

  /// No description provided for @preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get preview;

  /// No description provided for @auto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get auto;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @importFromURL.
  ///
  /// In en, this message translates to:
  /// **'Import from URL'**
  String get importFromURL;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @doYouWantToPass.
  ///
  /// In en, this message translates to:
  /// **'Do you want to pass'**
  String get doYouWantToPass;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @pleaseUploadValidQrcode.
  ///
  /// In en, this message translates to:
  /// **'Please upload a valid QR code'**
  String get pleaseUploadValidQrcode;

  /// No description provided for @blacklistMode.
  ///
  /// In en, this message translates to:
  /// **'Blacklist mode'**
  String get blacklistMode;

  /// No description provided for @whitelistMode.
  ///
  /// In en, this message translates to:
  /// **'Whitelist mode'**
  String get whitelistMode;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// No description provided for @cancelSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Cancel select all'**
  String get cancelSelectAll;

  /// No description provided for @appAccessControl.
  ///
  /// In en, this message translates to:
  /// **'App access control'**
  String get appAccessControl;

  /// No description provided for @accessControlAllowDesc.
  ///
  /// In en, this message translates to:
  /// **'Only allow selected app to enter VPN'**
  String get accessControlAllowDesc;

  /// No description provided for @accessControlNotAllowDesc.
  ///
  /// In en, this message translates to:
  /// **'The selected application will be excluded from VPN'**
  String get accessControlNotAllowDesc;

  /// No description provided for @selected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get selected;

  /// No description provided for @proxyPort.
  ///
  /// In en, this message translates to:
  /// **'Proxy Port'**
  String get proxyPort;

  /// No description provided for @port.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get port;

  /// No description provided for @logLevel.
  ///
  /// In en, this message translates to:
  /// **'LogLevel'**
  String get logLevel;

  /// No description provided for @show.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get show;

  /// No description provided for @hide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get hide;

  /// No description provided for @exit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exit;

  /// No description provided for @systemProxy.
  ///
  /// In en, this message translates to:
  /// **'System proxy'**
  String get systemProxy;

  /// No description provided for @project.
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get project;

  /// No description provided for @core.
  ///
  /// In en, this message translates to:
  /// **'Core'**
  String get core;

  /// No description provided for @tabAnimation.
  ///
  /// In en, this message translates to:
  /// **'Tab animation'**
  String get tabAnimation;

  /// No description provided for @desc.
  ///
  /// In en, this message translates to:
  /// **'LongyunVPN provides fast, secure, and reliable VPN services to protect your online privacy and enhance your internet experience. With optimized servers and modern security technology, we help users connect safely and access the internet freely from anywhere.\n\nOur goal is to deliver a simple, stable, and trusted VPN solution with continuous improvements for a better online experience.'**
  String get desc;

  /// No description provided for @startVpn.
  ///
  /// In en, this message translates to:
  /// **'Starting VPN...'**
  String get startVpn;

  /// No description provided for @stopVpn.
  ///
  /// In en, this message translates to:
  /// **'Stopping VPN...'**
  String get stopVpn;

  /// No description provided for @compatible.
  ///
  /// In en, this message translates to:
  /// **'Compatibility mode'**
  String get compatible;

  /// No description provided for @notSelectedTip.
  ///
  /// In en, this message translates to:
  /// **'The current proxy group cannot be selected.'**
  String get notSelectedTip;

  /// No description provided for @tip.
  ///
  /// In en, this message translates to:
  /// **'Tip'**
  String get tip;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @backup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backup;

  /// No description provided for @backupSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup success'**
  String get backupSuccess;

  /// No description provided for @noInfo.
  ///
  /// In en, this message translates to:
  /// **'No info'**
  String get noInfo;

  /// No description provided for @pleaseBindWebDAV.
  ///
  /// In en, this message translates to:
  /// **'Please bind WebDAV'**
  String get pleaseBindWebDAV;

  /// No description provided for @bind.
  ///
  /// In en, this message translates to:
  /// **'Bind'**
  String get bind;

  /// No description provided for @connectivity.
  ///
  /// In en, this message translates to:
  /// **'Connectivity：'**
  String get connectivity;

  /// No description provided for @webDAVConfiguration.
  ///
  /// In en, this message translates to:
  /// **'WebDAV configuration'**
  String get webDAVConfiguration;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @addressHelp.
  ///
  /// In en, this message translates to:
  /// **'WebDAV server address'**
  String get addressHelp;

  /// No description provided for @addressTip.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid WebDAV address'**
  String get addressTip;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @checkUpdate.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get checkUpdate;

  /// No description provided for @rateUs.
  ///
  /// In en, this message translates to:
  /// **'Rate us'**
  String get rateUs;

  /// No description provided for @googlePlayUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open Google Play. Please try again.'**
  String get googlePlayUnavailable;

  /// No description provided for @discoverNewVersion.
  ///
  /// In en, this message translates to:
  /// **'Discover the new version'**
  String get discoverNewVersion;

  /// No description provided for @checkUpdateError.
  ///
  /// In en, this message translates to:
  /// **'The current application is already the latest version'**
  String get checkUpdateError;

  /// No description provided for @checkUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not check for updates'**
  String get checkUpdateFailed;

  /// No description provided for @pruneCacheDone.
  ///
  /// In en, this message translates to:
  /// **'Cache pruned'**
  String get pruneCacheDone;

  /// No description provided for @logsTestDone.
  ///
  /// In en, this message translates to:
  /// **'Test logs added'**
  String get logsTestDone;

  /// No description provided for @goDownload.
  ///
  /// In en, this message translates to:
  /// **'Go to download'**
  String get goDownload;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @allowBypass.
  ///
  /// In en, this message translates to:
  /// **'Allow applications to bypass VPN'**
  String get allowBypass;

  /// No description provided for @allowBypassDesc.
  ///
  /// In en, this message translates to:
  /// **'Some apps can bypass VPN when turned on'**
  String get allowBypassDesc;

  /// No description provided for @externalController.
  ///
  /// In en, this message translates to:
  /// **'ExternalController'**
  String get externalController;

  /// No description provided for @externalControllerDesc.
  ///
  /// In en, this message translates to:
  /// **'Once enabled, the Clash kernel can be controlled on port 9090'**
  String get externalControllerDesc;

  /// No description provided for @ipv6Desc.
  ///
  /// In en, this message translates to:
  /// **'When turned on it will be able to receive IPv6 traffic'**
  String get ipv6Desc;

  /// No description provided for @app.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get app;

  /// No description provided for @general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// No description provided for @systemProxyDesc.
  ///
  /// In en, this message translates to:
  /// **'Attach HTTP proxy to VpnService'**
  String get systemProxyDesc;

  /// No description provided for @unifiedDelay.
  ///
  /// In en, this message translates to:
  /// **'Unified delay'**
  String get unifiedDelay;

  /// No description provided for @unifiedDelayDesc.
  ///
  /// In en, this message translates to:
  /// **'Remove extra delays such as handshaking'**
  String get unifiedDelayDesc;

  /// No description provided for @tcpConcurrent.
  ///
  /// In en, this message translates to:
  /// **'TCP concurrent'**
  String get tcpConcurrent;

  /// No description provided for @tcpConcurrentDesc.
  ///
  /// In en, this message translates to:
  /// **'Enabling it will allow TCP concurrency'**
  String get tcpConcurrentDesc;

  /// No description provided for @geodataLoader.
  ///
  /// In en, this message translates to:
  /// **'Geo Low Memory Mode'**
  String get geodataLoader;

  /// No description provided for @geodataLoaderDesc.
  ///
  /// In en, this message translates to:
  /// **'Enabling will use the Geo low memory loader'**
  String get geodataLoaderDesc;

  /// No description provided for @requests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get requests;

  /// No description provided for @requestsDesc.
  ///
  /// In en, this message translates to:
  /// **'View recently request records'**
  String get requestsDesc;

  /// No description provided for @findProcessMode.
  ///
  /// In en, this message translates to:
  /// **'Find process'**
  String get findProcessMode;

  /// No description provided for @init.
  ///
  /// In en, this message translates to:
  /// **'Init'**
  String get init;

  /// No description provided for @infiniteTime.
  ///
  /// In en, this message translates to:
  /// **'Long term effective'**
  String get infiniteTime;

  /// No description provided for @connections.
  ///
  /// In en, this message translates to:
  /// **'Connections'**
  String get connections;

  /// No description provided for @connectionsDesc.
  ///
  /// In en, this message translates to:
  /// **'View current connections data'**
  String get connectionsDesc;

  /// No description provided for @intranetIP.
  ///
  /// In en, this message translates to:
  /// **'Intranet IP'**
  String get intranetIP;

  /// No description provided for @view.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get view;

  /// No description provided for @cut.
  ///
  /// In en, this message translates to:
  /// **'Cut'**
  String get cut;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @paste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get paste;

  /// No description provided for @testUrl.
  ///
  /// In en, this message translates to:
  /// **'Test url'**
  String get testUrl;

  /// No description provided for @sync.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get sync;

  /// No description provided for @exclude.
  ///
  /// In en, this message translates to:
  /// **'Hidden from recent tasks'**
  String get exclude;

  /// No description provided for @excludeDesc.
  ///
  /// In en, this message translates to:
  /// **'When the app is in the background, the app is hidden from the recent task'**
  String get excludeDesc;

  /// No description provided for @expand.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get expand;

  /// No description provided for @shrink.
  ///
  /// In en, this message translates to:
  /// **'Shrink'**
  String get shrink;

  /// No description provided for @min.
  ///
  /// In en, this message translates to:
  /// **'Min'**
  String get min;

  /// No description provided for @tab.
  ///
  /// In en, this message translates to:
  /// **'Tab'**
  String get tab;

  /// No description provided for @list.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get list;

  /// No description provided for @delay.
  ///
  /// In en, this message translates to:
  /// **'Delay'**
  String get delay;

  /// No description provided for @style.
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get style;

  /// No description provided for @size.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get size;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// No description provided for @columns.
  ///
  /// In en, this message translates to:
  /// **'Columns'**
  String get columns;

  /// No description provided for @proxyGroup.
  ///
  /// In en, this message translates to:
  /// **'Proxy group'**
  String get proxyGroup;

  /// No description provided for @go.
  ///
  /// In en, this message translates to:
  /// **'Go'**
  String get go;

  /// No description provided for @externalLink.
  ///
  /// In en, this message translates to:
  /// **'External link'**
  String get externalLink;

  /// No description provided for @otherContributors.
  ///
  /// In en, this message translates to:
  /// **'Other contributors'**
  String get otherContributors;

  /// No description provided for @autoCloseConnections.
  ///
  /// In en, this message translates to:
  /// **'Auto close connections'**
  String get autoCloseConnections;

  /// No description provided for @autoCloseConnectionsDesc.
  ///
  /// In en, this message translates to:
  /// **'Auto close connections after change node'**
  String get autoCloseConnectionsDesc;

  /// No description provided for @onlyStatisticsProxy.
  ///
  /// In en, this message translates to:
  /// **'Only statistics proxy'**
  String get onlyStatisticsProxy;

  /// No description provided for @onlyStatisticsProxyDesc.
  ///
  /// In en, this message translates to:
  /// **'When turned on, only statistics proxy traffic'**
  String get onlyStatisticsProxyDesc;

  /// No description provided for @pureBlackMode.
  ///
  /// In en, this message translates to:
  /// **'Pure black mode'**
  String get pureBlackMode;

  /// No description provided for @keepAliveIntervalDesc.
  ///
  /// In en, this message translates to:
  /// **'Tcp keep alive interval'**
  String get keepAliveIntervalDesc;

  /// No description provided for @entries.
  ///
  /// In en, this message translates to:
  /// **' entries'**
  String get entries;

  /// No description provided for @local.
  ///
  /// In en, this message translates to:
  /// **'Local'**
  String get local;

  /// No description provided for @remote.
  ///
  /// In en, this message translates to:
  /// **'Remote'**
  String get remote;

  /// No description provided for @remoteBackupDesc.
  ///
  /// In en, this message translates to:
  /// **'Backup local data to WebDAV'**
  String get remoteBackupDesc;

  /// No description provided for @localBackupDesc.
  ///
  /// In en, this message translates to:
  /// **'Backup local data to local'**
  String get localBackupDesc;

  /// No description provided for @mode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get mode;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @source.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get source;

  /// No description provided for @action.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get action;

  /// No description provided for @intelligentSelected.
  ///
  /// In en, this message translates to:
  /// **'Intelligent selection'**
  String get intelligentSelected;

  /// No description provided for @clipboardImport.
  ///
  /// In en, this message translates to:
  /// **'Clipboard import'**
  String get clipboardImport;

  /// No description provided for @clipboardExport.
  ///
  /// In en, this message translates to:
  /// **'Export clipboard'**
  String get clipboardExport;

  /// No description provided for @layout.
  ///
  /// In en, this message translates to:
  /// **'Layout'**
  String get layout;

  /// No description provided for @tight.
  ///
  /// In en, this message translates to:
  /// **'Tight'**
  String get tight;

  /// No description provided for @standard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get standard;

  /// No description provided for @loose.
  ///
  /// In en, this message translates to:
  /// **'Loose'**
  String get loose;

  /// No description provided for @profilesSort.
  ///
  /// In en, this message translates to:
  /// **'Profiles sort'**
  String get profilesSort;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @dnsDesc.
  ///
  /// In en, this message translates to:
  /// **'Update DNS related settings'**
  String get dnsDesc;

  /// No description provided for @key.
  ///
  /// In en, this message translates to:
  /// **'Key'**
  String get key;

  /// No description provided for @value.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get value;

  /// No description provided for @hostsDesc.
  ///
  /// In en, this message translates to:
  /// **'Add Hosts'**
  String get hostsDesc;

  /// No description provided for @vpnTip.
  ///
  /// In en, this message translates to:
  /// **'Changes take effect after restarting the VPN'**
  String get vpnTip;

  /// No description provided for @vpnEnableDesc.
  ///
  /// In en, this message translates to:
  /// **'Auto routes all system traffic through VpnService'**
  String get vpnEnableDesc;

  /// No description provided for @options.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get options;

  /// No description provided for @loopback.
  ///
  /// In en, this message translates to:
  /// **'Loopback unlock tool'**
  String get loopback;

  /// No description provided for @loopbackDesc.
  ///
  /// In en, this message translates to:
  /// **'Used for UWP loopback unlocking'**
  String get loopbackDesc;

  /// No description provided for @providers.
  ///
  /// In en, this message translates to:
  /// **'Providers'**
  String get providers;

  /// No description provided for @proxyProviders.
  ///
  /// In en, this message translates to:
  /// **'Proxy providers'**
  String get proxyProviders;

  /// No description provided for @ruleProviders.
  ///
  /// In en, this message translates to:
  /// **'Rule providers'**
  String get ruleProviders;

  /// No description provided for @overrideDns.
  ///
  /// In en, this message translates to:
  /// **'Override Dns'**
  String get overrideDns;

  /// No description provided for @overrideDnsDesc.
  ///
  /// In en, this message translates to:
  /// **'Override profile DNS settings with the options below'**
  String get overrideDnsDesc;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @statusDesc.
  ///
  /// In en, this message translates to:
  /// **'System DNS will be used when turned off'**
  String get statusDesc;

  /// No description provided for @preferH3Desc.
  ///
  /// In en, this message translates to:
  /// **'Prioritize the use of DOH\'s http/3'**
  String get preferH3Desc;

  /// No description provided for @respectRules.
  ///
  /// In en, this message translates to:
  /// **'Respect rules'**
  String get respectRules;

  /// No description provided for @respectRulesDesc.
  ///
  /// In en, this message translates to:
  /// **'DNS connection following rules, need to configure proxy-server-nameserver'**
  String get respectRulesDesc;

  /// No description provided for @dnsMode.
  ///
  /// In en, this message translates to:
  /// **'DNS mode'**
  String get dnsMode;

  /// No description provided for @fakeipRange.
  ///
  /// In en, this message translates to:
  /// **'Fakeip range'**
  String get fakeipRange;

  /// No description provided for @fakeipFilter.
  ///
  /// In en, this message translates to:
  /// **'Fakeip filter'**
  String get fakeipFilter;

  /// No description provided for @defaultNameserver.
  ///
  /// In en, this message translates to:
  /// **'Default nameserver'**
  String get defaultNameserver;

  /// No description provided for @defaultNameserverDesc.
  ///
  /// In en, this message translates to:
  /// **'For resolving DNS server'**
  String get defaultNameserverDesc;

  /// No description provided for @nameserver.
  ///
  /// In en, this message translates to:
  /// **'Nameserver'**
  String get nameserver;

  /// No description provided for @nameserverDesc.
  ///
  /// In en, this message translates to:
  /// **'For resolving domain'**
  String get nameserverDesc;

  /// No description provided for @useHosts.
  ///
  /// In en, this message translates to:
  /// **'Use hosts'**
  String get useHosts;

  /// No description provided for @useSystemHosts.
  ///
  /// In en, this message translates to:
  /// **'Use system hosts'**
  String get useSystemHosts;

  /// No description provided for @nameserverPolicy.
  ///
  /// In en, this message translates to:
  /// **'Nameserver policy'**
  String get nameserverPolicy;

  /// No description provided for @nameserverPolicyDesc.
  ///
  /// In en, this message translates to:
  /// **'Specify the corresponding nameserver policy'**
  String get nameserverPolicyDesc;

  /// No description provided for @proxyNameserver.
  ///
  /// In en, this message translates to:
  /// **'Proxy nameserver'**
  String get proxyNameserver;

  /// No description provided for @proxyNameserverDesc.
  ///
  /// In en, this message translates to:
  /// **'Domain for resolving proxy nodes'**
  String get proxyNameserverDesc;

  /// No description provided for @fallback.
  ///
  /// In en, this message translates to:
  /// **'Fallback'**
  String get fallback;

  /// No description provided for @fallbackDesc.
  ///
  /// In en, this message translates to:
  /// **'Generally use offshore DNS'**
  String get fallbackDesc;

  /// No description provided for @fallbackFilter.
  ///
  /// In en, this message translates to:
  /// **'Fallback filter'**
  String get fallbackFilter;

  /// No description provided for @geoipCode.
  ///
  /// In en, this message translates to:
  /// **'Geoip code'**
  String get geoipCode;

  /// No description provided for @ipcidr.
  ///
  /// In en, this message translates to:
  /// **'Ipcidr'**
  String get ipcidr;

  /// No description provided for @domain.
  ///
  /// In en, this message translates to:
  /// **'Domain'**
  String get domain;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @action_view.
  ///
  /// In en, this message translates to:
  /// **'Show/Hide'**
  String get action_view;

  /// No description provided for @action_start.
  ///
  /// In en, this message translates to:
  /// **'Start/Stop'**
  String get action_start;

  /// No description provided for @action_mode.
  ///
  /// In en, this message translates to:
  /// **'Switch mode'**
  String get action_mode;

  /// No description provided for @action_proxy.
  ///
  /// In en, this message translates to:
  /// **'System proxy'**
  String get action_proxy;

  /// No description provided for @action_tun.
  ///
  /// In en, this message translates to:
  /// **'TUN'**
  String get action_tun;

  /// No description provided for @disclaimer.
  ///
  /// In en, this message translates to:
  /// **'Disclaimer'**
  String get disclaimer;

  /// No description provided for @disclaimerDesc.
  ///
  /// In en, this message translates to:
  /// **'LongyunVPN is a VPN service designed to provide secure, private, and reliable internet access for users. This service is intended for legitimate purposes, including privacy protection, secure browsing, and improving online connectivity.\n\nUsers are responsible for complying with the laws and regulations of their own country or region while using LongyunVPN. LongyunVPN does not encourage or support any illegal activities, misuse, or violation of applicable laws.\n\nLongyunVPN is not responsible for any misuse of the service by users or any consequences resulting from activities performed through the VPN connection. By using this service, users agree to follow the terms of service and use the VPN responsibly.'**
  String get disclaimerDesc;

  /// No description provided for @agree.
  ///
  /// In en, this message translates to:
  /// **'Agree'**
  String get agree;

  /// No description provided for @hotkeyManagement.
  ///
  /// In en, this message translates to:
  /// **'Hotkey Management'**
  String get hotkeyManagement;

  /// No description provided for @hotkeyManagementDesc.
  ///
  /// In en, this message translates to:
  /// **'Use keyboard to control applications'**
  String get hotkeyManagementDesc;

  /// No description provided for @pressKeyboard.
  ///
  /// In en, this message translates to:
  /// **'Please press the keyboard.'**
  String get pressKeyboard;

  /// No description provided for @inputCorrectHotkey.
  ///
  /// In en, this message translates to:
  /// **'Please enter the correct hotkey'**
  String get inputCorrectHotkey;

  /// No description provided for @hotkeyConflict.
  ///
  /// In en, this message translates to:
  /// **'Hotkey conflict'**
  String get hotkeyConflict;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @noHotKey.
  ///
  /// In en, this message translates to:
  /// **'No HotKey'**
  String get noHotKey;

  /// No description provided for @noNetwork.
  ///
  /// In en, this message translates to:
  /// **'No network'**
  String get noNetwork;

  /// No description provided for @ipv6InboundDesc.
  ///
  /// In en, this message translates to:
  /// **'Allow IPv6 inbound'**
  String get ipv6InboundDesc;

  /// No description provided for @exportLogs.
  ///
  /// In en, this message translates to:
  /// **'Export logs'**
  String get exportLogs;

  /// No description provided for @copyEffectiveConfig.
  ///
  /// In en, this message translates to:
  /// **'Copy effective config'**
  String get copyEffectiveConfig;

  /// No description provided for @exportEffectiveConfig.
  ///
  /// In en, this message translates to:
  /// **'Export effective config'**
  String get exportEffectiveConfig;

  /// No description provided for @exportCrashLog.
  ///
  /// In en, this message translates to:
  /// **'Export crash log'**
  String get exportCrashLog;

  /// No description provided for @noCrashLog.
  ///
  /// In en, this message translates to:
  /// **'No crash log yet'**
  String get noCrashLog;

  /// No description provided for @exportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Export Success'**
  String get exportSuccess;

  /// No description provided for @iconStyle.
  ///
  /// In en, this message translates to:
  /// **'Icon style'**
  String get iconStyle;

  /// No description provided for @onlyIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get onlyIcon;

  /// No description provided for @stackMode.
  ///
  /// In en, this message translates to:
  /// **'Stack mode'**
  String get stackMode;

  /// No description provided for @network.
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get network;

  /// No description provided for @networkDesc.
  ///
  /// In en, this message translates to:
  /// **'Modify network-related settings'**
  String get networkDesc;

  /// No description provided for @bypassDomain.
  ///
  /// In en, this message translates to:
  /// **'Bypass domain'**
  String get bypassDomain;

  /// No description provided for @bypassDomainDesc.
  ///
  /// In en, this message translates to:
  /// **'Only takes effect when the system proxy is enabled'**
  String get bypassDomainDesc;

  /// No description provided for @resetTip.
  ///
  /// In en, this message translates to:
  /// **'Make sure to reset'**
  String get resetTip;

  /// No description provided for @icon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get icon;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get noData;

  /// No description provided for @fontFamily.
  ///
  /// In en, this message translates to:
  /// **'FontFamily'**
  String get fontFamily;

  /// No description provided for @toggle.
  ///
  /// In en, this message translates to:
  /// **'Toggle'**
  String get toggle;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @routeMode.
  ///
  /// In en, this message translates to:
  /// **'Route mode'**
  String get routeMode;

  /// No description provided for @routeMode_bypassPrivate.
  ///
  /// In en, this message translates to:
  /// **'Bypass private route address'**
  String get routeMode_bypassPrivate;

  /// No description provided for @routeMode_config.
  ///
  /// In en, this message translates to:
  /// **'Use config'**
  String get routeMode_config;

  /// No description provided for @routeAddress.
  ///
  /// In en, this message translates to:
  /// **'Route address'**
  String get routeAddress;

  /// No description provided for @routeAddressDesc.
  ///
  /// In en, this message translates to:
  /// **'Config listen route address'**
  String get routeAddressDesc;

  /// No description provided for @pleaseInputAdminPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter the admin password'**
  String get pleaseInputAdminPassword;

  /// No description provided for @copyEnvVar.
  ///
  /// In en, this message translates to:
  /// **'Copying environment variables'**
  String get copyEnvVar;

  /// No description provided for @memoryInfo.
  ///
  /// In en, this message translates to:
  /// **'Memory info'**
  String get memoryInfo;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @fileIsUpdate.
  ///
  /// In en, this message translates to:
  /// **'The file has been modified. Do you want to save the changes?'**
  String get fileIsUpdate;

  /// No description provided for @profileHasUpdate.
  ///
  /// In en, this message translates to:
  /// **'The profile has been modified. Do you want to disable auto update?'**
  String get profileHasUpdate;

  /// No description provided for @hasCacheChange.
  ///
  /// In en, this message translates to:
  /// **'Do you want to cache the changes?'**
  String get hasCacheChange;

  /// No description provided for @copySuccess.
  ///
  /// In en, this message translates to:
  /// **'Copy success'**
  String get copySuccess;

  /// No description provided for @copyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get copyLink;

  /// No description provided for @exportFile.
  ///
  /// In en, this message translates to:
  /// **'Export file'**
  String get exportFile;

  /// No description provided for @cacheCorrupt.
  ///
  /// In en, this message translates to:
  /// **'The cache is corrupt. Do you want to clear it?'**
  String get cacheCorrupt;

  /// No description provided for @detectionTip.
  ///
  /// In en, this message translates to:
  /// **'Relying on third-party api is for reference only'**
  String get detectionTip;

  /// No description provided for @listen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get listen;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'undo'**
  String get undo;

  /// No description provided for @redo.
  ///
  /// In en, this message translates to:
  /// **'redo'**
  String get redo;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'none'**
  String get none;

  /// No description provided for @basicConfig.
  ///
  /// In en, this message translates to:
  /// **'Basic configuration'**
  String get basicConfig;

  /// No description provided for @basicConfigDesc.
  ///
  /// In en, this message translates to:
  /// **'Modify the basic configuration globally'**
  String get basicConfigDesc;

  /// No description provided for @advancedConfig.
  ///
  /// In en, this message translates to:
  /// **'Advanced configuration'**
  String get advancedConfig;

  /// No description provided for @advancedConfigDesc.
  ///
  /// In en, this message translates to:
  /// **'Provide diverse configuration options'**
  String get advancedConfigDesc;

  /// No description provided for @selectedCountTitle.
  ///
  /// In en, this message translates to:
  /// **'{count} items have been selected'**
  String selectedCountTitle(Object count);

  /// No description provided for @addRule.
  ///
  /// In en, this message translates to:
  /// **'Add rule'**
  String get addRule;

  /// No description provided for @ruleName.
  ///
  /// In en, this message translates to:
  /// **'Rule name'**
  String get ruleName;

  /// No description provided for @content.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get content;

  /// No description provided for @subRule.
  ///
  /// In en, this message translates to:
  /// **'Sub rule'**
  String get subRule;

  /// No description provided for @ruleTarget.
  ///
  /// In en, this message translates to:
  /// **'Rule target'**
  String get ruleTarget;

  /// No description provided for @sourceIp.
  ///
  /// In en, this message translates to:
  /// **'Source IP'**
  String get sourceIp;

  /// No description provided for @noResolve.
  ///
  /// In en, this message translates to:
  /// **'No resolve IP'**
  String get noResolve;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Do you want to save the changes?'**
  String get saveChanges;

  /// No description provided for @findProcessModeDesc.
  ///
  /// In en, this message translates to:
  /// **'There is a certain performance loss after opening'**
  String get findProcessModeDesc;

  /// No description provided for @tabAnimationDesc.
  ///
  /// In en, this message translates to:
  /// **'Effective only in mobile view'**
  String get tabAnimationDesc;

  /// No description provided for @colorSchemes.
  ///
  /// In en, this message translates to:
  /// **'Color schemes'**
  String get colorSchemes;

  /// No description provided for @palette.
  ///
  /// In en, this message translates to:
  /// **'Palette'**
  String get palette;

  /// No description provided for @tonalSpotScheme.
  ///
  /// In en, this message translates to:
  /// **'TonalSpot'**
  String get tonalSpotScheme;

  /// No description provided for @fidelityScheme.
  ///
  /// In en, this message translates to:
  /// **'Fidelity'**
  String get fidelityScheme;

  /// No description provided for @monochromeScheme.
  ///
  /// In en, this message translates to:
  /// **'Monochrome'**
  String get monochromeScheme;

  /// No description provided for @neutralScheme.
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get neutralScheme;

  /// No description provided for @vibrantScheme.
  ///
  /// In en, this message translates to:
  /// **'Vibrant'**
  String get vibrantScheme;

  /// No description provided for @expressiveScheme.
  ///
  /// In en, this message translates to:
  /// **'Expressive'**
  String get expressiveScheme;

  /// No description provided for @contentScheme.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get contentScheme;

  /// No description provided for @rainbowScheme.
  ///
  /// In en, this message translates to:
  /// **'Rainbow'**
  String get rainbowScheme;

  /// No description provided for @fruitSaladScheme.
  ///
  /// In en, this message translates to:
  /// **'FruitSalad'**
  String get fruitSaladScheme;

  /// No description provided for @developerMode.
  ///
  /// In en, this message translates to:
  /// **'Developer mode'**
  String get developerMode;

  /// No description provided for @developerModeEnableTip.
  ///
  /// In en, this message translates to:
  /// **'Developer mode is enabled.'**
  String get developerModeEnableTip;

  /// No description provided for @messageTest.
  ///
  /// In en, this message translates to:
  /// **'Message test'**
  String get messageTest;

  /// No description provided for @messageTestTip.
  ///
  /// In en, this message translates to:
  /// **'This is a message.'**
  String get messageTestTip;

  /// No description provided for @clearData.
  ///
  /// In en, this message translates to:
  /// **'Clear Data'**
  String get clearData;

  /// No description provided for @textScale.
  ///
  /// In en, this message translates to:
  /// **'Text Scaling'**
  String get textScale;

  /// No description provided for @internet.
  ///
  /// In en, this message translates to:
  /// **'Internet'**
  String get internet;

  /// No description provided for @systemApp.
  ///
  /// In en, this message translates to:
  /// **'System APP'**
  String get systemApp;

  /// No description provided for @noNetworkApp.
  ///
  /// In en, this message translates to:
  /// **'No network APP'**
  String get noNetworkApp;

  /// No description provided for @restoreStrategy.
  ///
  /// In en, this message translates to:
  /// **'Restore strategy'**
  String get restoreStrategy;

  /// No description provided for @restoreStrategy_override.
  ///
  /// In en, this message translates to:
  /// **'Override'**
  String get restoreStrategy_override;

  /// No description provided for @restoreStrategy_compatible.
  ///
  /// In en, this message translates to:
  /// **'Compatible'**
  String get restoreStrategy_compatible;

  /// No description provided for @logsTest.
  ///
  /// In en, this message translates to:
  /// **'Logs test'**
  String get logsTest;

  /// No description provided for @emptyTip.
  ///
  /// In en, this message translates to:
  /// **'{label} cannot be empty'**
  String emptyTip(Object label);

  /// No description provided for @urlTip.
  ///
  /// In en, this message translates to:
  /// **'{label} must be a url'**
  String urlTip(Object label);

  /// No description provided for @numberTip.
  ///
  /// In en, this message translates to:
  /// **'{label} must be a number'**
  String numberTip(Object label);

  /// No description provided for @interval.
  ///
  /// In en, this message translates to:
  /// **'Interval'**
  String get interval;

  /// No description provided for @existsTip.
  ///
  /// In en, this message translates to:
  /// **'Current {label} already exists'**
  String existsTip(Object label);

  /// No description provided for @deleteTip.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete the current {label}?'**
  String deleteTip(Object label);

  /// No description provided for @deleteMultipTip.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete the selected {label}?'**
  String deleteMultipTip(Object label);

  /// No description provided for @nullTip.
  ///
  /// In en, this message translates to:
  /// **'No {label} yet'**
  String nullTip(Object label);

  /// No description provided for @script.
  ///
  /// In en, this message translates to:
  /// **'Script'**
  String get script;

  /// No description provided for @color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get color;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @unnamed.
  ///
  /// In en, this message translates to:
  /// **'Unnamed'**
  String get unnamed;

  /// No description provided for @pleaseEnterScriptName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a script name'**
  String get pleaseEnterScriptName;

  /// No description provided for @mixedPort.
  ///
  /// In en, this message translates to:
  /// **'Mixed Port'**
  String get mixedPort;

  /// No description provided for @socksPort.
  ///
  /// In en, this message translates to:
  /// **'Socks Port'**
  String get socksPort;

  /// No description provided for @redirPort.
  ///
  /// In en, this message translates to:
  /// **'Redir Port'**
  String get redirPort;

  /// No description provided for @tproxyPort.
  ///
  /// In en, this message translates to:
  /// **'Tproxy Port'**
  String get tproxyPort;

  /// No description provided for @portTip.
  ///
  /// In en, this message translates to:
  /// **'{label} must be between 1024 and 65535'**
  String portTip(Object label);

  /// No description provided for @portConflictTip.
  ///
  /// In en, this message translates to:
  /// **'Please enter a different port'**
  String get portConflictTip;

  /// No description provided for @import.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get import;

  /// No description provided for @importFile.
  ///
  /// In en, this message translates to:
  /// **'Import from file'**
  String get importFile;

  /// No description provided for @importUrl.
  ///
  /// In en, this message translates to:
  /// **'Import from URL'**
  String get importUrl;

  /// No description provided for @autoSetSystemDns.
  ///
  /// In en, this message translates to:
  /// **'Auto set system DNS'**
  String get autoSetSystemDns;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'{label} details'**
  String details(Object label);

  /// No description provided for @creationTime.
  ///
  /// In en, this message translates to:
  /// **'Creation time'**
  String get creationTime;

  /// No description provided for @process.
  ///
  /// In en, this message translates to:
  /// **'Process'**
  String get process;

  /// No description provided for @host.
  ///
  /// In en, this message translates to:
  /// **'Host'**
  String get host;

  /// No description provided for @destination.
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get destination;

  /// No description provided for @destinationGeoIP.
  ///
  /// In en, this message translates to:
  /// **'Destination GeoIP'**
  String get destinationGeoIP;

  /// No description provided for @destinationIPASN.
  ///
  /// In en, this message translates to:
  /// **'Destination IPASN'**
  String get destinationIPASN;

  /// No description provided for @specialProxy.
  ///
  /// In en, this message translates to:
  /// **'Special proxy'**
  String get specialProxy;

  /// No description provided for @specialRules.
  ///
  /// In en, this message translates to:
  /// **'special rules'**
  String get specialRules;

  /// No description provided for @remoteDestination.
  ///
  /// In en, this message translates to:
  /// **'Remote destination'**
  String get remoteDestination;

  /// No description provided for @networkType.
  ///
  /// In en, this message translates to:
  /// **'Network type'**
  String get networkType;

  /// No description provided for @proxyChains.
  ///
  /// In en, this message translates to:
  /// **'Proxy chains'**
  String get proxyChains;

  /// No description provided for @log.
  ///
  /// In en, this message translates to:
  /// **'Log'**
  String get log;

  /// No description provided for @connection.
  ///
  /// In en, this message translates to:
  /// **'Connection'**
  String get connection;

  /// No description provided for @request.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get request;

  /// No description provided for @connected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connected;

  /// No description provided for @disconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get disconnected;

  /// No description provided for @connecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting...'**
  String get connecting;

  /// No description provided for @restartCoreTip.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to restart the core?'**
  String get restartCoreTip;

  /// No description provided for @forceRestartCoreTip.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to force restart the core?'**
  String get forceRestartCoreTip;

  /// No description provided for @dnsHijacking.
  ///
  /// In en, this message translates to:
  /// **'DNS hijacking'**
  String get dnsHijacking;

  /// No description provided for @coreStatus.
  ///
  /// In en, this message translates to:
  /// **'Core status'**
  String get coreStatus;

  /// No description provided for @coreStartFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start the VPN core. Please try again.'**
  String get coreStartFailed;

  /// No description provided for @appendSystemDns.
  ///
  /// In en, this message translates to:
  /// **'Append System DNS'**
  String get appendSystemDns;

  /// No description provided for @appendSystemDnsTip.
  ///
  /// In en, this message translates to:
  /// **'Append the device\'s system DNS servers alongside configured DNS'**
  String get appendSystemDnsTip;

  /// No description provided for @editRule.
  ///
  /// In en, this message translates to:
  /// **'Edit rule'**
  String get editRule;

  /// No description provided for @overrideMode.
  ///
  /// In en, this message translates to:
  /// **'Override mode'**
  String get overrideMode;

  /// No description provided for @standardModeDesc.
  ///
  /// In en, this message translates to:
  /// **'Standard mode, override basic configuration, provide simple rule addition capability'**
  String get standardModeDesc;

  /// No description provided for @scriptModeDesc.
  ///
  /// In en, this message translates to:
  /// **'Script mode, use external extension scripts, provide one-click override configuration capability'**
  String get scriptModeDesc;

  /// No description provided for @addedRules.
  ///
  /// In en, this message translates to:
  /// **'Added rules'**
  String get addedRules;

  /// No description provided for @controlGlobalAddedRules.
  ///
  /// In en, this message translates to:
  /// **'Control global added rules'**
  String get controlGlobalAddedRules;

  /// No description provided for @overrideScript.
  ///
  /// In en, this message translates to:
  /// **'Override script'**
  String get overrideScript;

  /// No description provided for @goToConfigureScript.
  ///
  /// In en, this message translates to:
  /// **'Go to configure script'**
  String get goToConfigureScript;

  /// No description provided for @editGlobalRules.
  ///
  /// In en, this message translates to:
  /// **'Edit global rules'**
  String get editGlobalRules;

  /// No description provided for @externalFetch.
  ///
  /// In en, this message translates to:
  /// **'External fetch'**
  String get externalFetch;

  /// No description provided for @confirmClearAllData.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to clear all data?'**
  String get confirmClearAllData;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @loadTest.
  ///
  /// In en, this message translates to:
  /// **'Load test'**
  String get loadTest;

  /// No description provided for @yearsAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 year ago} other{{count} years ago}}'**
  String yearsAgo(num count);

  /// No description provided for @monthsAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month ago} other{{count} months ago}}'**
  String monthsAgo(num count);

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String daysAgo(num count);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour ago} other{{count} hours ago}}'**
  String hoursAgo(num count);

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute ago} other{{count} minutes ago}}'**
  String minutesAgo(num count);

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// No description provided for @noLongerRemind.
  ///
  /// In en, this message translates to:
  /// **'Don\'t remind again'**
  String get noLongerRemind;

  /// No description provided for @skipThisVersion.
  ///
  /// In en, this message translates to:
  /// **'Skip this version'**
  String get skipThisVersion;

  /// No description provided for @accessControlSettings.
  ///
  /// In en, this message translates to:
  /// **'Access Control Settings'**
  String get accessControlSettings;

  /// No description provided for @turnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn On'**
  String get turnOn;

  /// No description provided for @turnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn Off'**
  String get turnOff;

  /// No description provided for @vpnConfigChangeDetected.
  ///
  /// In en, this message translates to:
  /// **'VPN configuration change detected'**
  String get vpnConfigChangeDetected;

  /// No description provided for @restart.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get restart;

  /// No description provided for @speedStatistics.
  ///
  /// In en, this message translates to:
  /// **'Speed statistics'**
  String get speedStatistics;

  /// No description provided for @resetPageChangesTip.
  ///
  /// In en, this message translates to:
  /// **'The current page has changes. Are you sure you want to reset?'**
  String get resetPageChangesTip;

  /// No description provided for @overwriteTypeCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get overwriteTypeCustom;

  /// No description provided for @overwriteTypeCustomDesc.
  ///
  /// In en, this message translates to:
  /// **'Custom mode, fully customize proxy groups and rules'**
  String get overwriteTypeCustomDesc;

  /// No description provided for @unknownNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Unknown network error'**
  String get unknownNetworkError;

  /// No description provided for @restoreException.
  ///
  /// In en, this message translates to:
  /// **'Recovery exception'**
  String get restoreException;

  /// No description provided for @networkException.
  ///
  /// In en, this message translates to:
  /// **'Network exception, please check your connection and try again'**
  String get networkException;

  /// No description provided for @invalidBackupFile.
  ///
  /// In en, this message translates to:
  /// **'Invalid backup file'**
  String get invalidBackupFile;

  /// No description provided for @pruneCache.
  ///
  /// In en, this message translates to:
  /// **'Prune cache'**
  String get pruneCache;

  /// No description provided for @backupAndRestore.
  ///
  /// In en, this message translates to:
  /// **'Backup and Restore'**
  String get backupAndRestore;

  /// No description provided for @backupAndRestoreDesc.
  ///
  /// In en, this message translates to:
  /// **'Sync data via WebDAV or files'**
  String get backupAndRestoreDesc;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @restoreSuccess.
  ///
  /// In en, this message translates to:
  /// **'Restore success'**
  String get restoreSuccess;

  /// No description provided for @restoreFromWebDAVDesc.
  ///
  /// In en, this message translates to:
  /// **'Restore data via WebDAV'**
  String get restoreFromWebDAVDesc;

  /// No description provided for @restoreFromFileDesc.
  ///
  /// In en, this message translates to:
  /// **'Restore data via file'**
  String get restoreFromFileDesc;

  /// No description provided for @restoreOnlyConfig.
  ///
  /// In en, this message translates to:
  /// **'Restore configuration files only'**
  String get restoreOnlyConfig;

  /// No description provided for @restoreAllData.
  ///
  /// In en, this message translates to:
  /// **'Restore all data'**
  String get restoreAllData;

  /// No description provided for @addProfile.
  ///
  /// In en, this message translates to:
  /// **'Add Profile'**
  String get addProfile;

  /// No description provided for @delayTest.
  ///
  /// In en, this message translates to:
  /// **'Delay Test'**
  String get delayTest;

  /// No description provided for @proxyGroupEmpty.
  ///
  /// In en, this message translates to:
  /// **'Proxy group is empty'**
  String get proxyGroupEmpty;

  /// No description provided for @proxyGroupNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Proxy group name cannot be empty'**
  String get proxyGroupNameEmpty;

  /// No description provided for @proxyGroupNameDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Proxy group name is duplicate'**
  String get proxyGroupNameDuplicate;

  /// No description provided for @confirmExitWindow.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to exit the current window?'**
  String get confirmExitWindow;

  /// No description provided for @dataChangedSave.
  ///
  /// In en, this message translates to:
  /// **'Data changes detected, do you want to save?'**
  String get dataChangedSave;

  /// No description provided for @selectProxyProviders.
  ///
  /// In en, this message translates to:
  /// **'Select proxy providers'**
  String get selectProxyProviders;

  /// No description provided for @proxyFilter.
  ///
  /// In en, this message translates to:
  /// **'Proxy filter'**
  String get proxyFilter;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @maxFailedTimes.
  ///
  /// In en, this message translates to:
  /// **'Max failed times'**
  String get maxFailedTimes;

  /// No description provided for @testInterval.
  ///
  /// In en, this message translates to:
  /// **'Test interval'**
  String get testInterval;

  /// No description provided for @excludeProxyFilter.
  ///
  /// In en, this message translates to:
  /// **'Exclude proxy filter'**
  String get excludeProxyFilter;

  /// No description provided for @excludeType.
  ///
  /// In en, this message translates to:
  /// **'Exclude type'**
  String get excludeType;

  /// No description provided for @expectedStatus.
  ///
  /// In en, this message translates to:
  /// **'Expected status'**
  String get expectedStatus;

  /// No description provided for @selectProxies.
  ///
  /// In en, this message translates to:
  /// **'Select proxies'**
  String get selectProxies;

  /// No description provided for @inputProxyGroupName.
  ///
  /// In en, this message translates to:
  /// **'Input proxy group name'**
  String get inputProxyGroupName;

  /// No description provided for @hideFromList.
  ///
  /// In en, this message translates to:
  /// **'Hide from list'**
  String get hideFromList;

  /// No description provided for @testWhenUsed.
  ///
  /// In en, this message translates to:
  /// **'Test when used'**
  String get testWhenUsed;

  /// No description provided for @disableUDP.
  ///
  /// In en, this message translates to:
  /// **'Disable UDP'**
  String get disableUDP;

  /// No description provided for @confirmDeleteProxyGroup.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete the current proxy group?'**
  String get confirmDeleteProxyGroup;

  /// No description provided for @ruleEmpty.
  ///
  /// In en, this message translates to:
  /// **'Rule is empty'**
  String get ruleEmpty;

  /// No description provided for @inputRuleContent.
  ///
  /// In en, this message translates to:
  /// **'Input rule content'**
  String get inputRuleContent;

  /// No description provided for @ruleSet.
  ///
  /// In en, this message translates to:
  /// **'Rule set'**
  String get ruleSet;

  /// No description provided for @selectRuleSet.
  ///
  /// In en, this message translates to:
  /// **'Please select rule set'**
  String get selectRuleSet;

  /// No description provided for @splitStrategy.
  ///
  /// In en, this message translates to:
  /// **'Split strategy'**
  String get splitStrategy;

  /// No description provided for @selectSplitStrategy.
  ///
  /// In en, this message translates to:
  /// **'Please select split strategy'**
  String get selectSplitStrategy;

  /// No description provided for @selectSubRule.
  ///
  /// In en, this message translates to:
  /// **'Please select sub rule'**
  String get selectSubRule;

  /// No description provided for @noResolveHostname.
  ///
  /// In en, this message translates to:
  /// **'No resolve hostname'**
  String get noResolveHostname;

  /// No description provided for @matchSourceIp.
  ///
  /// In en, this message translates to:
  /// **'Match source IP'**
  String get matchSourceIp;

  /// No description provided for @basicInfo.
  ///
  /// In en, this message translates to:
  /// **'Basic info'**
  String get basicInfo;

  /// No description provided for @additionalParameters.
  ///
  /// In en, this message translates to:
  /// **'Additional parameters'**
  String get additionalParameters;

  /// No description provided for @proxyType.
  ///
  /// In en, this message translates to:
  /// **'Proxy type'**
  String get proxyType;

  /// No description provided for @basicStrategy.
  ///
  /// In en, this message translates to:
  /// **'Basic strategy'**
  String get basicStrategy;

  /// No description provided for @editProxy.
  ///
  /// In en, this message translates to:
  /// **'Edit proxy'**
  String get editProxy;

  /// No description provided for @includeAllProxyProviders.
  ///
  /// In en, this message translates to:
  /// **'Include all proxy providers'**
  String get includeAllProxyProviders;

  /// No description provided for @includeAllProxyProvidersTip.
  ///
  /// In en, this message translates to:
  /// **'When enabled, it will override the imported proxy providers'**
  String get includeAllProxyProvidersTip;

  /// No description provided for @addProxyProviders.
  ///
  /// In en, this message translates to:
  /// **'Add proxy providers'**
  String get addProxyProviders;

  /// No description provided for @includeAllProxies.
  ///
  /// In en, this message translates to:
  /// **'Include all proxies'**
  String get includeAllProxies;

  /// No description provided for @includeAllProxiesTip.
  ///
  /// In en, this message translates to:
  /// **'Import all proxies not containing proxy groups, additional proxy groups can be added below'**
  String get includeAllProxiesTip;

  /// No description provided for @proxiesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Proxies is empty'**
  String get proxiesEmpty;

  /// No description provided for @addProxies.
  ///
  /// In en, this message translates to:
  /// **'Add proxies'**
  String get addProxies;

  /// No description provided for @addProxyGroup.
  ///
  /// In en, this message translates to:
  /// **'Add proxy group'**
  String get addProxyGroup;

  /// No description provided for @editProxyGroup.
  ///
  /// In en, this message translates to:
  /// **'Edit proxy group'**
  String get editProxyGroup;

  /// No description provided for @confirmOverwriteTip.
  ///
  /// In en, this message translates to:
  /// **'Existing data will be overwritten after confirmation'**
  String get confirmOverwriteTip;

  /// No description provided for @configDataDetected.
  ///
  /// In en, this message translates to:
  /// **'Data detected in configuration'**
  String get configDataDetected;

  /// No description provided for @quickFill.
  ///
  /// In en, this message translates to:
  /// **'Quick fill'**
  String get quickFill;

  /// No description provided for @iconUrl.
  ///
  /// In en, this message translates to:
  /// **'Icon URL'**
  String get iconUrl;

  /// No description provided for @iconRecords.
  ///
  /// In en, this message translates to:
  /// **'Icon records'**
  String get iconRecords;

  /// No description provided for @noRecords.
  ///
  /// In en, this message translates to:
  /// **'No records'**
  String get noRecords;

  /// No description provided for @custom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get custom;

  /// No description provided for @ruleActionDomainDesc.
  ///
  /// In en, this message translates to:
  /// **'Match full domain'**
  String get ruleActionDomainDesc;

  /// No description provided for @ruleActionDomainSuffixDesc.
  ///
  /// In en, this message translates to:
  /// **'Match domain suffix'**
  String get ruleActionDomainSuffixDesc;

  /// No description provided for @ruleActionDomainKeywordDesc.
  ///
  /// In en, this message translates to:
  /// **'Match domain keyword'**
  String get ruleActionDomainKeywordDesc;

  /// No description provided for @ruleActionDomainRegexDesc.
  ///
  /// In en, this message translates to:
  /// **'Wildcard match, only supports * and ? wildcards'**
  String get ruleActionDomainRegexDesc;

  /// No description provided for @ruleActionGeositeDesc.
  ///
  /// In en, this message translates to:
  /// **'Match domains within Geosite'**
  String get ruleActionGeositeDesc;

  /// No description provided for @ruleActionIpCidrDesc.
  ///
  /// In en, this message translates to:
  /// **'Match IP address range'**
  String get ruleActionIpCidrDesc;

  /// No description provided for @ruleActionIpCidr6Desc.
  ///
  /// In en, this message translates to:
  /// **'Match IP address range, IP-CIDR6 is just an alias'**
  String get ruleActionIpCidr6Desc;

  /// No description provided for @ruleActionIpSuffixDesc.
  ///
  /// In en, this message translates to:
  /// **'Match IP suffix range'**
  String get ruleActionIpSuffixDesc;

  /// No description provided for @ruleActionIpAsnDesc.
  ///
  /// In en, this message translates to:
  /// **'Match IP\'s ASN'**
  String get ruleActionIpAsnDesc;

  /// No description provided for @ruleActionGeoipDesc.
  ///
  /// In en, this message translates to:
  /// **'Match IP\'s country code'**
  String get ruleActionGeoipDesc;

  /// No description provided for @ruleActionSrcGeoipDesc.
  ///
  /// In en, this message translates to:
  /// **'Match source IP\'s country code'**
  String get ruleActionSrcGeoipDesc;

  /// No description provided for @ruleActionSrcIpAsnDesc.
  ///
  /// In en, this message translates to:
  /// **'Match source IP\'s ASN'**
  String get ruleActionSrcIpAsnDesc;

  /// No description provided for @ruleActionSrcIpCidrDesc.
  ///
  /// In en, this message translates to:
  /// **'Match source IP address range'**
  String get ruleActionSrcIpCidrDesc;

  /// No description provided for @ruleActionSrcIpSuffixDesc.
  ///
  /// In en, this message translates to:
  /// **'Match source IP suffix range'**
  String get ruleActionSrcIpSuffixDesc;

  /// No description provided for @ruleActionDstPortDesc.
  ///
  /// In en, this message translates to:
  /// **'Match request target port range'**
  String get ruleActionDstPortDesc;

  /// No description provided for @ruleActionSrcPortDesc.
  ///
  /// In en, this message translates to:
  /// **'Match request source port range'**
  String get ruleActionSrcPortDesc;

  /// No description provided for @ruleActionInPortDesc.
  ///
  /// In en, this message translates to:
  /// **'Match inbound port'**
  String get ruleActionInPortDesc;

  /// No description provided for @ruleActionInTypeDesc.
  ///
  /// In en, this message translates to:
  /// **'Match inbound type'**
  String get ruleActionInTypeDesc;

  /// No description provided for @ruleActionInUserDesc.
  ///
  /// In en, this message translates to:
  /// **'Match inbound username, supports multiple usernames separated by /'**
  String get ruleActionInUserDesc;

  /// No description provided for @ruleActionInNameDesc.
  ///
  /// In en, this message translates to:
  /// **'Match inbound name'**
  String get ruleActionInNameDesc;

  /// No description provided for @ruleActionProcessPathDesc.
  ///
  /// In en, this message translates to:
  /// **'Match using full process path'**
  String get ruleActionProcessPathDesc;

  /// No description provided for @ruleActionProcessPathRegexDesc.
  ///
  /// In en, this message translates to:
  /// **'Match using process path regex'**
  String get ruleActionProcessPathRegexDesc;

  /// No description provided for @ruleActionProcessNameDesc.
  ///
  /// In en, this message translates to:
  /// **'Match using process name, matches package name on Android'**
  String get ruleActionProcessNameDesc;

  /// No description provided for @ruleActionProcessNameRegexDesc.
  ///
  /// In en, this message translates to:
  /// **'Match using process name regex, matches package name on Android'**
  String get ruleActionProcessNameRegexDesc;

  /// No description provided for @ruleActionUidDesc.
  ///
  /// In en, this message translates to:
  /// **'Match Linux USER ID'**
  String get ruleActionUidDesc;

  /// No description provided for @ruleActionNetworkDesc.
  ///
  /// In en, this message translates to:
  /// **'Match TCP or UDP'**
  String get ruleActionNetworkDesc;

  /// No description provided for @ruleActionDscpDesc.
  ///
  /// In en, this message translates to:
  /// **'Match DSCP mark (tproxy udp inbound only)'**
  String get ruleActionDscpDesc;

  /// No description provided for @ruleActionRuleSetDesc.
  ///
  /// In en, this message translates to:
  /// **'Reference rule set, requires rule-providers configuration'**
  String get ruleActionRuleSetDesc;

  /// No description provided for @ruleActionAndDesc.
  ///
  /// In en, this message translates to:
  /// **'Logical rule AND'**
  String get ruleActionAndDesc;

  /// No description provided for @ruleActionOrDesc.
  ///
  /// In en, this message translates to:
  /// **'Logical rule OR'**
  String get ruleActionOrDesc;

  /// No description provided for @ruleActionNotDesc.
  ///
  /// In en, this message translates to:
  /// **'Logical rule NOT'**
  String get ruleActionNotDesc;

  /// No description provided for @ruleActionSubRuleDesc.
  ///
  /// In en, this message translates to:
  /// **'Match to sub-rule, pay attention to the use of parentheses'**
  String get ruleActionSubRuleDesc;

  /// No description provided for @ruleActionMatchDesc.
  ///
  /// In en, this message translates to:
  /// **'Match all requests, no conditions needed'**
  String get ruleActionMatchDesc;

  /// No description provided for @subRuleEmpty.
  ///
  /// In en, this message translates to:
  /// **'Sub rule is empty'**
  String get subRuleEmpty;

  /// No description provided for @proxyProvidersNotEmpty.
  ///
  /// In en, this message translates to:
  /// **'Proxy providers cannot be empty'**
  String get proxyProvidersNotEmpty;

  /// No description provided for @contentNotEmpty.
  ///
  /// In en, this message translates to:
  /// **'Content cannot be empty'**
  String get contentNotEmpty;

  /// No description provided for @subRuleNotEmpty.
  ///
  /// In en, this message translates to:
  /// **'Sub rule cannot be empty'**
  String get subRuleNotEmpty;

  /// No description provided for @splitStrategyNotEmpty.
  ///
  /// In en, this message translates to:
  /// **'Split strategy cannot be empty'**
  String get splitStrategyNotEmpty;

  /// No description provided for @proxyProvidersEmpty.
  ///
  /// In en, this message translates to:
  /// **'Proxy providers is empty'**
  String get proxyProvidersEmpty;

  /// No description provided for @timeout.
  ///
  /// In en, this message translates to:
  /// **'Timeout'**
  String get timeout;

  /// No description provided for @invalidSubRule.
  ///
  /// In en, this message translates to:
  /// **'{subRule} is an invalid SUB_RULE'**
  String invalidSubRule(Object subRule);

  /// No description provided for @invalidPolicy.
  ///
  /// In en, this message translates to:
  /// **'{target} is an invalid policy'**
  String invalidPolicy(Object target);

  /// No description provided for @invalidProxyProvider.
  ///
  /// In en, this message translates to:
  /// **'{providerName} is an invalid proxy provider'**
  String invalidProxyProvider(Object providerName);

  /// No description provided for @invalidProxy.
  ///
  /// In en, this message translates to:
  /// **'{proxyName} is an invalid proxy'**
  String invalidProxy(Object proxyName);

  /// No description provided for @proxyGroupDetectedAbnormal.
  ///
  /// In en, this message translates to:
  /// **'Detected current proxy group is abnormal'**
  String get proxyGroupDetectedAbnormal;

  /// No description provided for @proxyProviderDetectedAbnormal.
  ///
  /// In en, this message translates to:
  /// **'Detected selected proxy providers are abnormal'**
  String get proxyProviderDetectedAbnormal;

  /// No description provided for @proxyDetectedAbnormal.
  ///
  /// In en, this message translates to:
  /// **'Detected selected proxies are abnormal'**
  String get proxyDetectedAbnormal;

  /// No description provided for @createProfile.
  ///
  /// In en, this message translates to:
  /// **'Create Profile'**
  String get createProfile;

  /// No description provided for @locationPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Location Permission Required'**
  String get locationPermissionRequired;

  /// No description provided for @locationPermissionGuide.
  ///
  /// In en, this message translates to:
  /// **'1. Open System Settings > Privacy & Security\n2. Choose Location Services\n3. Find and check {appName} in the right list\n\nAfter completing the setup, return to the app and use it normally. Thank you for your cooperation.'**
  String locationPermissionGuide(Object appName);

  /// No description provided for @prerequisites.
  ///
  /// In en, this message translates to:
  /// **'Prerequisites'**
  String get prerequisites;

  /// No description provided for @ignoreBatteryOptimization.
  ///
  /// In en, this message translates to:
  /// **'Ignore Battery Optimization'**
  String get ignoreBatteryOptimization;

  /// No description provided for @batteryOptimizationDesc.
  ///
  /// In en, this message translates to:
  /// **'To ensure background operation, please disable battery optimization for this app. Tap to go to settings.'**
  String get batteryOptimizationDesc;

  /// No description provided for @batteryOptimizationStatusTip.
  ///
  /// In en, this message translates to:
  /// **'Affected by the system, this status may not always be accurate.'**
  String get batteryOptimizationStatusTip;

  /// No description provided for @locationPermission.
  ///
  /// In en, this message translates to:
  /// **'Location Permission'**
  String get locationPermission;

  /// No description provided for @locationPermissionDesc.
  ///
  /// In en, this message translates to:
  /// **'According to system requirements, obtaining the Wi-Fi name requires you to grant location permission.'**
  String get locationPermissionDesc;

  /// No description provided for @excludeSsids.
  ///
  /// In en, this message translates to:
  /// **'Exclude SSIDs'**
  String get excludeSsids;

  /// No description provided for @excludeSsidsDesc.
  ///
  /// In en, this message translates to:
  /// **'When connected to an excluded SSID Wi-Fi, the app running state will be automatically switched.'**
  String get excludeSsidsDesc;

  /// No description provided for @ssidsEmpty.
  ///
  /// In en, this message translates to:
  /// **'SSIDs is empty'**
  String get ssidsEmpty;

  /// No description provided for @onDemand.
  ///
  /// In en, this message translates to:
  /// **'On Demand'**
  String get onDemand;

  /// No description provided for @onDemandDesc.
  ///
  /// In en, this message translates to:
  /// **'Configure the program running state for specific scenarios'**
  String get onDemandDesc;

  /// No description provided for @locationPermissionDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'Location permission was denied, so the current Wi-Fi name cannot be obtained. Please open location permission manually in system settings.'**
  String get locationPermissionDeniedMessage;

  /// No description provided for @addSsid.
  ///
  /// In en, this message translates to:
  /// **'Add SSID'**
  String get addSsid;

  /// No description provided for @editSsid.
  ///
  /// In en, this message translates to:
  /// **'Edit SSID'**
  String get editSsid;

  /// No description provided for @authorized.
  ///
  /// In en, this message translates to:
  /// **'Authorized'**
  String get authorized;

  /// No description provided for @tapToAuthorize.
  ///
  /// In en, this message translates to:
  /// **'Tap to authorize'**
  String get tapToAuthorize;

  /// No description provided for @suspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended...'**
  String get suspended;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @logIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get logIn;

  /// No description provided for @noAccountSignUp.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? Sign Up'**
  String get noAccountSignUp;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required.'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get emailInvalid;

  /// No description provided for @emailDomainNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Email domain not allowed. Allowed: {domains}'**
  String emailDomainNotAllowed(Object domains);

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required.'**
  String get passwordRequired;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters.'**
  String get passwordTooShort;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get passwordsDoNotMatch;

  /// No description provided for @verificationCodeRequired.
  ///
  /// In en, this message translates to:
  /// **'Verification code is required.'**
  String get verificationCodeRequired;

  /// No description provided for @signupConfigError.
  ///
  /// In en, this message translates to:
  /// **'Could not load signup requirements: {error}'**
  String signupConfigError(Object error);

  /// No description provided for @verificationCode.
  ///
  /// In en, this message translates to:
  /// **'Verification Code'**
  String get verificationCode;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send Code'**
  String get sendCode;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @invitationCodeRequired.
  ///
  /// In en, this message translates to:
  /// **'Invitation code is required.'**
  String get invitationCodeRequired;

  /// No description provided for @invitationCode.
  ///
  /// In en, this message translates to:
  /// **'Invitation Code'**
  String get invitationCode;

  /// No description provided for @invitationCodeOptional.
  ///
  /// In en, this message translates to:
  /// **'Invitation Code (optional)'**
  String get invitationCodeOptional;

  /// No description provided for @alreadyHaveAccountSignIn.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign In'**
  String get alreadyHaveAccountSignIn;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @buy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get buy;

  /// No description provided for @renew.
  ///
  /// In en, this message translates to:
  /// **'Renew'**
  String get renew;

  /// No description provided for @currentPlan.
  ///
  /// In en, this message translates to:
  /// **'Current plan'**
  String get currentPlan;

  /// No description provided for @resetTraffic.
  ///
  /// In en, this message translates to:
  /// **'Reset traffic'**
  String get resetTraffic;

  /// No description provided for @noPlansAvailable.
  ///
  /// In en, this message translates to:
  /// **'No plans available.'**
  String get noPlansAvailable;

  /// No description provided for @noPaymentMethods.
  ///
  /// In en, this message translates to:
  /// **'No payment methods are available.'**
  String get noPaymentMethods;

  /// No description provided for @completePaymentInBrowser.
  ///
  /// In en, this message translates to:
  /// **'Complete the payment in your browser, then tap \"I\'ve paid\".'**
  String get completePaymentInBrowser;

  /// No description provided for @noActiveSubscriptionYet.
  ///
  /// In en, this message translates to:
  /// **'No active subscription yet. Try again shortly.'**
  String get noActiveSubscriptionYet;

  /// No description provided for @subscriptionActiveImported.
  ///
  /// In en, this message translates to:
  /// **'Subscription active. Profile imported.'**
  String get subscriptionActiveImported;

  /// No description provided for @subscriptionActive.
  ///
  /// In en, this message translates to:
  /// **'Subscription active'**
  String get subscriptionActive;

  /// No description provided for @noSubscription.
  ///
  /// In en, this message translates to:
  /// **'No subscription'**
  String get noSubscription;

  /// No description provided for @lifetimePlan.
  ///
  /// In en, this message translates to:
  /// **'Lifetime plan'**
  String get lifetimePlan;

  /// No description provided for @expiresDate.
  ///
  /// In en, this message translates to:
  /// **'Expires {date}'**
  String expiresDate(Object date);

  /// No description provided for @noActivePlanChoose.
  ///
  /// In en, this message translates to:
  /// **'No active plan — choose one below to get connected.'**
  String get noActivePlanChoose;

  /// No description provided for @waitingForPayment.
  ///
  /// In en, this message translates to:
  /// **'Waiting for payment. After you pay, tap below to activate.'**
  String get waitingForPayment;

  /// No description provided for @ivePaid.
  ///
  /// In en, this message translates to:
  /// **'I\'ve paid'**
  String get ivePaid;

  /// No description provided for @checkout.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkout;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get paymentMethod;

  /// No description provided for @couponCodeOptional.
  ///
  /// In en, this message translates to:
  /// **'Coupon code (optional)'**
  String get couponCodeOptional;

  /// No description provided for @continueToPayment.
  ///
  /// In en, this message translates to:
  /// **'Continue to payment'**
  String get continueToPayment;

  /// No description provided for @periodMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get periodMonthly;

  /// No description provided for @periodQuarterly.
  ///
  /// In en, this message translates to:
  /// **'Quarterly'**
  String get periodQuarterly;

  /// No description provided for @periodHalfYearly.
  ///
  /// In en, this message translates to:
  /// **'Half-yearly'**
  String get periodHalfYearly;

  /// No description provided for @periodYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get periodYearly;

  /// No description provided for @periodTwoYears.
  ///
  /// In en, this message translates to:
  /// **'2 Years'**
  String get periodTwoYears;

  /// No description provided for @periodThreeYears.
  ///
  /// In en, this message translates to:
  /// **'3 Years'**
  String get periodThreeYears;

  /// No description provided for @periodOneTime.
  ///
  /// In en, this message translates to:
  /// **'One-time'**
  String get periodOneTime;

  /// No description provided for @diagnostics.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics'**
  String get diagnostics;

  /// No description provided for @diagnosticsDesc.
  ///
  /// In en, this message translates to:
  /// **'Per-node TCP, DNS and proxy delay tests'**
  String get diagnosticsDesc;

  /// No description provided for @copyReport.
  ///
  /// In en, this message translates to:
  /// **'Copy report'**
  String get copyReport;

  /// No description provided for @fastTcpPing.
  ///
  /// In en, this message translates to:
  /// **'Fast TCP Ping (host → node)'**
  String get fastTcpPing;

  /// No description provided for @runFullTests.
  ///
  /// In en, this message translates to:
  /// **'Run full tests'**
  String get runFullTests;

  /// No description provided for @runTest.
  ///
  /// In en, this message translates to:
  /// **'Run'**
  String get runTest;

  /// No description provided for @recheckExitIp.
  ///
  /// In en, this message translates to:
  /// **'Re-check exit IP'**
  String get recheckExitIp;

  /// No description provided for @stepDnsLookup.
  ///
  /// In en, this message translates to:
  /// **'DNS lookup'**
  String get stepDnsLookup;

  /// No description provided for @stepTcpConnectivity.
  ///
  /// In en, this message translates to:
  /// **'TCP connectivity'**
  String get stepTcpConnectivity;

  /// No description provided for @stepTlsHandshake.
  ///
  /// In en, this message translates to:
  /// **'TLS / HTTPS handshake'**
  String get stepTlsHandshake;

  /// No description provided for @stepHttpDelay.
  ///
  /// In en, this message translates to:
  /// **'HTTP delay (via proxy)'**
  String get stepHttpDelay;

  /// No description provided for @verdictTesting.
  ///
  /// In en, this message translates to:
  /// **'Testing…'**
  String get verdictTesting;

  /// No description provided for @verdictNotTested.
  ///
  /// In en, this message translates to:
  /// **'Not tested yet'**
  String get verdictNotTested;

  /// No description provided for @verdictDnsFailed.
  ///
  /// In en, this message translates to:
  /// **'Name lookup failed'**
  String get verdictDnsFailed;

  /// No description provided for @verdictServerNotResponding.
  ///
  /// In en, this message translates to:
  /// **'Server not responding'**
  String get verdictServerNotResponding;

  /// No description provided for @verdictTlsFailed.
  ///
  /// In en, this message translates to:
  /// **'Secure handshake failed'**
  String get verdictTlsFailed;

  /// No description provided for @verdictCantPassTraffic.
  ///
  /// In en, this message translates to:
  /// **'Can\'t pass traffic'**
  String get verdictCantPassTraffic;

  /// No description provided for @verdictHealthy.
  ///
  /// In en, this message translates to:
  /// **'Healthy'**
  String get verdictHealthy;

  /// No description provided for @verdictIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Incomplete'**
  String get verdictIncomplete;

  /// No description provided for @adviceDnsExplanation.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t look up this server\'s address. This is almost always a problem with your internet or DNS, not the server.'**
  String get adviceDnsExplanation;

  /// No description provided for @adviceDnsFix.
  ///
  /// In en, this message translates to:
  /// **'Check your network connection, then refresh the subscription.'**
  String get adviceDnsFix;

  /// No description provided for @adviceTcpExplanation.
  ///
  /// In en, this message translates to:
  /// **'This server isn\'t responding from your network. It may be temporarily down, or blocked by your ISP/firewall.'**
  String get adviceTcpExplanation;

  /// No description provided for @adviceTcpFix.
  ///
  /// In en, this message translates to:
  /// **'Switch to another node. If many nodes fail, check your network or contact support.'**
  String get adviceTcpFix;

  /// No description provided for @adviceTlsExplanation.
  ///
  /// In en, this message translates to:
  /// **'The server is reachable, but the secure (TLS/Reality) handshake failed. The server keys in your subscription may be outdated.'**
  String get adviceTlsExplanation;

  /// No description provided for @adviceTlsFix.
  ///
  /// In en, this message translates to:
  /// **'Refresh the subscription. If it still fails, switch nodes or contact support.'**
  String get adviceTlsFix;

  /// No description provided for @adviceHttpExplanation.
  ///
  /// In en, this message translates to:
  /// **'This node connects, but can\'t reach the internet through it — usually a temporary server-side routing issue on that node.'**
  String get adviceHttpExplanation;

  /// No description provided for @adviceHttpFix.
  ///
  /// In en, this message translates to:
  /// **'Switch to another node. If it persists across nodes, contact support.'**
  String get adviceHttpFix;

  /// No description provided for @adviceHealthyExplanation.
  ///
  /// In en, this message translates to:
  /// **'This node is reachable and passing traffic normally.'**
  String get adviceHealthyExplanation;

  /// No description provided for @adviceHealthyFix.
  ///
  /// In en, this message translates to:
  /// **'You\'re good to go — select this node to connect.'**
  String get adviceHealthyFix;

  /// No description provided for @adviceIncompleteExplanation.
  ///
  /// In en, this message translates to:
  /// **'Testing did not complete.'**
  String get adviceIncompleteExplanation;

  /// No description provided for @adviceIncompleteFix.
  ///
  /// In en, this message translates to:
  /// **'Try running again.'**
  String get adviceIncompleteFix;

  /// No description provided for @exitIpChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking real exit IP…'**
  String get exitIpChecking;

  /// No description provided for @exitIpUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Exit IP unavailable — the active node can\'t reach the internet'**
  String get exitIpUnavailable;

  /// No description provided for @exitIpValue.
  ///
  /// In en, this message translates to:
  /// **'Exit IP: {value}'**
  String exitIpValue(Object value);

  /// No description provided for @nHealthy.
  ///
  /// In en, this message translates to:
  /// **'{count} healthy'**
  String nHealthy(Object count);

  /// No description provided for @nFailing.
  ///
  /// In en, this message translates to:
  /// **'{count} failing'**
  String nFailing(Object count);

  /// No description provided for @nTotal.
  ///
  /// In en, this message translates to:
  /// **'{count} total'**
  String nTotal(Object count);

  /// No description provided for @tapToTest.
  ///
  /// In en, this message translates to:
  /// **'Tap ▶ to test'**
  String get tapToTest;

  /// No description provided for @noNodesFound.
  ///
  /// In en, this message translates to:
  /// **'No nodes found in the active profile.'**
  String get noNodesFound;

  /// No description provided for @noActiveProfileImport.
  ///
  /// In en, this message translates to:
  /// **'No active profile. Import a subscription first.'**
  String get noActiveProfileImport;

  /// No description provided for @profileFileNotFound.
  ///
  /// In en, this message translates to:
  /// **'Profile file not found.'**
  String get profileFileNotFound;

  /// No description provided for @failedToReadNodes.
  ///
  /// In en, this message translates to:
  /// **'Failed to read nodes: {error}'**
  String failedToReadNodes(Object error);

  /// No description provided for @reportCopied.
  ///
  /// In en, this message translates to:
  /// **'Diagnostic report copied to clipboard'**
  String get reportCopied;

  /// No description provided for @detailReachableMs.
  ///
  /// In en, this message translates to:
  /// **'Reachable — {ms} ms'**
  String detailReachableMs(Object ms);

  /// No description provided for @detailMsViaProxy.
  ///
  /// In en, this message translates to:
  /// **'{ms} ms through the proxy'**
  String detailMsViaProxy(Object ms);

  /// No description provided for @detailNoResponseProxy.
  ///
  /// In en, this message translates to:
  /// **'No response through the proxy'**
  String get detailNoResponseProxy;

  /// No description provided for @detailSkippedFastPing.
  ///
  /// In en, this message translates to:
  /// **'Skipped (fast ping)'**
  String get detailSkippedFastPing;

  /// No description provided for @detailNoServerAddress.
  ///
  /// In en, this message translates to:
  /// **'No server address (provider-based)'**
  String get detailNoServerAddress;

  /// No description provided for @detailDirectIp.
  ///
  /// In en, this message translates to:
  /// **'Direct IP ({server}) — no lookup needed'**
  String detailDirectIp(Object server);

  /// No description provided for @detailNoAddressRecords.
  ///
  /// In en, this message translates to:
  /// **'No address records for {server}'**
  String detailNoAddressRecords(Object server);

  /// No description provided for @detailNoHostPort.
  ///
  /// In en, this message translates to:
  /// **'No host:port available'**
  String get detailNoHostPort;

  /// No description provided for @detailTlsSkippedNoTcp.
  ///
  /// In en, this message translates to:
  /// **'Skipped — server didn\'t connect'**
  String get detailTlsSkippedNoTcp;

  /// No description provided for @detailHandshakeOk.
  ///
  /// In en, this message translates to:
  /// **'Handshake OK'**
  String get detailHandshakeOk;

  /// No description provided for @detailHandshakeOkCert.
  ///
  /// In en, this message translates to:
  /// **'Handshake OK (cert: {cn})'**
  String detailHandshakeOkCert(Object cn);

  /// No description provided for @timedOut.
  ///
  /// In en, this message translates to:
  /// **'Timed out'**
  String get timedOut;

  /// No description provided for @dataLabel.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get dataLabel;

  /// No description provided for @usedOfTotal.
  ///
  /// In en, this message translates to:
  /// **'Used {used} of {total}'**
  String usedOfTotal(Object used, Object total);

  /// No description provided for @amountLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String amountLeft(Object amount);

  /// No description provided for @planLabel.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get planLabel;

  /// No description provided for @expires.
  ///
  /// In en, this message translates to:
  /// **'Expires'**
  String get expires;

  /// No description provided for @devices.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get devices;

  /// No description provided for @balance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get balance;

  /// No description provided for @noExpiry.
  ///
  /// In en, this message translates to:
  /// **'No expiry'**
  String get noExpiry;

  /// No description provided for @lifetime.
  ///
  /// In en, this message translates to:
  /// **'Lifetime'**
  String get lifetime;

  /// No description provided for @nDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} days left'**
  String nDaysLeft(Object count);

  /// No description provided for @daysLeftLabel.
  ///
  /// In en, this message translates to:
  /// **'days left'**
  String get daysLeftLabel;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActive;

  /// No description provided for @statusExpiringSoon.
  ///
  /// In en, this message translates to:
  /// **'Expiring soon'**
  String get statusExpiringSoon;

  /// No description provided for @statusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get statusExpired;

  /// No description provided for @statusInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get statusInactive;

  /// No description provided for @renewUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Renew / Upgrade'**
  String get renewUpgrade;

  /// No description provided for @getAPlan.
  ///
  /// In en, this message translates to:
  /// **'Get a plan'**
  String get getAPlan;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @renewNow.
  ///
  /// In en, this message translates to:
  /// **'Renew Now'**
  String get renewNow;

  /// No description provided for @managePlan.
  ///
  /// In en, this message translates to:
  /// **'Manage Plan'**
  String get managePlan;

  /// No description provided for @resetData.
  ///
  /// In en, this message translates to:
  /// **'Reset data'**
  String get resetData;

  /// No description provided for @currentVersion.
  ///
  /// In en, this message translates to:
  /// **'Current version'**
  String get currentVersion;

  /// No description provided for @latestVersion.
  ///
  /// In en, this message translates to:
  /// **'Latest version'**
  String get latestVersion;

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get updateNow;

  /// No description provided for @downloadingUpdate.
  ///
  /// In en, this message translates to:
  /// **'Downloading update…'**
  String get downloadingUpdate;

  /// No description provided for @installerLaunched.
  ///
  /// In en, this message translates to:
  /// **'Updating LongyunVPN — the app will close and reopen automatically.'**
  String get installerLaunched;

  /// No description provided for @updateDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed. Opening the releases page instead.'**
  String get updateDownloadFailed;

  /// No description provided for @updateVerificationFailed.
  ///
  /// In en, this message translates to:
  /// **'Update verification failed. Opening the releases page instead.'**
  String get updateVerificationFailed;

  /// No description provided for @installPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Allow LongyunVPN to install apps, then tap Update again.'**
  String get installPermissionRequired;

  /// No description provided for @reconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting… ({current}/{total})'**
  String reconnecting(Object current, Object total);

  /// No description provided for @reconnectFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reconnect automatically. Tap to try again.'**
  String get reconnectFailed;

  /// No description provided for @noActiveSubscription.
  ///
  /// In en, this message translates to:
  /// **'No Active Subscription'**
  String get noActiveSubscription;

  /// No description provided for @noSubscriptionServersMessage.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have an active VPN package.\nPurchase a plan to access VPN servers.'**
  String get noSubscriptionServersMessage;

  /// No description provided for @buyPremium.
  ///
  /// In en, this message translates to:
  /// **'Buy Premium'**
  String get buyPremium;

  /// No description provided for @nodeStatus.
  ///
  /// In en, this message translates to:
  /// **'Node Status'**
  String get nodeStatus;

  /// No description provided for @refreshStatus.
  ///
  /// In en, this message translates to:
  /// **'Refresh Status'**
  String get refreshStatus;

  /// No description provided for @totalNodes.
  ///
  /// In en, this message translates to:
  /// **'Total Nodes'**
  String get totalNodes;

  /// No description provided for @onlineNodes.
  ///
  /// In en, this message translates to:
  /// **'Online Nodes'**
  String get onlineNodes;

  /// No description provided for @offlineNodes.
  ///
  /// In en, this message translates to:
  /// **'Offline Nodes'**
  String get offlineNodes;

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @noNodesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No Nodes Available'**
  String get noNodesAvailable;

  /// No description provided for @noNodesFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'No nodes found'**
  String get noNodesFoundTitle;

  /// No description provided for @refreshSubscriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Please refresh your subscription.'**
  String get refreshSubscriptionHint;

  /// No description provided for @unknownNodes.
  ///
  /// In en, this message translates to:
  /// **'Unknown Nodes'**
  String get unknownNodes;

  /// No description provided for @lastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last Updated'**
  String get lastUpdated;

  /// No description provided for @lastChecked.
  ///
  /// In en, this message translates to:
  /// **'Last checked'**
  String get lastChecked;

  /// No description provided for @never.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get never;

  /// No description provided for @refreshing.
  ///
  /// In en, this message translates to:
  /// **'Refreshing…'**
  String get refreshing;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @checkingProgress.
  ///
  /// In en, this message translates to:
  /// **'Checking… ({done}/{total})'**
  String checkingProgress(int done, int total);

  /// No description provided for @killSwitch.
  ///
  /// In en, this message translates to:
  /// **'Kill switch'**
  String get killSwitch;

  /// No description provided for @killSwitchDesc.
  ///
  /// In en, this message translates to:
  /// **'Block the internet if the VPN drops (Always-on VPN)'**
  String get killSwitchDesc;

  /// No description provided for @killSwitchGuide.
  ///
  /// In en, this message translates to:
  /// **'In system settings, turn on \"Always-on VPN\" and \"Block connections without VPN\" for LongyunVPN. This blocks all traffic whenever the VPN is not connected, preventing leaks.'**
  String get killSwitchGuide;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @quickConnect.
  ///
  /// In en, this message translates to:
  /// **'Quick connect'**
  String get quickConnect;

  /// No description provided for @quickConnectedTo.
  ///
  /// In en, this message translates to:
  /// **'Connected to {name}'**
  String quickConnectedTo(Object name);

  /// No description provided for @quickConnectNoNode.
  ///
  /// In en, this message translates to:
  /// **'No node responded'**
  String get quickConnectNoNode;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @whitelistYourIp.
  ///
  /// In en, this message translates to:
  /// **'Whitelist Your IP'**
  String get whitelistYourIp;

  /// No description provided for @whitelistWhyTitle.
  ///
  /// In en, this message translates to:
  /// **'Why do I need to verify my IP?'**
  String get whitelistWhyTitle;

  /// No description provided for @whitelistInfo.
  ///
  /// In en, this message translates to:
  /// **'For security and network optimization, your current IP address must be added to our whitelist before accessing servers.\n\nAfter verification:\n✓ Server ping/status will be displayed correctly\n✓ All servers will become accessible\n✓ Connection speed and stability will improve\n\nIf your network IP changes, you need to verify again to whitelist the new IP address. This is not an error — you only need to verify once per network/IP change.'**
  String get whitelistInfo;

  /// No description provided for @reload.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get reload;

  /// No description provided for @openInBrowser.
  ///
  /// In en, this message translates to:
  /// **'Open in browser'**
  String get openInBrowser;

  /// No description provided for @openInApp.
  ///
  /// In en, this message translates to:
  /// **'Open in LongyunVPN'**
  String get openInApp;

  /// No description provided for @resetSubscribeUrl.
  ///
  /// In en, this message translates to:
  /// **'Reset Access Key'**
  String get resetSubscribeUrl;

  /// No description provided for @resetSubscribeUrlTip.
  ///
  /// In en, this message translates to:
  /// **'This generates a new device access key and refreshes your server credentials. Your other signed-in devices may need to refresh to stay connected. Continue?'**
  String get resetSubscribeUrlTip;

  /// No description provided for @resetSubscribeUrlSuccess.
  ///
  /// In en, this message translates to:
  /// **'Access key reset and synced'**
  String get resetSubscribeUrlSuccess;

  /// No description provided for @connectAction.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connectAction;

  /// No description provided for @disconnectAction.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnectAction;

  /// No description provided for @orderHistory.
  ///
  /// In en, this message translates to:
  /// **'Order history'**
  String get orderHistory;

  /// No description provided for @noOrders.
  ///
  /// In en, this message translates to:
  /// **'No orders yet'**
  String get noOrders;

  /// No description provided for @orderPending.
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get orderPending;

  /// No description provided for @orderProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get orderProcessing;

  /// No description provided for @orderCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get orderCancelled;

  /// No description provided for @orderCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get orderCompleted;

  /// No description provided for @orderDiscounted.
  ///
  /// In en, this message translates to:
  /// **'Discounted'**
  String get orderDiscounted;

  /// No description provided for @cancelOrder.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get cancelOrder;

  /// No description provided for @orderCancelled_success.
  ///
  /// In en, this message translates to:
  /// **'Order cancelled'**
  String get orderCancelled_success;

  /// No description provided for @payNow.
  ///
  /// In en, this message translates to:
  /// **'Pay now'**
  String get payNow;

  /// No description provided for @orderNotPaidYet.
  ///
  /// In en, this message translates to:
  /// **'This order has not been paid yet. Complete the payment to activate it.'**
  String get orderNotPaidYet;

  /// No description provided for @orderProcessingHint.
  ///
  /// In en, this message translates to:
  /// **'Payment received. Activating your plan — this usually takes a moment.'**
  String get orderProcessingHint;

  /// No description provided for @orderWasCancelled.
  ///
  /// In en, this message translates to:
  /// **'This order was cancelled.'**
  String get orderWasCancelled;

  /// No description provided for @visitWebsite.
  ///
  /// In en, this message translates to:
  /// **'Visit our website'**
  String get visitWebsite;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPassword;

  /// No description provided for @resetPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We will email you a verification code.'**
  String get resetPasswordSubtitle;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @resetPasswordSuccess.
  ///
  /// In en, this message translates to:
  /// **'Password changed. You can sign in now.'**
  String get resetPasswordSuccess;

  /// No description provided for @backToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get backToSignIn;

  /// No description provided for @rememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember me'**
  String get rememberMe;

  /// No description provided for @subscriptionApplyFailed.
  ///
  /// In en, this message translates to:
  /// **'Subscription downloaded, but the new settings could not be applied. Please retry.'**
  String get subscriptionApplyFailed;

  /// No description provided for @subscriptionDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t download your subscription. Check your internet connection and try again.'**
  String get subscriptionDownloadFailed;

  /// No description provided for @appTranslocatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Move LongyunVPN to Applications'**
  String get appTranslocatedTitle;

  /// No description provided for @appTranslocatedMessage.
  ///
  /// In en, this message translates to:
  /// **'LongyunVPN was opened straight from the download or the disk image, so macOS is running it from a temporary, read-only copy. From there, TUN mode cannot be turned on, and Launch at startup stops working after a restart.\n\nQuit, drag LongyunVPN into the Applications folder, and open it from there.'**
  String get appTranslocatedMessage;

  /// No description provided for @quitAndMove.
  ///
  /// In en, this message translates to:
  /// **'Quit and move'**
  String get quitAndMove;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @proxyOnlyWarning.
  ///
  /// In en, this message translates to:
  /// **'Proxy only. WebRTC can expose your ISP address.'**
  String get proxyOnlyWarning;

  /// No description provided for @tunDnsWarning.
  ///
  /// In en, this message translates to:
  /// **'TUN is on without strict routing. DNS may reach your ISP.'**
  String get tunDnsWarning;

  /// No description provided for @enableStrictTun.
  ///
  /// In en, this message translates to:
  /// **'Enable TUN with strict routing'**
  String get enableStrictTun;

  /// No description provided for @proxyRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not restore the system proxy. Check your system proxy settings.'**
  String get proxyRestoreFailed;

  /// No description provided for @leakTestMismatch.
  ///
  /// In en, this message translates to:
  /// **'Different from the VPN exit. Check routing and split rules.'**
  String get leakTestMismatch;

  /// No description provided for @desktopKillSwitchDesc.
  ///
  /// In en, this message translates to:
  /// **'Use strict routing while TUN is active. On Windows this also restricts DNS outside TUN. Protection ends when TUN stops.'**
  String get desktopKillSwitchDesc;

  /// No description provided for @leakTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Leak test'**
  String get leakTestTitle;

  /// No description provided for @leakTestMenuDesc.
  ///
  /// In en, this message translates to:
  /// **'Check whether your traffic is really tunneled'**
  String get leakTestMenuDesc;

  /// No description provided for @leakTestIntro.
  ///
  /// In en, this message translates to:
  /// **'Checks whether your traffic is really going through the VPN by comparing your exit IP with direct IPv4/IPv6, WebRTC UDP STUN, and DNS probes.'**
  String get leakTestIntro;

  /// No description provided for @leakTestRun.
  ///
  /// In en, this message translates to:
  /// **'Run test'**
  String get leakTestRun;

  /// No description provided for @leakTestRunning.
  ///
  /// In en, this message translates to:
  /// **'Testing…'**
  String get leakTestRunning;

  /// No description provided for @leakTestNotConnected.
  ///
  /// In en, this message translates to:
  /// **'The VPN is not connected. Connect first, then run the test.'**
  String get leakTestNotConnected;

  /// No description provided for @leakTestVerdictProtected.
  ///
  /// In en, this message translates to:
  /// **'No mismatch found in the completed checks'**
  String get leakTestVerdictProtected;

  /// No description provided for @leakTestVerdictLeak.
  ///
  /// In en, this message translates to:
  /// **'Leak detected — your traffic is not going through the VPN'**
  String get leakTestVerdictLeak;

  /// No description provided for @leakTestVerdictWarn.
  ///
  /// In en, this message translates to:
  /// **'Possible leak — review the details below'**
  String get leakTestVerdictWarn;

  /// No description provided for @leakTestVerdictError.
  ///
  /// In en, this message translates to:
  /// **'Could not complete the test (network error)'**
  String get leakTestVerdictError;

  /// No description provided for @leakTestRowExitIp.
  ///
  /// In en, this message translates to:
  /// **'Exit IP (through VPN)'**
  String get leakTestRowExitIp;

  /// No description provided for @leakTestRowRealIp.
  ///
  /// In en, this message translates to:
  /// **'IP without the HTTP proxy'**
  String get leakTestRowRealIp;

  /// No description provided for @leakTestRowIpv6.
  ///
  /// In en, this message translates to:
  /// **'IPv6 exposure'**
  String get leakTestRowIpv6;

  /// No description provided for @leakTestRowDns.
  ///
  /// In en, this message translates to:
  /// **'DNS path (Fake-IP / UDP:53)'**
  String get leakTestRowDns;

  /// No description provided for @leakTestRowStun.
  ///
  /// In en, this message translates to:
  /// **'WebRTC / UDP STUN'**
  String get leakTestRowStun;

  /// No description provided for @leakTestDnsTunCaptured.
  ///
  /// In en, this message translates to:
  /// **'This lookup returned a Fake-IP address'**
  String get leakTestDnsTunCaptured;

  /// No description provided for @leakTestDnsMatchExit.
  ///
  /// In en, this message translates to:
  /// **'UDP DNS matched the VPN exit'**
  String get leakTestDnsMatchExit;

  /// No description provided for @leakTestDnsBypassWarn.
  ///
  /// In en, this message translates to:
  /// **'UDP:53 exposed outside HTTP proxy — enable TUN to tunnel DNS'**
  String get leakTestDnsBypassWarn;

  /// No description provided for @leakTestStunBlocked.
  ///
  /// In en, this message translates to:
  /// **'Direct UDP blocked — no WebRTC STUN leak'**
  String get leakTestStunBlocked;

  /// No description provided for @leakTestStunTunneled.
  ///
  /// In en, this message translates to:
  /// **'STUN UDP egress matches VPN exit'**
  String get leakTestStunTunneled;

  /// No description provided for @leakTestStunLeak.
  ///
  /// In en, this message translates to:
  /// **'WebRTC STUN exposes your real IP over UDP — enable TUN mode'**
  String get leakTestStunLeak;

  /// No description provided for @leakTestSameAsReal.
  ///
  /// In en, this message translates to:
  /// **'Same as your real IP'**
  String get leakTestSameAsReal;

  /// No description provided for @leakTestDiffersFromReal.
  ///
  /// In en, this message translates to:
  /// **'Different from your real IP'**
  String get leakTestDiffersFromReal;

  /// No description provided for @leakTestTunCapturesAll.
  ///
  /// In en, this message translates to:
  /// **'This probe matched the VPN exit'**
  String get leakTestTunCapturesAll;

  /// No description provided for @leakTestIpv6None.
  ///
  /// In en, this message translates to:
  /// **'No IPv6 result'**
  String get leakTestIpv6None;

  /// No description provided for @leakTestIpv6Exposed.
  ///
  /// In en, this message translates to:
  /// **'Public IPv6 reachable — may bypass the tunnel'**
  String get leakTestIpv6Exposed;

  /// No description provided for @leakTestCouldNotDetermine.
  ///
  /// In en, this message translates to:
  /// **'Could not determine'**
  String get leakTestCouldNotDetermine;

  /// No description provided for @leakTestUdp53Blocked.
  ///
  /// In en, this message translates to:
  /// **'UDP:53 blocked'**
  String get leakTestUdp53Blocked;

  /// No description provided for @leakTestUdpStunClosed.
  ///
  /// In en, this message translates to:
  /// **'UDP 19302 closed'**
  String get leakTestUdpStunClosed;

  /// No description provided for @leakTestFootnote.
  ///
  /// In en, this message translates to:
  /// **'Checks exit IP masking, direct IPv4/IPv6, Fake-IP/UDP:53 DNS path, and WebRTC STUN UDP reachability.'**
  String get leakTestFootnote;

  /// No description provided for @splitTunnelTitle.
  ///
  /// In en, this message translates to:
  /// **'Split tunnel'**
  String get splitTunnelTitle;

  /// No description provided for @splitTunnelMenuDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose which apps use the VPN'**
  String get splitTunnelMenuDesc;

  /// No description provided for @splitTunnelIntro.
  ///
  /// In en, this message translates to:
  /// **'Route specific apps around the VPN, or send only specific apps through it. Matches by process name and applies on desktop.'**
  String get splitTunnelIntro;

  /// No description provided for @splitTunnelModeOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get splitTunnelModeOff;

  /// No description provided for @splitTunnelModeExclude.
  ///
  /// In en, this message translates to:
  /// **'Exclude selected apps'**
  String get splitTunnelModeExclude;

  /// No description provided for @splitTunnelModeInclude.
  ///
  /// In en, this message translates to:
  /// **'Only selected apps'**
  String get splitTunnelModeInclude;

  /// No description provided for @splitTunnelModeOffDesc.
  ///
  /// In en, this message translates to:
  /// **'All traffic goes through the VPN.'**
  String get splitTunnelModeOffDesc;

  /// No description provided for @splitTunnelModeExcludeDesc.
  ///
  /// In en, this message translates to:
  /// **'Listed apps bypass the VPN; everything else is tunneled.'**
  String get splitTunnelModeExcludeDesc;

  /// No description provided for @splitTunnelModeIncludeDesc.
  ///
  /// In en, this message translates to:
  /// **'Only listed apps are tunneled; everything else goes direct.'**
  String get splitTunnelModeIncludeDesc;

  /// No description provided for @splitTunnelAppsHeader.
  ///
  /// In en, this message translates to:
  /// **'Apps'**
  String get splitTunnelAppsHeader;

  /// No description provided for @splitTunnelAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a process'**
  String get splitTunnelAddTitle;

  /// No description provided for @splitTunnelAddHint.
  ///
  /// In en, this message translates to:
  /// **'Process name, e.g. chrome.exe'**
  String get splitTunnelAddHint;

  /// No description provided for @splitTunnelEmptyList.
  ///
  /// In en, this message translates to:
  /// **'No apps added yet.'**
  String get splitTunnelEmptyList;

  /// No description provided for @splitTunnelFootnote.
  ///
  /// In en, this message translates to:
  /// **'Enter the exact process/executable name the system reports (for example “chrome.exe” on Windows, “Telegram” on macOS/Linux).'**
  String get splitTunnelFootnote;

  /// No description provided for @splitTunnelPickRunningApp.
  ///
  /// In en, this message translates to:
  /// **'Pick running app'**
  String get splitTunnelPickRunningApp;

  /// No description provided for @splitTunnelFilterProcessesHint.
  ///
  /// In en, this message translates to:
  /// **'Filter running processes…'**
  String get splitTunnelFilterProcessesHint;

  /// No description provided for @splitTunnelNoMatchingApps.
  ///
  /// In en, this message translates to:
  /// **'No matching running apps'**
  String get splitTunnelNoMatchingApps;

  /// No description provided for @orderCredited.
  ///
  /// In en, this message translates to:
  /// **'Applied as credit'**
  String get orderCredited;

  /// No description provided for @orderCreditedHint.
  ///
  /// In en, this message translates to:
  /// **'This order was applied as credit toward another upgrade.'**
  String get orderCreditedHint;

  /// No description provided for @orderStatusUnknownHint.
  ///
  /// In en, this message translates to:
  /// **'Could not verify this order\'s status. Please try again.'**
  String get orderStatusUnknownHint;

  /// No description provided for @statusTrafficExhausted.
  ///
  /// In en, this message translates to:
  /// **'Traffic exhausted'**
  String get statusTrafficExhausted;

  /// No description provided for @trafficExhaustedBannerHint.
  ///
  /// In en, this message translates to:
  /// **'You have used all data for this cycle. Reset traffic or upgrade to reconnect.'**
  String get trafficExhaustedBannerHint;

  /// No description provided for @trafficExhaustedServersMessage.
  ///
  /// In en, this message translates to:
  /// **'You have used all available data on your plan.\nReset traffic, wait for your next reset, or upgrade your plan to reconnect.'**
  String get trafficExhaustedServersMessage;

  /// No description provided for @deviceLimit.
  ///
  /// In en, this message translates to:
  /// **'Device limit'**
  String get deviceLimit;

  /// No description provided for @unlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get unlimited;

  /// No description provided for @resetsToday.
  ///
  /// In en, this message translates to:
  /// **'Resets today'**
  String get resetsToday;

  /// No description provided for @resetsInDays.
  ///
  /// In en, this message translates to:
  /// **'Resets in {count} days'**
  String resetsInDays(Object count);

  /// No description provided for @resetsInOneDay.
  ///
  /// In en, this message translates to:
  /// **'Resets in 1 day'**
  String get resetsInOneDay;

  /// No description provided for @dailyTraffic.
  ///
  /// In en, this message translates to:
  /// **'Daily traffic'**
  String get dailyTraffic;

  /// No description provided for @hideChart.
  ///
  /// In en, this message translates to:
  /// **'Hide chart'**
  String get hideChart;

  /// No description provided for @announcements.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get announcements;

  /// No description provided for @offlineCachedJustNow.
  ///
  /// In en, this message translates to:
  /// **'Offline · Cached just now'**
  String get offlineCachedJustNow;

  /// No description provided for @offlineCachedMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'Offline · Cached {count}m ago'**
  String offlineCachedMinutesAgo(Object count);

  /// No description provided for @offlineCachedHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'Offline · Cached {count}h ago'**
  String offlineCachedHoursAgo(Object count);

  /// No description provided for @offlineCachedDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'Offline · Cached {count}d ago'**
  String offlineCachedDaysAgo(Object count);

  /// No description provided for @offlineCachedSnapshot.
  ///
  /// In en, this message translates to:
  /// **'Offline · Cached data'**
  String get offlineCachedSnapshot;

  /// No description provided for @resumePayment.
  ///
  /// In en, this message translates to:
  /// **'Resume payment'**
  String get resumePayment;

  /// No description provided for @paymentReceivedUpdatingAccess.
  ///
  /// In en, this message translates to:
  /// **'Payment received · Updating access…'**
  String get paymentReceivedUpdatingAccess;

  /// No description provided for @accessSyncFailedHint.
  ///
  /// In en, this message translates to:
  /// **'Payment confirmed, but your account profile hasn\'t updated yet.'**
  String get accessSyncFailedHint;

  /// No description provided for @retrySync.
  ///
  /// In en, this message translates to:
  /// **'Retry sync'**
  String get retrySync;

  /// No description provided for @planSwitchConfirm.
  ///
  /// In en, this message translates to:
  /// **'Switching to a different plan will replace your current active subscription under upgrade rules. Continue?'**
  String get planSwitchConfirm;

  /// No description provided for @scanWithPaymentApp.
  ///
  /// In en, this message translates to:
  /// **'Scan with your payment app to finish checkout:'**
  String get scanWithPaymentApp;

  /// No description provided for @applyCoupon.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get applyCoupon;

  /// No description provided for @couponApplied.
  ///
  /// In en, this message translates to:
  /// **'Coupon applied: {name}'**
  String couponApplied(Object name);

  /// No description provided for @planPrice.
  ///
  /// In en, this message translates to:
  /// **'Plan price'**
  String get planPrice;

  /// No description provided for @couponDiscount.
  ///
  /// In en, this message translates to:
  /// **'Coupon discount'**
  String get couponDiscount;

  /// No description provided for @paymentFee.
  ///
  /// In en, this message translates to:
  /// **'Payment fee'**
  String get paymentFee;

  /// No description provided for @paymentFeeLabel.
  ///
  /// In en, this message translates to:
  /// **'Fee: {fee}'**
  String paymentFeeLabel(Object fee);

  /// No description provided for @totalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get totalLabel;

  /// No description provided for @commissionLabel.
  ///
  /// In en, this message translates to:
  /// **'Commission'**
  String get commissionLabel;

  /// No description provided for @preferencesSaved.
  ///
  /// In en, this message translates to:
  /// **'Preferences saved'**
  String get preferencesSaved;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @buyPlan.
  ///
  /// In en, this message translates to:
  /// **'Buy Plan'**
  String get buyPlan;

  /// No description provided for @nodes.
  ///
  /// In en, this message translates to:
  /// **'Nodes'**
  String get nodes;

  /// No description provided for @traffic.
  ///
  /// In en, this message translates to:
  /// **'Traffic'**
  String get traffic;

  /// No description provided for @inviteAndEarn.
  ///
  /// In en, this message translates to:
  /// **'Invite & Earn'**
  String get inviteAndEarn;

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// No description provided for @notConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get notConnected;

  /// No description provided for @ruleMode.
  ///
  /// In en, this message translates to:
  /// **'Rule Mode'**
  String get ruleMode;

  /// No description provided for @globalMode.
  ///
  /// In en, this message translates to:
  /// **'Global Mode'**
  String get globalMode;

  /// No description provided for @tunMode.
  ///
  /// In en, this message translates to:
  /// **'TUN Mode'**
  String get tunMode;

  /// No description provided for @switchNode.
  ///
  /// In en, this message translates to:
  /// **'Switch Node'**
  String get switchNode;

  /// No description provided for @downloadSpeed.
  ///
  /// In en, this message translates to:
  /// **'Download Speed'**
  String get downloadSpeed;

  /// No description provided for @uploadSpeed.
  ///
  /// In en, this message translates to:
  /// **'Upload Speed'**
  String get uploadSpeed;

  /// No description provided for @smartConnect.
  ///
  /// In en, this message translates to:
  /// **'Smart Connect'**
  String get smartConnect;

  /// No description provided for @untested.
  ///
  /// In en, this message translates to:
  /// **'Untested'**
  String get untested;

  /// No description provided for @noNodeSelected.
  ///
  /// In en, this message translates to:
  /// **'No node selected'**
  String get noNodeSelected;

  /// No description provided for @viewAllNodes.
  ///
  /// In en, this message translates to:
  /// **'View all nodes'**
  String get viewAllNodes;

  /// No description provided for @logOutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Log out of your account and remove this device\'s synced subscription profile?'**
  String get logOutConfirm;

  /// No description provided for @subscriptionRefreshed.
  ///
  /// In en, this message translates to:
  /// **'Subscription refreshed'**
  String get subscriptionRefreshed;

  /// No description provided for @dailyUsageHistory.
  ///
  /// In en, this message translates to:
  /// **'Daily usage history'**
  String get dailyUsageHistory;

  /// No description provided for @sessionTraffic.
  ///
  /// In en, this message translates to:
  /// **'Session traffic'**
  String get sessionTraffic;

  /// No description provided for @giftCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Gift Card'**
  String get giftCardTitle;

  /// No description provided for @collapseSidebar.
  ///
  /// In en, this message translates to:
  /// **'Collapse sidebar'**
  String get collapseSidebar;

  /// No description provided for @expandSidebar.
  ///
  /// In en, this message translates to:
  /// **'Expand sidebar'**
  String get expandSidebar;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// No description provided for @legalAndPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Legal & Privacy'**
  String get legalAndPrivacy;

  /// No description provided for @agreeToPoliciesLabel.
  ///
  /// In en, this message translates to:
  /// **'I agree to the'**
  String get agreeToPoliciesLabel;

  /// No description provided for @andWord.
  ///
  /// In en, this message translates to:
  /// **'and'**
  String get andWord;

  /// No description provided for @pleaseAgreeToPolicies.
  ///
  /// In en, this message translates to:
  /// **'Please agree to the Terms of Service and Privacy Policy to continue.'**
  String get pleaseAgreeToPolicies;

  /// No description provided for @vpnDisclosureTitle.
  ///
  /// In en, this message translates to:
  /// **'VPN Service & Privacy Notice'**
  String get vpnDisclosureTitle;

  /// No description provided for @vpnDisclosureBody.
  ///
  /// In en, this message translates to:
  /// **'LongyunVPN uses Android\'s system VpnService to establish an encrypted device-level tunnel for private and secure internet connectivity. We do not log your browsing activity or redirect traffic for advertising. Account email and subscription metadata are processed only to authenticate your account and deliver service.'**
  String get vpnDisclosureBody;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete your account and associated data'**
  String get deleteAccountSubtitle;

  /// No description provided for @deleteAccountConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Account?'**
  String get deleteAccountConfirmTitle;

  /// No description provided for @deleteAccountConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This will submit a permanent account deletion request for {email}. Your account profile, active sessions, and subscription data will be permanently erased within 72 hours. This action cannot be undone.'**
  String deleteAccountConfirmBody(Object email);

  /// No description provided for @deleteAccountSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Account deletion request submitted. You have been signed out.'**
  String get deleteAccountSubmitted;

  /// No description provided for @deleteAccountSubmitFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not submit the request automatically. You can complete account deletion on our website.'**
  String get deleteAccountSubmitFailed;

  /// No description provided for @openWebDeletionPage.
  ///
  /// In en, this message translates to:
  /// **'Open Web Deletion Page'**
  String get openWebDeletionPage;

  /// No description provided for @playStorePlanManagementHint.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions are managed through your existing LongyunVPN account. Tap Refresh after making any changes to sync your access.'**
  String get playStorePlanManagementHint;

  /// No description provided for @subscriptionStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscription Status'**
  String get subscriptionStatusTitle;

  /// No description provided for @generalSection.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get generalSection;

  /// No description provided for @connectionSection.
  ///
  /// In en, this message translates to:
  /// **'Connection'**
  String get connectionSection;

  /// No description provided for @diagnosticsAndMoreSection.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics & More'**
  String get diagnosticsAndMoreSection;

  /// No description provided for @blockQuic.
  ///
  /// In en, this message translates to:
  /// **'Block QUIC (HTTP/3)'**
  String get blockQuic;

  /// No description provided for @blockQuicDesc.
  ///
  /// In en, this message translates to:
  /// **'Blocks UDP port 443 in Rule and Global modes. Apps may switch to TCP.'**
  String get blockQuicDesc;

  /// No description provided for @accountAndSecuritySection.
  ///
  /// In en, this message translates to:
  /// **'Account & Security'**
  String get accountAndSecuritySection;

  /// No description provided for @activeSessions.
  ///
  /// In en, this message translates to:
  /// **'Active Sessions'**
  String get activeSessions;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// No description provided for @expiryEmailReminders.
  ///
  /// In en, this message translates to:
  /// **'Expiry email reminders'**
  String get expiryEmailReminders;

  /// No description provided for @lowTrafficEmailReminders.
  ///
  /// In en, this message translates to:
  /// **'Low-traffic email reminders'**
  String get lowTrafficEmailReminders;

  /// No description provided for @subscriptionCountdown.
  ///
  /// In en, this message translates to:
  /// **'Subscription Countdown'**
  String get subscriptionCountdown;

  /// No description provided for @countdownDays.
  ///
  /// In en, this message translates to:
  /// **'DAYS'**
  String get countdownDays;

  /// No description provided for @countdownHours.
  ///
  /// In en, this message translates to:
  /// **'HRS'**
  String get countdownHours;

  /// No description provided for @countdownMinutes.
  ///
  /// In en, this message translates to:
  /// **'MIN'**
  String get countdownMinutes;

  /// No description provided for @countdownSeconds.
  ///
  /// In en, this message translates to:
  /// **'SEC'**
  String get countdownSeconds;

  /// No description provided for @vpnDisclosureBodyDesktop.
  ///
  /// In en, this message translates to:
  /// **'LongyunVPN creates an encrypted proxy or TUN tunnel on your computer for private and secure internet connectivity. We do not log your browsing activity or redirect traffic for advertising. Account email and subscription metadata are processed only to authenticate your account and deliver service.'**
  String get vpnDisclosureBodyDesktop;

  /// No description provided for @systemProxyDescDesktop.
  ///
  /// In en, this message translates to:
  /// **'Configure the OS system proxy to route traffic through LongyunVPN'**
  String get systemProxyDescDesktop;

  /// No description provided for @systemProxyFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to enable system proxy'**
  String get systemProxyFailed;

  /// No description provided for @invalidFormatTip.
  ///
  /// In en, this message translates to:
  /// **'Invalid format'**
  String get invalidFormatTip;

  /// No description provided for @loopbackToolMissing.
  ///
  /// In en, this message translates to:
  /// **'Loopback utility not found'**
  String get loopbackToolMissing;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'bn',
    'en',
    'ja',
    'ko',
    'ru',
    'vi',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.countryCode) {
          case 'CN':
            return AppLocalizationsZhCn();
          case 'TW':
            return AppLocalizationsZhTw();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'ru':
      return AppLocalizationsRu();
    case 'vi':
      return AppLocalizationsVi();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
