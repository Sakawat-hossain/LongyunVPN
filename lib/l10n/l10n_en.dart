// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get androidVpnTitle => 'VPN privacy notice';

  @override
  String get androidTunnelNotice =>
      'LongyunVPN uses Android’s VpnService to send selected apps’ traffic and destination addresses through an encrypted tunnel to your chosen VPN server. Excluded apps and direct routes use your regular network.\n\nWe temporarily use your IP address to enforce device limits and prevent abuse. We count uploaded and downloaded bytes toward your data allowance.\n\nTo show your connection location, we share your network or VPN IP address with ipwho.is during each IP check. You can disconnect at any time.';

  @override
  String get declineVpn => 'Decline';

  @override
  String get allowVpn => 'Allow VPN';

  @override
  String get appListNotice =>
      'To choose which apps use the VPN, LongyunVPN reads the apps with launcher icons on your device. The list is processed locally for routing.';

  @override
  String get showApps => 'Show apps';

  @override
  String get probeNotice =>
      'This test contacts ipify and Google DNS and STUN services. Depending on routing, they may see your regular IP address or your VPN exit address.';

  @override
  String get rule => 'Rule';

  @override
  String get global => 'Global';

  @override
  String get direct => 'Direct';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get proxies => 'Servers';

  @override
  String get premium => 'Premium';

  @override
  String get profile => 'Profile';

  @override
  String get profiles => 'Profiles';

  @override
  String get tools => 'Tools';

  @override
  String get logs => 'Logs';

  @override
  String get logsDesc => 'Log capture records';

  @override
  String get resources => 'Resources';

  @override
  String get resourcesDesc => 'External resource related info';

  @override
  String get trafficUsage => 'Traffic usage';

  @override
  String get networkSpeed => 'Network speed';

  @override
  String get outboundMode => 'Outbound mode';

  @override
  String get networkDetection => 'Network detection';

  @override
  String get upload => 'Upload';

  @override
  String get download => 'Download';

  @override
  String get nullProfileDesc => 'No profile, Please add a profile';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get defaultText => 'Default';

  @override
  String get more => 'More';

  @override
  String get other => 'Other';

  @override
  String get about => 'About';

  @override
  String get en => 'English';

  @override
  String get ja => 'Japanese';

  @override
  String get ru => 'Russian';

  @override
  String get zh_CN => 'Simplified Chinese';

  @override
  String get zh_TW => 'Traditional Chinese';

  @override
  String get ko => 'Korean';

  @override
  String get vi => 'Vietnamese';

  @override
  String get bn => 'Bengali';

  @override
  String get theme => 'Theme';

  @override
  String get themeDesc => 'Set dark mode,adjust the color';

  @override
  String get overrideConfig => 'Override';

  @override
  String get allowLan => 'Allow LAN';

  @override
  String get allowLanDesc => 'Allow access proxy through the LAN';

  @override
  String get tun => 'TUN';

  @override
  String get tunDesc => 'only effective in administrator mode';

  @override
  String get minimizeOnExit => 'Minimize on exit';

  @override
  String get minimizeOnExitDesc => 'Modify the default system exit event';

  @override
  String get autoLaunch => 'Auto launch';

  @override
  String get autoLaunchDesc => 'Follow the system self startup';

  @override
  String get silentLaunch => 'Silent Launch';

  @override
  String get silentLaunchDesc => 'Start in the background';

  @override
  String get autoRun => 'Auto Run';

  @override
  String get autoRunDesc => 'Automatically connect when the application opens';

  @override
  String get logcat => 'Logcat';

  @override
  String get logcatDesc => 'Disabling will hide the log entry';

  @override
  String get autoCheckUpdate => 'Auto check updates';

  @override
  String get autoCheckUpdateDesc =>
      'Auto check for updates when the app starts';

  @override
  String get accessControl => 'Access Control';

  @override
  String get accessControlDesc => 'Configure application access proxy';

  @override
  String get application => 'Application';

  @override
  String get applicationDesc => 'Modify application related settings';

  @override
  String get edit => 'Edit';

  @override
  String get confirm => 'Confirm';

  @override
  String get update => 'Update';

  @override
  String get add => 'Add';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get seconds => 'Seconds';

  @override
  String get qrcode => 'QR code';

  @override
  String get qrcodeDesc => 'Scan QR code to obtain profile';

  @override
  String get url => 'URL';

  @override
  String get urlDesc => 'Obtain profile through URL';

  @override
  String get file => 'File';

  @override
  String get fileDesc => 'Directly upload profile';

  @override
  String get name => 'Name';

  @override
  String get profileNameNullValidationDesc => 'Please input the profile name';

  @override
  String get profileUrlNullValidationDesc => 'Please input the profile URL';

  @override
  String get profileUrlInvalidValidationDesc =>
      'Please input a valid profile URL';

  @override
  String get autoUpdate => 'Auto update';

  @override
  String get autoUpdateInterval => 'Auto update interval (minutes)';

  @override
  String get profileAutoUpdateIntervalNullValidationDesc =>
      'Please enter the auto update interval time';

  @override
  String get profileAutoUpdateIntervalInvalidValidationDesc =>
      'Please input a valid interval time format';

  @override
  String get themeMode => 'Theme mode';

  @override
  String get themeColor => 'Theme color';

  @override
  String get preview => 'Preview';

  @override
  String get auto => 'Auto';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get importFromURL => 'Import from URL';

  @override
  String get submit => 'Submit';

  @override
  String get doYouWantToPass => 'Do you want to pass';

  @override
  String get create => 'Create';

  @override
  String get pleaseUploadValidQrcode => 'Please upload a valid QR code';

  @override
  String get blacklistMode => 'Blacklist mode';

  @override
  String get whitelistMode => 'Whitelist mode';

  @override
  String get selectAll => 'Select all';

  @override
  String get cancelSelectAll => 'Cancel select all';

  @override
  String get appAccessControl => 'App access control';

  @override
  String get accessControlAllowDesc => 'Only allow selected app to enter VPN';

  @override
  String get accessControlNotAllowDesc =>
      'The selected application will be excluded from VPN';

  @override
  String get selected => 'Selected';

  @override
  String get proxyPort => 'Proxy Port';

  @override
  String get port => 'Port';

  @override
  String get logLevel => 'LogLevel';

  @override
  String get show => 'Show';

  @override
  String get hide => 'Hide';

  @override
  String get exit => 'Exit';

  @override
  String get systemProxy => 'System proxy';

  @override
  String get project => 'Project';

  @override
  String get core => 'Core';

  @override
  String get tabAnimation => 'Tab animation';

  @override
  String get desc =>
      'LongyunVPN provides fast, secure, and reliable VPN services to protect your online privacy and enhance your internet experience. With optimized servers and modern security technology, we help users connect safely and access the internet freely from anywhere.\n\nOur goal is to deliver a simple, stable, and trusted VPN solution with continuous improvements for a better online experience.';

  @override
  String get startVpn => 'Starting VPN...';

  @override
  String get stopVpn => 'Stopping VPN...';

  @override
  String get compatible => 'Compatibility mode';

  @override
  String get notSelectedTip => 'The current proxy group cannot be selected.';

  @override
  String get tip => 'Tip';

  @override
  String get account => 'Account';

  @override
  String get backup => 'Backup';

  @override
  String get backupSuccess => 'Backup success';

  @override
  String get noInfo => 'No info';

  @override
  String get pleaseBindWebDAV => 'Please bind WebDAV';

  @override
  String get bind => 'Bind';

  @override
  String get connectivity => 'Connectivity：';

  @override
  String get webDAVConfiguration => 'WebDAV configuration';

  @override
  String get address => 'Address';

  @override
  String get addressHelp => 'WebDAV server address';

  @override
  String get addressTip => 'Please enter a valid WebDAV address';

  @override
  String get password => 'Password';

  @override
  String get checkUpdate => 'Check for updates';

  @override
  String get rateUs => 'Rate us';

  @override
  String get googlePlayUnavailable =>
      'Couldn’t open Google Play. Please try again.';

  @override
  String get discoverNewVersion => 'Discover the new version';

  @override
  String get checkUpdateError =>
      'The current application is already the latest version';

  @override
  String get checkUpdateFailed => 'Could not check for updates';

  @override
  String get pruneCacheDone => 'Cache pruned';

  @override
  String get logsTestDone => 'Test logs added';

  @override
  String get goDownload => 'Go to download';

  @override
  String get unknown => 'Unknown';

  @override
  String get country => 'Country';

  @override
  String get search => 'Search';

  @override
  String get allowBypass => 'Allow applications to bypass VPN';

  @override
  String get allowBypassDesc => 'Some apps can bypass VPN when turned on';

  @override
  String get externalController => 'ExternalController';

  @override
  String get externalControllerDesc =>
      'Once enabled, the Clash kernel can be controlled on port 9090';

  @override
  String get ipv6Desc =>
      'When turned on it will be able to receive IPv6 traffic';

  @override
  String get app => 'App';

  @override
  String get general => 'General';

  @override
  String get systemProxyDesc => 'Attach HTTP proxy to VpnService';

  @override
  String get unifiedDelay => 'Unified delay';

  @override
  String get unifiedDelayDesc => 'Remove extra delays such as handshaking';

  @override
  String get tcpConcurrent => 'TCP concurrent';

  @override
  String get tcpConcurrentDesc => 'Enabling it will allow TCP concurrency';

  @override
  String get geodataLoader => 'Geo Low Memory Mode';

  @override
  String get geodataLoaderDesc => 'Enabling will use the Geo low memory loader';

  @override
  String get requests => 'Requests';

  @override
  String get requestsDesc => 'View recently request records';

  @override
  String get findProcessMode => 'Find process';

  @override
  String get init => 'Init';

  @override
  String get infiniteTime => 'Long term effective';

  @override
  String get connections => 'Connections';

  @override
  String get connectionsDesc => 'View current connections data';

  @override
  String get intranetIP => 'Intranet IP';

  @override
  String get view => 'View';

  @override
  String get cut => 'Cut';

  @override
  String get copy => 'Copy';

  @override
  String get paste => 'Paste';

  @override
  String get testUrl => 'Test url';

  @override
  String get sync => 'Sync';

  @override
  String get exclude => 'Hidden from recent tasks';

  @override
  String get excludeDesc =>
      'When the app is in the background, the app is hidden from the recent task';

  @override
  String get expand => 'Standard';

  @override
  String get shrink => 'Shrink';

  @override
  String get min => 'Min';

  @override
  String get tab => 'Tab';

  @override
  String get list => 'List';

  @override
  String get delay => 'Delay';

  @override
  String get style => 'Style';

  @override
  String get size => 'Size';

  @override
  String get sort => 'Sort';

  @override
  String get columns => 'Columns';

  @override
  String get proxyGroup => 'Proxy group';

  @override
  String get go => 'Go';

  @override
  String get externalLink => 'External link';

  @override
  String get otherContributors => 'Other contributors';

  @override
  String get autoCloseConnections => 'Auto close connections';

  @override
  String get autoCloseConnectionsDesc =>
      'Auto close connections after change node';

  @override
  String get onlyStatisticsProxy => 'Only statistics proxy';

  @override
  String get onlyStatisticsProxyDesc =>
      'When turned on, only statistics proxy traffic';

  @override
  String get pureBlackMode => 'Pure black mode';

  @override
  String get keepAliveIntervalDesc => 'Tcp keep alive interval';

  @override
  String get entries => ' entries';

  @override
  String get local => 'Local';

  @override
  String get remote => 'Remote';

  @override
  String get remoteBackupDesc => 'Backup local data to WebDAV';

  @override
  String get localBackupDesc => 'Backup local data to local';

  @override
  String get mode => 'Mode';

  @override
  String get time => 'Time';

  @override
  String get source => 'Source';

  @override
  String get action => 'Action';

  @override
  String get intelligentSelected => 'Intelligent selection';

  @override
  String get clipboardImport => 'Clipboard import';

  @override
  String get clipboardExport => 'Export clipboard';

  @override
  String get layout => 'Layout';

  @override
  String get tight => 'Tight';

  @override
  String get standard => 'Standard';

  @override
  String get loose => 'Loose';

  @override
  String get profilesSort => 'Profiles sort';

  @override
  String get start => 'Start';

  @override
  String get stop => 'Stop';

  @override
  String get dnsDesc => 'Update DNS related settings';

  @override
  String get key => 'Key';

  @override
  String get value => 'Value';

  @override
  String get hostsDesc => 'Add Hosts';

  @override
  String get vpnTip => 'Changes take effect after restarting the VPN';

  @override
  String get vpnEnableDesc =>
      'Auto routes all system traffic through VpnService';

  @override
  String get options => 'Options';

  @override
  String get loopback => 'Loopback unlock tool';

  @override
  String get loopbackDesc => 'Used for UWP loopback unlocking';

  @override
  String get providers => 'Providers';

  @override
  String get proxyProviders => 'Proxy providers';

  @override
  String get ruleProviders => 'Rule providers';

  @override
  String get overrideDns => 'Override Dns';

  @override
  String get overrideDnsDesc =>
      'Override profile DNS settings with the options below';

  @override
  String get status => 'Status';

  @override
  String get statusDesc => 'System DNS will be used when turned off';

  @override
  String get preferH3Desc => 'Prioritize the use of DOH\'s http/3';

  @override
  String get respectRules => 'Respect rules';

  @override
  String get respectRulesDesc =>
      'DNS connection following rules, need to configure proxy-server-nameserver';

  @override
  String get dnsMode => 'DNS mode';

  @override
  String get fakeipRange => 'Fakeip range';

  @override
  String get fakeipFilter => 'Fakeip filter';

  @override
  String get defaultNameserver => 'Default nameserver';

  @override
  String get defaultNameserverDesc => 'For resolving DNS server';

  @override
  String get nameserver => 'Nameserver';

  @override
  String get nameserverDesc => 'For resolving domain';

  @override
  String get useHosts => 'Use hosts';

  @override
  String get useSystemHosts => 'Use system hosts';

  @override
  String get nameserverPolicy => 'Nameserver policy';

  @override
  String get nameserverPolicyDesc =>
      'Specify the corresponding nameserver policy';

  @override
  String get proxyNameserver => 'Proxy nameserver';

  @override
  String get proxyNameserverDesc => 'Domain for resolving proxy nodes';

  @override
  String get fallback => 'Fallback';

  @override
  String get fallbackDesc => 'Generally use offshore DNS';

  @override
  String get fallbackFilter => 'Fallback filter';

  @override
  String get geoipCode => 'Geoip code';

  @override
  String get ipcidr => 'Ipcidr';

  @override
  String get domain => 'Domain';

  @override
  String get reset => 'Reset';

  @override
  String get action_view => 'Show/Hide';

  @override
  String get action_start => 'Start/Stop';

  @override
  String get action_mode => 'Switch mode';

  @override
  String get action_proxy => 'System proxy';

  @override
  String get action_tun => 'TUN';

  @override
  String get disclaimer => 'Disclaimer';

  @override
  String get disclaimerDesc =>
      'LongyunVPN is a VPN service designed to provide secure, private, and reliable internet access for users. This service is intended for legitimate purposes, including privacy protection, secure browsing, and improving online connectivity.\n\nUsers are responsible for complying with the laws and regulations of their own country or region while using LongyunVPN. LongyunVPN does not encourage or support any illegal activities, misuse, or violation of applicable laws.\n\nLongyunVPN is not responsible for any misuse of the service by users or any consequences resulting from activities performed through the VPN connection. By using this service, users agree to follow the terms of service and use the VPN responsibly.';

  @override
  String get agree => 'Agree';

  @override
  String get hotkeyManagement => 'Hotkey Management';

  @override
  String get hotkeyManagementDesc => 'Use keyboard to control applications';

  @override
  String get pressKeyboard => 'Please press the keyboard.';

  @override
  String get inputCorrectHotkey => 'Please enter the correct hotkey';

  @override
  String get hotkeyConflict => 'Hotkey conflict';

  @override
  String get remove => 'Remove';

  @override
  String get noHotKey => 'No HotKey';

  @override
  String get noNetwork => 'No network';

  @override
  String get ipv6InboundDesc => 'Allow IPv6 inbound';

  @override
  String get exportLogs => 'Export logs';

  @override
  String get copyEffectiveConfig => 'Copy effective config';

  @override
  String get exportEffectiveConfig => 'Export effective config';

  @override
  String get exportCrashLog => 'Export crash log';

  @override
  String get noCrashLog => 'No crash log yet';

  @override
  String get exportSuccess => 'Export Success';

  @override
  String get iconStyle => 'Icon style';

  @override
  String get onlyIcon => 'Icon';

  @override
  String get stackMode => 'Stack mode';

  @override
  String get network => 'Network';

  @override
  String get networkDesc => 'Modify network-related settings';

  @override
  String get bypassDomain => 'Bypass domain';

  @override
  String get bypassDomainDesc =>
      'Only takes effect when the system proxy is enabled';

  @override
  String get resetTip => 'Make sure to reset';

  @override
  String get icon => 'Icon';

  @override
  String get noData => 'No data';

  @override
  String get fontFamily => 'FontFamily';

  @override
  String get toggle => 'Toggle';

  @override
  String get system => 'System';

  @override
  String get routeMode => 'Route mode';

  @override
  String get routeMode_bypassPrivate => 'Bypass private route address';

  @override
  String get routeMode_config => 'Use config';

  @override
  String get routeAddress => 'Route address';

  @override
  String get routeAddressDesc => 'Config listen route address';

  @override
  String get pleaseInputAdminPassword => 'Please enter the admin password';

  @override
  String get copyEnvVar => 'Copying environment variables';

  @override
  String get memoryInfo => 'Memory info';

  @override
  String get cancel => 'Cancel';

  @override
  String get fileIsUpdate =>
      'The file has been modified. Do you want to save the changes?';

  @override
  String get profileHasUpdate =>
      'The profile has been modified. Do you want to disable auto update?';

  @override
  String get hasCacheChange => 'Do you want to cache the changes?';

  @override
  String get copySuccess => 'Copy success';

  @override
  String get copyLink => 'Copy link';

  @override
  String get exportFile => 'Export file';

  @override
  String get cacheCorrupt => 'The cache is corrupt. Do you want to clear it?';

  @override
  String get detectionTip => 'Relying on third-party api is for reference only';

  @override
  String get listen => 'Listen';

  @override
  String get undo => 'undo';

  @override
  String get redo => 'redo';

  @override
  String get none => 'none';

  @override
  String get basicConfig => 'Basic configuration';

  @override
  String get basicConfigDesc => 'Modify the basic configuration globally';

  @override
  String get advancedConfig => 'Advanced configuration';

  @override
  String get advancedConfigDesc => 'Provide diverse configuration options';

  @override
  String selectedCountTitle(Object count) {
    return '$count items have been selected';
  }

  @override
  String get addRule => 'Add rule';

  @override
  String get ruleName => 'Rule name';

  @override
  String get content => 'Content';

  @override
  String get subRule => 'Sub rule';

  @override
  String get ruleTarget => 'Rule target';

  @override
  String get sourceIp => 'Source IP';

  @override
  String get noResolve => 'No resolve IP';

  @override
  String get saveChanges => 'Do you want to save the changes?';

  @override
  String get findProcessModeDesc =>
      'There is a certain performance loss after opening';

  @override
  String get tabAnimationDesc => 'Effective only in mobile view';

  @override
  String get colorSchemes => 'Color schemes';

  @override
  String get palette => 'Palette';

  @override
  String get tonalSpotScheme => 'TonalSpot';

  @override
  String get fidelityScheme => 'Fidelity';

  @override
  String get monochromeScheme => 'Monochrome';

  @override
  String get neutralScheme => 'Neutral';

  @override
  String get vibrantScheme => 'Vibrant';

  @override
  String get expressiveScheme => 'Expressive';

  @override
  String get contentScheme => 'Content';

  @override
  String get rainbowScheme => 'Rainbow';

  @override
  String get fruitSaladScheme => 'FruitSalad';

  @override
  String get developerMode => 'Developer mode';

  @override
  String get developerModeEnableTip => 'Developer mode is enabled.';

  @override
  String get messageTest => 'Message test';

  @override
  String get messageTestTip => 'This is a message.';

  @override
  String get clearData => 'Clear Data';

  @override
  String get textScale => 'Text Scaling';

  @override
  String get internet => 'Internet';

  @override
  String get systemApp => 'System APP';

  @override
  String get noNetworkApp => 'No network APP';

  @override
  String get restoreStrategy => 'Restore strategy';

  @override
  String get restoreStrategy_override => 'Override';

  @override
  String get restoreStrategy_compatible => 'Compatible';

  @override
  String get logsTest => 'Logs test';

  @override
  String emptyTip(Object label) {
    return '$label cannot be empty';
  }

  @override
  String urlTip(Object label) {
    return '$label must be a url';
  }

  @override
  String numberTip(Object label) {
    return '$label must be a number';
  }

  @override
  String get interval => 'Interval';

  @override
  String existsTip(Object label) {
    return 'Current $label already exists';
  }

  @override
  String deleteTip(Object label) {
    return 'Are you sure you want to delete the current $label?';
  }

  @override
  String deleteMultipTip(Object label) {
    return 'Are you sure you want to delete the selected $label?';
  }

  @override
  String nullTip(Object label) {
    return 'No $label yet';
  }

  @override
  String get script => 'Script';

  @override
  String get color => 'Color';

  @override
  String get rename => 'Rename';

  @override
  String get unnamed => 'Unnamed';

  @override
  String get pleaseEnterScriptName => 'Please enter a script name';

  @override
  String get mixedPort => 'Mixed Port';

  @override
  String get socksPort => 'Socks Port';

  @override
  String get redirPort => 'Redir Port';

  @override
  String get tproxyPort => 'Tproxy Port';

  @override
  String portTip(Object label) {
    return '$label must be between 1024 and 65535';
  }

  @override
  String get portConflictTip => 'Please enter a different port';

  @override
  String get import => 'Import';

  @override
  String get importFile => 'Import from file';

  @override
  String get importUrl => 'Import from URL';

  @override
  String get autoSetSystemDns => 'Auto set system DNS';

  @override
  String details(Object label) {
    return '$label details';
  }

  @override
  String get creationTime => 'Creation time';

  @override
  String get process => 'Process';

  @override
  String get host => 'Host';

  @override
  String get destination => 'Destination';

  @override
  String get destinationGeoIP => 'Destination GeoIP';

  @override
  String get destinationIPASN => 'Destination IPASN';

  @override
  String get specialProxy => 'Special proxy';

  @override
  String get specialRules => 'special rules';

  @override
  String get remoteDestination => 'Remote destination';

  @override
  String get networkType => 'Network type';

  @override
  String get proxyChains => 'Proxy chains';

  @override
  String get log => 'Log';

  @override
  String get connection => 'Connection';

  @override
  String get request => 'Request';

  @override
  String get connected => 'Connected';

  @override
  String get disconnected => 'Disconnected';

  @override
  String get connecting => 'Connecting...';

  @override
  String get restartCoreTip => 'Are you sure you want to restart the core?';

  @override
  String get forceRestartCoreTip =>
      'Are you sure you want to force restart the core?';

  @override
  String get dnsHijacking => 'DNS hijacking';

  @override
  String get coreStatus => 'Core status';

  @override
  String get coreStartFailed =>
      'Couldn\'t start the VPN core. Please try again.';

  @override
  String get appendSystemDns => 'Append System DNS';

  @override
  String get appendSystemDnsTip =>
      'Append the device\'s system DNS servers alongside configured DNS';

  @override
  String get editRule => 'Edit rule';

  @override
  String get overrideMode => 'Override mode';

  @override
  String get standardModeDesc =>
      'Standard mode, override basic configuration, provide simple rule addition capability';

  @override
  String get scriptModeDesc =>
      'Script mode, use external extension scripts, provide one-click override configuration capability';

  @override
  String get addedRules => 'Added rules';

  @override
  String get controlGlobalAddedRules => 'Control global added rules';

  @override
  String get overrideScript => 'Override script';

  @override
  String get goToConfigureScript => 'Go to configure script';

  @override
  String get editGlobalRules => 'Edit global rules';

  @override
  String get externalFetch => 'External fetch';

  @override
  String get confirmClearAllData => 'Are you sure you want to clear all data?';

  @override
  String get loading => 'Loading...';

  @override
  String get loadTest => 'Load test';

  @override
  String yearsAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years ago',
      one: '1 year ago',
    );
    return '$_temp0';
  }

  @override
  String monthsAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months ago',
      one: '1 month ago',
    );
    return '$_temp0';
  }

  @override
  String daysAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String hoursAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String minutesAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String get justNow => 'Just now';

  @override
  String get noLongerRemind => 'Don\'t remind again';

  @override
  String get skipThisVersion => 'Skip this version';

  @override
  String get accessControlSettings => 'Access Control Settings';

  @override
  String get turnOn => 'Turn On';

  @override
  String get turnOff => 'Turn Off';

  @override
  String get vpnConfigChangeDetected => 'VPN configuration change detected';

  @override
  String get restart => 'Restart';

  @override
  String get speedStatistics => 'Speed statistics';

  @override
  String get resetPageChangesTip =>
      'The current page has changes. Are you sure you want to reset?';

  @override
  String get overwriteTypeCustom => 'Custom';

  @override
  String get overwriteTypeCustomDesc =>
      'Custom mode, fully customize proxy groups and rules';

  @override
  String get unknownNetworkError => 'Unknown network error';

  @override
  String get restoreException => 'Recovery exception';

  @override
  String get networkException =>
      'Network exception, please check your connection and try again';

  @override
  String get invalidBackupFile => 'Invalid backup file';

  @override
  String get pruneCache => 'Prune cache';

  @override
  String get backupAndRestore => 'Backup and Restore';

  @override
  String get backupAndRestoreDesc => 'Sync data via WebDAV or files';

  @override
  String get restore => 'Restore';

  @override
  String get restoreSuccess => 'Restore success';

  @override
  String get restoreFromWebDAVDesc => 'Restore data via WebDAV';

  @override
  String get restoreFromFileDesc => 'Restore data via file';

  @override
  String get restoreOnlyConfig => 'Restore configuration files only';

  @override
  String get restoreAllData => 'Restore all data';

  @override
  String get addProfile => 'Add Profile';

  @override
  String get delayTest => 'Delay Test';

  @override
  String get proxyGroupEmpty => 'Proxy group is empty';

  @override
  String get proxyGroupNameEmpty => 'Proxy group name cannot be empty';

  @override
  String get proxyGroupNameDuplicate => 'Proxy group name is duplicate';

  @override
  String get confirmExitWindow =>
      'Are you sure you want to exit the current window?';

  @override
  String get dataChangedSave => 'Data changes detected, do you want to save?';

  @override
  String get selectProxyProviders => 'Select proxy providers';

  @override
  String get proxyFilter => 'Proxy filter';

  @override
  String get optional => 'Optional';

  @override
  String get maxFailedTimes => 'Max failed times';

  @override
  String get testInterval => 'Test interval';

  @override
  String get excludeProxyFilter => 'Exclude proxy filter';

  @override
  String get excludeType => 'Exclude type';

  @override
  String get expectedStatus => 'Expected status';

  @override
  String get selectProxies => 'Select proxies';

  @override
  String get inputProxyGroupName => 'Input proxy group name';

  @override
  String get hideFromList => 'Hide from list';

  @override
  String get testWhenUsed => 'Test when used';

  @override
  String get disableUDP => 'Disable UDP';

  @override
  String get confirmDeleteProxyGroup =>
      'Are you sure you want to delete the current proxy group?';

  @override
  String get ruleEmpty => 'Rule is empty';

  @override
  String get inputRuleContent => 'Input rule content';

  @override
  String get ruleSet => 'Rule set';

  @override
  String get selectRuleSet => 'Please select rule set';

  @override
  String get splitStrategy => 'Split strategy';

  @override
  String get selectSplitStrategy => 'Please select split strategy';

  @override
  String get selectSubRule => 'Please select sub rule';

  @override
  String get noResolveHostname => 'No resolve hostname';

  @override
  String get matchSourceIp => 'Match source IP';

  @override
  String get basicInfo => 'Basic info';

  @override
  String get additionalParameters => 'Additional parameters';

  @override
  String get proxyType => 'Proxy type';

  @override
  String get basicStrategy => 'Basic strategy';

  @override
  String get editProxy => 'Edit proxy';

  @override
  String get includeAllProxyProviders => 'Include all proxy providers';

  @override
  String get includeAllProxyProvidersTip =>
      'When enabled, it will override the imported proxy providers';

  @override
  String get addProxyProviders => 'Add proxy providers';

  @override
  String get includeAllProxies => 'Include all proxies';

  @override
  String get includeAllProxiesTip =>
      'Import all proxies not containing proxy groups, additional proxy groups can be added below';

  @override
  String get proxiesEmpty => 'Proxies is empty';

  @override
  String get addProxies => 'Add proxies';

  @override
  String get addProxyGroup => 'Add proxy group';

  @override
  String get editProxyGroup => 'Edit proxy group';

  @override
  String get confirmOverwriteTip =>
      'Existing data will be overwritten after confirmation';

  @override
  String get configDataDetected => 'Data detected in configuration';

  @override
  String get quickFill => 'Quick fill';

  @override
  String get iconUrl => 'Icon URL';

  @override
  String get iconRecords => 'Icon records';

  @override
  String get noRecords => 'No records';

  @override
  String get custom => 'Custom';

  @override
  String get ruleActionDomainDesc => 'Match full domain';

  @override
  String get ruleActionDomainSuffixDesc => 'Match domain suffix';

  @override
  String get ruleActionDomainKeywordDesc => 'Match domain keyword';

  @override
  String get ruleActionDomainRegexDesc =>
      'Wildcard match, only supports * and ? wildcards';

  @override
  String get ruleActionGeositeDesc => 'Match domains within Geosite';

  @override
  String get ruleActionIpCidrDesc => 'Match IP address range';

  @override
  String get ruleActionIpCidr6Desc =>
      'Match IP address range, IP-CIDR6 is just an alias';

  @override
  String get ruleActionIpSuffixDesc => 'Match IP suffix range';

  @override
  String get ruleActionIpAsnDesc => 'Match IP\'s ASN';

  @override
  String get ruleActionGeoipDesc => 'Match IP\'s country code';

  @override
  String get ruleActionSrcGeoipDesc => 'Match source IP\'s country code';

  @override
  String get ruleActionSrcIpAsnDesc => 'Match source IP\'s ASN';

  @override
  String get ruleActionSrcIpCidrDesc => 'Match source IP address range';

  @override
  String get ruleActionSrcIpSuffixDesc => 'Match source IP suffix range';

  @override
  String get ruleActionDstPortDesc => 'Match request target port range';

  @override
  String get ruleActionSrcPortDesc => 'Match request source port range';

  @override
  String get ruleActionInPortDesc => 'Match inbound port';

  @override
  String get ruleActionInTypeDesc => 'Match inbound type';

  @override
  String get ruleActionInUserDesc =>
      'Match inbound username, supports multiple usernames separated by /';

  @override
  String get ruleActionInNameDesc => 'Match inbound name';

  @override
  String get ruleActionProcessPathDesc => 'Match using full process path';

  @override
  String get ruleActionProcessPathRegexDesc => 'Match using process path regex';

  @override
  String get ruleActionProcessNameDesc =>
      'Match using process name, matches package name on Android';

  @override
  String get ruleActionProcessNameRegexDesc =>
      'Match using process name regex, matches package name on Android';

  @override
  String get ruleActionUidDesc => 'Match Linux USER ID';

  @override
  String get ruleActionNetworkDesc => 'Match TCP or UDP';

  @override
  String get ruleActionDscpDesc => 'Match DSCP mark (tproxy udp inbound only)';

  @override
  String get ruleActionRuleSetDesc =>
      'Reference rule set, requires rule-providers configuration';

  @override
  String get ruleActionAndDesc => 'Logical rule AND';

  @override
  String get ruleActionOrDesc => 'Logical rule OR';

  @override
  String get ruleActionNotDesc => 'Logical rule NOT';

  @override
  String get ruleActionSubRuleDesc =>
      'Match to sub-rule, pay attention to the use of parentheses';

  @override
  String get ruleActionMatchDesc => 'Match all requests, no conditions needed';

  @override
  String get subRuleEmpty => 'Sub rule is empty';

  @override
  String get proxyProvidersNotEmpty => 'Proxy providers cannot be empty';

  @override
  String get contentNotEmpty => 'Content cannot be empty';

  @override
  String get subRuleNotEmpty => 'Sub rule cannot be empty';

  @override
  String get splitStrategyNotEmpty => 'Split strategy cannot be empty';

  @override
  String get proxyProvidersEmpty => 'Proxy providers is empty';

  @override
  String get timeout => 'Timeout';

  @override
  String invalidSubRule(Object subRule) {
    return '$subRule is an invalid SUB_RULE';
  }

  @override
  String invalidPolicy(Object target) {
    return '$target is an invalid policy';
  }

  @override
  String invalidProxyProvider(Object providerName) {
    return '$providerName is an invalid proxy provider';
  }

  @override
  String invalidProxy(Object proxyName) {
    return '$proxyName is an invalid proxy';
  }

  @override
  String get proxyGroupDetectedAbnormal =>
      'Detected current proxy group is abnormal';

  @override
  String get proxyProviderDetectedAbnormal =>
      'Detected selected proxy providers are abnormal';

  @override
  String get proxyDetectedAbnormal => 'Detected selected proxies are abnormal';

  @override
  String get createProfile => 'Create Profile';

  @override
  String get locationPermissionRequired => 'Location Permission Required';

  @override
  String locationPermissionGuide(Object appName) {
    return '1. Open System Settings > Privacy & Security\n2. Choose Location Services\n3. Find and check $appName in the right list\n\nAfter completing the setup, return to the app and use it normally. Thank you for your cooperation.';
  }

  @override
  String get prerequisites => 'Prerequisites';

  @override
  String get ignoreBatteryOptimization => 'Ignore Battery Optimization';

  @override
  String get batteryOptimizationDesc =>
      'To ensure background operation, please disable battery optimization for this app. Tap to go to settings.';

  @override
  String get batteryOptimizationStatusTip =>
      'Affected by the system, this status may not always be accurate.';

  @override
  String get locationPermission => 'Location Permission';

  @override
  String get locationPermissionDesc =>
      'According to system requirements, obtaining the Wi-Fi name requires you to grant location permission.';

  @override
  String get excludeSsids => 'Exclude SSIDs';

  @override
  String get excludeSsidsDesc =>
      'When connected to an excluded SSID Wi-Fi, the app running state will be automatically switched.';

  @override
  String get ssidsEmpty => 'SSIDs is empty';

  @override
  String get onDemand => 'On Demand';

  @override
  String get onDemandDesc =>
      'Configure the program running state for specific scenarios';

  @override
  String get locationPermissionDeniedMessage =>
      'Location permission was denied, so the current Wi-Fi name cannot be obtained. Please open location permission manually in system settings.';

  @override
  String get addSsid => 'Add SSID';

  @override
  String get editSsid => 'Edit SSID';

  @override
  String get authorized => 'Authorized';

  @override
  String get tapToAuthorize => 'Tap to authorize';

  @override
  String get suspended => 'Suspended...';

  @override
  String get signIn => 'Sign In';

  @override
  String get email => 'Email';

  @override
  String get logIn => 'Log in';

  @override
  String get noAccountSignUp => 'Don\'t have an account? Sign Up';

  @override
  String get signUp => 'Sign Up';

  @override
  String get emailRequired => 'Email is required.';

  @override
  String get emailInvalid => 'Enter a valid email address.';

  @override
  String emailDomainNotAllowed(Object domains) {
    return 'Email domain not allowed. Allowed: $domains';
  }

  @override
  String get passwordRequired => 'Password is required.';

  @override
  String get passwordTooShort => 'Password must be at least 8 characters.';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match.';

  @override
  String get verificationCodeRequired => 'Verification code is required.';

  @override
  String signupConfigError(Object error) {
    return 'Could not load signup requirements: $error';
  }

  @override
  String get verificationCode => 'Verification Code';

  @override
  String get sendCode => 'Send Code';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get invitationCodeRequired => 'Invitation code is required.';

  @override
  String get invitationCode => 'Invitation Code';

  @override
  String get invitationCodeOptional => 'Invitation Code (optional)';

  @override
  String get alreadyHaveAccountSignIn => 'Already have an account? Sign In';

  @override
  String get refresh => 'Refresh';

  @override
  String get retry => 'Retry';

  @override
  String get buy => 'Buy';

  @override
  String get renew => 'Renew';

  @override
  String get currentPlan => 'Current plan';

  @override
  String get resetTraffic => 'Reset traffic';

  @override
  String get noPlansAvailable => 'No plans available.';

  @override
  String get noPaymentMethods => 'No payment methods are available.';

  @override
  String get completePaymentInBrowser =>
      'Complete the payment in your browser, then tap \"I\'ve paid\".';

  @override
  String get noActiveSubscriptionYet =>
      'No active subscription yet. Try again shortly.';

  @override
  String get subscriptionActiveImported =>
      'Subscription active. Profile imported.';

  @override
  String get subscriptionActive => 'Subscription active';

  @override
  String get noSubscription => 'No subscription';

  @override
  String get lifetimePlan => 'Lifetime plan';

  @override
  String expiresDate(Object date) {
    return 'Expires $date';
  }

  @override
  String get noActivePlanChoose =>
      'No active plan — choose one below to get connected.';

  @override
  String get waitingForPayment =>
      'Waiting for payment. After you pay, tap below to activate.';

  @override
  String get ivePaid => 'I\'ve paid';

  @override
  String get checkout => 'Checkout';

  @override
  String get paymentMethod => 'Payment method';

  @override
  String get couponCodeOptional => 'Coupon code (optional)';

  @override
  String get continueToPayment => 'Continue to payment';

  @override
  String get periodMonthly => 'Monthly';

  @override
  String get periodQuarterly => 'Quarterly';

  @override
  String get periodHalfYearly => 'Half-yearly';

  @override
  String get periodYearly => 'Yearly';

  @override
  String get periodTwoYears => '2 Years';

  @override
  String get periodThreeYears => '3 Years';

  @override
  String get periodOneTime => 'One-time';

  @override
  String get diagnostics => 'Diagnostics';

  @override
  String get diagnosticsDesc => 'Per-node TCP, DNS and proxy delay tests';

  @override
  String get copyReport => 'Copy report';

  @override
  String get fastTcpPing => 'Fast TCP Ping (host → node)';

  @override
  String get runFullTests => 'Run full tests';

  @override
  String get runTest => 'Run';

  @override
  String get recheckExitIp => 'Re-check exit IP';

  @override
  String get stepDnsLookup => 'DNS lookup';

  @override
  String get stepTcpConnectivity => 'TCP connectivity';

  @override
  String get stepTlsHandshake => 'TLS / HTTPS handshake';

  @override
  String get stepHttpDelay => 'HTTP delay (via proxy)';

  @override
  String get verdictTesting => 'Testing…';

  @override
  String get verdictNotTested => 'Not tested yet';

  @override
  String get verdictDnsFailed => 'Name lookup failed';

  @override
  String get verdictServerNotResponding => 'Server not responding';

  @override
  String get verdictTlsFailed => 'Secure handshake failed';

  @override
  String get verdictCantPassTraffic => 'Can\'t pass traffic';

  @override
  String get verdictHealthy => 'Healthy';

  @override
  String get verdictIncomplete => 'Incomplete';

  @override
  String get adviceDnsExplanation =>
      'We couldn\'t look up this server\'s address. This is almost always a problem with your internet or DNS, not the server.';

  @override
  String get adviceDnsFix =>
      'Check your network connection, then refresh the subscription.';

  @override
  String get adviceTcpExplanation =>
      'This server isn\'t responding from your network. It may be temporarily down, or blocked by your ISP/firewall.';

  @override
  String get adviceTcpFix =>
      'Switch to another node. If many nodes fail, check your network or contact support.';

  @override
  String get adviceTlsExplanation =>
      'The server is reachable, but the secure (TLS/Reality) handshake failed. The server keys in your subscription may be outdated.';

  @override
  String get adviceTlsFix =>
      'Refresh the subscription. If it still fails, switch nodes or contact support.';

  @override
  String get adviceHttpExplanation =>
      'This node connects, but can\'t reach the internet through it — usually a temporary server-side routing issue on that node.';

  @override
  String get adviceHttpFix =>
      'Switch to another node. If it persists across nodes, contact support.';

  @override
  String get adviceHealthyExplanation =>
      'This node is reachable and passing traffic normally.';

  @override
  String get adviceHealthyFix =>
      'You\'re good to go — select this node to connect.';

  @override
  String get adviceIncompleteExplanation => 'Testing did not complete.';

  @override
  String get adviceIncompleteFix => 'Try running again.';

  @override
  String get exitIpChecking => 'Checking real exit IP…';

  @override
  String get exitIpUnavailable =>
      'Exit IP unavailable — the active node can\'t reach the internet';

  @override
  String exitIpValue(Object value) {
    return 'Exit IP: $value';
  }

  @override
  String nHealthy(Object count) {
    return '$count healthy';
  }

  @override
  String nFailing(Object count) {
    return '$count failing';
  }

  @override
  String nTotal(Object count) {
    return '$count total';
  }

  @override
  String get tapToTest => 'Tap ▶ to test';

  @override
  String get noNodesFound => 'No nodes found in the active profile.';

  @override
  String get noActiveProfileImport =>
      'No active profile. Import a subscription first.';

  @override
  String get profileFileNotFound => 'Profile file not found.';

  @override
  String failedToReadNodes(Object error) {
    return 'Failed to read nodes: $error';
  }

  @override
  String get reportCopied => 'Diagnostic report copied to clipboard';

  @override
  String detailReachableMs(Object ms) {
    return 'Reachable — $ms ms';
  }

  @override
  String detailMsViaProxy(Object ms) {
    return '$ms ms through the proxy';
  }

  @override
  String get detailNoResponseProxy => 'No response through the proxy';

  @override
  String get detailSkippedFastPing => 'Skipped (fast ping)';

  @override
  String get detailNoServerAddress => 'No server address (provider-based)';

  @override
  String detailDirectIp(Object server) {
    return 'Direct IP ($server) — no lookup needed';
  }

  @override
  String detailNoAddressRecords(Object server) {
    return 'No address records for $server';
  }

  @override
  String get detailNoHostPort => 'No host:port available';

  @override
  String get detailTlsSkippedNoTcp => 'Skipped — server didn\'t connect';

  @override
  String get detailHandshakeOk => 'Handshake OK';

  @override
  String detailHandshakeOkCert(Object cn) {
    return 'Handshake OK (cert: $cn)';
  }

  @override
  String get timedOut => 'Timed out';

  @override
  String get dataLabel => 'Data';

  @override
  String usedOfTotal(Object used, Object total) {
    return 'Used $used of $total';
  }

  @override
  String amountLeft(Object amount) {
    return '$amount left';
  }

  @override
  String get planLabel => 'Plan';

  @override
  String get expires => 'Expires';

  @override
  String get devices => 'Devices';

  @override
  String get balance => 'Balance';

  @override
  String get noExpiry => 'No expiry';

  @override
  String get lifetime => 'Lifetime';

  @override
  String nDaysLeft(Object count) {
    return '$count days left';
  }

  @override
  String get daysLeftLabel => 'days left';

  @override
  String get statusActive => 'Active';

  @override
  String get statusExpiringSoon => 'Expiring soon';

  @override
  String get statusExpired => 'Expired';

  @override
  String get statusInactive => 'Inactive';

  @override
  String get renewUpgrade => 'Renew / Upgrade';

  @override
  String get getAPlan => 'Get a plan';

  @override
  String get logOut => 'Log out';

  @override
  String get renewNow => 'Renew Now';

  @override
  String get managePlan => 'Manage Plan';

  @override
  String get resetData => 'Reset data';

  @override
  String get currentVersion => 'Current version';

  @override
  String get latestVersion => 'Latest version';

  @override
  String get updateNow => 'Update now';

  @override
  String get downloadingUpdate => 'Downloading update…';

  @override
  String get installerLaunched =>
      'Updating LongyunVPN — the app will close and reopen automatically.';

  @override
  String get updateDownloadFailed =>
      'Download failed. Opening the releases page instead.';

  @override
  String get updateVerificationFailed =>
      'Update verification failed. Opening the releases page instead.';

  @override
  String get installPermissionRequired =>
      'Allow LongyunVPN to install apps, then tap Update again.';

  @override
  String reconnecting(Object current, Object total) {
    return 'Reconnecting… ($current/$total)';
  }

  @override
  String get reconnectFailed =>
      'Couldn\'t reconnect automatically. Tap to try again.';

  @override
  String get noActiveSubscription => 'No Active Subscription';

  @override
  String get noSubscriptionServersMessage =>
      'You don\'t have an active VPN package.\nPurchase a plan to access VPN servers.';

  @override
  String get buyPremium => 'Buy Premium';

  @override
  String get nodeStatus => 'Node Status';

  @override
  String get refreshStatus => 'Refresh Status';

  @override
  String get totalNodes => 'Total Nodes';

  @override
  String get onlineNodes => 'Online Nodes';

  @override
  String get offlineNodes => 'Offline Nodes';

  @override
  String get online => 'Online';

  @override
  String get offline => 'Offline';

  @override
  String get noNodesAvailable => 'No Nodes Available';

  @override
  String get noNodesFoundTitle => 'No nodes found';

  @override
  String get refreshSubscriptionHint => 'Please refresh your subscription.';

  @override
  String get unknownNodes => 'Unknown Nodes';

  @override
  String get lastUpdated => 'Last Updated';

  @override
  String get lastChecked => 'Last checked';

  @override
  String get never => 'Never';

  @override
  String get refreshing => 'Refreshing…';

  @override
  String get completed => 'Completed';

  @override
  String checkingProgress(int done, int total) {
    return 'Checking… ($done/$total)';
  }

  @override
  String get killSwitch => 'Kill switch';

  @override
  String get killSwitchDesc =>
      'Block the internet if the VPN drops (Always-on VPN)';

  @override
  String get killSwitchGuide =>
      'In system settings, turn on \"Always-on VPN\" and \"Block connections without VPN\" for LongyunVPN. This blocks all traffic whenever the VPN is not connected, preventing leaks.';

  @override
  String get openSettings => 'Open settings';

  @override
  String get quickConnect => 'Quick connect';

  @override
  String quickConnectedTo(Object name) {
    return 'Connected to $name';
  }

  @override
  String get quickConnectNoNode => 'No node responded';

  @override
  String get close => 'Close';

  @override
  String get whitelistYourIp => 'Whitelist Your IP';

  @override
  String get whitelistWhyTitle => 'Why do I need to verify my IP?';

  @override
  String get whitelistInfo =>
      'For security and network optimization, your current IP address must be added to our whitelist before accessing servers.\n\nAfter verification:\n✓ Server ping/status will be displayed correctly\n✓ All servers will become accessible\n✓ Connection speed and stability will improve\n\nIf your network IP changes, you need to verify again to whitelist the new IP address. This is not an error — you only need to verify once per network/IP change.';

  @override
  String get reload => 'Reload';

  @override
  String get openInBrowser => 'Open in browser';

  @override
  String get openInApp => 'Open in LongyunVPN';

  @override
  String get resetSubscribeUrl => 'Reset Access Key';

  @override
  String get resetSubscribeUrlTip =>
      'This generates a new device access key and refreshes your server credentials. Your other signed-in devices may need to refresh to stay connected. Continue?';

  @override
  String get resetSubscribeUrlSuccess => 'Access key reset and synced';

  @override
  String get connectAction => 'Connect';

  @override
  String get disconnectAction => 'Disconnect';

  @override
  String get orderHistory => 'Order history';

  @override
  String get noOrders => 'No orders yet';

  @override
  String get orderPending => 'Unpaid';

  @override
  String get orderProcessing => 'Processing';

  @override
  String get orderCancelled => 'Cancelled';

  @override
  String get orderCompleted => 'Completed';

  @override
  String get orderDiscounted => 'Discounted';

  @override
  String get cancelOrder => 'Cancel order';

  @override
  String get orderCancelled_success => 'Order cancelled';

  @override
  String get payNow => 'Pay now';

  @override
  String get orderNotPaidYet =>
      'This order has not been paid yet. Complete the payment to activate it.';

  @override
  String get orderProcessingHint =>
      'Payment received. Activating your plan — this usually takes a moment.';

  @override
  String get orderWasCancelled => 'This order was cancelled.';

  @override
  String get visitWebsite => 'Visit our website';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get resetPassword => 'Reset password';

  @override
  String get resetPasswordSubtitle => 'We will email you a verification code.';

  @override
  String get newPassword => 'New password';

  @override
  String get resetPasswordSuccess => 'Password changed. You can sign in now.';

  @override
  String get backToSignIn => 'Back to sign in';

  @override
  String get rememberMe => 'Remember me';

  @override
  String get subscriptionApplyFailed =>
      'Subscription downloaded, but the new settings could not be applied. Please retry.';

  @override
  String get subscriptionDownloadFailed =>
      'Couldn\'t download your subscription. Check your internet connection and try again.';

  @override
  String get appTranslocatedTitle => 'Move LongyunVPN to Applications';

  @override
  String get appTranslocatedMessage =>
      'LongyunVPN was opened straight from the download or the disk image, so macOS is running it from a temporary, read-only copy. From there, TUN mode cannot be turned on, and Launch at startup stops working after a restart.\n\nQuit, drag LongyunVPN into the Applications folder, and open it from there.';

  @override
  String get quitAndMove => 'Quit and move';

  @override
  String get notNow => 'Not now';

  @override
  String get proxyOnlyWarning =>
      'Proxy only. WebRTC can expose your ISP address.';

  @override
  String get tunDnsWarning =>
      'TUN is on without strict routing. DNS may reach your ISP.';

  @override
  String get enableStrictTun => 'Enable TUN with strict routing';

  @override
  String get proxyRestoreFailed =>
      'Could not restore the system proxy. Check your system proxy settings.';

  @override
  String get leakTestMismatch =>
      'Different from the VPN exit. Check routing and split rules.';

  @override
  String get desktopKillSwitchDesc =>
      'Use strict routing while TUN is active. On Windows this also restricts DNS outside TUN. Protection ends when TUN stops.';

  @override
  String get leakTestTitle => 'Leak test';

  @override
  String get leakTestMenuDesc =>
      'Check whether your traffic is really tunneled';

  @override
  String get leakTestIntro =>
      'Checks whether your traffic is really going through the VPN by comparing your exit IP with direct IPv4/IPv6, WebRTC UDP STUN, and DNS probes.';

  @override
  String get leakTestRun => 'Run test';

  @override
  String get leakTestRunning => 'Testing…';

  @override
  String get leakTestNotConnected =>
      'The VPN is not connected. Connect first, then run the test.';

  @override
  String get leakTestVerdictProtected =>
      'No mismatch found in the completed checks';

  @override
  String get leakTestVerdictLeak =>
      'Leak detected — your traffic is not going through the VPN';

  @override
  String get leakTestVerdictWarn => 'Possible leak — review the details below';

  @override
  String get leakTestVerdictError =>
      'Could not complete the test (network error)';

  @override
  String get leakTestRowExitIp => 'Exit IP (through VPN)';

  @override
  String get leakTestRowRealIp => 'IP without the HTTP proxy';

  @override
  String get leakTestRowIpv6 => 'IPv6 exposure';

  @override
  String get leakTestRowDns => 'DNS path (Fake-IP / UDP:53)';

  @override
  String get leakTestRowStun => 'WebRTC / UDP STUN';

  @override
  String get leakTestDnsTunCaptured => 'This lookup returned a Fake-IP address';

  @override
  String get leakTestDnsMatchExit => 'UDP DNS matched the VPN exit';

  @override
  String get leakTestDnsBypassWarn =>
      'UDP:53 exposed outside HTTP proxy — enable TUN to tunnel DNS';

  @override
  String get leakTestStunBlocked => 'Direct UDP blocked — no WebRTC STUN leak';

  @override
  String get leakTestStunTunneled => 'STUN UDP egress matches VPN exit';

  @override
  String get leakTestStunLeak =>
      'WebRTC STUN exposes your real IP over UDP — enable TUN mode';

  @override
  String get leakTestSameAsReal => 'Same as your real IP';

  @override
  String get leakTestDiffersFromReal => 'Different from your real IP';

  @override
  String get leakTestTunCapturesAll => 'This probe matched the VPN exit';

  @override
  String get leakTestIpv6None => 'No IPv6 result';

  @override
  String get leakTestIpv6Exposed =>
      'Public IPv6 reachable — may bypass the tunnel';

  @override
  String get leakTestCouldNotDetermine => 'Could not determine';

  @override
  String get leakTestUdp53Blocked => 'UDP:53 blocked';

  @override
  String get leakTestUdpStunClosed => 'UDP 19302 closed';

  @override
  String get leakTestFootnote =>
      'Checks exit IP masking, direct IPv4/IPv6, Fake-IP/UDP:53 DNS path, and WebRTC STUN UDP reachability.';

  @override
  String get splitTunnelTitle => 'Split tunnel';

  @override
  String get splitTunnelMenuDesc => 'Choose which apps use the VPN';

  @override
  String get splitTunnelIntro =>
      'Route specific apps around the VPN, or send only specific apps through it. Matches by process name and applies on desktop.';

  @override
  String get splitTunnelModeOff => 'Off';

  @override
  String get splitTunnelModeExclude => 'Exclude selected apps';

  @override
  String get splitTunnelModeInclude => 'Only selected apps';

  @override
  String get splitTunnelModeOffDesc => 'All traffic goes through the VPN.';

  @override
  String get splitTunnelModeExcludeDesc =>
      'Listed apps bypass the VPN; everything else is tunneled.';

  @override
  String get splitTunnelModeIncludeDesc =>
      'Only listed apps are tunneled; everything else goes direct.';

  @override
  String get splitTunnelAppsHeader => 'Apps';

  @override
  String get splitTunnelAddTitle => 'Add a process';

  @override
  String get splitTunnelAddHint => 'Process name, e.g. chrome.exe';

  @override
  String get splitTunnelEmptyList => 'No apps added yet.';

  @override
  String get splitTunnelFootnote =>
      'Enter the exact process/executable name the system reports (for example “chrome.exe” on Windows, “Telegram” on macOS/Linux).';

  @override
  String get splitTunnelPickRunningApp => 'Pick running app';

  @override
  String get splitTunnelFilterProcessesHint => 'Filter running processes…';

  @override
  String get splitTunnelNoMatchingApps => 'No matching running apps';

  @override
  String get orderCredited => 'Applied as credit';

  @override
  String get orderCreditedHint =>
      'This order was applied as credit toward another upgrade.';

  @override
  String get orderStatusUnknownHint =>
      'Could not verify this order\'s status. Please try again.';

  @override
  String get statusTrafficExhausted => 'Traffic exhausted';

  @override
  String get trafficExhaustedBannerHint =>
      'You have used all data for this cycle. Reset traffic or upgrade to reconnect.';

  @override
  String get trafficExhaustedServersMessage =>
      'You have used all available data on your plan.\nReset traffic, wait for your next reset, or upgrade your plan to reconnect.';

  @override
  String get deviceLimit => 'Device limit';

  @override
  String get unlimited => 'Unlimited';

  @override
  String get resetsToday => 'Resets today';

  @override
  String resetsInDays(Object count) {
    return 'Resets in $count days';
  }

  @override
  String get resetsInOneDay => 'Resets in 1 day';

  @override
  String get dailyTraffic => 'Daily traffic';

  @override
  String get hideChart => 'Hide chart';

  @override
  String get announcements => 'Announcements';

  @override
  String get offlineCachedJustNow => 'Offline · Cached just now';

  @override
  String offlineCachedMinutesAgo(Object count) {
    return 'Offline · Cached ${count}m ago';
  }

  @override
  String offlineCachedHoursAgo(Object count) {
    return 'Offline · Cached ${count}h ago';
  }

  @override
  String offlineCachedDaysAgo(Object count) {
    return 'Offline · Cached ${count}d ago';
  }

  @override
  String get offlineCachedSnapshot => 'Offline · Cached data';

  @override
  String get resumePayment => 'Resume payment';

  @override
  String get paymentReceivedUpdatingAccess =>
      'Payment received · Updating access…';

  @override
  String get accessSyncFailedHint =>
      'Payment confirmed, but your account profile hasn\'t updated yet.';

  @override
  String get retrySync => 'Retry sync';

  @override
  String get planSwitchConfirm =>
      'Switching to a different plan will replace your current active subscription under upgrade rules. Continue?';

  @override
  String get scanWithPaymentApp =>
      'Scan with your payment app to finish checkout:';

  @override
  String get applyCoupon => 'Apply';

  @override
  String couponApplied(Object name) {
    return 'Coupon applied: $name';
  }

  @override
  String get planPrice => 'Plan price';

  @override
  String get couponDiscount => 'Coupon discount';

  @override
  String get paymentFee => 'Payment fee';

  @override
  String paymentFeeLabel(Object fee) {
    return 'Fee: $fee';
  }

  @override
  String get totalLabel => 'Total';

  @override
  String get commissionLabel => 'Commission';

  @override
  String get preferencesSaved => 'Preferences saved';

  @override
  String get home => 'Home';

  @override
  String get buyPlan => 'Buy Plan';

  @override
  String get nodes => 'Nodes';

  @override
  String get traffic => 'Traffic';

  @override
  String get inviteAndEarn => 'Invite & Earn';

  @override
  String get support => 'Support';

  @override
  String get notConnected => 'Not connected';

  @override
  String get ruleMode => 'Rule Mode';

  @override
  String get globalMode => 'Global Mode';

  @override
  String get tunMode => 'TUN Mode';

  @override
  String get switchNode => 'Switch Node';

  @override
  String get downloadSpeed => 'Download Speed';

  @override
  String get uploadSpeed => 'Upload Speed';

  @override
  String get smartConnect => 'Smart Connect';

  @override
  String get untested => 'Untested';

  @override
  String get noNodeSelected => 'No node selected';

  @override
  String get viewAllNodes => 'View all nodes';

  @override
  String get logOutConfirm =>
      'Log out of your account and remove this device\'s synced subscription profile?';

  @override
  String get subscriptionRefreshed => 'Subscription refreshed';

  @override
  String get dailyUsageHistory => 'Daily usage history';

  @override
  String get sessionTraffic => 'Session traffic';

  @override
  String get giftCardTitle => 'Gift Card';

  @override
  String get collapseSidebar => 'Collapse sidebar';

  @override
  String get expandSidebar => 'Expand sidebar';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get legalAndPrivacy => 'Legal & Privacy';

  @override
  String get agreeToPoliciesLabel => 'I agree to the';

  @override
  String get andWord => 'and';

  @override
  String get pleaseAgreeToPolicies =>
      'Please agree to the Terms of Service and Privacy Policy to continue.';

  @override
  String get vpnDisclosureTitle => 'VPN Service & Privacy Notice';

  @override
  String get vpnDisclosureBody =>
      'LongyunVPN uses Android\'s system VpnService to establish an encrypted device-level tunnel for private and secure internet connectivity. We do not log your browsing activity or redirect traffic for advertising. Account email and subscription metadata are processed only to authenticate your account and deliver service.';

  @override
  String get deleteAccount => 'Delete Account';

  @override
  String get deleteAccountSubtitle =>
      'Permanently delete your account and associated data';

  @override
  String get deleteAccountConfirmTitle => 'Delete Account?';

  @override
  String deleteAccountConfirmBody(Object email) {
    return 'This will submit a permanent account deletion request for $email. Your account profile, active sessions, and subscription data will be permanently erased within 72 hours. This action cannot be undone.';
  }

  @override
  String get deleteAccountSubmitted =>
      'Account deletion request submitted. You have been signed out.';

  @override
  String get deleteAccountSubmitFailed =>
      'Could not submit the request automatically. You can complete account deletion on our website.';

  @override
  String get openWebDeletionPage => 'Open Web Deletion Page';

  @override
  String get playStorePlanManagementHint =>
      'Subscriptions are managed through your existing LongyunVPN account. Tap Refresh after making any changes to sync your access.';

  @override
  String get subscriptionStatusTitle => 'Subscription Status';

  @override
  String get generalSection => 'General';

  @override
  String get connectionSection => 'Connection';

  @override
  String get diagnosticsAndMoreSection => 'Diagnostics & More';

  @override
  String get blockQuic => 'Block QUIC (HTTP/3)';

  @override
  String get blockQuicDesc =>
      'Blocks UDP port 443 in Rule and Global modes. Apps may switch to TCP.';

  @override
  String get accountAndSecuritySection => 'Account & Security';

  @override
  String get activeSessions => 'Active Sessions';

  @override
  String get changePassword => 'Change Password';

  @override
  String get expiryEmailReminders => 'Expiry email reminders';

  @override
  String get lowTrafficEmailReminders => 'Low-traffic email reminders';

  @override
  String get subscriptionCountdown => 'Subscription Countdown';

  @override
  String get countdownDays => 'DAYS';

  @override
  String get countdownHours => 'HRS';

  @override
  String get countdownMinutes => 'MIN';

  @override
  String get countdownSeconds => 'SEC';

  @override
  String get vpnDisclosureBodyDesktop =>
      'LongyunVPN creates an encrypted proxy or TUN tunnel on your computer for private and secure internet connectivity. We do not log your browsing activity or redirect traffic for advertising. Account email and subscription metadata are processed only to authenticate your account and deliver service.';

  @override
  String get systemProxyDescDesktop =>
      'Configure the OS system proxy to route traffic through LongyunVPN';

  @override
  String get systemProxyFailed => 'Failed to enable system proxy';

  @override
  String get invalidFormatTip => 'Invalid format';

  @override
  String get loopbackToolMissing => 'Loopback utility not found';
}
