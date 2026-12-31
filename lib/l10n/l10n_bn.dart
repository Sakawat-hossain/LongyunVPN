// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get androidVpnTitle => 'VPN গোপনীয়তা বিজ্ঞপ্তি';

  @override
  String get androidTunnelNotice =>
      'LongyunVPN অ্যান্ড্রয়েডের VpnService ব্যবহার করে নির্বাচিত অ্যাপের ট্রাফিক ও গন্তব্যের ঠিকানা এনক্রিপ্ট করা টানেলের মাধ্যমে আপনার পছন্দের VPN সার্ভারে পাঠায়। বাদ দেওয়া অ্যাপ ও সরাসরি সংযোগের জন্য আপনার সাধারণ নেটওয়ার্ক ব্যবহৃত হয়।\n\nডিভাইসের সংখ্যার সীমা কার্যকর করতে ও অপব্যবহার ঠেকাতে আমরা সাময়িকভাবে আপনার IP ঠিকানা ব্যবহার করি। আপলোড ও ডাউনলোড করা ডেটা আপনার বরাদ্দ থেকে কাটা হয়।\n\nসংযোগের অবস্থান দেখাতে IP যাচাইয়ের সময় আমরা আপনার নেটওয়ার্ক বা VPN-এর IP ঠিকানা ipwho.is-এ পাঠাই। আপনি যেকোনো সময় সংযোগ বিচ্ছিন্ন করতে পারেন।';

  @override
  String get declineVpn => 'সম্মত নই';

  @override
  String get allowVpn => 'VPN অনুমোদন করুন';

  @override
  String get appListNotice =>
      'কোন অ্যাপ VPN ব্যবহার করবে তা বাছাই করতে LongyunVPN ডিভাইসের লঞ্চারে থাকা অ্যাপের তালিকা পড়ে। রাউটিংয়ের জন্য তালিকাটি ডিভাইসেই প্রক্রিয়া করা হয়।';

  @override
  String get showApps => 'অ্যাপ দেখুন';

  @override
  String get probeNotice =>
      'এই পরীক্ষায় ipify ও Google এর DNS ও STUN সেবার সঙ্গে যোগাযোগ করা হয়। রুট অনুযায়ী তারা আপনার নিজের বা VPN এর IP দেখতে পারে।';

  @override
  String get rule => 'নিয়ম';

  @override
  String get global => 'গ্লোবাল';

  @override
  String get direct => 'সরাসরি';

  @override
  String get dashboard => 'ড্যাশবোর্ড';

  @override
  String get proxies => 'সার্ভার';

  @override
  String get premium => 'প্রিমিয়াম';

  @override
  String get profile => 'প্রোফাইল';

  @override
  String get profiles => 'প্রোফাইলসমূহ';

  @override
  String get tools => 'টুলস';

  @override
  String get logs => 'লগ';

  @override
  String get logsDesc => 'লগ ধারণের রেকর্ড';

  @override
  String get resources => 'রিসোর্স';

  @override
  String get resourcesDesc => 'বাহ্যিক রিসোর্স সম্পর্কিত তথ্য';

  @override
  String get trafficUsage => 'ট্রাফিক ব্যবহার';

  @override
  String get networkSpeed => 'নেটওয়ার্ক গতি';

  @override
  String get outboundMode => 'আউটবাউন্ড মোড';

  @override
  String get networkDetection => 'নেটওয়ার্ক শনাক্তকরণ';

  @override
  String get upload => 'আপলোড';

  @override
  String get download => 'ডাউনলোড';

  @override
  String get nullProfileDesc =>
      'কোনো প্রোফাইল নেই, অনুগ্রহ করে একটি প্রোফাইল যোগ করুন';

  @override
  String get settings => 'সেটিংস';

  @override
  String get language => 'ভাষা';

  @override
  String get defaultText => 'ডিফল্ট';

  @override
  String get more => 'আরও';

  @override
  String get other => 'অন্যান্য';

  @override
  String get about => 'সম্পর্কে';

  @override
  String get en => 'ইংরেজি';

  @override
  String get ja => 'জাপানি';

  @override
  String get ru => 'রুশ';

  @override
  String get zh_CN => 'সরলীকৃত চীনা';

  @override
  String get zh_TW => 'ঐতিহ্যবাহী চীনা';

  @override
  String get ko => 'কোরীয়';

  @override
  String get vi => 'ভিয়েতনামী';

  @override
  String get bn => 'বাংলা';

  @override
  String get theme => 'থিম';

  @override
  String get themeDesc => 'ডার্ক মোড সেট করুন, রঙ সামঞ্জস্য করুন';

  @override
  String get overrideConfig => 'ওভাররাইড';

  @override
  String get allowLan => 'LAN অনুমোদন';

  @override
  String get allowLanDesc => 'LAN-এর মাধ্যমে প্রক্সি অ্যাক্সেস করার অনুমতি দিন';

  @override
  String get tun => 'TUN';

  @override
  String get tunDesc => 'শুধুমাত্র অ্যাডমিনিস্ট্রেটর মোডে কার্যকর';

  @override
  String get minimizeOnExit => 'প্রস্থানে মিনিমাইজ করুন';

  @override
  String get minimizeOnExitDesc =>
      'ডিফল্ট সিস্টেম প্রস্থান ইভেন্ট পরিবর্তন করুন';

  @override
  String get autoLaunch => 'স্বয়ংক্রিয় চালু';

  @override
  String get autoLaunchDesc => 'সিস্টেম স্টার্টআপের সাথে চালু করুন';

  @override
  String get silentLaunch => 'নীরব চালু';

  @override
  String get silentLaunchDesc => 'ব্যাকগ্রাউন্ডে চালু করুন';

  @override
  String get autoRun => 'স্বয়ংক্রিয় সংযোগ';

  @override
  String get autoRunDesc => 'অ্যাপ্লিকেশন খুললে স্বয়ংক্রিয়ভাবে চালু হবে';

  @override
  String get logcat => 'লগক্যাট';

  @override
  String get logcatDesc => 'নিষ্ক্রিয় করলে লগ এন্ট্রি লুকানো হবে';

  @override
  String get autoCheckUpdate => 'স্বয়ংক্রিয় আপডেট পরীক্ষা';

  @override
  String get autoCheckUpdateDesc =>
      'অ্যাপ চালু হলে স্বয়ংক্রিয়ভাবে আপডেট পরীক্ষা করুন';

  @override
  String get accessControl => 'অ্যাক্সেস কন্ট্রোল';

  @override
  String get accessControlDesc => 'অ্যাপ্লিকেশন প্রক্সি অ্যাক্সেস কনফিগার করুন';

  @override
  String get application => 'অ্যাপ্লিকেশন';

  @override
  String get applicationDesc => 'অ্যাপ্লিকেশন সম্পর্কিত সেটিংস পরিবর্তন করুন';

  @override
  String get edit => 'সম্পাদনা';

  @override
  String get confirm => 'নিশ্চিত করুন';

  @override
  String get update => 'আপডেট';

  @override
  String get add => 'যোগ করুন';

  @override
  String get save => 'সংরক্ষণ করুন';

  @override
  String get delete => 'মুছুন';

  @override
  String get seconds => 'সেকেন্ড';

  @override
  String get qrcode => 'QR কোড';

  @override
  String get qrcodeDesc => 'প্রোফাইল পেতে QR কোড স্ক্যান করুন';

  @override
  String get url => 'URL';

  @override
  String get urlDesc => 'URL-এর মাধ্যমে প্রোফাইল সংগ্রহ করুন';

  @override
  String get file => 'ফাইল';

  @override
  String get fileDesc => 'সরাসরি প্রোফাইল আপলোড করুন';

  @override
  String get name => 'নাম';

  @override
  String get profileNameNullValidationDesc =>
      'অনুগ্রহ করে প্রোফাইলের নাম লিখুন';

  @override
  String get profileUrlNullValidationDesc => 'অনুগ্রহ করে প্রোফাইল URL লিখুন';

  @override
  String get profileUrlInvalidValidationDesc =>
      'অনুগ্রহ করে একটি বৈধ প্রোফাইল URL লিখুন';

  @override
  String get autoUpdate => 'স্বয়ংক্রিয় আপডেট';

  @override
  String get autoUpdateInterval => 'স্বয়ংক্রিয় আপডেটের ব্যবধান (মিনিট)';

  @override
  String get profileAutoUpdateIntervalNullValidationDesc =>
      'অনুগ্রহ করে স্বয়ংক্রিয় আপডেটের ব্যবধানের সময় লিখুন';

  @override
  String get profileAutoUpdateIntervalInvalidValidationDesc =>
      'অনুগ্রহ করে সঠিক সময় ব্যবধানের ফরম্যাট লিখুন';

  @override
  String get themeMode => 'থিম মোড';

  @override
  String get themeColor => 'থিমের রঙ';

  @override
  String get preview => 'পূর্বরূপ';

  @override
  String get auto => 'স্বয়ংক্রিয়';

  @override
  String get light => 'হালকা';

  @override
  String get dark => 'ডার্ক';

  @override
  String get importFromURL => 'URL থেকে আমদানি করুন';

  @override
  String get submit => 'জমা দিন';

  @override
  String get doYouWantToPass => 'আপনি কি এগিয়ে যেতে চান';

  @override
  String get create => 'তৈরি করুন';

  @override
  String get pleaseUploadValidQrcode =>
      'অনুগ্রহ করে একটি বৈধ QR কোড আপলোড করুন';

  @override
  String get blacklistMode => 'ব্ল্যাকলিস্ট মোড';

  @override
  String get whitelistMode => 'হোয়াইটলিস্ট মোড';

  @override
  String get selectAll => 'সব নির্বাচন করুন';

  @override
  String get cancelSelectAll => 'সব নির্বাচন বাতিল করুন';

  @override
  String get appAccessControl => 'অ্যাপ অ্যাক্সেস কন্ট্রোল';

  @override
  String get accessControlAllowDesc =>
      'শুধুমাত্র নির্বাচিত অ্যাপকে VPN ব্যবহারের অনুমতি দিন';

  @override
  String get accessControlNotAllowDesc =>
      'নির্বাচিত অ্যাপ্লিকেশনকে VPN থেকে বাদ দেওয়া হবে';

  @override
  String get selected => 'নির্বাচিত';

  @override
  String get proxyPort => 'প্রক্সি পোর্ট';

  @override
  String get port => 'পোর্ট';

  @override
  String get logLevel => 'লগ স্তর';

  @override
  String get show => 'দেখান';

  @override
  String get hide => 'লুকান';

  @override
  String get exit => 'প্রস্থান';

  @override
  String get systemProxy => 'সিস্টেম প্রক্সি';

  @override
  String get project => 'প্রকল্প';

  @override
  String get core => 'কোর';

  @override
  String get tabAnimation => 'ট্যাব অ্যানিমেশন';

  @override
  String get desc =>
      'LongyunVPN আপনার অনলাইন গোপনীয়তা রক্ষা এবং ইন্টারনেট অভিজ্ঞতা উন্নত করতে দ্রুত, নিরাপদ ও নির্ভরযোগ্য VPN সেবা প্রদান করে। অপ্টিমাইজড সার্ভার এবং আধুনিক নিরাপত্তা প্রযুক্তির মাধ্যমে, আমরা ব্যবহারকারীদের যেকোনো জায়গা থেকে নিরাপদে সংযুক্ত হতে এবং স্বাধীনভাবে ইন্টারনেট ব্যবহার করতে সাহায্য করি।\n\nআমাদের লক্ষ্য হলো আরও ভালো অনলাইন অভিজ্ঞতার জন্য নিরবচ্ছিন্ন উন্নতির সাথে একটি সহজ, স্থিতিশীল ও বিশ্বস্ত VPN সমাধান প্রদান করা।';

  @override
  String get startVpn => 'VPN চালু হচ্ছে...';

  @override
  String get stopVpn => 'VPN বন্ধ হচ্ছে...';

  @override
  String get compatible => 'সামঞ্জস্য মোড';

  @override
  String get notSelectedTip => 'বর্তমান প্রক্সি গ্রুপটি নির্বাচন করা যাবে না।';

  @override
  String get tip => 'ইঙ্গিত';

  @override
  String get account => 'অ্যাকাউন্ট';

  @override
  String get backup => 'ব্যাকআপ';

  @override
  String get backupSuccess => 'ব্যাকআপ সফল হয়েছে';

  @override
  String get noInfo => 'কোনো তথ্য নেই';

  @override
  String get pleaseBindWebDAV => 'অনুগ্রহ করে WebDAV সংযুক্ত করুন';

  @override
  String get bind => 'সংযুক্ত করুন';

  @override
  String get connectivity => 'সংযোগযোগ্যতা:';

  @override
  String get webDAVConfiguration => 'WebDAV কনফিগারেশন';

  @override
  String get address => 'ঠিকানা';

  @override
  String get addressHelp => 'WebDAV সার্ভারের ঠিকানা';

  @override
  String get addressTip => 'অনুগ্রহ করে একটি বৈধ WebDAV ঠিকানা লিখুন';

  @override
  String get password => 'পাসওয়ার্ড';

  @override
  String get checkUpdate => 'আপডেট পরীক্ষা করুন';

  @override
  String get rateUs => 'আমাদের রেটিং দিন';

  @override
  String get googlePlayUnavailable =>
      'Google Play খোলা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get discoverNewVersion => 'নতুন সংস্করণ পাওয়া গেছে';

  @override
  String get checkUpdateError =>
      'বর্তমান অ্যাপ্লিকেশনটি ইতিমধ্যেই সর্বশেষ সংস্করণে রয়েছে';

  @override
  String get checkUpdateFailed => 'আপডেট পরীক্ষা করা যায়নি';

  @override
  String get pruneCacheDone => 'ক্যাশ পরিষ্কার করা হয়েছে';

  @override
  String get logsTestDone => 'টেস্ট লগ যোগ করা হয়েছে';

  @override
  String get goDownload => 'ডাউনলোডে যান';

  @override
  String get unknown => 'অজানা';

  @override
  String get country => 'দেশ';

  @override
  String get search => 'অনুসন্ধান';

  @override
  String get allowBypass => 'অ্যাপ্লিকেশনগুলোকে VPN এড়ানোর অনুমতি দিন';

  @override
  String get allowBypassDesc => 'চালু থাকলে কিছু অ্যাপ VPN এড়িয়ে চলতে পারবে';

  @override
  String get externalController => 'বাহ্যিক কন্ট্রোলার';

  @override
  String get externalControllerDesc =>
      'সক্রিয় হলে, 9090 পোর্টে Clash কার্নেল নিয়ন্ত্রণ করা যাবে';

  @override
  String get ipv6Desc => 'চালু করলে IPv6 ট্রাফিক গ্রহণ করা সম্ভব হবে';

  @override
  String get app => 'অ্যাপ';

  @override
  String get general => 'সাধারণ';

  @override
  String get systemProxyDesc => 'VpnService-এর সাথে HTTP প্রক্সি সংযুক্ত করুন';

  @override
  String get unifiedDelay => 'সমন্বিত বিলম্ব';

  @override
  String get unifiedDelayDesc =>
      'হ্যান্ডশেকিংয়ের মতো অতিরিক্ত বিলম্ব দূর করুন';

  @override
  String get tcpConcurrent => 'TCP সমকালীনতা';

  @override
  String get tcpConcurrentDesc => 'সক্রিয় করলে TCP সমকালীন সংযোগ অনুমোদিত হবে';

  @override
  String get geodataLoader => 'Geo নিম্ন মেমোরি মোড';

  @override
  String get geodataLoaderDesc =>
      'সক্রিয় করলে Geo নিম্ন মেমোরি লোডার ব্যবহৃত হবে';

  @override
  String get requests => 'অনুরোধ';

  @override
  String get requestsDesc => 'সাম্প্রতিক অনুরোধের রেকর্ড দেখুন';

  @override
  String get findProcessMode => 'প্রসেস খুঁজুন';

  @override
  String get init => 'শুরু';

  @override
  String get infiniteTime => 'দীর্ঘমেয়াদী কার্যকর';

  @override
  String get connections => 'সংযোগ';

  @override
  String get connectionsDesc => 'বর্তমান সংযোগের ডেটা দেখুন';

  @override
  String get intranetIP => 'ইন্ট্রানেট IP';

  @override
  String get view => 'দৃশ্য';

  @override
  String get cut => 'কাট';

  @override
  String get copy => 'কপি';

  @override
  String get paste => 'পেস্ট';

  @override
  String get testUrl => 'পরীক্ষার URL';

  @override
  String get sync => 'সিঙ্ক';

  @override
  String get exclude => 'সাম্প্রতিক কাজ থেকে লুকানো';

  @override
  String get excludeDesc =>
      'অ্যাপটি ব্যাকগ্রাউন্ডে থাকলে সাম্প্রতিক কাজের তালিকা থেকে লুকানো থাকবে';

  @override
  String get expand => 'মানসম্মত';

  @override
  String get shrink => 'সংকুচিত';

  @override
  String get min => 'সর্বনিম্ন';

  @override
  String get tab => 'ট্যাব';

  @override
  String get list => 'তালিকা';

  @override
  String get delay => 'বিলম্ব';

  @override
  String get style => 'শৈলী';

  @override
  String get size => 'আকার';

  @override
  String get sort => 'সাজানো';

  @override
  String get columns => 'কলাম';

  @override
  String get proxyGroup => 'প্রক্সি গ্রুপ';

  @override
  String get go => 'যান';

  @override
  String get externalLink => 'বাহ্যিক লিংক';

  @override
  String get otherContributors => 'অন্যান্য অবদানকারী';

  @override
  String get autoCloseConnections => 'স্বয়ংক্রিয়ভাবে সংযোগ বন্ধ করুন';

  @override
  String get autoCloseConnectionsDesc =>
      'নোড পরিবর্তনের পর স্বয়ংক্রিয়ভাবে সংযোগ বন্ধ করুন';

  @override
  String get onlyStatisticsProxy => 'শুধুমাত্র প্রক্সি পরিসংখ্যান';

  @override
  String get onlyStatisticsProxyDesc =>
      'চালু থাকলে শুধুমাত্র প্রক্সি ট্রাফিকের পরিসংখ্যান হিসাব করা হবে';

  @override
  String get pureBlackMode => 'বিশুদ্ধ কালো মোড';

  @override
  String get keepAliveIntervalDesc => 'TCP কিপ-অ্যালাইভ ব্যবধান';

  @override
  String get entries => ' এন্ট্রি';

  @override
  String get local => 'স্থানীয়';

  @override
  String get remote => 'দূরবর্তী';

  @override
  String get remoteBackupDesc => 'স্থানীয় ডেটা WebDAV-এ ব্যাকআপ করুন';

  @override
  String get localBackupDesc => 'স্থানীয় ডেটা ডিভাইসে ব্যাকআপ করুন';

  @override
  String get mode => 'মোড';

  @override
  String get time => 'সময়';

  @override
  String get source => 'উৎস';

  @override
  String get action => 'কার্য';

  @override
  String get intelligentSelected => 'বুদ্ধিমান নির্বাচন';

  @override
  String get clipboardImport => 'ক্লিপবোর্ড থেকে আমদানি';

  @override
  String get clipboardExport => 'ক্লিপবোর্ডে রপ্তানি';

  @override
  String get layout => 'লেআউট';

  @override
  String get tight => 'ঘন';

  @override
  String get standard => 'মানসম্মত';

  @override
  String get loose => 'প্রশস্ত';

  @override
  String get profilesSort => 'প্রোফাইল সাজানো';

  @override
  String get start => 'শুরু';

  @override
  String get stop => 'বন্ধ';

  @override
  String get dnsDesc => 'DNS সম্পর্কিত সেটিংস আপডেট করুন';

  @override
  String get key => 'কী';

  @override
  String get value => 'মান';

  @override
  String get hostsDesc => 'Hosts যোগ করুন';

  @override
  String get vpnTip => 'পরিবর্তনগুলো VPN পুনরায় চালু করার পর কার্যকর হবে';

  @override
  String get vpnEnableDesc =>
      'VpnService-এর মাধ্যমে সমস্ত সিস্টেম ট্রাফিক স্বয়ংক্রিয়ভাবে রাউট করে';

  @override
  String get options => 'বিকল্প';

  @override
  String get loopback => 'লুপব্যাক আনলক টুল';

  @override
  String get loopbackDesc => 'UWP লুপব্যাক আনলক করার জন্য ব্যবহৃত হয়';

  @override
  String get providers => 'প্রোভাইডার';

  @override
  String get proxyProviders => 'প্রক্সি প্রোভাইডার';

  @override
  String get ruleProviders => 'নিয়ম প্রোভাইডার';

  @override
  String get overrideDns => 'DNS ওভাররাইড করুন';

  @override
  String get overrideDnsDesc =>
      'এটি চালু করলে প্রোফাইলের DNS বিকল্পগুলো ওভাররাইড হবে';

  @override
  String get status => 'অবস্থা';

  @override
  String get statusDesc => 'বন্ধ থাকলে সিস্টেম DNS ব্যবহৃত হবে';

  @override
  String get preferH3Desc => 'DOH-এর HTTP/3 ব্যবহারকে অগ্রাধিকার দিন';

  @override
  String get respectRules => 'নিয়ম অনুসরণ করুন';

  @override
  String get respectRulesDesc =>
      'নিয়ম অনুযায়ী DNS সংযোগ; proxy-server-nameserver কনফিগার করতে হবে';

  @override
  String get dnsMode => 'DNS মোড';

  @override
  String get fakeipRange => 'Fake-IP পরিসর';

  @override
  String get fakeipFilter => 'Fake-IP ফিল্টার';

  @override
  String get defaultNameserver => 'ডিফল্ট নেমসার্ভার';

  @override
  String get defaultNameserverDesc => 'DNS সার্ভার সমাধানের জন্য';

  @override
  String get nameserver => 'নেমসার্ভার';

  @override
  String get nameserverDesc => 'ডোমেইন সমাধানের জন্য';

  @override
  String get useHosts => 'Hosts ব্যবহার করুন';

  @override
  String get useSystemHosts => 'সিস্টেম Hosts ব্যবহার করুন';

  @override
  String get nameserverPolicy => 'নেমসার্ভার নীতি';

  @override
  String get nameserverPolicyDesc => 'সংশ্লিষ্ট নেমসার্ভার নীতি নির্ধারণ করুন';

  @override
  String get proxyNameserver => 'প্রক্সি নেমসার্ভার';

  @override
  String get proxyNameserverDesc => 'প্রক্সি নোড সমাধানের জন্য ডোমেইন';

  @override
  String get fallback => 'ফলব্যাক';

  @override
  String get fallbackDesc => 'সাধারণত অফশোর DNS ব্যবহার করুন';

  @override
  String get fallbackFilter => 'ফলব্যাক ফিল্টার';

  @override
  String get geoipCode => 'GeoIP কোড';

  @override
  String get ipcidr => 'IP-CIDR';

  @override
  String get domain => 'ডোমেইন';

  @override
  String get reset => 'রিসেট';

  @override
  String get action_view => 'দেখান/লুকান';

  @override
  String get action_start => 'চালু/বন্ধ';

  @override
  String get action_mode => 'মোড পরিবর্তন';

  @override
  String get action_proxy => 'সিস্টেম প্রক্সি';

  @override
  String get action_tun => 'TUN';

  @override
  String get disclaimer => 'দাবিত্যাগ';

  @override
  String get disclaimerDesc =>
      'LongyunVPN একটি VPN সেবা যা ব্যবহারকারীদের জন্য নিরাপদ, গোপনীয় এবং নির্ভরযোগ্য ইন্টারনেট অ্যাক্সেস প্রদানের উদ্দেশ্যে তৈরি। এই সেবাটি গোপনীয়তা রক্ষা, নিরাপদ ব্রাউজিং এবং অনলাইন সংযোগ উন্নত করাসহ বৈধ উদ্দেশ্যে ব্যবহারের জন্য নির্ধারিত।\n\nLongyunVPN ব্যবহারের সময় ব্যবহারকারীরা নিজ নিজ দেশ বা অঞ্চলের আইন ও বিধিমালা মেনে চলার জন্য দায়ী। LongyunVPN কোনো অবৈধ কার্যকলাপ, অপব্যবহার বা প্রযোজ্য আইন লঙ্ঘনকে উৎসাহিত বা সমর্থন করে না।\n\nব্যবহারকারীদের দ্বারা সেবার কোনো অপব্যবহার বা VPN সংযোগের মাধ্যমে সম্পাদিত কার্যকলাপের ফলে সৃষ্ট কোনো পরিণতির জন্য LongyunVPN দায়ী নয়। এই সেবা ব্যবহারের মাধ্যমে ব্যবহারকারীরা সেবার শর্তাবলি মেনে চলতে এবং দায়িত্বশীলভাবে VPN ব্যবহার করতে সম্মত হন।';

  @override
  String get agree => 'সম্মত';

  @override
  String get hotkeyManagement => 'হটকী ব্যবস্থাপনা';

  @override
  String get hotkeyManagementDesc =>
      'অ্যাপ্লিকেশন নিয়ন্ত্রণে কীবোর্ড ব্যবহার করুন';

  @override
  String get pressKeyboard => 'অনুগ্রহ করে কীবোর্ড চাপুন।';

  @override
  String get inputCorrectHotkey => 'অনুগ্রহ করে সঠিক হটকী লিখুন';

  @override
  String get hotkeyConflict => 'হটকী দ্বন্দ্ব';

  @override
  String get remove => 'সরান';

  @override
  String get noHotKey => 'কোনো হটকী নেই';

  @override
  String get noNetwork => 'কোনো নেটওয়ার্ক নেই';

  @override
  String get ipv6InboundDesc => 'IPv6 ইনবাউন্ড অনুমোদন করুন';

  @override
  String get exportLogs => 'লগ রপ্তানি করুন';

  @override
  String get copyEffectiveConfig => 'কার্যকর কনফিগ কপি করুন';

  @override
  String get exportEffectiveConfig => 'কার্যকর কনফিগ রপ্তানি করুন';

  @override
  String get exportCrashLog => 'ক্র্যাশ লগ রপ্তানি করুন';

  @override
  String get noCrashLog => 'এখনও কোনো ক্র্যাশ লগ নেই';

  @override
  String get exportSuccess => 'রপ্তানি সফল হয়েছে';

  @override
  String get iconStyle => 'আইকনের শৈলী';

  @override
  String get onlyIcon => 'আইকন';

  @override
  String get stackMode => 'স্ট্যাক মোড';

  @override
  String get network => 'নেটওয়ার্ক';

  @override
  String get networkDesc => 'নেটওয়ার্ক সম্পর্কিত সেটিংস পরিবর্তন করুন';

  @override
  String get bypassDomain => 'বাইপাস ডোমেইন';

  @override
  String get bypassDomainDesc =>
      'শুধুমাত্র সিস্টেম প্রক্সি সক্রিয় থাকলে কার্যকর হয়';

  @override
  String get resetTip => 'রিসেট করা নিশ্চিত করুন';

  @override
  String get icon => 'আইকন';

  @override
  String get noData => 'কোনো ডেটা নেই';

  @override
  String get fontFamily => 'ফন্ট পরিবার';

  @override
  String get toggle => 'টগল';

  @override
  String get system => 'সিস্টেম';

  @override
  String get routeMode => 'রাউট মোড';

  @override
  String get routeMode_bypassPrivate => 'প্রাইভেট রাউট ঠিকানা বাইপাস করুন';

  @override
  String get routeMode_config => 'কনফিগ ব্যবহার করুন';

  @override
  String get routeAddress => 'রাউট ঠিকানা';

  @override
  String get routeAddressDesc => 'শোনার রাউট ঠিকানা কনফিগার করুন';

  @override
  String get pleaseInputAdminPassword =>
      'অনুগ্রহ করে অ্যাডমিন পাসওয়ার্ড লিখুন';

  @override
  String get copyEnvVar => 'এনভায়রনমেন্ট ভেরিয়েবল কপি হচ্ছে';

  @override
  String get memoryInfo => 'মেমোরি তথ্য';

  @override
  String get cancel => 'বাতিল';

  @override
  String get fileIsUpdate =>
      'ফাইলটি পরিবর্তিত হয়েছে। আপনি কি পরিবর্তনগুলো সংরক্ষণ করতে চান?';

  @override
  String get profileHasUpdate =>
      'প্রোফাইলটি পরিবর্তিত হয়েছে। আপনি কি স্বয়ংক্রিয় আপডেট নিষ্ক্রিয় করতে চান?';

  @override
  String get hasCacheChange => 'আপনি কি পরিবর্তনগুলো ক্যাশ করতে চান?';

  @override
  String get copySuccess => 'কপি সফল হয়েছে';

  @override
  String get copyLink => 'লিংক কপি করুন';

  @override
  String get exportFile => 'ফাইল রপ্তানি করুন';

  @override
  String get cacheCorrupt =>
      'ক্যাশ নষ্ট হয়ে গেছে। আপনি কি এটি পরিষ্কার করতে চান?';

  @override
  String get detectionTip =>
      'তৃতীয় পক্ষের API-এর ওপর নির্ভরশীল এবং শুধুমাত্র তথ্যসূত্রের জন্য';

  @override
  String get listen => 'শোনা';

  @override
  String get undo => 'পূর্বাবস্থায় ফেরান';

  @override
  String get redo => 'পুনরায় করুন';

  @override
  String get none => 'কিছুই নয়';

  @override
  String get basicConfig => 'মৌলিক কনফিগারেশন';

  @override
  String get basicConfigDesc => 'গ্লোবালি মৌলিক কনফিগারেশন পরিবর্তন করুন';

  @override
  String get advancedConfig => 'উন্নত কনফিগারেশন';

  @override
  String get advancedConfigDesc => 'বিভিন্ন ধরনের কনফিগারেশন বিকল্প প্রদান করে';

  @override
  String selectedCountTitle(Object count) {
    return '$countটি আইটেম নির্বাচিত হয়েছে';
  }

  @override
  String get addRule => 'নিয়ম যোগ করুন';

  @override
  String get ruleName => 'নিয়মের নাম';

  @override
  String get content => 'বিষয়বস্তু';

  @override
  String get subRule => 'উপ-নিয়ম';

  @override
  String get ruleTarget => 'নিয়মের লক্ষ্য';

  @override
  String get sourceIp => 'উৎস IP';

  @override
  String get noResolve => 'IP সমাধান করবেন না';

  @override
  String get saveChanges => 'আপনি কি পরিবর্তনগুলো সংরক্ষণ করতে চান?';

  @override
  String get findProcessModeDesc =>
      'চালু করলে কর্মক্ষমতায় কিছুটা হ্রাস হতে পারে';

  @override
  String get tabAnimationDesc => 'শুধুমাত্র মোবাইল ভিউতে কার্যকর';

  @override
  String get colorSchemes => 'রঙের স্কিম';

  @override
  String get palette => 'প্যালেট';

  @override
  String get tonalSpotScheme => 'টোনাল স্পট';

  @override
  String get fidelityScheme => 'ফিডেলিটি';

  @override
  String get monochromeScheme => 'মনোক্রোম';

  @override
  String get neutralScheme => 'নিরপেক্ষ';

  @override
  String get vibrantScheme => 'প্রাণবন্ত';

  @override
  String get expressiveScheme => 'অভিব্যক্তিপূর্ণ';

  @override
  String get contentScheme => 'কনটেন্ট';

  @override
  String get rainbowScheme => 'রংধনু';

  @override
  String get fruitSaladScheme => 'ফ্রুট সালাদ';

  @override
  String get developerMode => 'ডেভেলপার মোড';

  @override
  String get developerModeEnableTip => 'ডেভেলপার মোড সক্রিয় করা হয়েছে।';

  @override
  String get messageTest => 'বার্তা পরীক্ষা';

  @override
  String get messageTestTip => 'এটি একটি বার্তা।';

  @override
  String get clearData => 'ডেটা মুছুন';

  @override
  String get textScale => 'লেখার আকার';

  @override
  String get internet => 'ইন্টারনেট';

  @override
  String get systemApp => 'সিস্টেম অ্যাপ';

  @override
  String get noNetworkApp => 'নেটওয়ার্কবিহীন অ্যাপ';

  @override
  String get restoreStrategy => 'পুনরুদ্ধার কৌশল';

  @override
  String get restoreStrategy_override => 'ওভাররাইড';

  @override
  String get restoreStrategy_compatible => 'সামঞ্জস্যপূর্ণ';

  @override
  String get logsTest => 'লগ পরীক্ষা';

  @override
  String emptyTip(Object label) {
    return '$label খালি হতে পারবে না';
  }

  @override
  String urlTip(Object label) {
    return '$label অবশ্যই একটি URL হতে হবে';
  }

  @override
  String numberTip(Object label) {
    return '$label অবশ্যই একটি সংখ্যা হতে হবে';
  }

  @override
  String get interval => 'ব্যবধান';

  @override
  String existsTip(Object label) {
    return 'বর্তমান $label ইতিমধ্যেই বিদ্যমান';
  }

  @override
  String deleteTip(Object label) {
    return 'আপনি কি নিশ্চিত যে বর্তমান $label মুছে ফেলতে চান?';
  }

  @override
  String deleteMultipTip(Object label) {
    return 'আপনি কি নিশ্চিত যে নির্বাচিত $label মুছে ফেলতে চান?';
  }

  @override
  String nullTip(Object label) {
    return 'এখনও কোনো $label নেই';
  }

  @override
  String get script => 'স্ক্রিপ্ট';

  @override
  String get color => 'রঙ';

  @override
  String get rename => 'পুনঃনামকরণ';

  @override
  String get unnamed => 'নামহীন';

  @override
  String get pleaseEnterScriptName => 'অনুগ্রহ করে একটি স্ক্রিপ্টের নাম লিখুন';

  @override
  String get mixedPort => 'মিক্সড পোর্ট';

  @override
  String get socksPort => 'Socks পোর্ট';

  @override
  String get redirPort => 'Redir পোর্ট';

  @override
  String get tproxyPort => 'Tproxy পোর্ট';

  @override
  String portTip(Object label) {
    return '$label অবশ্যই 1024 এবং 65535-এর মধ্যে হতে হবে';
  }

  @override
  String get portConflictTip => 'অনুগ্রহ করে ভিন্ন একটি পোর্ট লিখুন';

  @override
  String get import => 'আমদানি';

  @override
  String get importFile => 'ফাইল থেকে আমদানি';

  @override
  String get importUrl => 'URL থেকে আমদানি';

  @override
  String get autoSetSystemDns => 'স্বয়ংক্রিয়ভাবে সিস্টেম DNS সেট করুন';

  @override
  String details(Object label) {
    return '$label বিস্তারিত';
  }

  @override
  String get creationTime => 'তৈরির সময়';

  @override
  String get process => 'প্রসেস';

  @override
  String get host => 'হোস্ট';

  @override
  String get destination => 'গন্তব্য';

  @override
  String get destinationGeoIP => 'গন্তব্য GeoIP';

  @override
  String get destinationIPASN => 'গন্তব্য IP ASN';

  @override
  String get specialProxy => 'বিশেষ প্রক্সি';

  @override
  String get specialRules => 'বিশেষ নিয়ম';

  @override
  String get remoteDestination => 'দূরবর্তী গন্তব্য';

  @override
  String get networkType => 'নেটওয়ার্কের ধরন';

  @override
  String get proxyChains => 'প্রক্সি চেইন';

  @override
  String get log => 'লগ';

  @override
  String get connection => 'সংযোগ';

  @override
  String get request => 'অনুরোধ';

  @override
  String get connected => 'সংযুক্ত';

  @override
  String get disconnected => 'বিচ্ছিন্ন';

  @override
  String get connecting => 'সংযোগ হচ্ছে...';

  @override
  String get restartCoreTip => 'আপনি কি নিশ্চিত যে কোর পুনরায় চালু করতে চান?';

  @override
  String get forceRestartCoreTip =>
      'আপনি কি নিশ্চিত যে জোরপূর্বক কোর পুনরায় চালু করতে চান?';

  @override
  String get dnsHijacking => 'DNS হাইজ্যাকিং';

  @override
  String get coreStatus => 'কোর অবস্থা';

  @override
  String get coreStartFailed =>
      'VPN কোর চালু করা যায়নি। অনুগ্রহ করে আবার চেষ্টা করুন।';

  @override
  String get appendSystemDns => 'সিস্টেম DNS যোগ করুন';

  @override
  String get appendSystemDnsTip =>
      'কনফিগারেশনে জোরপূর্বক সিস্টেম DNS সংযুক্ত করুন';

  @override
  String get editRule => 'নিয়ম সম্পাদনা করুন';

  @override
  String get overrideMode => 'ওভাররাইড মোড';

  @override
  String get standardModeDesc =>
      'মানসম্মত মোড, মৌলিক কনফিগারেশন ওভাররাইড করে এবং সহজ নিয়ম যোগ করার সুবিধা দেয়';

  @override
  String get scriptModeDesc =>
      'স্ক্রিপ্ট মোড, বাহ্যিক এক্সটেনশন স্ক্রিপ্ট ব্যবহার করে এবং এক-ক্লিকে ওভাররাইড কনফিগারেশনের সুবিধা দেয়';

  @override
  String get addedRules => 'যোগ করা নিয়ম';

  @override
  String get controlGlobalAddedRules => 'গ্লোবাল যোগ করা নিয়ম নিয়ন্ত্রণ করুন';

  @override
  String get overrideScript => 'ওভাররাইড স্ক্রিপ্ট';

  @override
  String get goToConfigureScript => 'স্ক্রিপ্ট কনফিগার করতে যান';

  @override
  String get editGlobalRules => 'গ্লোবাল নিয়ম সম্পাদনা করুন';

  @override
  String get externalFetch => 'বাহ্যিক সংগ্রহ';

  @override
  String get confirmClearAllData =>
      'আপনি কি নিশ্চিত যে সমস্ত ডেটা মুছে ফেলতে চান?';

  @override
  String get loading => 'লোড হচ্ছে...';

  @override
  String get loadTest => 'লোড পরীক্ষা';

  @override
  String yearsAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count বছর আগে',
      one: '1 বছর আগে',
    );
    return '$_temp0';
  }

  @override
  String monthsAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count মাস আগে',
      one: '1 মাস আগে',
    );
    return '$_temp0';
  }

  @override
  String daysAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count দিন আগে',
      one: '1 দিন আগে',
    );
    return '$_temp0';
  }

  @override
  String hoursAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ঘণ্টা আগে',
      one: '1 ঘণ্টা আগে',
    );
    return '$_temp0';
  }

  @override
  String minutesAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count মিনিট আগে',
      one: '1 মিনিট আগে',
    );
    return '$_temp0';
  }

  @override
  String get justNow => 'এইমাত্র';

  @override
  String get noLongerRemind => 'আর মনে করিয়ে দেবেন না';

  @override
  String get skipThisVersion => 'এই সংস্করণটি এড়িয়ে যান';

  @override
  String get accessControlSettings => 'অ্যাক্সেস কন্ট্রোল সেটিংস';

  @override
  String get turnOn => 'চালু করুন';

  @override
  String get turnOff => 'বন্ধ করুন';

  @override
  String get vpnConfigChangeDetected =>
      'VPN কনফিগারেশনে পরিবর্তন শনাক্ত হয়েছে';

  @override
  String get restart => 'পুনরায় চালু করুন';

  @override
  String get speedStatistics => 'গতির পরিসংখ্যান';

  @override
  String get resetPageChangesTip =>
      'বর্তমান পৃষ্ঠায় পরিবর্তন রয়েছে। আপনি কি নিশ্চিত যে রিসেট করতে চান?';

  @override
  String get overwriteTypeCustom => 'কাস্টম';

  @override
  String get overwriteTypeCustomDesc =>
      'কাস্টম মোড, সম্পূর্ণরূপে প্রক্সি গ্রুপ ও নিয়ম কাস্টমাইজ করুন';

  @override
  String get unknownNetworkError => 'অজানা নেটওয়ার্ক ত্রুটি';

  @override
  String get restoreException => 'পুনরুদ্ধার ত্রুটি';

  @override
  String get networkException =>
      'নেটওয়ার্ক ত্রুটি, অনুগ্রহ করে আপনার সংযোগ পরীক্ষা করে আবার চেষ্টা করুন';

  @override
  String get invalidBackupFile => 'অবৈধ ব্যাকআপ ফাইল';

  @override
  String get pruneCache => 'ক্যাশ পরিষ্কার করুন';

  @override
  String get backupAndRestore => 'ব্যাকআপ ও পুনরুদ্ধার';

  @override
  String get backupAndRestoreDesc => 'WebDAV বা ফাইলের মাধ্যমে ডেটা সিঙ্ক করুন';

  @override
  String get restore => 'পুনরুদ্ধার';

  @override
  String get restoreSuccess => 'পুনরুদ্ধার সফল হয়েছে';

  @override
  String get restoreFromWebDAVDesc => 'WebDAV-এর মাধ্যমে ডেটা পুনরুদ্ধার করুন';

  @override
  String get restoreFromFileDesc => 'ফাইলের মাধ্যমে ডেটা পুনরুদ্ধার করুন';

  @override
  String get restoreOnlyConfig => 'শুধুমাত্র কনফিগারেশন ফাইল পুনরুদ্ধার করুন';

  @override
  String get restoreAllData => 'সমস্ত ডেটা পুনরুদ্ধার করুন';

  @override
  String get addProfile => 'প্রোফাইল যোগ করুন';

  @override
  String get delayTest => 'বিলম্ব পরীক্ষা';

  @override
  String get proxyGroupEmpty => 'প্রক্সি গ্রুপ খালি';

  @override
  String get proxyGroupNameEmpty => 'প্রক্সি গ্রুপের নাম খালি হতে পারবে না';

  @override
  String get proxyGroupNameDuplicate => 'প্রক্সি গ্রুপের নাম অনুলিপি হয়েছে';

  @override
  String get confirmExitWindow =>
      'আপনি কি নিশ্চিত যে বর্তমান উইন্ডো থেকে প্রস্থান করতে চান?';

  @override
  String get dataChangedSave =>
      'ডেটা পরিবর্তন শনাক্ত হয়েছে, আপনি কি সংরক্ষণ করতে চান?';

  @override
  String get selectProxyProviders => 'প্রক্সি প্রোভাইডার নির্বাচন করুন';

  @override
  String get proxyFilter => 'প্রক্সি ফিল্টার';

  @override
  String get optional => 'ঐচ্ছিক';

  @override
  String get maxFailedTimes => 'সর্বোচ্চ ব্যর্থতার সংখ্যা';

  @override
  String get testInterval => 'পরীক্ষার ব্যবধান';

  @override
  String get excludeProxyFilter => 'প্রক্সি ফিল্টার বাদ দিন';

  @override
  String get excludeType => 'বাদ দেওয়ার ধরন';

  @override
  String get expectedStatus => 'প্রত্যাশিত অবস্থা';

  @override
  String get selectProxies => 'প্রক্সি নির্বাচন করুন';

  @override
  String get inputProxyGroupName => 'প্রক্সি গ্রুপের নাম লিখুন';

  @override
  String get hideFromList => 'তালিকা থেকে লুকান';

  @override
  String get testWhenUsed => 'ব্যবহারের সময় পরীক্ষা করুন';

  @override
  String get disableUDP => 'UDP নিষ্ক্রিয় করুন';

  @override
  String get confirmDeleteProxyGroup =>
      'আপনি কি নিশ্চিত যে বর্তমান প্রক্সি গ্রুপটি মুছে ফেলতে চান?';

  @override
  String get ruleEmpty => 'নিয়ম খালি';

  @override
  String get inputRuleContent => 'নিয়মের বিষয়বস্তু লিখুন';

  @override
  String get ruleSet => 'নিয়ম সেট';

  @override
  String get selectRuleSet => 'অনুগ্রহ করে নিয়ম সেট নির্বাচন করুন';

  @override
  String get splitStrategy => 'বিভাজন কৌশল';

  @override
  String get selectSplitStrategy => 'অনুগ্রহ করে বিভাজন কৌশল নির্বাচন করুন';

  @override
  String get selectSubRule => 'অনুগ্রহ করে উপ-নিয়ম নির্বাচন করুন';

  @override
  String get noResolveHostname => 'হোস্টনাম সমাধান করবেন না';

  @override
  String get matchSourceIp => 'উৎস IP মেলান';

  @override
  String get basicInfo => 'মৌলিক তথ্য';

  @override
  String get additionalParameters => 'অতিরিক্ত প্যারামিটার';

  @override
  String get proxyType => 'প্রক্সির ধরন';

  @override
  String get basicStrategy => 'মৌলিক কৌশল';

  @override
  String get editProxy => 'প্রক্সি সম্পাদনা করুন';

  @override
  String get includeAllProxyProviders =>
      'সমস্ত প্রক্সি প্রোভাইডার অন্তর্ভুক্ত করুন';

  @override
  String get includeAllProxyProvidersTip =>
      'সক্রিয় করলে এটি আমদানিকৃত প্রক্সি প্রোভাইডারদের ওভাররাইড করবে';

  @override
  String get addProxyProviders => 'প্রক্সি প্রোভাইডার যোগ করুন';

  @override
  String get includeAllProxies => 'সমস্ত প্রক্সি অন্তর্ভুক্ত করুন';

  @override
  String get includeAllProxiesTip =>
      'প্রক্সি গ্রুপবিহীন সমস্ত প্রক্সি আমদানি করুন, নিচে অতিরিক্ত প্রক্সি গ্রুপ যোগ করা যাবে';

  @override
  String get proxiesEmpty => 'প্রক্সি খালি';

  @override
  String get addProxies => 'প্রক্সি যোগ করুন';

  @override
  String get addProxyGroup => 'প্রক্সি গ্রুপ যোগ করুন';

  @override
  String get editProxyGroup => 'প্রক্সি গ্রুপ সম্পাদনা করুন';

  @override
  String get confirmOverwriteTip =>
      'নিশ্চিত করার পর বিদ্যমান ডেটা প্রতিস্থাপিত হবে';

  @override
  String get configDataDetected => 'কনফিগারেশনে ডেটা শনাক্ত হয়েছে';

  @override
  String get quickFill => 'দ্রুত পূরণ';

  @override
  String get iconUrl => 'আইকন URL';

  @override
  String get iconRecords => 'আইকন রেকর্ড';

  @override
  String get noRecords => 'কোনো রেকর্ড নেই';

  @override
  String get custom => 'কাস্টম';

  @override
  String get ruleActionDomainDesc => 'সম্পূর্ণ ডোমেইন মেলান';

  @override
  String get ruleActionDomainSuffixDesc => 'ডোমেইন সাফিক্স মেলান';

  @override
  String get ruleActionDomainKeywordDesc => 'ডোমেইন কীওয়ার্ড মেলান';

  @override
  String get ruleActionDomainRegexDesc =>
      'ওয়াইল্ডকার্ড ম্যাচ, শুধুমাত্র * এবং ? ওয়াইল্ডকার্ড সমর্থন করে';

  @override
  String get ruleActionGeositeDesc => 'GeoSite-এর মধ্যে থাকা ডোমেইন মেলান';

  @override
  String get ruleActionIpCidrDesc => 'IP ঠিকানার পরিসর মেলান';

  @override
  String get ruleActionIpCidr6Desc =>
      'IP ঠিকানার পরিসর মেলান, IP-CIDR6 কেবল একটি উপনাম';

  @override
  String get ruleActionIpSuffixDesc => 'IP সাফিক্স পরিসর মেলান';

  @override
  String get ruleActionIpAsnDesc => 'IP-এর ASN মেলান';

  @override
  String get ruleActionGeoipDesc => 'IP-এর দেশের কোড মেলান';

  @override
  String get ruleActionSrcGeoipDesc => 'উৎস IP-এর দেশের কোড মেলান';

  @override
  String get ruleActionSrcIpAsnDesc => 'উৎস IP-এর ASN মেলান';

  @override
  String get ruleActionSrcIpCidrDesc => 'উৎস IP ঠিকানার পরিসর মেলান';

  @override
  String get ruleActionSrcIpSuffixDesc => 'উৎস IP সাফিক্স পরিসর মেলান';

  @override
  String get ruleActionDstPortDesc => 'অনুরোধের লক্ষ্য পোর্ট পরিসর মেলান';

  @override
  String get ruleActionSrcPortDesc => 'অনুরোধের উৎস পোর্ট পরিসর মেলান';

  @override
  String get ruleActionInPortDesc => 'ইনবাউন্ড পোর্ট মেলান';

  @override
  String get ruleActionInTypeDesc => 'ইনবাউন্ড ধরন মেলান';

  @override
  String get ruleActionInUserDesc =>
      'ইনবাউন্ড ব্যবহারকারীর নাম মেলান, / দিয়ে পৃথক একাধিক নাম সমর্থন করে';

  @override
  String get ruleActionInNameDesc => 'ইনবাউন্ড নাম মেলান';

  @override
  String get ruleActionProcessPathDesc =>
      'সম্পূর্ণ প্রসেস পাথ ব্যবহার করে মেলান';

  @override
  String get ruleActionProcessPathRegexDesc =>
      'প্রসেস পাথ রেজেক্স ব্যবহার করে মেলান';

  @override
  String get ruleActionProcessNameDesc =>
      'প্রসেসের নাম ব্যবহার করে মেলান, Android-এ প্যাকেজের নাম মেলায়';

  @override
  String get ruleActionProcessNameRegexDesc =>
      'প্রসেস নামের রেজেক্স ব্যবহার করে মেলান, Android-এ প্যাকেজের নাম মেলায়';

  @override
  String get ruleActionUidDesc => 'Linux USER ID মেলান';

  @override
  String get ruleActionNetworkDesc => 'TCP অথবা UDP মেলান';

  @override
  String get ruleActionDscpDesc =>
      'DSCP মার্ক মেলান (শুধুমাত্র tproxy udp ইনবাউন্ড)';

  @override
  String get ruleActionRuleSetDesc =>
      'নিয়ম সেট উল্লেখ করুন, rule-providers কনফিগারেশন প্রয়োজন';

  @override
  String get ruleActionAndDesc => 'লজিক্যাল নিয়ম AND';

  @override
  String get ruleActionOrDesc => 'লজিক্যাল নিয়ম OR';

  @override
  String get ruleActionNotDesc => 'লজিক্যাল নিয়ম NOT';

  @override
  String get ruleActionSubRuleDesc =>
      'উপ-নিয়মে মেলান, প্রথম বন্ধনীর ব্যবহারের দিকে মনোযোগ দিন';

  @override
  String get ruleActionMatchDesc =>
      'সমস্ত অনুরোধ মেলান, কোনো শর্তের প্রয়োজন নেই';

  @override
  String get subRuleEmpty => 'উপ-নিয়ম খালি';

  @override
  String get proxyProvidersNotEmpty => 'প্রক্সি প্রোভাইডার খালি হতে পারবে না';

  @override
  String get contentNotEmpty => 'বিষয়বস্তু খালি হতে পারবে না';

  @override
  String get subRuleNotEmpty => 'উপ-নিয়ম খালি হতে পারবে না';

  @override
  String get splitStrategyNotEmpty => 'বিভাজন কৌশল খালি হতে পারবে না';

  @override
  String get proxyProvidersEmpty => 'প্রক্সি প্রোভাইডার খালি';

  @override
  String get timeout => 'সময়সীমা শেষ';

  @override
  String invalidSubRule(Object subRule) {
    return '$subRule একটি অবৈধ SUB_RULE';
  }

  @override
  String invalidPolicy(Object target) {
    return '$target একটি অবৈধ নীতি';
  }

  @override
  String invalidProxyProvider(Object providerName) {
    return '$providerName একটি অবৈধ প্রক্সি প্রোভাইডার';
  }

  @override
  String invalidProxy(Object proxyName) {
    return '$proxyName একটি অবৈধ প্রক্সি';
  }

  @override
  String get proxyGroupDetectedAbnormal =>
      'বর্তমান প্রক্সি গ্রুপটি অস্বাভাবিক হিসেবে শনাক্ত হয়েছে';

  @override
  String get proxyProviderDetectedAbnormal =>
      'নির্বাচিত প্রক্সি প্রোভাইডারগুলো অস্বাভাবিক হিসেবে শনাক্ত হয়েছে';

  @override
  String get proxyDetectedAbnormal =>
      'নির্বাচিত প্রক্সিগুলো অস্বাভাবিক হিসেবে শনাক্ত হয়েছে';

  @override
  String get createProfile => 'প্রোফাইল তৈরি করুন';

  @override
  String get locationPermissionRequired => 'অবস্থানের অনুমতি প্রয়োজন';

  @override
  String locationPermissionGuide(Object appName) {
    return '১. সিস্টেম সেটিংস > গোপনীয়তা ও নিরাপত্তা খুলুন\n২. লোকেশন সার্ভিস নির্বাচন করুন\n৩. ডানদিকের তালিকায় $appName খুঁজে নিয়ে টিক দিন\n\nসেটআপ সম্পন্ন হলে অ্যাপে ফিরে এসে স্বাভাবিকভাবে ব্যবহার করুন। আপনার সহযোগিতার জন্য ধন্যবাদ।';
  }

  @override
  String get prerequisites => 'পূর্বশর্ত';

  @override
  String get ignoreBatteryOptimization => 'ব্যাটারি অপ্টিমাইজেশন উপেক্ষা করুন';

  @override
  String get batteryOptimizationDesc =>
      'ব্যাকগ্রাউন্ডে চলমান নিশ্চিত করতে অনুগ্রহ করে এই অ্যাপের জন্য ব্যাটারি অপ্টিমাইজেশন নিষ্ক্রিয় করুন। সেটিংসে যেতে ট্যাপ করুন।';

  @override
  String get batteryOptimizationStatusTip =>
      'সিস্টেমের কারণে প্রভাবিত হওয়ায় এই অবস্থা সবসময় সঠিক নাও হতে পারে।';

  @override
  String get locationPermission => 'অবস্থানের অনুমতি';

  @override
  String get locationPermissionDesc =>
      'সিস্টেমের নিয়ম অনুযায়ী, Wi-Fi-এর নাম পেতে আপনাকে অবস্থানের অনুমতি দিতে হবে।';

  @override
  String get excludeSsids => 'SSID বাদ দিন';

  @override
  String get excludeSsidsDesc =>
      'বাদ দেওয়া কোনো SSID Wi-Fi-এ সংযুক্ত হলে অ্যাপের চলমান অবস্থা স্বয়ংক্রিয়ভাবে পরিবর্তিত হবে।';

  @override
  String get ssidsEmpty => 'SSID খালি';

  @override
  String get onDemand => 'চাহিদা অনুযায়ী';

  @override
  String get onDemandDesc =>
      'নির্দিষ্ট পরিস্থিতির জন্য প্রোগ্রামের চলমান অবস্থা কনফিগার করুন';

  @override
  String get locationPermissionDeniedMessage =>
      'অবস্থানের অনুমতি প্রত্যাখ্যান করা হয়েছে, তাই বর্তমান Wi-Fi-এর নাম পাওয়া যাচ্ছে না। অনুগ্রহ করে সিস্টেম সেটিংস থেকে ম্যানুয়ালি অবস্থানের অনুমতি চালু করুন।';

  @override
  String get addSsid => 'SSID যোগ করুন';

  @override
  String get editSsid => 'SSID সম্পাদনা করুন';

  @override
  String get authorized => 'অনুমোদিত';

  @override
  String get tapToAuthorize => 'অনুমোদন করতে ট্যাপ করুন';

  @override
  String get suspended => 'স্থগিত...';

  @override
  String get signIn => 'সাইন ইন';

  @override
  String get email => 'ইমেইল';

  @override
  String get logIn => 'লগ ইন';

  @override
  String get noAccountSignUp => 'অ্যাকাউন্ট নেই? সাইন আপ করুন';

  @override
  String get signUp => 'সাইন আপ';

  @override
  String get emailRequired => 'ইমেইল আবশ্যক।';

  @override
  String get emailInvalid => 'একটি বৈধ ইমেইল ঠিকানা লিখুন।';

  @override
  String emailDomainNotAllowed(Object domains) {
    return 'ইমেইল ডোমেইন অনুমোদিত নয়। অনুমোদিত: $domains';
  }

  @override
  String get passwordRequired => 'পাসওয়ার্ড আবশ্যক।';

  @override
  String get passwordTooShort => 'পাসওয়ার্ড কমপক্ষে ৮ অক্ষরের হতে হবে।';

  @override
  String get passwordsDoNotMatch => 'পাসওয়ার্ড দুটি মেলেনি।';

  @override
  String get verificationCodeRequired => 'যাচাইকরণ কোড আবশ্যক।';

  @override
  String signupConfigError(Object error) {
    return 'সাইন আপের প্রয়োজনীয়তা লোড করা যায়নি: $error';
  }

  @override
  String get verificationCode => 'যাচাইকরণ কোড';

  @override
  String get sendCode => 'কোড পাঠান';

  @override
  String get confirmPassword => 'পাসওয়ার্ড নিশ্চিত করুন';

  @override
  String get invitationCodeRequired => 'আমন্ত্রণ কোড আবশ্যক।';

  @override
  String get invitationCode => 'আমন্ত্রণ কোড';

  @override
  String get invitationCodeOptional => 'আমন্ত্রণ কোড (ঐচ্ছিক)';

  @override
  String get alreadyHaveAccountSignIn =>
      'ইতিমধ্যেই অ্যাকাউন্ট আছে? সাইন ইন করুন';

  @override
  String get refresh => 'রিফ্রেশ';

  @override
  String get retry => 'পুনরায় চেষ্টা';

  @override
  String get buy => 'কিনুন';

  @override
  String get renew => 'নবায়ন করুন';

  @override
  String get currentPlan => 'বর্তমান প্ল্যান';

  @override
  String get resetTraffic => 'ট্রাফিক রিসেট করুন';

  @override
  String get noPlansAvailable => 'কোনো প্ল্যান উপলব্ধ নেই।';

  @override
  String get noPaymentMethods => 'কোনো পেমেন্ট পদ্ধতি উপলব্ধ নেই।';

  @override
  String get completePaymentInBrowser =>
      'আপনার ব্রাউজারে পেমেন্ট সম্পন্ন করুন, তারপর \"আমি পেমেন্ট করেছি\" ট্যাপ করুন।';

  @override
  String get noActiveSubscriptionYet =>
      'এখনও কোনো সক্রিয় সাবস্ক্রিপশন নেই। কিছুক্ষণ পর আবার চেষ্টা করুন।';

  @override
  String get subscriptionActiveImported =>
      'সাবস্ক্রিপশন সক্রিয়। প্রোফাইল আমদানি হয়েছে।';

  @override
  String get subscriptionActive => 'সাবস্ক্রিপশন সক্রিয়';

  @override
  String get noSubscription => 'সাবস্ক্রিপশন নেই';

  @override
  String get lifetimePlan => 'আজীবন প্ল্যান';

  @override
  String expiresDate(Object date) {
    return 'মেয়াদ শেষ $date';
  }

  @override
  String get noActivePlanChoose =>
      'কোনো সক্রিয় প্ল্যান নেই — সংযুক্ত হতে নিচ থেকে একটি বেছে নিন।';

  @override
  String get waitingForPayment =>
      'পেমেন্টের জন্য অপেক্ষা করা হচ্ছে। পেমেন্ট করার পর সক্রিয় করতে নিচে ট্যাপ করুন।';

  @override
  String get ivePaid => 'আমি পেমেন্ট করেছি';

  @override
  String get checkout => 'চেকআউট';

  @override
  String get paymentMethod => 'পেমেন্ট পদ্ধতি';

  @override
  String get couponCodeOptional => 'কুপন কোড (ঐচ্ছিক)';

  @override
  String get continueToPayment => 'পেমেন্টে এগিয়ে যান';

  @override
  String get periodMonthly => 'মাসিক';

  @override
  String get periodQuarterly => 'ত্রৈমাসিক';

  @override
  String get periodHalfYearly => 'অর্ধবার্ষিক';

  @override
  String get periodYearly => 'বার্ষিক';

  @override
  String get periodTwoYears => '২ বছর';

  @override
  String get periodThreeYears => '৩ বছর';

  @override
  String get periodOneTime => 'এককালীন';

  @override
  String get diagnostics => 'ডায়াগনস্টিকস';

  @override
  String get diagnosticsDesc => 'প্রতি-নোড TCP, DNS এবং প্রক্সি বিলম্ব পরীক্ষা';

  @override
  String get copyReport => 'রিপোর্ট কপি করুন';

  @override
  String get fastTcpPing => 'দ্রুত TCP পিং (হোস্ট → নোড)';

  @override
  String get runFullTests => 'সম্পূর্ণ পরীক্ষা চালান';

  @override
  String get runTest => 'চালান';

  @override
  String get recheckExitIp => 'এক্সিট IP পুনরায় পরীক্ষা করুন';

  @override
  String get stepDnsLookup => 'DNS অনুসন্ধান';

  @override
  String get stepTcpConnectivity => 'TCP সংযোগযোগ্যতা';

  @override
  String get stepTlsHandshake => 'TLS / HTTPS হ্যান্ডশেক';

  @override
  String get stepHttpDelay => 'HTTP বিলম্ব (প্রক্সির মাধ্যমে)';

  @override
  String get verdictTesting => 'পরীক্ষা চলছে…';

  @override
  String get verdictNotTested => 'এখনও পরীক্ষা করা হয়নি';

  @override
  String get verdictDnsFailed => 'নাম অনুসন্ধান ব্যর্থ হয়েছে';

  @override
  String get verdictServerNotResponding => 'সার্ভার সাড়া দিচ্ছে না';

  @override
  String get verdictTlsFailed => 'নিরাপদ হ্যান্ডশেক ব্যর্থ হয়েছে';

  @override
  String get verdictCantPassTraffic => 'ট্রাফিক প্রবাহিত হতে পারছে না';

  @override
  String get verdictHealthy => 'সুস্থ';

  @override
  String get verdictIncomplete => 'অসম্পূর্ণ';

  @override
  String get adviceDnsExplanation =>
      'আমরা এই সার্ভারের ঠিকানা খুঁজে পাইনি। এটি প্রায় সবসময়ই সার্ভারের নয়, বরং আপনার ইন্টারনেট বা DNS-এর সমস্যা।';

  @override
  String get adviceDnsFix =>
      'আপনার নেটওয়ার্ক সংযোগ পরীক্ষা করুন, তারপর সাবস্ক্রিপশন রিফ্রেশ করুন।';

  @override
  String get adviceTcpExplanation =>
      'আপনার নেটওয়ার্ক থেকে এই সার্ভারটি সাড়া দিচ্ছে না। এটি সাময়িকভাবে বন্ধ থাকতে পারে, অথবা আপনার ISP বা ফায়ারওয়াল দ্বারা ব্লক করা হতে পারে।';

  @override
  String get adviceTcpFix =>
      'অন্য একটি নোডে পরিবর্তন করুন। অনেকগুলো নোড ব্যর্থ হলে আপনার নেটওয়ার্ক পরীক্ষা করুন বা সহায়তায় যোগাযোগ করুন।';

  @override
  String get adviceTlsExplanation =>
      'সার্ভারটিতে পৌঁছানো যাচ্ছে, কিন্তু নিরাপদ (TLS/Reality) হ্যান্ডশেক ব্যর্থ হয়েছে। আপনার সাবস্ক্রিপশনের সার্ভার কীগুলো মেয়াদোত্তীর্ণ হতে পারে।';

  @override
  String get adviceTlsFix =>
      'সাবস্ক্রিপশন রিফ্রেশ করুন। তবুও ব্যর্থ হলে নোড পরিবর্তন করুন বা সহায়তায় যোগাযোগ করুন।';

  @override
  String get adviceHttpExplanation =>
      'এই নোডটি সংযুক্ত হয়, কিন্তু এর মাধ্যমে ইন্টারনেটে পৌঁছাতে পারছে না — সাধারণত ওই নোডের সার্ভার-সাইডে সাময়িক রাউটিং সমস্যার কারণে।';

  @override
  String get adviceHttpFix =>
      'অন্য একটি নোডে পরিবর্তন করুন। একাধিক নোডে এই সমস্যা থাকলে সহায়তায় যোগাযোগ করুন।';

  @override
  String get adviceHealthyExplanation =>
      'এই নোডটিতে পৌঁছানো যাচ্ছে এবং স্বাভাবিকভাবে ট্রাফিক প্রবাহিত হচ্ছে।';

  @override
  String get adviceHealthyFix =>
      'সবকিছু ঠিক আছে — সংযুক্ত হতে এই নোডটি নির্বাচন করুন।';

  @override
  String get adviceIncompleteExplanation => 'পরীক্ষা সম্পূর্ণ হয়নি।';

  @override
  String get adviceIncompleteFix => 'আবার চালানোর চেষ্টা করুন।';

  @override
  String get exitIpChecking => 'প্রকৃত এক্সিট IP পরীক্ষা করা হচ্ছে…';

  @override
  String get exitIpUnavailable =>
      'এক্সিট IP পাওয়া যাচ্ছে না — সক্রিয় নোডটি ইন্টারনেটে পৌঁছাতে পারছে না';

  @override
  String exitIpValue(Object value) {
    return 'এক্সিট IP: $value';
  }

  @override
  String nHealthy(Object count) {
    return '$countটি সুস্থ';
  }

  @override
  String nFailing(Object count) {
    return '$countটি ব্যর্থ';
  }

  @override
  String nTotal(Object count) {
    return 'মোট $countটি';
  }

  @override
  String get tapToTest => 'পরীক্ষা করতে ▶ ট্যাপ করুন';

  @override
  String get noNodesFound => 'সক্রিয় প্রোফাইলে কোনো নোড পাওয়া যায়নি।';

  @override
  String get noActiveProfileImport =>
      'কোনো সক্রিয় প্রোফাইল নেই। প্রথমে একটি সাবস্ক্রিপশন আমদানি করুন।';

  @override
  String get profileFileNotFound => 'প্রোফাইল ফাইল পাওয়া যায়নি।';

  @override
  String failedToReadNodes(Object error) {
    return 'নোড পড়া যায়নি: $error';
  }

  @override
  String get reportCopied => 'ডায়াগনস্টিক রিপোর্ট ক্লিপবোর্ডে কপি হয়েছে';

  @override
  String detailReachableMs(Object ms) {
    return 'পৌঁছানো যাচ্ছে — $ms ms';
  }

  @override
  String detailMsViaProxy(Object ms) {
    return 'প্রক্সির মাধ্যমে $ms ms';
  }

  @override
  String get detailNoResponseProxy => 'প্রক্সির মাধ্যমে কোনো সাড়া নেই';

  @override
  String get detailSkippedFastPing => 'এড়িয়ে যাওয়া হয়েছে (দ্রুত পিং)';

  @override
  String get detailNoServerAddress =>
      'কোনো সার্ভার ঠিকানা নেই (প্রোভাইডার-ভিত্তিক)';

  @override
  String detailDirectIp(Object server) {
    return 'সরাসরি IP ($server) — অনুসন্ধানের প্রয়োজন নেই';
  }

  @override
  String detailNoAddressRecords(Object server) {
    return '$server-এর জন্য কোনো ঠিকানা রেকর্ড নেই';
  }

  @override
  String get detailNoHostPort => 'কোনো host:port উপলব্ধ নেই';

  @override
  String get detailTlsSkippedNoTcp =>
      'এড়িয়ে যাওয়া হয়েছে — সার্ভার সংযুক্ত হয়নি';

  @override
  String get detailHandshakeOk => 'হ্যান্ডশেক সফল';

  @override
  String detailHandshakeOkCert(Object cn) {
    return 'হ্যান্ডশেক সফল (সার্টিফিকেট: $cn)';
  }

  @override
  String get timedOut => 'সময়সীমা শেষ';

  @override
  String get dataLabel => 'ডেটা';

  @override
  String usedOfTotal(Object used, Object total) {
    return '$total-এর মধ্যে $used ব্যবহৃত';
  }

  @override
  String amountLeft(Object amount) {
    return '$amount বাকি';
  }

  @override
  String get planLabel => 'প্ল্যান';

  @override
  String get expires => 'মেয়াদ শেষ';

  @override
  String get devices => 'ডিভাইস';

  @override
  String get balance => 'ব্যালেন্স';

  @override
  String get noExpiry => 'মেয়াদহীন';

  @override
  String get lifetime => 'আজীবন';

  @override
  String nDaysLeft(Object count) {
    return '$count দিন বাকি';
  }

  @override
  String get daysLeftLabel => 'দিন বাকি';

  @override
  String get statusActive => 'সক্রিয়';

  @override
  String get statusExpiringSoon => 'শীঘ্রই মেয়াদ শেষ হবে';

  @override
  String get statusExpired => 'মেয়াদোত্তীর্ণ';

  @override
  String get statusInactive => 'নিষ্ক্রিয়';

  @override
  String get renewUpgrade => 'নবায়ন / আপগ্রেড';

  @override
  String get getAPlan => 'একটি প্ল্যান নিন';

  @override
  String get logOut => 'লগ আউট';

  @override
  String get renewNow => 'এখনই নবায়ন করুন';

  @override
  String get managePlan => 'প্ল্যান পরিচালনা করুন';

  @override
  String get resetData => 'ডেটা রিসেট করুন';

  @override
  String get currentVersion => 'বর্তমান সংস্করণ';

  @override
  String get latestVersion => 'সর্বশেষ সংস্করণ';

  @override
  String get updateNow => 'এখনই আপডেট করুন';

  @override
  String get downloadingUpdate => 'আপডেট ডাউনলোড হচ্ছে…';

  @override
  String get installerLaunched =>
      'LongyunVPN আপডেট হচ্ছে — অ্যাপটি স্বয়ংক্রিয়ভাবে বন্ধ হয়ে পুনরায় খুলবে।';

  @override
  String get updateDownloadFailed =>
      'ডাউনলোড ব্যর্থ হয়েছে। পরিবর্তে রিলিজ পৃষ্ঠা খোলা হচ্ছে।';

  @override
  String get updateVerificationFailed =>
      'আপডেট যাচাইকরণ ব্যর্থ হয়েছে। পরিবর্তে রিলিজ পৃষ্ঠা খোলা হচ্ছে।';

  @override
  String get installPermissionRequired =>
      'LongyunVPN-কে অ্যাপ ইনস্টল করার অনুমতি দিন, তারপর আবার আপডেট ট্যাপ করুন।';

  @override
  String reconnecting(Object current, Object total) {
    return 'পুনরায় সংযোগ হচ্ছে… ($current/$total)';
  }

  @override
  String get reconnectFailed =>
      'স্বয়ংক্রিয়ভাবে পুনরায় সংযোগ করা যায়নি। আবার চেষ্টা করতে ট্যাপ করুন।';

  @override
  String get noActiveSubscription => 'কোনো সক্রিয় সাবস্ক্রিপশন নেই';

  @override
  String get noSubscriptionServersMessage =>
      'আপনার কোনো সক্রিয় VPN প্যাকেজ নেই।\nVPN সার্ভার ব্যবহার করতে একটি প্ল্যান কিনুন।';

  @override
  String get buyPremium => 'প্রিমিয়াম কিনুন';

  @override
  String get nodeStatus => 'নোডের অবস্থা';

  @override
  String get refreshStatus => 'অবস্থা রিফ্রেশ করুন';

  @override
  String get totalNodes => 'মোট নোড';

  @override
  String get onlineNodes => 'অনলাইন নোড';

  @override
  String get offlineNodes => 'অফলাইন নোড';

  @override
  String get online => 'অনলাইন';

  @override
  String get offline => 'অফলাইন';

  @override
  String get noNodesAvailable => 'কোনো নোড উপলব্ধ নেই';

  @override
  String get noNodesFoundTitle => 'কোনো নোড পাওয়া যায়নি';

  @override
  String get refreshSubscriptionHint =>
      'অনুগ্রহ করে আপনার সাবস্ক্রিপশন রিফ্রেশ করুন।';

  @override
  String get unknownNodes => 'অজানা নোড';

  @override
  String get lastUpdated => 'সর্বশেষ আপডেট';

  @override
  String get lastChecked => 'সর্বশেষ পরীক্ষা';

  @override
  String get never => 'কখনোই নয়';

  @override
  String get refreshing => 'রিফ্রেশ হচ্ছে…';

  @override
  String get completed => 'সম্পন্ন';

  @override
  String checkingProgress(int done, int total) {
    return 'পরীক্ষা হচ্ছে… ($done/$total)';
  }

  @override
  String get killSwitch => 'কিল সুইচ';

  @override
  String get killSwitchDesc =>
      'VPN বিচ্ছিন্ন হলে ইন্টারনেট ব্লক করুন (সর্বদা-চালু VPN)';

  @override
  String get killSwitchGuide =>
      'সিস্টেম সেটিংসে LongyunVPN-এর জন্য \"সর্বদা-চালু VPN\" এবং \"VPN ছাড়া সংযোগ ব্লক করুন\" চালু করুন। এটি VPN সংযুক্ত না থাকলে সমস্ত ট্রাফিক ব্লক করে ডেটা ফাঁস রোধ করে।';

  @override
  String get openSettings => 'সেটিংস খুলুন';

  @override
  String get quickConnect => 'দ্রুত সংযোগ';

  @override
  String quickConnectedTo(Object name) {
    return '$name-এর সাথে সংযুক্ত';
  }

  @override
  String get quickConnectNoNode => 'কোনো নোড সাড়া দেয়নি';

  @override
  String get close => 'বন্ধ করুন';

  @override
  String get whitelistYourIp => 'আপনার IP হোয়াইটলিস্ট করুন';

  @override
  String get whitelistWhyTitle => 'কেন আমাকে আমার IP যাচাই করতে হবে?';

  @override
  String get whitelistInfo =>
      'নিরাপত্তা এবং নেটওয়ার্ক অপ্টিমাইজেশনের জন্য, সার্ভার ব্যবহার করার আগে আপনার বর্তমান IP ঠিকানা আমাদের হোয়াইটলিস্টে যোগ করতে হবে।\n\nযাচাইকরণের পর:\n✓ সার্ভারের পিং/অবস্থা সঠিকভাবে প্রদর্শিত হবে\n✓ সমস্ত সার্ভার ব্যবহারযোগ্য হবে\n✓ সংযোগের গতি ও স্থিতিশীলতা উন্নত হবে\n\nআপনার নেটওয়ার্কের IP পরিবর্তিত হলে, নতুন IP ঠিকানা হোয়াইটলিস্ট করতে পুনরায় যাচাই করতে হবে। এটি কোনো ত্রুটি নয় — প্রতিটি নেটওয়ার্ক/IP পরিবর্তনের পর শুধুমাত্র একবার যাচাই করতে হয়।';

  @override
  String get reload => 'পুনরায় লোড করুন';

  @override
  String get openInBrowser => 'ব্রাউজারে খুলুন';

  @override
  String get openInApp => 'LongyunVPN-এ খুলুন';

  @override
  String get resetSubscribeUrl => 'অ্যাক্সেস কী রিসেট';

  @override
  String get resetSubscribeUrlTip =>
      'এটি একটি নতুন ডিভাইস অ্যাক্সেস কী এবং সার্ভার শংসাপত্র তৈরি করবে। সংযুক্ত থাকতে আপনার অন্যান্য লগইন করা ডিভাইসগুলোতে রিফ্রেশ করার প্রয়োজন হতে পারে। চালিয়ে যেতে চান?';

  @override
  String get resetSubscribeUrlSuccess => 'অ্যাক্সেস কী রিসেট এবং সিঙ্ক হয়েছে';

  @override
  String get connectAction => 'সংযোগ করুন';

  @override
  String get disconnectAction => 'বিচ্ছিন্ন করুন';

  @override
  String get orderHistory => 'অর্ডারের ইতিহাস';

  @override
  String get noOrders => 'এখনও কোনো অর্ডার নেই';

  @override
  String get orderPending => 'অপরিশোধিত';

  @override
  String get orderProcessing => 'প্রক্রিয়াধীন';

  @override
  String get orderCancelled => 'বাতিল';

  @override
  String get orderCompleted => 'সম্পন্ন';

  @override
  String get orderDiscounted => 'ছাড়প্রাপ্ত';

  @override
  String get cancelOrder => 'অর্ডার বাতিল করুন';

  @override
  String get orderCancelled_success => 'অর্ডার বাতিল করা হয়েছে';

  @override
  String get payNow => 'এখনই পেমেন্ট করুন';

  @override
  String get orderNotPaidYet =>
      'এই অর্ডারটির পেমেন্ট এখনও করা হয়নি। এটি সক্রিয় করতে পেমেন্ট সম্পন্ন করুন।';

  @override
  String get orderProcessingHint =>
      'পেমেন্ট গৃহীত হয়েছে। আপনার প্ল্যান সক্রিয় করা হচ্ছে — এতে সাধারণত কিছুক্ষণ সময় লাগে।';

  @override
  String get orderWasCancelled => 'এই অর্ডারটি বাতিল করা হয়েছিল।';

  @override
  String get visitWebsite => 'আমাদের ওয়েবসাইট ভিজিট করুন';

  @override
  String get forgotPassword => 'পাসওয়ার্ড ভুলে গেছেন?';

  @override
  String get resetPassword => 'পাসওয়ার্ড রিসেট করুন';

  @override
  String get resetPasswordSubtitle =>
      'আমরা আপনাকে ইমেইলে একটি যাচাইকরণ কোড পাঠাব।';

  @override
  String get newPassword => 'নতুন পাসওয়ার্ড';

  @override
  String get resetPasswordSuccess =>
      'পাসওয়ার্ড পরিবর্তিত হয়েছে। আপনি এখন সাইন ইন করতে পারেন।';

  @override
  String get backToSignIn => 'সাইন ইনে ফিরে যান';

  @override
  String get rememberMe => 'আমাকে মনে রাখুন';

  @override
  String get subscriptionApplyFailed =>
      'সাবস্ক্রিপশন ডাউনলোড হয়েছে, কিন্তু নতুন সেটিংস প্রয়োগ করা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get subscriptionDownloadFailed =>
      'আপনার সাবস্ক্রিপশন ডাউনলোড করা যায়নি। আপনার ইন্টারনেট সংযোগ পরীক্ষা করে আবার চেষ্টা করুন।';

  @override
  String get appTranslocatedTitle => 'LongyunVPN-কে Applications-এ সরান';

  @override
  String get appTranslocatedMessage =>
      'LongyunVPN সরাসরি ডাউনলোড বা ডিস্ক ইমেজ থেকে খোলা হয়েছে, তাই macOS এটিকে একটি অস্থায়ী, শুধুমাত্র-পঠনযোগ্য কপি থেকে চালাচ্ছে। সেখান থেকে TUN মোড চালু করা যায় না এবং রিস্টার্টের পর স্টার্টআপে স্বয়ংক্রিয় চালু হওয়া বন্ধ হয়ে যায়।\n\nপ্রস্থান করুন, LongyunVPN-কে Applications ফোল্ডারে টেনে নিয়ে যান এবং সেখান থেকে খুলুন।';

  @override
  String get quitAndMove => 'প্রস্থান করে সরান';

  @override
  String get notNow => 'এখন নয়';

  @override
  String get proxyOnlyWarning =>
      'শুধু প্রক্সি চালু। WebRTC আপনার আইএসপির দেওয়া IP প্রকাশ করতে পারে।';

  @override
  String get tunDnsWarning =>
      'TUN চালু থাকলেও কঠোর রাউটিং বন্ধ। DNS অনুরোধ আইএসপির কাছে যেতে পারে।';

  @override
  String get enableStrictTun => 'TUN ও কঠোর রাউটিং চালু করুন';

  @override
  String get proxyRestoreFailed =>
      'সিস্টেম প্রক্সি পুনরুদ্ধার করা যায়নি। প্রক্সি সেটিংস দেখুন।';

  @override
  String get leakTestMismatch =>
      'VPN-এর এক্সিট IP থেকে আলাদা। রাউটিং ও বিভাজনের নিয়ম দেখুন।';

  @override
  String get desktopKillSwitchDesc =>
      'TUN চালু থাকলে কঠোর রাউটিং ব্যবহার করুন। Windows-এ এটি TUN-এর বাইরে DNS-ও সীমিত করে। TUN বন্ধ হলে সুরক্ষা শেষ হয়।';

  @override
  String get leakTestTitle => 'ফাঁস পরীক্ষা';

  @override
  String get leakTestMenuDesc =>
      'আপনার ট্রাফিক সত্যিই টানেল করা হচ্ছে কিনা পরীক্ষা করুন';

  @override
  String get leakTestIntro =>
      'আপনার এক্সিট IP-কে সরাসরি IPv4/IPv6, WebRTC UDP STUN এবং DNS পরীক্ষার সাথে তুলনা করে আপনার ট্রাফিক সত্যিই VPN-এর মাধ্যমে যাচ্ছে কিনা তা পরীক্ষা করে।';

  @override
  String get leakTestRun => 'পরীক্ষা চালান';

  @override
  String get leakTestRunning => 'পরীক্ষা চলছে…';

  @override
  String get leakTestNotConnected =>
      'VPN সংযুক্ত নয়। প্রথমে সংযোগ করুন, তারপর পরীক্ষা চালান।';

  @override
  String get leakTestVerdictProtected =>
      'সম্পন্ন পরীক্ষায় কোনো অমিল পাওয়া যায়নি';

  @override
  String get leakTestVerdictLeak =>
      'ফাঁস শনাক্ত হয়েছে — আপনার ট্রাফিক VPN-এর মাধ্যমে যাচ্ছে না';

  @override
  String get leakTestVerdictWarn =>
      'সম্ভাব্য ফাঁস — নিচের বিবরণ পর্যালোচনা করুন';

  @override
  String get leakTestVerdictError =>
      'পরীক্ষা সম্পন্ন করা যায়নি (নেটওয়ার্ক ত্রুটি)';

  @override
  String get leakTestRowExitIp => 'এক্সিট IP (VPN-এর মাধ্যমে)';

  @override
  String get leakTestRowRealIp => 'HTTP প্রক্সি ছাড়া IP';

  @override
  String get leakTestRowIpv6 => 'IPv6 উন্মুক্ততা';

  @override
  String get leakTestRowDns => 'DNS পথ (Fake-IP / UDP:53)';

  @override
  String get leakTestRowStun => 'WebRTC / UDP STUN';

  @override
  String get leakTestDnsTunCaptured => 'এই অনুরোধে Fake-IP ঠিকানা পাওয়া গেছে';

  @override
  String get leakTestDnsMatchExit => 'UDP DNS ও VPN-এর এক্সিট IP মিলেছে';

  @override
  String get leakTestDnsBypassWarn =>
      'HTTP প্রক্সির বাইরে UDP:53 উন্মুক্ত — DNS টানেল করতে TUN সক্রিয় করুন';

  @override
  String get leakTestStunBlocked =>
      'সরাসরি UDP ব্লক করা হয়েছে — কোনো WebRTC STUN ফাঁস নেই';

  @override
  String get leakTestStunTunneled => 'STUN UDP ইগ্রেস VPN এক্সিটের সাথে মেলে';

  @override
  String get leakTestStunLeak =>
      'WebRTC STUN UDP-এর মাধ্যমে আপনার প্রকৃত IP প্রকাশ করছে — TUN মোড সক্রিয় করুন';

  @override
  String get leakTestSameAsReal => 'আপনার প্রকৃত IP-এর মতোই';

  @override
  String get leakTestDiffersFromReal => 'আপনার প্রকৃত IP থেকে ভিন্ন';

  @override
  String get leakTestTunCapturesAll =>
      'এই পরীক্ষার ফল VPN-এর এক্সিট IP-এর সঙ্গে মিলেছে';

  @override
  String get leakTestIpv6None => 'IPv6 ফলাফল পাওয়া যায়নি';

  @override
  String get leakTestIpv6Exposed =>
      'পাবলিক IPv6 পৌঁছানো যাচ্ছে — টানেল বাইপাস করতে পারে';

  @override
  String get leakTestCouldNotDetermine => 'নির্ণয় করা যায়নি';

  @override
  String get leakTestUdp53Blocked => 'UDP:53 ব্লক করা';

  @override
  String get leakTestUdpStunClosed => 'UDP 19302 বন্ধ';

  @override
  String get leakTestFootnote =>
      'এক্সিট IP আড়াল করা, সরাসরি IPv4/IPv6, Fake-IP/UDP:53 DNS পথ এবং WebRTC STUN UDP পৌঁছানোর ক্ষমতা পরীক্ষা করে।';

  @override
  String get splitTunnelTitle => 'স্প্লিট টানেল';

  @override
  String get splitTunnelMenuDesc =>
      'কোন অ্যাপগুলো VPN ব্যবহার করবে তা বেছে নিন';

  @override
  String get splitTunnelIntro =>
      'নির্দিষ্ট অ্যাপগুলোকে VPN এড়িয়ে রাউট করুন, অথবা শুধুমাত্র নির্দিষ্ট অ্যাপগুলোকে এর মাধ্যমে পাঠান। প্রসেসের নাম অনুযায়ী মেলায় এবং ডেস্কটপে প্রযোজ্য।';

  @override
  String get splitTunnelModeOff => 'বন্ধ';

  @override
  String get splitTunnelModeExclude => 'নির্বাচিত অ্যাপগুলো বাদ দিন';

  @override
  String get splitTunnelModeInclude => 'শুধুমাত্র নির্বাচিত অ্যাপগুলো';

  @override
  String get splitTunnelModeOffDesc => 'সমস্ত ট্রাফিক VPN-এর মাধ্যমে যায়।';

  @override
  String get splitTunnelModeExcludeDesc =>
      'তালিকাভুক্ত অ্যাপগুলো VPN এড়িয়ে চলে; বাকি সবকিছু টানেল করা হয়।';

  @override
  String get splitTunnelModeIncludeDesc =>
      'শুধুমাত্র তালিকাভুক্ত অ্যাপগুলো টানেল করা হয়; বাকি সবকিছু সরাসরি যায়।';

  @override
  String get splitTunnelAppsHeader => 'অ্যাপসমূহ';

  @override
  String get splitTunnelAddTitle => 'একটি প্রসেস যোগ করুন';

  @override
  String get splitTunnelAddHint => 'প্রসেসের নাম, যেমন chrome.exe';

  @override
  String get splitTunnelEmptyList => 'এখনও কোনো অ্যাপ যোগ করা হয়নি।';

  @override
  String get splitTunnelFootnote =>
      'সিস্টেম যে সঠিক প্রসেস/এক্সিকিউটেবল নাম দেখায় সেটি লিখুন (যেমন Windows-এ “chrome.exe”, macOS/Linux-এ “Telegram”)।';

  @override
  String get splitTunnelPickRunningApp => 'চলমান অ্যাপ বেছে নিন';

  @override
  String get splitTunnelFilterProcessesHint => 'চলমান প্রসেস ফিল্টার করুন…';

  @override
  String get splitTunnelNoMatchingApps => 'কোনো মিল থাকা চলমান অ্যাপ নেই';

  @override
  String get orderCredited => 'ক্রেডিট হিসেবে সমন্বিত';

  @override
  String get orderCreditedHint =>
      'এই অর্ডারটি অন্য একটি আপগ্রেডে ক্রেডিট হিসেবে সমন্বয় করা হয়েছে।';

  @override
  String get orderStatusUnknownHint =>
      'এই অর্ডারের অবস্থা যাচাই করা যায়নি। অনুগ্রহ করে আবার চেষ্টা করুন।';

  @override
  String get statusTrafficExhausted => 'ডেটা শেষ';

  @override
  String get trafficExhaustedBannerHint =>
      'এই চক্রের সব ডেটা ব্যবহার হয়ে গেছে। পুনরায় সংযোগ করতে ট্র্যাফিক রিসেট বা আপগ্রেড করুন।';

  @override
  String get trafficExhaustedServersMessage =>
      'আপনার প্ল্যানের সব ডেটা শেষ হয়ে গেছে।\nআবার সংযোগ করতে ট্র্যাফিক রিসেট করুন, পরবর্তী রিসেটের জন্য অপেক্ষা করুন, অথবা প্ল্যান আপগ্রেড করুন।';

  @override
  String get deviceLimit => 'ডিভাইস সীমা';

  @override
  String get unlimited => 'সীমাহীন';

  @override
  String get resetsToday => 'আজ রিসেট হবে';

  @override
  String resetsInDays(Object count) {
    return '$count দিন পর রিসেট';
  }

  @override
  String get resetsInOneDay => '১ দিন পর রিসেট';

  @override
  String get dailyTraffic => 'দৈনিক ট্র্যাফিক';

  @override
  String get hideChart => 'চার্ট লুকান';

  @override
  String get announcements => 'ঘোষণা';

  @override
  String get offlineCachedJustNow => 'অফলাইন · এইমাত্র ক্যাশ করা';

  @override
  String offlineCachedMinutesAgo(Object count) {
    return 'অফলাইন · $count মি. আগে ক্যাশ করা';
  }

  @override
  String offlineCachedHoursAgo(Object count) {
    return 'অফলাইন · $count ঘ. আগে ক্যাশ করা';
  }

  @override
  String offlineCachedDaysAgo(Object count) {
    return 'অফলাইন · $count দিন আগে ক্যাশ করা';
  }

  @override
  String get offlineCachedSnapshot => 'অফলাইন · ক্যাশ করা ডেটা';

  @override
  String get resumePayment => 'পেমেন্ট চালিয়ে যান';

  @override
  String get paymentReceivedUpdatingAccess =>
      'পেমেন্ট গৃহীত · অ্যাক্সেস আপডেট হচ্ছে…';

  @override
  String get accessSyncFailedHint =>
      'পেমেন্ট নিশ্চিত হয়েছে, কিন্তু আপনার অ্যাকাউন্ট প্রোফাইল এখনও আপডেট হয়নি।';

  @override
  String get retrySync => 'আবার সিঙ্ক করুন';

  @override
  String get planSwitchConfirm =>
      'অন্য প্ল্যানে পরিবর্তন করলে আপগ্রেড নিয়ম অনুযায়ী আপনার বর্তমান সক্রিয় সাবস্ক্রিপশনটি প্রতিস্থাপিত হবে। চালিয়ে যাবেন?';

  @override
  String get scanWithPaymentApp =>
      'চেকআউট সম্পূর্ণ করতে আপনার পেমেন্ট অ্যাপ দিয়ে স্ক্যান করুন:';

  @override
  String get applyCoupon => 'প্রয়োগ';

  @override
  String couponApplied(Object name) {
    return 'কুপন প্রয়োগ হয়েছে: $name';
  }

  @override
  String get planPrice => 'প্ল্যানের মূল্য';

  @override
  String get couponDiscount => 'কুপন ছাড়';

  @override
  String get paymentFee => 'পেমেন্ট ফি';

  @override
  String paymentFeeLabel(Object fee) {
    return 'ফি: $fee';
  }

  @override
  String get totalLabel => 'মোট';

  @override
  String get commissionLabel => 'কমিশন';

  @override
  String get preferencesSaved => 'পছন্দসমূহ সংরক্ষিত হয়েছে';

  @override
  String get home => 'হোম';

  @override
  String get buyPlan => 'প্ল্যান কিনুন';

  @override
  String get nodes => 'সার্ভার';

  @override
  String get traffic => 'ট্র্যাফিক';

  @override
  String get inviteAndEarn => 'আমন্ত্রণ ও আয়';

  @override
  String get support => 'সাপোর্ট';

  @override
  String get notConnected => 'সংযুক্ত নয়';

  @override
  String get ruleMode => 'রুল মোড';

  @override
  String get globalMode => 'গ্লোবাল মোড';

  @override
  String get tunMode => 'TUN মোড';

  @override
  String get switchNode => 'সার্ভার বদলান';

  @override
  String get downloadSpeed => 'ডাউনলোড গতি';

  @override
  String get uploadSpeed => 'আপলোড গতি';

  @override
  String get smartConnect => 'স্মার্ট কানেক্ট';

  @override
  String get untested => 'পরীক্ষিত নয়';

  @override
  String get noNodeSelected => 'কোনো সার্ভার নির্বাচিত নয়';

  @override
  String get viewAllNodes => 'সব সার্ভার দেখুন';

  @override
  String get logOutConfirm =>
      'অ্যাকাউন্ট থেকে লগ আউট করে এই ডিভাইসের সিঙ্ক করা সাবস্ক্রিপশন প্রোফাইল মুছে ফেলবেন?';

  @override
  String get subscriptionRefreshed => 'সাবস্ক্রিপশন রিফ্রেশ হয়েছে';

  @override
  String get dailyUsageHistory => 'দৈনিক ব্যবহারের ইতিহাস';

  @override
  String get sessionTraffic => 'সেশন ট্র্যাফিক';

  @override
  String get giftCardTitle => 'গিফট কার্ড';

  @override
  String get collapseSidebar => 'সাইডবার গুটিয়ে নিন';

  @override
  String get expandSidebar => 'সাইডবার প্রসারিত করুন';

  @override
  String get privacyPolicy => 'গোপনীয়তা নীতি';

  @override
  String get termsOfService => 'ব্যবহারের শর্তাবলী';

  @override
  String get legalAndPrivacy => 'আইনি ও গোপনীয়তা';

  @override
  String get agreeToPoliciesLabel => 'আমি সম্মত আছি';

  @override
  String get andWord => 'এবং';

  @override
  String get pleaseAgreeToPolicies =>
      'চালিয়ে যেতে অনুগ্রহ করে ব্যবহারের শর্তাবলী এবং গোপনীয়তা নীতিতে সম্মত হন।';

  @override
  String get vpnDisclosureTitle => 'ভিপিএন সেবা ও গোপনীয়তা বিজ্ঞপ্তি';

  @override
  String get vpnDisclosureBody =>
      'নিরাপদ ও এনক্রিপ্টেড ডিভাইস-স্তরের টানেল তৈরি করতে LongyunVPN অ্যান্ড্রয়েডের VpnService ব্যবহার করে। আমরা আপনার ব্রাউজিং ইতিহাস সংরক্ষণ করি না বা বিজ্ঞাপনের জন্য ট্র্যাফিক পুনঃনির্দেশ করি না। কেবল অ্যাকাউন্ট যাচাই ও সেবা প্রদানের জন্য ইমেইল ও সাবস্ক্রিপশন তথ্য ব্যবহৃত হয়।';

  @override
  String get deleteAccount => 'অ্যাকাউন্ট মুছুন';

  @override
  String get deleteAccountSubtitle =>
      'আপনার অ্যাকাউন্ট এবং সংশ্লিষ্ট ডেটা স্থায়ীভাবে মুছে ফেলুন';

  @override
  String get deleteAccountConfirmTitle => 'অ্যাকাউন্ট মুছে ফেলবেন?';

  @override
  String deleteAccountConfirmBody(Object email) {
    return 'এটি $email-এর জন্য একটি স্থায়ী অ্যাকাউন্ট মুছে ফেলার অনুরোধ জমা দেবে। আপনার প্রোফাইল, সক্রিয় সেশন এবং সাবস্ক্রিপশন ডেটা ৭২ ঘণ্টার মধ্যে স্থায়ীভাবে মুছে ফেলা হবে। এই কাজটি পূর্বাবস্থায় ফেরানো যাবে না।';
  }

  @override
  String get deleteAccountSubmitted =>
      'অ্যাকাউন্ট মুছে ফেলার অনুরোধ জমা হয়েছে। আপনাকে লগ আউট করা হয়েছে।';

  @override
  String get deleteAccountSubmitFailed =>
      'স্বয়ংক্রিয়ভাবে অনুরোধ জমা দেওয়া যায়নি। আমাদের ওয়েবসাইটে গিয়ে অ্যাকাউন্ট মুছে ফেলতে পারেন।';

  @override
  String get openWebDeletionPage => 'ওয়েব মুছে ফেলার পৃষ্ঠা খুলুন';

  @override
  String get playStorePlanManagementHint =>
      'সাবস্ক্রিপশন আপনার বিদ্যমান LongyunVPN অ্যাকাউন্টের মাধ্যমে পরিচালিত হয়। কোনো পরিবর্তনের পরে অ্যাক্সেস সিঙ্ক করতে রিফ্রেশ চাপুন।';

  @override
  String get subscriptionStatusTitle => 'সাবস্ক্রিপশন অবস্থা';

  @override
  String get generalSection => 'সাধারণ';

  @override
  String get connectionSection => 'সংযোগ';

  @override
  String get diagnosticsAndMoreSection => 'ডায়াগনস্টিকস ও আরও';

  @override
  String get blockQuic => 'QUIC (HTTP/3) ব্লক করুন';

  @override
  String get blockQuicDesc =>
      'রুল ও গ্লোবাল মোডে UDP পোর্ট 443 বন্ধ রাখে। অ্যাপগুলো TCP ব্যবহার করতে পারে।';

  @override
  String get accountAndSecuritySection => 'অ্যাকাউন্ট ও নিরাপত্তা';

  @override
  String get activeSessions => 'সক্রিয় সেশন';

  @override
  String get changePassword => 'পাসওয়ার্ড পরিবর্তন করুন';

  @override
  String get expiryEmailReminders => 'মেয়াদোত্তীর্ণ ইমেইল অনুস্মারক';

  @override
  String get lowTrafficEmailReminders => 'কম ট্রাফিক ইমেইল অনুস্মারক';

  @override
  String get subscriptionCountdown => 'সাবস্ক্রিপশন কাউন্টডাউন';

  @override
  String get countdownDays => 'দিন';

  @override
  String get countdownHours => 'ঘণ্টা';

  @override
  String get countdownMinutes => 'মিনিট';

  @override
  String get countdownSeconds => 'সেকেন্ড';

  @override
  String get vpnDisclosureBodyDesktop =>
      'LongyunVPN ব্যক্তিগত ও নিরাপদ ইন্টারনেট সংযোগের জন্য আপনার কম্পিউটারে এনক্রিপ্টেড প্রক্সি বা TUN টানেল তৈরি করে। আমরা আপনার ব্রাউজিং ইতিহাস সংরক্ষণ করি না বা বিজ্ঞাপনের জন্য ট্র্যাফিক রিডাইরেক্ট করি না।';

  @override
  String get systemProxyDescDesktop =>
      'LongyunVPN-এর মাধ্যমে ট্র্যাফিক রুট করতে OS সিস্টেম প্রক্সি কনফিগার করুন';

  @override
  String get systemProxyFailed => 'সিস্টেম প্রক্সি চালু করা যায়নি';

  @override
  String get invalidFormatTip => 'অবৈধ ফরম্যাট';

  @override
  String get loopbackToolMissing => 'লুপব্যাক ইউটিলিটি পাওয়া যায়নি';
}
