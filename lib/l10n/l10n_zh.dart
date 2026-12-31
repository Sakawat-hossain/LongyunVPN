// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get androidVpnTitle => 'VPN 隐私说明';

  @override
  String get androidTunnelNotice =>
      'LongyunVPN 使用 Android VpnService，通过加密隧道将所选应用的流量和目标地址发送至您选择的 VPN 服务器。排除的应用和直连流量使用原有网络。\n\n我们会临时使用您的 IP 地址来限制连接设备数量并防止滥用。上传和下载的字节数均计入您的流量额度。\n\n检查 IP 时，我们会将您的网络或 VPN 出口 IP 地址发送给 ipwho.is，用于显示您的连接位置。您可以随时断开连接。';

  @override
  String get declineVpn => '拒绝';

  @override
  String get allowVpn => '允许 VPN';

  @override
  String get appListNotice =>
      '为了让您选择哪些应用使用 VPN，LongyunVPN 会读取设备启动器中可见的应用列表。该列表在本机处理，用于分流。';

  @override
  String get showApps => '显示应用';

  @override
  String get probeNotice =>
      '测试会访问 ipify 及 Google 的 DNS 和 STUN 服务。根据路由设置，这些服务可能会看到您的原始 IP 或 VPN 出口 IP。';

  @override
  String get rule => '规则';

  @override
  String get global => '全局';

  @override
  String get direct => '直连';

  @override
  String get dashboard => '仪表盘';

  @override
  String get proxies => '服务器';

  @override
  String get premium => '会员';

  @override
  String get profile => '配置';

  @override
  String get profiles => '配置';

  @override
  String get tools => '工具';

  @override
  String get logs => '日志';

  @override
  String get logsDesc => '日志捕获记录';

  @override
  String get resources => '资源';

  @override
  String get resourcesDesc => '外部资源相关信息';

  @override
  String get trafficUsage => '流量统计';

  @override
  String get networkSpeed => '网络速度';

  @override
  String get outboundMode => '出站模式';

  @override
  String get networkDetection => '网络检测';

  @override
  String get upload => '上传';

  @override
  String get download => '下载';

  @override
  String get nullProfileDesc => '没有配置文件,请先添加配置文件';

  @override
  String get settings => '设置';

  @override
  String get language => '语言';

  @override
  String get defaultText => '默认';

  @override
  String get more => '更多';

  @override
  String get other => '其他';

  @override
  String get about => '关于';

  @override
  String get en => '英语';

  @override
  String get ja => '日语';

  @override
  String get ru => '俄语';

  @override
  String get zh_CN => '中文简体';

  @override
  String get zh_TW => '繁体中文';

  @override
  String get ko => '韩语';

  @override
  String get vi => '越南语';

  @override
  String get bn => '孟加拉语';

  @override
  String get theme => '主题';

  @override
  String get themeDesc => '设置深色模式，调整色彩';

  @override
  String get overrideConfig => '覆写';

  @override
  String get allowLan => '局域网代理';

  @override
  String get allowLanDesc => '允许通过局域网访问代理';

  @override
  String get tun => '虚拟网卡';

  @override
  String get tunDesc => '仅在管理员模式生效';

  @override
  String get minimizeOnExit => '退出时最小化';

  @override
  String get minimizeOnExitDesc => '修改系统默认退出事件';

  @override
  String get autoLaunch => '自启动';

  @override
  String get autoLaunchDesc => '跟随系统自启动';

  @override
  String get silentLaunch => '静默启动';

  @override
  String get silentLaunchDesc => '后台启动';

  @override
  String get autoRun => '自动运行';

  @override
  String get autoRunDesc => '应用打开时自动运行';

  @override
  String get logcat => '日志捕获';

  @override
  String get logcatDesc => '禁用将会隐藏日志入口';

  @override
  String get autoCheckUpdate => '自动检查更新';

  @override
  String get autoCheckUpdateDesc => '应用启动时自动检查更新';

  @override
  String get accessControl => '访问控制';

  @override
  String get accessControlDesc => '配置应用访问代理';

  @override
  String get application => '应用程序';

  @override
  String get applicationDesc => '修改应用程序相关设置';

  @override
  String get edit => '编辑';

  @override
  String get confirm => '确定';

  @override
  String get update => '更新';

  @override
  String get add => '添加';

  @override
  String get save => '保存';

  @override
  String get delete => '删除';

  @override
  String get seconds => '秒';

  @override
  String get qrcode => '二维码';

  @override
  String get qrcodeDesc => '扫描二维码获取配置文件';

  @override
  String get url => 'URL';

  @override
  String get urlDesc => '通过URL获取配置文件';

  @override
  String get file => '文件';

  @override
  String get fileDesc => '直接上传配置文件';

  @override
  String get name => '名称';

  @override
  String get profileNameNullValidationDesc => '请输入配置名称';

  @override
  String get profileUrlNullValidationDesc => '请输入配置URL';

  @override
  String get profileUrlInvalidValidationDesc => '请输入有效配置URL';

  @override
  String get autoUpdate => '自动更新';

  @override
  String get autoUpdateInterval => '自动更新间隔（分钟）';

  @override
  String get profileAutoUpdateIntervalNullValidationDesc => '请输入自动更新间隔时间';

  @override
  String get profileAutoUpdateIntervalInvalidValidationDesc => '请输入有效间隔时间格式';

  @override
  String get themeMode => '主题模式';

  @override
  String get themeColor => '主题色彩';

  @override
  String get preview => '预览';

  @override
  String get auto => '自动';

  @override
  String get light => '浅色';

  @override
  String get dark => '深色';

  @override
  String get importFromURL => '从URL导入';

  @override
  String get submit => '提交';

  @override
  String get doYouWantToPass => '是否要通过';

  @override
  String get create => '创建';

  @override
  String get pleaseUploadValidQrcode => '请上传有效的二维码';

  @override
  String get blacklistMode => '黑名单模式';

  @override
  String get whitelistMode => '白名单模式';

  @override
  String get selectAll => '全选';

  @override
  String get cancelSelectAll => '取消全选';

  @override
  String get appAccessControl => '应用访问控制';

  @override
  String get accessControlAllowDesc => '只允许选中应用进入VPN';

  @override
  String get accessControlNotAllowDesc => '选中应用将会被排除在VPN之外';

  @override
  String get selected => '已选择';

  @override
  String get proxyPort => '代理端口';

  @override
  String get port => '端口';

  @override
  String get logLevel => '日志等级';

  @override
  String get show => '显示';

  @override
  String get hide => '隐藏';

  @override
  String get exit => '退出';

  @override
  String get systemProxy => '系统代理';

  @override
  String get project => '项目';

  @override
  String get core => '内核';

  @override
  String get tabAnimation => '选项卡动画';

  @override
  String get desc =>
      'LongyunVPN 提供快速、安全、可靠的 VPN 服务，保护您的在线隐私并提升上网体验。凭借优化的服务器和现代安全技术，我们帮助用户在任何地方都能安全连接、自由访问互联网。\n\n我们的目标是提供简单、稳定、值得信赖的 VPN 解决方案，并持续改进，带来更好的上网体验。';

  @override
  String get startVpn => '正在启动VPN...';

  @override
  String get stopVpn => '正在停止VPN...';

  @override
  String get compatible => '兼容模式';

  @override
  String get notSelectedTip => '当前代理组无法选中';

  @override
  String get tip => '提示';

  @override
  String get account => '账号';

  @override
  String get backup => '备份';

  @override
  String get backupSuccess => '备份成功';

  @override
  String get noInfo => '暂无信息';

  @override
  String get pleaseBindWebDAV => '请绑定WebDAV';

  @override
  String get bind => '绑定';

  @override
  String get connectivity => '连通性：';

  @override
  String get webDAVConfiguration => 'WebDAV配置';

  @override
  String get address => '地址';

  @override
  String get addressHelp => 'WebDAV服务器地址';

  @override
  String get addressTip => '请输入有效的WebDAV地址';

  @override
  String get password => '密码';

  @override
  String get checkUpdate => '检查更新';

  @override
  String get rateUs => '给我们评分';

  @override
  String get googlePlayUnavailable => '无法打开 Google Play，请重试。';

  @override
  String get discoverNewVersion => '发现新版本';

  @override
  String get checkUpdateError => '当前应用已经是最新版了';

  @override
  String get checkUpdateFailed => '无法检查更新';

  @override
  String get pruneCacheDone => '缓存已清理';

  @override
  String get logsTestDone => '已添加测试日志';

  @override
  String get goDownload => '前往下载';

  @override
  String get unknown => '未知';

  @override
  String get country => '区域';

  @override
  String get search => '搜索';

  @override
  String get allowBypass => '允许应用绕过VPN';

  @override
  String get allowBypassDesc => '开启后部分应用可绕过VPN';

  @override
  String get externalController => '外部控制器';

  @override
  String get externalControllerDesc => '开启后将可以通过9090端口控制Clash内核';

  @override
  String get ipv6Desc => '开启后将可以接收IPv6流量';

  @override
  String get app => '应用';

  @override
  String get general => '常规';

  @override
  String get systemProxyDesc => '设置系统代理';

  @override
  String get unifiedDelay => '统一延迟';

  @override
  String get unifiedDelayDesc => '去除握手等额外延迟';

  @override
  String get tcpConcurrent => 'TCP并发';

  @override
  String get tcpConcurrentDesc => '开启后允许TCP并发';

  @override
  String get geodataLoader => 'Geo低内存模式';

  @override
  String get geodataLoaderDesc => '开启将使用Geo低内存加载器';

  @override
  String get requests => '请求';

  @override
  String get requestsDesc => '查看最近请求记录';

  @override
  String get findProcessMode => '查找进程';

  @override
  String get init => '初始化';

  @override
  String get infiniteTime => '长期有效';

  @override
  String get connections => '连接';

  @override
  String get connectionsDesc => '查看当前连接数据';

  @override
  String get intranetIP => '内网 IP';

  @override
  String get view => '查看';

  @override
  String get cut => '剪切';

  @override
  String get copy => '复制';

  @override
  String get paste => '粘贴';

  @override
  String get testUrl => '测速链接';

  @override
  String get sync => '同步';

  @override
  String get exclude => '从最近任务中隐藏';

  @override
  String get excludeDesc => '应用在后台时,从最近任务中隐藏应用';

  @override
  String get expand => '标准';

  @override
  String get shrink => '紧凑';

  @override
  String get min => '最小';

  @override
  String get tab => '标签页';

  @override
  String get list => '列表';

  @override
  String get delay => '延迟';

  @override
  String get style => '风格';

  @override
  String get size => '尺寸';

  @override
  String get sort => '排序';

  @override
  String get columns => '列数';

  @override
  String get proxyGroup => '策略组';

  @override
  String get go => '前往';

  @override
  String get externalLink => '外部链接';

  @override
  String get otherContributors => '其他贡献者';

  @override
  String get autoCloseConnections => '自动关闭连接';

  @override
  String get autoCloseConnectionsDesc => '切换节点后自动关闭连接';

  @override
  String get onlyStatisticsProxy => '仅统计代理';

  @override
  String get onlyStatisticsProxyDesc => '开启后，将只统计代理流量';

  @override
  String get pureBlackMode => '纯黑模式';

  @override
  String get keepAliveIntervalDesc => 'TCP保持活动间隔';

  @override
  String get entries => '个条目';

  @override
  String get local => '本地';

  @override
  String get remote => '远程';

  @override
  String get remoteBackupDesc => '备份数据到WebDAV';

  @override
  String get localBackupDesc => '备份数据到本地';

  @override
  String get mode => '模式';

  @override
  String get time => '时间';

  @override
  String get source => '来源';

  @override
  String get action => '操作';

  @override
  String get intelligentSelected => '智能选择';

  @override
  String get clipboardImport => '剪贴板导入';

  @override
  String get clipboardExport => '导出剪贴板';

  @override
  String get layout => '布局';

  @override
  String get tight => '紧凑';

  @override
  String get standard => '标准';

  @override
  String get loose => '宽松';

  @override
  String get profilesSort => '配置排序';

  @override
  String get start => '启动';

  @override
  String get stop => '暂停';

  @override
  String get dnsDesc => '更新DNS相关设置';

  @override
  String get key => '键';

  @override
  String get value => '值';

  @override
  String get hostsDesc => '追加Hosts';

  @override
  String get vpnTip => '重启VPN后改变生效';

  @override
  String get vpnEnableDesc => '通过VpnService自动路由系统所有流量';

  @override
  String get options => '选项';

  @override
  String get loopback => '回环解锁工具';

  @override
  String get loopbackDesc => '用于UWP回环解锁';

  @override
  String get providers => '提供者';

  @override
  String get proxyProviders => '代理集';

  @override
  String get ruleProviders => '规则集';

  @override
  String get overrideDns => '覆写DNS';

  @override
  String get overrideDnsDesc => '开启后将覆盖配置中的DNS选项';

  @override
  String get status => '状态';

  @override
  String get statusDesc => '关闭后将使用系统DNS';

  @override
  String get preferH3Desc => '优先使用DOH的http/3';

  @override
  String get respectRules => '遵守规则';

  @override
  String get respectRulesDesc => 'DNS连接跟随rules,需配置proxy-server-nameserver';

  @override
  String get dnsMode => 'DNS模式';

  @override
  String get fakeipRange => 'Fakeip范围';

  @override
  String get fakeipFilter => 'Fakeip过滤';

  @override
  String get defaultNameserver => '默认域名服务器';

  @override
  String get defaultNameserverDesc => '用于解析DNS服务器';

  @override
  String get nameserver => '域名服务器';

  @override
  String get nameserverDesc => '用于解析域名';

  @override
  String get useHosts => '使用Hosts';

  @override
  String get useSystemHosts => '使用系统Hosts';

  @override
  String get nameserverPolicy => '域名服务器策略';

  @override
  String get nameserverPolicyDesc => '指定对应域名服务器策略';

  @override
  String get proxyNameserver => '代理域名服务器';

  @override
  String get proxyNameserverDesc => '用于解析代理节点的域名';

  @override
  String get fallback => 'Fallback';

  @override
  String get fallbackDesc => '一般情况下使用境外DNS';

  @override
  String get fallbackFilter => 'Fallback过滤';

  @override
  String get geoipCode => 'Geoip代码';

  @override
  String get ipcidr => 'IP/掩码';

  @override
  String get domain => '域名';

  @override
  String get reset => '重置';

  @override
  String get action_view => '显示/隐藏';

  @override
  String get action_start => '启动/停止';

  @override
  String get action_mode => '切换模式';

  @override
  String get action_proxy => '系统代理';

  @override
  String get action_tun => '虚拟网卡';

  @override
  String get disclaimer => '免责声明';

  @override
  String get disclaimerDesc =>
      'LongyunVPN 是一项旨在为用户提供安全、私密、可靠互联网访问的 VPN 服务。本服务仅供合法用途使用，包括隐私保护、安全浏览以及改善网络连接质量。\n\n用户在使用 LongyunVPN 时，须自行遵守所在国家或地区的法律法规。LongyunVPN 不鼓励也不支持任何违法活动、滥用行为或违反适用法律的行为。\n\n对于用户滥用本服务的行为，以及通过 VPN 连接所进行活动产生的任何后果，LongyunVPN 概不负责。使用本服务即表示用户同意遵守服务条款并负责任地使用 VPN。';

  @override
  String get agree => '同意';

  @override
  String get hotkeyManagement => '快捷键管理';

  @override
  String get hotkeyManagementDesc => '使用键盘控制应用程序';

  @override
  String get pressKeyboard => '请按下按键';

  @override
  String get inputCorrectHotkey => '请输入正确的快捷键';

  @override
  String get hotkeyConflict => '快捷键冲突';

  @override
  String get remove => '移除';

  @override
  String get noHotKey => '暂无快捷键';

  @override
  String get noNetwork => '无网络';

  @override
  String get ipv6InboundDesc => '允许IPv6入站';

  @override
  String get exportLogs => '导出日志';

  @override
  String get copyEffectiveConfig => '复制生效配置';

  @override
  String get exportEffectiveConfig => '导出生效配置';

  @override
  String get exportCrashLog => '导出崩溃日志';

  @override
  String get noCrashLog => '暂无崩溃日志';

  @override
  String get exportSuccess => '导出成功';

  @override
  String get iconStyle => '图标样式';

  @override
  String get onlyIcon => '仅图标';

  @override
  String get stackMode => '栈模式';

  @override
  String get network => '网络';

  @override
  String get networkDesc => '修改网络相关设置';

  @override
  String get bypassDomain => '排除域名';

  @override
  String get bypassDomainDesc => '仅在系统代理启用时生效';

  @override
  String get resetTip => '确定要重置吗?';

  @override
  String get icon => '图片';

  @override
  String get noData => '暂无数据';

  @override
  String get fontFamily => '字体';

  @override
  String get toggle => '切换';

  @override
  String get system => '系统';

  @override
  String get routeMode => '路由模式';

  @override
  String get routeMode_bypassPrivate => '绕过私有路由地址';

  @override
  String get routeMode_config => '使用配置';

  @override
  String get routeAddress => '路由地址';

  @override
  String get routeAddressDesc => '配置监听路由地址';

  @override
  String get pleaseInputAdminPassword => '请输入管理员密码';

  @override
  String get copyEnvVar => '复制环境变量';

  @override
  String get memoryInfo => '内存信息';

  @override
  String get cancel => '取消';

  @override
  String get fileIsUpdate => '文件有修改，是否保存修改';

  @override
  String get profileHasUpdate => '配置文件已经修改,是否关闭自动更新 ';

  @override
  String get hasCacheChange => '是否缓存修改';

  @override
  String get copySuccess => '复制成功';

  @override
  String get copyLink => '复制链接';

  @override
  String get exportFile => '导出文件';

  @override
  String get cacheCorrupt => '缓存已损坏，是否清空？';

  @override
  String get detectionTip => '依赖第三方api，仅供参考';

  @override
  String get listen => '监听';

  @override
  String get undo => '撤销';

  @override
  String get redo => '重做';

  @override
  String get none => '无';

  @override
  String get basicConfig => '基本配置';

  @override
  String get basicConfigDesc => '全局修改基本配置';

  @override
  String get advancedConfig => '进阶配置';

  @override
  String get advancedConfigDesc => '提供多样化配置';

  @override
  String selectedCountTitle(Object count) {
    return '已选择 $count 项';
  }

  @override
  String get addRule => '添加规则';

  @override
  String get ruleName => '规则名称';

  @override
  String get content => '内容';

  @override
  String get subRule => '子规则';

  @override
  String get ruleTarget => '规则目标';

  @override
  String get sourceIp => '源IP';

  @override
  String get noResolve => '不解析IP';

  @override
  String get saveChanges => '是否保存更改？';

  @override
  String get findProcessModeDesc => '开启后会有一定性能损耗';

  @override
  String get tabAnimationDesc => '仅在移动视图中有效';

  @override
  String get colorSchemes => '配色方案';

  @override
  String get palette => '调色板';

  @override
  String get tonalSpotScheme => '调性点缀';

  @override
  String get fidelityScheme => '高保真';

  @override
  String get monochromeScheme => '单色';

  @override
  String get neutralScheme => '中性';

  @override
  String get vibrantScheme => '活力';

  @override
  String get expressiveScheme => '表现力';

  @override
  String get contentScheme => '内容主题';

  @override
  String get rainbowScheme => '彩虹';

  @override
  String get fruitSaladScheme => '果缤纷';

  @override
  String get developerMode => '开发者模式';

  @override
  String get developerModeEnableTip => '开发者模式已启用。';

  @override
  String get messageTest => '消息测试';

  @override
  String get messageTestTip => '这是一条消息。';

  @override
  String get clearData => '清除数据';

  @override
  String get textScale => '文本缩放';

  @override
  String get internet => '互联网';

  @override
  String get systemApp => '系统应用';

  @override
  String get noNetworkApp => '无网络应用';

  @override
  String get restoreStrategy => '恢复策略';

  @override
  String get restoreStrategy_override => '覆盖';

  @override
  String get restoreStrategy_compatible => '兼容';

  @override
  String get logsTest => '日志测试';

  @override
  String emptyTip(Object label) {
    return '$label不能为空';
  }

  @override
  String urlTip(Object label) {
    return '$label必须为URL';
  }

  @override
  String numberTip(Object label) {
    return '$label必须为数字';
  }

  @override
  String get interval => '间隔';

  @override
  String existsTip(Object label) {
    return '$label当前已存在';
  }

  @override
  String deleteTip(Object label) {
    return '确定删除当前$label吗？';
  }

  @override
  String deleteMultipTip(Object label) {
    return '确定删除选中的$label吗？';
  }

  @override
  String nullTip(Object label) {
    return '暂无$label';
  }

  @override
  String get script => '脚本';

  @override
  String get color => '颜色';

  @override
  String get rename => '重命名';

  @override
  String get unnamed => '未命名';

  @override
  String get pleaseEnterScriptName => '请输入脚本名称';

  @override
  String get mixedPort => '混合端口';

  @override
  String get socksPort => 'Socks端口';

  @override
  String get redirPort => 'Redir端口';

  @override
  String get tproxyPort => 'Tproxy端口';

  @override
  String portTip(Object label) {
    return '$label 必须在 1024 到 65535 之间';
  }

  @override
  String get portConflictTip => '请输入不同的端口';

  @override
  String get import => '导入';

  @override
  String get importFile => '通过文件导入';

  @override
  String get importUrl => '通过URL导入';

  @override
  String get autoSetSystemDns => '自动设置系统DNS';

  @override
  String details(Object label) {
    return '$label详情';
  }

  @override
  String get creationTime => '创建时间';

  @override
  String get process => '进程';

  @override
  String get host => '主机';

  @override
  String get destination => '目标地址';

  @override
  String get destinationGeoIP => '目标地理定位';

  @override
  String get destinationIPASN => '目标IP ASN';

  @override
  String get specialProxy => '特殊代理';

  @override
  String get specialRules => '特殊规则';

  @override
  String get remoteDestination => '远程目标';

  @override
  String get networkType => '网络类型';

  @override
  String get proxyChains => '代理链';

  @override
  String get log => '日志';

  @override
  String get connection => '连接';

  @override
  String get request => '请求';

  @override
  String get connected => '已连接';

  @override
  String get disconnected => '已断开';

  @override
  String get connecting => '连接中...';

  @override
  String get restartCoreTip => '您确定要重启核心吗？';

  @override
  String get forceRestartCoreTip => '您确定要强制重启核心吗？';

  @override
  String get dnsHijacking => 'DNS劫持';

  @override
  String get coreStatus => '核心状态';

  @override
  String get coreStartFailed => '无法启动 VPN 内核，请重试。';

  @override
  String get appendSystemDns => '追加系统DNS';

  @override
  String get appendSystemDnsTip => '强制为配置附加系统DNS';

  @override
  String get editRule => '编辑规则';

  @override
  String get overrideMode => '覆写模式';

  @override
  String get standardModeDesc => '标准模式，覆写基本配置，提供简单追加规则能力';

  @override
  String get scriptModeDesc => '脚本模式，使用外部扩展脚本，提供一键覆写配置的能力';

  @override
  String get addedRules => '附加规则';

  @override
  String get controlGlobalAddedRules => '控制全局附加规则';

  @override
  String get overrideScript => '覆写脚本';

  @override
  String get goToConfigureScript => '前往配置脚本';

  @override
  String get editGlobalRules => '编辑全局规则';

  @override
  String get externalFetch => '外部获取';

  @override
  String get confirmClearAllData => '确定要清除所有数据？';

  @override
  String get loading => '加载中...';

  @override
  String get loadTest => '加载测试';

  @override
  String yearsAgo(num count) {
    return '$count 年前';
  }

  @override
  String monthsAgo(num count) {
    return '$count 个月前';
  }

  @override
  String daysAgo(num count) {
    return '$count 天前';
  }

  @override
  String hoursAgo(num count) {
    return '$count 小时前';
  }

  @override
  String minutesAgo(num count) {
    return '$count 分钟前';
  }

  @override
  String get justNow => '刚刚';

  @override
  String get noLongerRemind => '不再提示';

  @override
  String get skipThisVersion => '跳过此版本';

  @override
  String get accessControlSettings => '访问控制设置';

  @override
  String get turnOn => '开启';

  @override
  String get turnOff => '关闭';

  @override
  String get vpnConfigChangeDetected => '检测到VPN相关配置改动';

  @override
  String get restart => '重启';

  @override
  String get speedStatistics => '网速统计';

  @override
  String get resetPageChangesTip => '当前页面存在更改，确定重置吗？';

  @override
  String get overwriteTypeCustom => '自定义';

  @override
  String get overwriteTypeCustomDesc => '自定义模式，支持完全自定义修改代理组以及规则';

  @override
  String get unknownNetworkError => '未知网络错误';

  @override
  String get restoreException => '恢复异常';

  @override
  String get networkException => '网络异常，请检查连接后重试';

  @override
  String get invalidBackupFile => '无效备份文件';

  @override
  String get pruneCache => '修剪缓存';

  @override
  String get backupAndRestore => '备份与恢复';

  @override
  String get backupAndRestoreDesc => '通过WebDAV或者文件同步数据';

  @override
  String get restore => '恢复';

  @override
  String get restoreSuccess => '恢复成功';

  @override
  String get restoreFromWebDAVDesc => '通过WebDAV恢复数据';

  @override
  String get restoreFromFileDesc => '通过文件恢复数据';

  @override
  String get restoreOnlyConfig => '仅恢复配置文件';

  @override
  String get restoreAllData => '恢复所有数据';

  @override
  String get addProfile => '添加配置';

  @override
  String get delayTest => '延迟测试';

  @override
  String get proxyGroupEmpty => '策略组为空';

  @override
  String get proxyGroupNameEmpty => '策略组名称不能为空';

  @override
  String get proxyGroupNameDuplicate => '策略组名称重复';

  @override
  String get confirmExitWindow => '确定要退出当前窗口吗?';

  @override
  String get dataChangedSave => '检测到数据有更改，是否保存';

  @override
  String get selectProxyProviders => '选择代理集';

  @override
  String get proxyFilter => '节点过滤器';

  @override
  String get optional => '可选';

  @override
  String get maxFailedTimes => '最大失败次数';

  @override
  String get testInterval => '测试间隔';

  @override
  String get excludeProxyFilter => '排除节点过滤器';

  @override
  String get excludeType => '排除类型';

  @override
  String get expectedStatus => '预期状态';

  @override
  String get selectProxies => '选择代理';

  @override
  String get inputProxyGroupName => '输入策略组名称';

  @override
  String get hideFromList => '从列表中隐藏';

  @override
  String get testWhenUsed => '使用时测试';

  @override
  String get disableUDP => '禁用UDP';

  @override
  String get confirmDeleteProxyGroup => '确定要删除当前策略组吗？';

  @override
  String get ruleEmpty => '规则为空';

  @override
  String get inputRuleContent => '输入规则内容';

  @override
  String get ruleSet => '规则集';

  @override
  String get selectRuleSet => '请选择规则集';

  @override
  String get splitStrategy => '分流策略';

  @override
  String get selectSplitStrategy => '请选择分流策略';

  @override
  String get selectSubRule => '请选择子规则';

  @override
  String get noResolveHostname => '不解析主机名';

  @override
  String get matchSourceIp => '匹配来源IP';

  @override
  String get basicInfo => '基础信息';

  @override
  String get additionalParameters => '附加参数';

  @override
  String get proxyType => '代理类型';

  @override
  String get basicStrategy => '基础策略';

  @override
  String get editProxy => '编辑代理';

  @override
  String get includeAllProxyProviders => '包含所有代理集';

  @override
  String get includeAllProxyProvidersTip => '开启后将覆盖引入的代理集';

  @override
  String get addProxyProviders => '添加代理集';

  @override
  String get includeAllProxies => '包含所有代理';

  @override
  String get includeAllProxiesTip => '引入不包含策略组的所有代理，可在下方额外添加策略组';

  @override
  String get proxiesEmpty => '代理为空';

  @override
  String get addProxies => '添加代理';

  @override
  String get addProxyGroup => '添加策略组';

  @override
  String get editProxyGroup => '编辑策略组';

  @override
  String get confirmOverwriteTip => '确定后将会覆盖已有数据';

  @override
  String get configDataDetected => '检测到配置中存在数据';

  @override
  String get quickFill => '一键填入';

  @override
  String get iconUrl => '图标链接';

  @override
  String get iconRecords => '图标记录';

  @override
  String get noRecords => '暂无记录';

  @override
  String get custom => '自定义';

  @override
  String get ruleActionDomainDesc => '匹配完整域名';

  @override
  String get ruleActionDomainSuffixDesc => '匹配域名后缀';

  @override
  String get ruleActionDomainKeywordDesc => '匹配域名关键字';

  @override
  String get ruleActionDomainRegexDesc => '通配符匹配，仅支持*和?通配符';

  @override
  String get ruleActionGeositeDesc => '匹配 Geosite 内的域名';

  @override
  String get ruleActionIpCidrDesc => '匹配 IP 地址范围';

  @override
  String get ruleActionIpCidr6Desc => '匹配 IP 地址范围, IP-CIDR6 只是一个别名';

  @override
  String get ruleActionIpSuffixDesc => '匹配 IP 后缀范围';

  @override
  String get ruleActionIpAsnDesc => '匹配 IP 所属 ASN';

  @override
  String get ruleActionGeoipDesc => '匹配 IP 所属国家代码';

  @override
  String get ruleActionSrcGeoipDesc => '匹配来源 IP 所属国家代码';

  @override
  String get ruleActionSrcIpAsnDesc => '匹配来源 IP 所属 ASN';

  @override
  String get ruleActionSrcIpCidrDesc => '匹配来源 IP 地址范围';

  @override
  String get ruleActionSrcIpSuffixDesc => '匹配来源 IP 后缀范围';

  @override
  String get ruleActionDstPortDesc => '匹配请求目标端口范围';

  @override
  String get ruleActionSrcPortDesc => '匹配请求来源端口范围';

  @override
  String get ruleActionInPortDesc => '匹配入站端口';

  @override
  String get ruleActionInTypeDesc => '匹配入站类型';

  @override
  String get ruleActionInUserDesc => '匹配入站用户名，支持使用 / 分隔多个用户名';

  @override
  String get ruleActionInNameDesc => '匹配入站名称';

  @override
  String get ruleActionProcessPathDesc => '使用完整进程路径匹配';

  @override
  String get ruleActionProcessPathRegexDesc => '使用进程路径正则表达式匹配';

  @override
  String get ruleActionProcessNameDesc => '使用进程匹配，在Android平台可以匹配包名';

  @override
  String get ruleActionProcessNameRegexDesc => '使用进程名称正则表达式匹配，在Android平台可以匹配包名';

  @override
  String get ruleActionUidDesc => '匹配 Linux USER ID';

  @override
  String get ruleActionNetworkDesc => '匹配TCP或者UDP';

  @override
  String get ruleActionDscpDesc => '匹配DSCP标记 (仅限 tproxy udp 入站)';

  @override
  String get ruleActionRuleSetDesc => '引用规则集合，需配置rule-providers';

  @override
  String get ruleActionAndDesc => '逻辑规则 AND';

  @override
  String get ruleActionOrDesc => '逻辑规则 OR';

  @override
  String get ruleActionNotDesc => '逻辑规则 NOT';

  @override
  String get ruleActionSubRuleDesc => '匹配至子规则,需要注意括号的使用';

  @override
  String get ruleActionMatchDesc => '匹配所有请求，无需条件';

  @override
  String get subRuleEmpty => '子规则为空';

  @override
  String get proxyProvidersNotEmpty => '代理集不能为空';

  @override
  String get contentNotEmpty => '内容不能为空';

  @override
  String get subRuleNotEmpty => '子规则不能为空';

  @override
  String get splitStrategyNotEmpty => '分流策略不能为空';

  @override
  String get proxyProvidersEmpty => '代理集为空';

  @override
  String get timeout => '超时';

  @override
  String invalidSubRule(Object subRule) {
    return '$subRule 是一个无效的SUB_RULE';
  }

  @override
  String invalidPolicy(Object target) {
    return '$target 是一个无效的策略';
  }

  @override
  String invalidProxyProvider(Object providerName) {
    return '$providerName 是一个无效的代理集';
  }

  @override
  String invalidProxy(Object proxyName) {
    return '$proxyName 是一个无效的代理';
  }

  @override
  String get proxyGroupDetectedAbnormal => '检测到当前策略组异常';

  @override
  String get proxyProviderDetectedAbnormal => '检测到选中的代理集存在异常';

  @override
  String get proxyDetectedAbnormal => '检测到选中的代理存在异常';

  @override
  String get createProfile => '创建配置';

  @override
  String get locationPermissionRequired => '需要位置权限';

  @override
  String locationPermissionGuide(Object appName) {
    return '1. 打开 系统设置 > 隐私与安全性\n2. 选择 定位服务\n3. 在右侧列表中找到并勾选 $appName\n\n完成设置后，返回应用即可正常使用。感谢您的配合。';
  }

  @override
  String get prerequisites => '前置条件';

  @override
  String get ignoreBatteryOptimization => '忽略电池优化';

  @override
  String get batteryOptimizationDesc => '为保证后台运行，请关闭本应用的电池优化。点击前往设置。';

  @override
  String get batteryOptimizationStatusTip => '受系统影响，不代表一定准确';

  @override
  String get locationPermission => '位置权限';

  @override
  String get locationPermissionDesc => '根据系统要求，获取Wi-Fi名称需要您授予位置权限。';

  @override
  String get excludeSsids => '排除SSIDs';

  @override
  String get excludeSsidsDesc => '连接到被排除SSID的WIFI时，将会自动切换应用运行状态';

  @override
  String get ssidsEmpty => 'SSIDs为空';

  @override
  String get onDemand => '按需运行';

  @override
  String get onDemandDesc => '配置程序特定场景运行状态';

  @override
  String get locationPermissionDeniedMessage =>
      '位置权限已被拒绝，无法获取当前 Wi-Fi 名称。请前往系统设置手动开启位置权限。';

  @override
  String get addSsid => '添加SSID';

  @override
  String get editSsid => '编辑SSID';

  @override
  String get authorized => '已授权';

  @override
  String get tapToAuthorize => '点击授权';

  @override
  String get suspended => '挂起中...';

  @override
  String get signIn => '登录';

  @override
  String get email => '邮箱';

  @override
  String get logIn => '登录';

  @override
  String get noAccountSignUp => '还没有账号？注册';

  @override
  String get signUp => '注册';

  @override
  String get emailRequired => '请输入邮箱。';

  @override
  String get emailInvalid => '请输入有效的邮箱地址。';

  @override
  String emailDomainNotAllowed(Object domains) {
    return '不支持该邮箱域名。可用：$domains';
  }

  @override
  String get passwordRequired => '请输入密码。';

  @override
  String get passwordTooShort => '密码至少为 8 个字符。';

  @override
  String get passwordsDoNotMatch => '两次输入的密码不一致。';

  @override
  String get verificationCodeRequired => '请输入验证码。';

  @override
  String signupConfigError(Object error) {
    return '无法加载注册配置：$error';
  }

  @override
  String get verificationCode => '验证码';

  @override
  String get sendCode => '发送验证码';

  @override
  String get confirmPassword => '确认密码';

  @override
  String get invitationCodeRequired => '请输入邀请码。';

  @override
  String get invitationCode => '邀请码';

  @override
  String get invitationCodeOptional => '邀请码（可选）';

  @override
  String get alreadyHaveAccountSignIn => '已有账号？登录';

  @override
  String get refresh => '刷新';

  @override
  String get retry => '重试';

  @override
  String get buy => '购买';

  @override
  String get renew => '续费';

  @override
  String get currentPlan => '当前套餐';

  @override
  String get resetTraffic => '重置流量';

  @override
  String get noPlansAvailable => '暂无可用套餐。';

  @override
  String get noPaymentMethods => '没有可用的支付方式。';

  @override
  String get completePaymentInBrowser => '请在浏览器中完成支付，然后点击“我已支付”。';

  @override
  String get noActiveSubscriptionYet => '暂未检测到有效订阅，请稍后重试。';

  @override
  String get subscriptionActiveImported => '订阅已激活，配置已导入。';

  @override
  String get subscriptionActive => '订阅有效';

  @override
  String get noSubscription => '无订阅';

  @override
  String get lifetimePlan => '永久套餐';

  @override
  String expiresDate(Object date) {
    return '到期：$date';
  }

  @override
  String get noActivePlanChoose => '暂无有效套餐 — 请在下方选择一个以开始使用。';

  @override
  String get waitingForPayment => '等待支付。支付完成后，点击下方激活。';

  @override
  String get ivePaid => '我已支付';

  @override
  String get checkout => '结算';

  @override
  String get paymentMethod => '支付方式';

  @override
  String get couponCodeOptional => '优惠码（可选）';

  @override
  String get continueToPayment => '继续支付';

  @override
  String get periodMonthly => '月付';

  @override
  String get periodQuarterly => '季付';

  @override
  String get periodHalfYearly => '半年付';

  @override
  String get periodYearly => '年付';

  @override
  String get periodTwoYears => '两年';

  @override
  String get periodThreeYears => '三年';

  @override
  String get periodOneTime => '一次性';

  @override
  String get diagnostics => '诊断';

  @override
  String get diagnosticsDesc => '逐节点的 TCP、DNS 与代理延迟测试';

  @override
  String get copyReport => '复制报告';

  @override
  String get fastTcpPing => '快速 TCP Ping（本机 → 节点）';

  @override
  String get runFullTests => '运行完整测试';

  @override
  String get runTest => '运行';

  @override
  String get recheckExitIp => '重新检测出口 IP';

  @override
  String get stepDnsLookup => 'DNS 解析';

  @override
  String get stepTcpConnectivity => 'TCP 连接';

  @override
  String get stepTlsHandshake => 'TLS / HTTPS 握手';

  @override
  String get stepHttpDelay => 'HTTP 延迟（经代理）';

  @override
  String get verdictTesting => '测试中…';

  @override
  String get verdictNotTested => '尚未测试';

  @override
  String get verdictDnsFailed => '域名解析失败';

  @override
  String get verdictServerNotResponding => '服务器无响应';

  @override
  String get verdictTlsFailed => '安全握手失败';

  @override
  String get verdictCantPassTraffic => '无法传输流量';

  @override
  String get verdictHealthy => '正常';

  @override
  String get verdictIncomplete => '未完成';

  @override
  String get adviceDnsExplanation => '无法解析该服务器的地址。这几乎都是您的网络或 DNS 的问题，而非服务器本身。';

  @override
  String get adviceDnsFix => '请检查网络连接，然后刷新订阅。';

  @override
  String get adviceTcpExplanation => '该服务器在您的网络中没有响应。它可能暂时下线，或被您的 ISP/防火墙拦截。';

  @override
  String get adviceTcpFix => '请切换到其他节点。如果多个节点都失败，请检查网络或联系客服。';

  @override
  String get adviceTlsExplanation =>
      '服务器可达，但安全（TLS/Reality）握手失败。您订阅中的服务器密钥可能已过期。';

  @override
  String get adviceTlsFix => '请刷新订阅。如果仍然失败，请切换节点或联系客服。';

  @override
  String get adviceHttpExplanation => '该节点已连接，但无法通过它访问互联网 — 通常是该节点暂时的服务端路由问题。';

  @override
  String get adviceHttpFix => '请切换到其他节点。如果所有节点都如此，请联系客服。';

  @override
  String get adviceHealthyExplanation => '该节点可达并能正常传输流量。';

  @override
  String get adviceHealthyFix => '一切就绪 — 选择该节点即可连接。';

  @override
  String get adviceIncompleteExplanation => '测试未完成。';

  @override
  String get adviceIncompleteFix => '请重试。';

  @override
  String get exitIpChecking => '正在检测真实出口 IP…';

  @override
  String get exitIpUnavailable => '无法获取出口 IP — 当前节点无法访问互联网';

  @override
  String exitIpValue(Object value) {
    return '出口 IP：$value';
  }

  @override
  String nHealthy(Object count) {
    return '$count 个正常';
  }

  @override
  String nFailing(Object count) {
    return '$count 个异常';
  }

  @override
  String nTotal(Object count) {
    return '共 $count 个';
  }

  @override
  String get tapToTest => '点击 ▶ 开始测试';

  @override
  String get noNodesFound => '当前配置中没有节点。';

  @override
  String get noActiveProfileImport => '没有有效配置，请先导入订阅。';

  @override
  String get profileFileNotFound => '未找到配置文件。';

  @override
  String failedToReadNodes(Object error) {
    return '读取节点失败：$error';
  }

  @override
  String get reportCopied => '诊断报告已复制到剪贴板';

  @override
  String detailReachableMs(Object ms) {
    return '可达 — $ms 毫秒';
  }

  @override
  String detailMsViaProxy(Object ms) {
    return '经代理 $ms 毫秒';
  }

  @override
  String get detailNoResponseProxy => '通过代理无响应';

  @override
  String get detailSkippedFastPing => '已跳过（快速 Ping）';

  @override
  String get detailNoServerAddress => '无服务器地址（基于订阅）';

  @override
  String detailDirectIp(Object server) {
    return '直连 IP（$server）— 无需解析';
  }

  @override
  String detailNoAddressRecords(Object server) {
    return '未找到 $server 的地址记录';
  }

  @override
  String get detailNoHostPort => '无可用的 主机:端口';

  @override
  String get detailTlsSkippedNoTcp => '已跳过 — 服务器未连接';

  @override
  String get detailHandshakeOk => '握手成功';

  @override
  String detailHandshakeOkCert(Object cn) {
    return '握手成功（证书：$cn）';
  }

  @override
  String get timedOut => '已超时';

  @override
  String get dataLabel => '流量';

  @override
  String usedOfTotal(Object used, Object total) {
    return '已用 $used / $total';
  }

  @override
  String amountLeft(Object amount) {
    return '剩余 $amount';
  }

  @override
  String get planLabel => '套餐';

  @override
  String get expires => '到期';

  @override
  String get devices => '设备';

  @override
  String get balance => '余额';

  @override
  String get noExpiry => '永不过期';

  @override
  String get lifetime => '永久';

  @override
  String nDaysLeft(Object count) {
    return '剩余 $count 天';
  }

  @override
  String get daysLeftLabel => '天';

  @override
  String get statusActive => '有效';

  @override
  String get statusExpiringSoon => '即将到期';

  @override
  String get statusExpired => '已过期';

  @override
  String get statusInactive => '未激活';

  @override
  String get renewUpgrade => '续费 / 升级';

  @override
  String get getAPlan => '选购套餐';

  @override
  String get logOut => '退出登录';

  @override
  String get renewNow => '立即续费';

  @override
  String get managePlan => '管理套餐';

  @override
  String get resetData => '重置流量';

  @override
  String get currentVersion => '当前版本';

  @override
  String get latestVersion => '最新版本';

  @override
  String get updateNow => '立即更新';

  @override
  String get downloadingUpdate => '正在下载更新…';

  @override
  String get installerLaunched => '正在更新 LongyunVPN — 应用将自动关闭并重新打开。';

  @override
  String get updateDownloadFailed => '下载失败，已改为打开发布页面。';

  @override
  String get updateVerificationFailed => '更新校验失败，已改为打开发布页面。';

  @override
  String get installPermissionRequired => '请允许 LongyunVPN 安装应用，然后重新点击更新。';

  @override
  String reconnecting(Object current, Object total) {
    return '正在重连… ($current/$total)';
  }

  @override
  String get reconnectFailed => '自动重连失败，点击重试。';

  @override
  String get noActiveSubscription => '无有效订阅';

  @override
  String get noSubscriptionServersMessage =>
      '您还没有有效的 VPN 套餐。\n购买套餐以访问 VPN 服务器。';

  @override
  String get buyPremium => '购买会员';

  @override
  String get nodeStatus => '节点状态';

  @override
  String get refreshStatus => '刷新状态';

  @override
  String get totalNodes => '节点总数';

  @override
  String get onlineNodes => '在线节点';

  @override
  String get offlineNodes => '离线节点';

  @override
  String get online => '在线';

  @override
  String get offline => '离线';

  @override
  String get noNodesAvailable => '暂无可用节点';

  @override
  String get noNodesFoundTitle => '未找到节点';

  @override
  String get refreshSubscriptionHint => '请刷新您的订阅。';

  @override
  String get unknownNodes => '未知节点';

  @override
  String get lastUpdated => '最近更新';

  @override
  String get lastChecked => '最近检测';

  @override
  String get never => '从未';

  @override
  String get refreshing => '正在刷新…';

  @override
  String get completed => '已完成';

  @override
  String checkingProgress(int done, int total) {
    return '检测中…（$done/$total）';
  }

  @override
  String get killSwitch => '断网保护';

  @override
  String get killSwitchDesc => 'VPN 断开时阻断联网（始终开启的 VPN）';

  @override
  String get killSwitchGuide =>
      '在系统设置中为 LongyunVPN 开启“始终开启 VPN”和“禁止在无 VPN 时联网”。这样在 VPN 未连接时会阻断所有流量，防止泄漏。';

  @override
  String get openSettings => '打开设置';

  @override
  String get quickConnect => '快速连接';

  @override
  String quickConnectedTo(Object name) {
    return '已连接到 $name';
  }

  @override
  String get quickConnectNoNode => '没有节点响应';

  @override
  String get close => '关闭';

  @override
  String get whitelistYourIp => '将您的 IP 加入白名单';

  @override
  String get whitelistWhyTitle => '为什么需要验证我的 IP？';

  @override
  String get whitelistInfo =>
      '出于安全和网络优化的考虑，在访问服务器之前，必须将您当前的 IP 地址加入白名单。\n\n验证后：\n✓ 服务器延迟/状态将正确显示\n✓ 所有服务器都可以访问\n✓ 连接速度和稳定性将得到改善\n\n如果您的网络 IP 发生变化，需要重新验证以将新的 IP 地址加入白名单。这不是错误——每次更换网络或 IP 时只需验证一次。';

  @override
  String get reload => '重新加载';

  @override
  String get openInBrowser => '在浏览器中打开';

  @override
  String get openInApp => '在 LongyunVPN 中打开';

  @override
  String get resetSubscribeUrl => '重置访问密钥';

  @override
  String get resetSubscribeUrlTip =>
      '将生成新的设备访问密钥并更新节点凭据。您的其他已登录设备可能需要刷新配置才能继续连接。是否继续？';

  @override
  String get resetSubscribeUrlSuccess => '访问密钥已重置并同步';

  @override
  String get connectAction => '连接';

  @override
  String get disconnectAction => '断开';

  @override
  String get orderHistory => '订单记录';

  @override
  String get noOrders => '暂无订单';

  @override
  String get orderPending => '待支付';

  @override
  String get orderProcessing => '处理中';

  @override
  String get orderCancelled => '已取消';

  @override
  String get orderCompleted => '已完成';

  @override
  String get orderDiscounted => '已折抵';

  @override
  String get cancelOrder => '取消订单';

  @override
  String get orderCancelled_success => '订单已取消';

  @override
  String get payNow => '立即支付';

  @override
  String get orderNotPaidYet => '此订单尚未支付，完成支付后即可开通。';

  @override
  String get orderProcessingHint => '已收到付款，正在开通套餐，请稍候。';

  @override
  String get orderWasCancelled => '此订单已取消。';

  @override
  String get visitWebsite => '访问官网';

  @override
  String get forgotPassword => '忘记密码？';

  @override
  String get resetPassword => '重置密码';

  @override
  String get resetPasswordSubtitle => '我们会向您的邮箱发送验证码。';

  @override
  String get newPassword => '新密码';

  @override
  String get resetPasswordSuccess => '密码已修改，现在可以登录了。';

  @override
  String get backToSignIn => '返回登录';

  @override
  String get rememberMe => '记住我';

  @override
  String get subscriptionApplyFailed => '订阅已下载，但无法应用新配置。请重试。';

  @override
  String get subscriptionDownloadFailed => '无法下载订阅，请检查网络连接后重试。';

  @override
  String get appTranslocatedTitle => '请将 LongyunVPN 移到“应用程序”文件夹';

  @override
  String get appTranslocatedMessage =>
      'LongyunVPN 是直接从下载位置或磁盘映像打开的，因此 macOS 正在从一个临时的只读副本运行它。在这种情况下无法开启 TUN 模式，“开机启动”在重启后也会失效。\n\n请退出，将 LongyunVPN 拖入“应用程序”文件夹，然后从那里打开。';

  @override
  String get quitAndMove => '退出并移动';

  @override
  String get notNow => '暂不';

  @override
  String get proxyOnlyWarning => '仅使用系统代理，WebRTC 可能暴露运营商分配的 IP。';

  @override
  String get tunDnsWarning => 'TUN 未启用严格路由，DNS 请求可能发往运营商。';

  @override
  String get enableStrictTun => '启用 TUN 和严格路由';

  @override
  String get proxyRestoreFailed => '无法还原系统代理，请检查系统代理设置。';

  @override
  String get leakTestMismatch => '与 VPN 出口不同，请检查路由和分流规则。';

  @override
  String get desktopKillSwitchDesc =>
      '仅在 TUN 运行时启用严格路由。在 Windows 上还会限制隧道外的 DNS 请求。TUN 停止后保护即结束。';

  @override
  String get leakTestTitle => '泄漏检测';

  @override
  String get leakTestMenuDesc => '检查流量是否真正通过隧道';

  @override
  String get leakTestIntro =>
      '通过比较出口 IP 与直连 IPv4/IPv6、WebRTC UDP STUN 及 DNS 路径，检查流量是否真正经过 VPN。';

  @override
  String get leakTestRun => '开始检测';

  @override
  String get leakTestRunning => '检测中…';

  @override
  String get leakTestNotConnected => 'VPN 尚未连接。请先连接，然后再运行检测。';

  @override
  String get leakTestVerdictProtected => '已完成的检测未发现地址不一致';

  @override
  String get leakTestVerdictLeak => '检测到泄漏 —— 你的流量没有经过 VPN';

  @override
  String get leakTestVerdictWarn => '可能存在泄漏 —— 请查看下方详情';

  @override
  String get leakTestVerdictError => '无法完成检测（网络错误）';

  @override
  String get leakTestRowExitIp => '出口 IP（经 VPN）';

  @override
  String get leakTestRowRealIp => '不使用 HTTP 代理时的 IP';

  @override
  String get leakTestRowIpv6 => 'IPv6 暴露';

  @override
  String get leakTestRowDns => 'DNS 路径（Fake-IP / UDP:53）';

  @override
  String get leakTestRowStun => 'WebRTC / UDP STUN';

  @override
  String get leakTestDnsTunCaptured => '本次查询返回了 Fake-IP 地址';

  @override
  String get leakTestDnsMatchExit => 'UDP DNS 与 VPN 出口一致';

  @override
  String get leakTestDnsBypassWarn => 'UDP:53 绕过 HTTP 代理 —— 请开启 TUN 模式接管 DNS';

  @override
  String get leakTestStunBlocked => '直连 UDP 已拦截 —— 无 WebRTC STUN 泄漏';

  @override
  String get leakTestStunTunneled => 'STUN UDP 出口与 VPN 一致';

  @override
  String get leakTestStunLeak => 'WebRTC STUN 暴露真实 UDP IP —— 请开启 TUN 模式';

  @override
  String get leakTestSameAsReal => '与真实 IP 相同';

  @override
  String get leakTestDiffersFromReal => '与真实 IP 不同';

  @override
  String get leakTestTunCapturesAll => '本次探测与 VPN 出口一致';

  @override
  String get leakTestIpv6None => '未获得 IPv6 结果';

  @override
  String get leakTestIpv6Exposed => '可访问公网 IPv6 —— 可能绕过隧道';

  @override
  String get leakTestCouldNotDetermine => '无法确定';

  @override
  String get leakTestUdp53Blocked => 'UDP:53 已拦截';

  @override
  String get leakTestUdpStunClosed => 'UDP 19302 已关闭';

  @override
  String get leakTestFootnote =>
      '此检测涵盖出口 IP 遮蔽、直连 IPv4/IPv6、Fake-IP / UDP:53 DNS 与 WebRTC STUN。';

  @override
  String get splitTunnelTitle => '分应用代理';

  @override
  String get splitTunnelMenuDesc => '选择哪些应用走 VPN';

  @override
  String get splitTunnelIntro => '让特定应用绕过 VPN，或仅让特定应用走 VPN。按进程名匹配，仅在桌面端生效。';

  @override
  String get splitTunnelModeOff => '关闭';

  @override
  String get splitTunnelModeExclude => '排除所选应用';

  @override
  String get splitTunnelModeInclude => '仅所选应用';

  @override
  String get splitTunnelModeOffDesc => '所有流量都走 VPN。';

  @override
  String get splitTunnelModeExcludeDesc => '列表中的应用绕过 VPN，其余流量走 VPN。';

  @override
  String get splitTunnelModeIncludeDesc => '仅列表中的应用走 VPN，其余流量直连。';

  @override
  String get splitTunnelAppsHeader => '应用';

  @override
  String get splitTunnelAddTitle => '添加进程';

  @override
  String get splitTunnelAddHint => '进程名，例如 chrome.exe';

  @override
  String get splitTunnelEmptyList => '尚未添加应用。';

  @override
  String get splitTunnelFootnote =>
      '请输入系统显示的准确进程/可执行文件名（例如 Windows 上的 “chrome.exe”，macOS/Linux 上的 “Telegram”）。';

  @override
  String get splitTunnelPickRunningApp => '选择运行中的应用';

  @override
  String get splitTunnelFilterProcessesHint => '筛选运行中的进程…';

  @override
  String get splitTunnelNoMatchingApps => '没有匹配的运行中应用';

  @override
  String get orderCredited => '已作升级抵扣';

  @override
  String get orderCreditedHint => '此订单金额已用于抵扣其他升级订单。';

  @override
  String get orderStatusUnknownHint => '暂时无法确认此订单状态，请稍后重试。';

  @override
  String get statusTrafficExhausted => '流量已用尽';

  @override
  String get trafficExhaustedBannerHint => '本周期流量已用完。请重置流量或升级套餐后重新连接。';

  @override
  String get trafficExhaustedServersMessage =>
      '当前套餐可用流量已用尽。\n请重置流量、等待下次自动重置，或升级套餐后重新连接。';

  @override
  String get deviceLimit => '设备限制';

  @override
  String get unlimited => '无限制';

  @override
  String get resetsToday => '今日重置';

  @override
  String resetsInDays(Object count) {
    return '$count 天后重置';
  }

  @override
  String get resetsInOneDay => '1 天后重置';

  @override
  String get dailyTraffic => '每日流量';

  @override
  String get hideChart => '收起图表';

  @override
  String get announcements => '公告';

  @override
  String get offlineCachedJustNow => '离线 · 刚刚缓存';

  @override
  String offlineCachedMinutesAgo(Object count) {
    return '离线 · 缓存于 $count 分钟前';
  }

  @override
  String offlineCachedHoursAgo(Object count) {
    return '离线 · 缓存于 $count 小时前';
  }

  @override
  String offlineCachedDaysAgo(Object count) {
    return '离线 · 缓存于 $count 天前';
  }

  @override
  String get offlineCachedSnapshot => '离线 · 已缓存数据';

  @override
  String get resumePayment => '继续支付';

  @override
  String get paymentReceivedUpdatingAccess => '已收到付款 · 正在更新访问权限…';

  @override
  String get accessSyncFailedHint => '付款已确认，但您的账号配置尚未同步成功。';

  @override
  String get retrySync => '重试同步';

  @override
  String get planSwitchConfirm => '切换到其他套餐将按升级规则替换当前有效订阅，是否继续？';

  @override
  String get scanWithPaymentApp => '请使用支付应用扫码完成结账：';

  @override
  String get applyCoupon => '应用';

  @override
  String couponApplied(Object name) {
    return '已应用优惠券：$name';
  }

  @override
  String get planPrice => '套餐价格';

  @override
  String get couponDiscount => '优惠券折扣';

  @override
  String get paymentFee => '支付手续费';

  @override
  String paymentFeeLabel(Object fee) {
    return '手续费：$fee';
  }

  @override
  String get totalLabel => '合计';

  @override
  String get commissionLabel => '佣金';

  @override
  String get preferencesSaved => '偏好设置已保存';

  @override
  String get home => '加速主页';

  @override
  String get buyPlan => '购买套餐';

  @override
  String get nodes => '节点状态';

  @override
  String get traffic => '流量详情';

  @override
  String get inviteAndEarn => '邀请推广';

  @override
  String get support => '在线客服';

  @override
  String get notConnected => '未加速';

  @override
  String get ruleMode => '规则模式';

  @override
  String get globalMode => '全局模式';

  @override
  String get tunMode => 'TUN模式';

  @override
  String get switchNode => '切换节点';

  @override
  String get downloadSpeed => '下载速度';

  @override
  String get uploadSpeed => '上传速度';

  @override
  String get smartConnect => '智能连接';

  @override
  String get untested => '未测速';

  @override
  String get noNodeSelected => '未选择节点';

  @override
  String get viewAllNodes => '查看全部节点';

  @override
  String get logOutConfirm => '确定退出登录并移除本设备已同步的订阅配置吗？';

  @override
  String get subscriptionRefreshed => '订阅已刷新';

  @override
  String get dailyUsageHistory => '每日流量明细';

  @override
  String get sessionTraffic => '本次会话流量';

  @override
  String get giftCardTitle => '礼品卡兑换';

  @override
  String get collapseSidebar => '收起侧边栏';

  @override
  String get expandSidebar => '展开侧边栏';

  @override
  String get privacyPolicy => '隐私政策';

  @override
  String get termsOfService => '服务条款';

  @override
  String get legalAndPrivacy => '法律与隐私';

  @override
  String get agreeToPoliciesLabel => '我已阅读并同意';

  @override
  String get andWord => '和';

  @override
  String get pleaseAgreeToPolicies => '请先同意服务条款和隐私政策后再继续。';

  @override
  String get vpnDisclosureTitle => 'VPN 服务与隐私声明';

  @override
  String get vpnDisclosureBody =>
      'LongyunVPN 使用 Android 系统 VpnService 建立设备级加密隧道，以提供安全私密的网络连接。我们不记录您的浏览活动，也不会为广告目的重定向流量。账号邮箱与订阅信息仅用于身份验证和服务交付。';

  @override
  String get deleteAccount => '删除账号';

  @override
  String get deleteAccountSubtitle => '永久删除您的账号及相关数据';

  @override
  String get deleteAccountConfirmTitle => '确认删除账号？';

  @override
  String deleteAccountConfirmBody(Object email) {
    return '此操作将为 $email 提交永久删除账号请求。您的账号资料、活跃会话与订阅数据将在 72 小时内被永久清除，且无法恢复。';
  }

  @override
  String get deleteAccountSubmitted => '已提交账号删除请求，您已退出登录。';

  @override
  String get deleteAccountSubmitFailed => '无法自动提交请求，您可以前往官网删除页面完成操作。';

  @override
  String get openWebDeletionPage => '打开网页删除页面';

  @override
  String get playStorePlanManagementHint =>
      '订阅通过您现有的 LongyunVPN 账号管理。变更后请点击“刷新”同步访问权限。';

  @override
  String get subscriptionStatusTitle => '订阅状态';

  @override
  String get generalSection => '常规设置';

  @override
  String get connectionSection => '连接设置';

  @override
  String get diagnosticsAndMoreSection => '诊断与更多';

  @override
  String get blockQuic => '屏蔽 QUIC (HTTP/3)';

  @override
  String get blockQuicDesc => '在规则模式和全局模式下阻止 UDP 443 端口的流量。应用可能会改用 TCP。';

  @override
  String get accountAndSecuritySection => '账号与安全';

  @override
  String get activeSessions => '活跃设备';

  @override
  String get changePassword => '修改密码';

  @override
  String get expiryEmailReminders => '到期邮件提醒';

  @override
  String get lowTrafficEmailReminders => '低流量邮件提醒';

  @override
  String get subscriptionCountdown => '订阅倒计时';

  @override
  String get countdownDays => '天';

  @override
  String get countdownHours => '小时';

  @override
  String get countdownMinutes => '分钟';

  @override
  String get countdownSeconds => '秒';

  @override
  String get vpnDisclosureBodyDesktop =>
      'LongyunVPN 在您的电脑上建立加密代理或 TUN 隧道，以提供私密安全的网络连接。我们不会记录您的浏览活动或将流量用于广告重定向。账户邮箱与订阅元数据仅用于身份验证和提供服务。';

  @override
  String get systemProxyDescDesktop => '配置系统代理以通过 LongyunVPN 转发流量';

  @override
  String get systemProxyFailed => '启用系统代理失败';

  @override
  String get invalidFormatTip => '格式无效';

  @override
  String get loopbackToolMissing => '未找到回环工具';
}

/// The translations for Chinese, as used in China (`zh_CN`).
class AppLocalizationsZhCn extends AppLocalizationsZh {
  AppLocalizationsZhCn() : super('zh_CN');

  @override
  String get androidVpnTitle => 'VPN 隐私说明';

  @override
  String get androidTunnelNotice =>
      'LongyunVPN 使用 Android VpnService，通过加密隧道将所选应用的流量和目标地址发送至您选择的 VPN 服务器。排除的应用和直连流量使用原有网络。\n\n我们会临时使用您的 IP 地址来限制连接设备数量并防止滥用。上传和下载的字节数均计入您的流量额度。\n\n检查 IP 时，我们会将您的网络或 VPN 出口 IP 地址发送给 ipwho.is，用于显示您的连接位置。您可以随时断开连接。';

  @override
  String get declineVpn => '拒绝';

  @override
  String get allowVpn => '允许 VPN';

  @override
  String get appListNotice =>
      '为了让您选择哪些应用使用 VPN，LongyunVPN 会读取设备启动器中可见的应用列表。该列表在本机处理，用于分流。';

  @override
  String get showApps => '显示应用';

  @override
  String get probeNotice =>
      '测试会访问 ipify 及 Google 的 DNS 和 STUN 服务。根据路由设置，这些服务可能会看到您的原始 IP 或 VPN 出口 IP。';

  @override
  String get rule => '规则';

  @override
  String get global => '全局';

  @override
  String get direct => '直连';

  @override
  String get dashboard => '仪表盘';

  @override
  String get proxies => '服务器';

  @override
  String get premium => '会员';

  @override
  String get profile => '配置';

  @override
  String get profiles => '配置';

  @override
  String get tools => '工具';

  @override
  String get logs => '日志';

  @override
  String get logsDesc => '日志捕获记录';

  @override
  String get resources => '资源';

  @override
  String get resourcesDesc => '外部资源相关信息';

  @override
  String get trafficUsage => '流量统计';

  @override
  String get networkSpeed => '网络速度';

  @override
  String get outboundMode => '出站模式';

  @override
  String get networkDetection => '网络检测';

  @override
  String get upload => '上传';

  @override
  String get download => '下载';

  @override
  String get nullProfileDesc => '没有配置文件,请先添加配置文件';

  @override
  String get settings => '设置';

  @override
  String get language => '语言';

  @override
  String get defaultText => '默认';

  @override
  String get more => '更多';

  @override
  String get other => '其他';

  @override
  String get about => '关于';

  @override
  String get en => '英语';

  @override
  String get ja => '日语';

  @override
  String get ru => '俄语';

  @override
  String get zh_CN => '中文简体';

  @override
  String get zh_TW => '繁体中文';

  @override
  String get ko => '韩语';

  @override
  String get vi => '越南语';

  @override
  String get bn => '孟加拉语';

  @override
  String get theme => '主题';

  @override
  String get themeDesc => '设置深色模式，调整色彩';

  @override
  String get overrideConfig => '覆写';

  @override
  String get allowLan => '局域网代理';

  @override
  String get allowLanDesc => '允许通过局域网访问代理';

  @override
  String get tun => '虚拟网卡';

  @override
  String get tunDesc => '仅在管理员模式生效';

  @override
  String get minimizeOnExit => '退出时最小化';

  @override
  String get minimizeOnExitDesc => '修改系统默认退出事件';

  @override
  String get autoLaunch => '自启动';

  @override
  String get autoLaunchDesc => '跟随系统自启动';

  @override
  String get silentLaunch => '静默启动';

  @override
  String get silentLaunchDesc => '后台启动';

  @override
  String get autoRun => '自动运行';

  @override
  String get autoRunDesc => '应用打开时自动运行';

  @override
  String get logcat => '日志捕获';

  @override
  String get logcatDesc => '禁用将会隐藏日志入口';

  @override
  String get autoCheckUpdate => '自动检查更新';

  @override
  String get autoCheckUpdateDesc => '应用启动时自动检查更新';

  @override
  String get accessControl => '访问控制';

  @override
  String get accessControlDesc => '配置应用访问代理';

  @override
  String get application => '应用程序';

  @override
  String get applicationDesc => '修改应用程序相关设置';

  @override
  String get edit => '编辑';

  @override
  String get confirm => '确定';

  @override
  String get update => '更新';

  @override
  String get add => '添加';

  @override
  String get save => '保存';

  @override
  String get delete => '删除';

  @override
  String get seconds => '秒';

  @override
  String get qrcode => '二维码';

  @override
  String get qrcodeDesc => '扫描二维码获取配置文件';

  @override
  String get url => 'URL';

  @override
  String get urlDesc => '通过URL获取配置文件';

  @override
  String get file => '文件';

  @override
  String get fileDesc => '直接上传配置文件';

  @override
  String get name => '名称';

  @override
  String get profileNameNullValidationDesc => '请输入配置名称';

  @override
  String get profileUrlNullValidationDesc => '请输入配置URL';

  @override
  String get profileUrlInvalidValidationDesc => '请输入有效配置URL';

  @override
  String get autoUpdate => '自动更新';

  @override
  String get autoUpdateInterval => '自动更新间隔（分钟）';

  @override
  String get profileAutoUpdateIntervalNullValidationDesc => '请输入自动更新间隔时间';

  @override
  String get profileAutoUpdateIntervalInvalidValidationDesc => '请输入有效间隔时间格式';

  @override
  String get themeMode => '主题模式';

  @override
  String get themeColor => '主题色彩';

  @override
  String get preview => '预览';

  @override
  String get auto => '自动';

  @override
  String get light => '浅色';

  @override
  String get dark => '深色';

  @override
  String get importFromURL => '从URL导入';

  @override
  String get submit => '提交';

  @override
  String get doYouWantToPass => '是否要通过';

  @override
  String get create => '创建';

  @override
  String get pleaseUploadValidQrcode => '请上传有效的二维码';

  @override
  String get blacklistMode => '黑名单模式';

  @override
  String get whitelistMode => '白名单模式';

  @override
  String get selectAll => '全选';

  @override
  String get cancelSelectAll => '取消全选';

  @override
  String get appAccessControl => '应用访问控制';

  @override
  String get accessControlAllowDesc => '只允许选中应用进入VPN';

  @override
  String get accessControlNotAllowDesc => '选中应用将会被排除在VPN之外';

  @override
  String get selected => '已选择';

  @override
  String get proxyPort => '代理端口';

  @override
  String get port => '端口';

  @override
  String get logLevel => '日志等级';

  @override
  String get show => '显示';

  @override
  String get hide => '隐藏';

  @override
  String get exit => '退出';

  @override
  String get systemProxy => '系统代理';

  @override
  String get project => '项目';

  @override
  String get core => '内核';

  @override
  String get tabAnimation => '选项卡动画';

  @override
  String get desc =>
      'LongyunVPN 提供快速、安全、可靠的 VPN 服务，保护您的在线隐私并提升上网体验。凭借优化的服务器和现代安全技术，我们帮助用户在任何地方都能安全连接、自由访问互联网。\n\n我们的目标是提供简单、稳定、值得信赖的 VPN 解决方案，并持续改进，带来更好的上网体验。';

  @override
  String get startVpn => '正在启动VPN...';

  @override
  String get stopVpn => '正在停止VPN...';

  @override
  String get compatible => '兼容模式';

  @override
  String get notSelectedTip => '当前代理组无法选中';

  @override
  String get tip => '提示';

  @override
  String get account => '账号';

  @override
  String get backup => '备份';

  @override
  String get backupSuccess => '备份成功';

  @override
  String get noInfo => '暂无信息';

  @override
  String get pleaseBindWebDAV => '请绑定WebDAV';

  @override
  String get bind => '绑定';

  @override
  String get connectivity => '连通性：';

  @override
  String get webDAVConfiguration => 'WebDAV配置';

  @override
  String get address => '地址';

  @override
  String get addressHelp => 'WebDAV服务器地址';

  @override
  String get addressTip => '请输入有效的WebDAV地址';

  @override
  String get password => '密码';

  @override
  String get checkUpdate => '检查更新';

  @override
  String get rateUs => '给我们评分';

  @override
  String get googlePlayUnavailable => '无法打开 Google Play，请重试。';

  @override
  String get discoverNewVersion => '发现新版本';

  @override
  String get checkUpdateError => '当前应用已经是最新版了';

  @override
  String get checkUpdateFailed => '无法检查更新';

  @override
  String get pruneCacheDone => '缓存已清理';

  @override
  String get logsTestDone => '已添加测试日志';

  @override
  String get goDownload => '前往下载';

  @override
  String get unknown => '未知';

  @override
  String get country => '区域';

  @override
  String get search => '搜索';

  @override
  String get allowBypass => '允许应用绕过VPN';

  @override
  String get allowBypassDesc => '开启后部分应用可绕过VPN';

  @override
  String get externalController => '外部控制器';

  @override
  String get externalControllerDesc => '开启后将可以通过9090端口控制Clash内核';

  @override
  String get ipv6Desc => '开启后将可以接收IPv6流量';

  @override
  String get app => '应用';

  @override
  String get general => '常规';

  @override
  String get systemProxyDesc => '设置系统代理';

  @override
  String get unifiedDelay => '统一延迟';

  @override
  String get unifiedDelayDesc => '去除握手等额外延迟';

  @override
  String get tcpConcurrent => 'TCP并发';

  @override
  String get tcpConcurrentDesc => '开启后允许TCP并发';

  @override
  String get geodataLoader => 'Geo低内存模式';

  @override
  String get geodataLoaderDesc => '开启将使用Geo低内存加载器';

  @override
  String get requests => '请求';

  @override
  String get requestsDesc => '查看最近请求记录';

  @override
  String get findProcessMode => '查找进程';

  @override
  String get init => '初始化';

  @override
  String get infiniteTime => '长期有效';

  @override
  String get connections => '连接';

  @override
  String get connectionsDesc => '查看当前连接数据';

  @override
  String get intranetIP => '内网 IP';

  @override
  String get view => '查看';

  @override
  String get cut => '剪切';

  @override
  String get copy => '复制';

  @override
  String get paste => '粘贴';

  @override
  String get testUrl => '测速链接';

  @override
  String get sync => '同步';

  @override
  String get exclude => '从最近任务中隐藏';

  @override
  String get excludeDesc => '应用在后台时,从最近任务中隐藏应用';

  @override
  String get expand => '标准';

  @override
  String get shrink => '紧凑';

  @override
  String get min => '最小';

  @override
  String get tab => '标签页';

  @override
  String get list => '列表';

  @override
  String get delay => '延迟';

  @override
  String get style => '风格';

  @override
  String get size => '尺寸';

  @override
  String get sort => '排序';

  @override
  String get columns => '列数';

  @override
  String get proxyGroup => '策略组';

  @override
  String get go => '前往';

  @override
  String get externalLink => '外部链接';

  @override
  String get otherContributors => '其他贡献者';

  @override
  String get autoCloseConnections => '自动关闭连接';

  @override
  String get autoCloseConnectionsDesc => '切换节点后自动关闭连接';

  @override
  String get onlyStatisticsProxy => '仅统计代理';

  @override
  String get onlyStatisticsProxyDesc => '开启后，将只统计代理流量';

  @override
  String get pureBlackMode => '纯黑模式';

  @override
  String get keepAliveIntervalDesc => 'TCP保持活动间隔';

  @override
  String get entries => '个条目';

  @override
  String get local => '本地';

  @override
  String get remote => '远程';

  @override
  String get remoteBackupDesc => '备份数据到WebDAV';

  @override
  String get localBackupDesc => '备份数据到本地';

  @override
  String get mode => '模式';

  @override
  String get time => '时间';

  @override
  String get source => '来源';

  @override
  String get action => '操作';

  @override
  String get intelligentSelected => '智能选择';

  @override
  String get clipboardImport => '剪贴板导入';

  @override
  String get clipboardExport => '导出剪贴板';

  @override
  String get layout => '布局';

  @override
  String get tight => '紧凑';

  @override
  String get standard => '标准';

  @override
  String get loose => '宽松';

  @override
  String get profilesSort => '配置排序';

  @override
  String get start => '启动';

  @override
  String get stop => '暂停';

  @override
  String get dnsDesc => '更新DNS相关设置';

  @override
  String get key => '键';

  @override
  String get value => '值';

  @override
  String get hostsDesc => '追加Hosts';

  @override
  String get vpnTip => '重启VPN后改变生效';

  @override
  String get vpnEnableDesc => '通过VpnService自动路由系统所有流量';

  @override
  String get options => '选项';

  @override
  String get loopback => '回环解锁工具';

  @override
  String get loopbackDesc => '用于UWP回环解锁';

  @override
  String get providers => '提供者';

  @override
  String get proxyProviders => '代理集';

  @override
  String get ruleProviders => '规则集';

  @override
  String get overrideDns => '覆写DNS';

  @override
  String get overrideDnsDesc => '开启后将覆盖配置中的DNS选项';

  @override
  String get status => '状态';

  @override
  String get statusDesc => '关闭后将使用系统DNS';

  @override
  String get preferH3Desc => '优先使用DOH的http/3';

  @override
  String get respectRules => '遵守规则';

  @override
  String get respectRulesDesc => 'DNS连接跟随rules,需配置proxy-server-nameserver';

  @override
  String get dnsMode => 'DNS模式';

  @override
  String get fakeipRange => 'Fakeip范围';

  @override
  String get fakeipFilter => 'Fakeip过滤';

  @override
  String get defaultNameserver => '默认域名服务器';

  @override
  String get defaultNameserverDesc => '用于解析DNS服务器';

  @override
  String get nameserver => '域名服务器';

  @override
  String get nameserverDesc => '用于解析域名';

  @override
  String get useHosts => '使用Hosts';

  @override
  String get useSystemHosts => '使用系统Hosts';

  @override
  String get nameserverPolicy => '域名服务器策略';

  @override
  String get nameserverPolicyDesc => '指定对应域名服务器策略';

  @override
  String get proxyNameserver => '代理域名服务器';

  @override
  String get proxyNameserverDesc => '用于解析代理节点的域名';

  @override
  String get fallback => 'Fallback';

  @override
  String get fallbackDesc => '一般情况下使用境外DNS';

  @override
  String get fallbackFilter => 'Fallback过滤';

  @override
  String get geoipCode => 'Geoip代码';

  @override
  String get ipcidr => 'IP/掩码';

  @override
  String get domain => '域名';

  @override
  String get reset => '重置';

  @override
  String get action_view => '显示/隐藏';

  @override
  String get action_start => '启动/停止';

  @override
  String get action_mode => '切换模式';

  @override
  String get action_proxy => '系统代理';

  @override
  String get action_tun => '虚拟网卡';

  @override
  String get disclaimer => '免责声明';

  @override
  String get disclaimerDesc =>
      'LongyunVPN 是一项旨在为用户提供安全、私密、可靠互联网访问的 VPN 服务。本服务仅供合法用途使用，包括隐私保护、安全浏览以及改善网络连接质量。\n\n用户在使用 LongyunVPN 时，须自行遵守所在国家或地区的法律法规。LongyunVPN 不鼓励也不支持任何违法活动、滥用行为或违反适用法律的行为。\n\n对于用户滥用本服务的行为，以及通过 VPN 连接所进行活动产生的任何后果，LongyunVPN 概不负责。使用本服务即表示用户同意遵守服务条款并负责任地使用 VPN。';

  @override
  String get agree => '同意';

  @override
  String get hotkeyManagement => '快捷键管理';

  @override
  String get hotkeyManagementDesc => '使用键盘控制应用程序';

  @override
  String get pressKeyboard => '请按下按键';

  @override
  String get inputCorrectHotkey => '请输入正确的快捷键';

  @override
  String get hotkeyConflict => '快捷键冲突';

  @override
  String get remove => '移除';

  @override
  String get noHotKey => '暂无快捷键';

  @override
  String get noNetwork => '无网络';

  @override
  String get ipv6InboundDesc => '允许IPv6入站';

  @override
  String get exportLogs => '导出日志';

  @override
  String get copyEffectiveConfig => '复制生效配置';

  @override
  String get exportEffectiveConfig => '导出生效配置';

  @override
  String get exportCrashLog => '导出崩溃日志';

  @override
  String get noCrashLog => '暂无崩溃日志';

  @override
  String get exportSuccess => '导出成功';

  @override
  String get iconStyle => '图标样式';

  @override
  String get onlyIcon => '仅图标';

  @override
  String get stackMode => '栈模式';

  @override
  String get network => '网络';

  @override
  String get networkDesc => '修改网络相关设置';

  @override
  String get bypassDomain => '排除域名';

  @override
  String get bypassDomainDesc => '仅在系统代理启用时生效';

  @override
  String get resetTip => '确定要重置吗?';

  @override
  String get icon => '图片';

  @override
  String get noData => '暂无数据';

  @override
  String get fontFamily => '字体';

  @override
  String get toggle => '切换';

  @override
  String get system => '系统';

  @override
  String get routeMode => '路由模式';

  @override
  String get routeMode_bypassPrivate => '绕过私有路由地址';

  @override
  String get routeMode_config => '使用配置';

  @override
  String get routeAddress => '路由地址';

  @override
  String get routeAddressDesc => '配置监听路由地址';

  @override
  String get pleaseInputAdminPassword => '请输入管理员密码';

  @override
  String get copyEnvVar => '复制环境变量';

  @override
  String get memoryInfo => '内存信息';

  @override
  String get cancel => '取消';

  @override
  String get fileIsUpdate => '文件有修改，是否保存修改';

  @override
  String get profileHasUpdate => '配置文件已经修改,是否关闭自动更新 ';

  @override
  String get hasCacheChange => '是否缓存修改';

  @override
  String get copySuccess => '复制成功';

  @override
  String get copyLink => '复制链接';

  @override
  String get exportFile => '导出文件';

  @override
  String get cacheCorrupt => '缓存已损坏，是否清空？';

  @override
  String get detectionTip => '依赖第三方api，仅供参考';

  @override
  String get listen => '监听';

  @override
  String get undo => '撤销';

  @override
  String get redo => '重做';

  @override
  String get none => '无';

  @override
  String get basicConfig => '基本配置';

  @override
  String get basicConfigDesc => '全局修改基本配置';

  @override
  String get advancedConfig => '进阶配置';

  @override
  String get advancedConfigDesc => '提供多样化配置';

  @override
  String selectedCountTitle(Object count) {
    return '已选择 $count 项';
  }

  @override
  String get addRule => '添加规则';

  @override
  String get ruleName => '规则名称';

  @override
  String get content => '内容';

  @override
  String get subRule => '子规则';

  @override
  String get ruleTarget => '规则目标';

  @override
  String get sourceIp => '源IP';

  @override
  String get noResolve => '不解析IP';

  @override
  String get saveChanges => '是否保存更改？';

  @override
  String get findProcessModeDesc => '开启后会有一定性能损耗';

  @override
  String get tabAnimationDesc => '仅在移动视图中有效';

  @override
  String get colorSchemes => '配色方案';

  @override
  String get palette => '调色板';

  @override
  String get tonalSpotScheme => '调性点缀';

  @override
  String get fidelityScheme => '高保真';

  @override
  String get monochromeScheme => '单色';

  @override
  String get neutralScheme => '中性';

  @override
  String get vibrantScheme => '活力';

  @override
  String get expressiveScheme => '表现力';

  @override
  String get contentScheme => '内容主题';

  @override
  String get rainbowScheme => '彩虹';

  @override
  String get fruitSaladScheme => '果缤纷';

  @override
  String get developerMode => '开发者模式';

  @override
  String get developerModeEnableTip => '开发者模式已启用。';

  @override
  String get messageTest => '消息测试';

  @override
  String get messageTestTip => '这是一条消息。';

  @override
  String get clearData => '清除数据';

  @override
  String get textScale => '文本缩放';

  @override
  String get internet => '互联网';

  @override
  String get systemApp => '系统应用';

  @override
  String get noNetworkApp => '无网络应用';

  @override
  String get restoreStrategy => '恢复策略';

  @override
  String get restoreStrategy_override => '覆盖';

  @override
  String get restoreStrategy_compatible => '兼容';

  @override
  String get logsTest => '日志测试';

  @override
  String emptyTip(Object label) {
    return '$label不能为空';
  }

  @override
  String urlTip(Object label) {
    return '$label必须为URL';
  }

  @override
  String numberTip(Object label) {
    return '$label必须为数字';
  }

  @override
  String get interval => '间隔';

  @override
  String existsTip(Object label) {
    return '$label当前已存在';
  }

  @override
  String deleteTip(Object label) {
    return '确定删除当前$label吗？';
  }

  @override
  String deleteMultipTip(Object label) {
    return '确定删除选中的$label吗？';
  }

  @override
  String nullTip(Object label) {
    return '暂无$label';
  }

  @override
  String get script => '脚本';

  @override
  String get color => '颜色';

  @override
  String get rename => '重命名';

  @override
  String get unnamed => '未命名';

  @override
  String get pleaseEnterScriptName => '请输入脚本名称';

  @override
  String get mixedPort => '混合端口';

  @override
  String get socksPort => 'Socks端口';

  @override
  String get redirPort => 'Redir端口';

  @override
  String get tproxyPort => 'Tproxy端口';

  @override
  String portTip(Object label) {
    return '$label 必须在 1024 到 65535 之间';
  }

  @override
  String get portConflictTip => '请输入不同的端口';

  @override
  String get import => '导入';

  @override
  String get importFile => '通过文件导入';

  @override
  String get importUrl => '通过URL导入';

  @override
  String get autoSetSystemDns => '自动设置系统DNS';

  @override
  String details(Object label) {
    return '$label详情';
  }

  @override
  String get creationTime => '创建时间';

  @override
  String get process => '进程';

  @override
  String get host => '主机';

  @override
  String get destination => '目标地址';

  @override
  String get destinationGeoIP => '目标地理定位';

  @override
  String get destinationIPASN => '目标IP ASN';

  @override
  String get specialProxy => '特殊代理';

  @override
  String get specialRules => '特殊规则';

  @override
  String get remoteDestination => '远程目标';

  @override
  String get networkType => '网络类型';

  @override
  String get proxyChains => '代理链';

  @override
  String get log => '日志';

  @override
  String get connection => '连接';

  @override
  String get request => '请求';

  @override
  String get connected => '已连接';

  @override
  String get disconnected => '已断开';

  @override
  String get connecting => '连接中...';

  @override
  String get restartCoreTip => '您确定要重启核心吗？';

  @override
  String get forceRestartCoreTip => '您确定要强制重启核心吗？';

  @override
  String get dnsHijacking => 'DNS劫持';

  @override
  String get coreStatus => '核心状态';

  @override
  String get coreStartFailed => '无法启动 VPN 内核，请重试。';

  @override
  String get appendSystemDns => '追加系统DNS';

  @override
  String get appendSystemDnsTip => '强制为配置附加系统DNS';

  @override
  String get editRule => '编辑规则';

  @override
  String get overrideMode => '覆写模式';

  @override
  String get standardModeDesc => '标准模式，覆写基本配置，提供简单追加规则能力';

  @override
  String get scriptModeDesc => '脚本模式，使用外部扩展脚本，提供一键覆写配置的能力';

  @override
  String get addedRules => '附加规则';

  @override
  String get controlGlobalAddedRules => '控制全局附加规则';

  @override
  String get overrideScript => '覆写脚本';

  @override
  String get goToConfigureScript => '前往配置脚本';

  @override
  String get editGlobalRules => '编辑全局规则';

  @override
  String get externalFetch => '外部获取';

  @override
  String get confirmClearAllData => '确定要清除所有数据？';

  @override
  String get loading => '加载中...';

  @override
  String get loadTest => '加载测试';

  @override
  String yearsAgo(num count) {
    return '$count 年前';
  }

  @override
  String monthsAgo(num count) {
    return '$count 个月前';
  }

  @override
  String daysAgo(num count) {
    return '$count 天前';
  }

  @override
  String hoursAgo(num count) {
    return '$count 小时前';
  }

  @override
  String minutesAgo(num count) {
    return '$count 分钟前';
  }

  @override
  String get justNow => '刚刚';

  @override
  String get noLongerRemind => '不再提示';

  @override
  String get skipThisVersion => '跳过此版本';

  @override
  String get accessControlSettings => '访问控制设置';

  @override
  String get turnOn => '开启';

  @override
  String get turnOff => '关闭';

  @override
  String get vpnConfigChangeDetected => '检测到VPN相关配置改动';

  @override
  String get restart => '重启';

  @override
  String get speedStatistics => '网速统计';

  @override
  String get resetPageChangesTip => '当前页面存在更改，确定重置吗？';

  @override
  String get overwriteTypeCustom => '自定义';

  @override
  String get overwriteTypeCustomDesc => '自定义模式，支持完全自定义修改代理组以及规则';

  @override
  String get unknownNetworkError => '未知网络错误';

  @override
  String get restoreException => '恢复异常';

  @override
  String get networkException => '网络异常，请检查连接后重试';

  @override
  String get invalidBackupFile => '无效备份文件';

  @override
  String get pruneCache => '修剪缓存';

  @override
  String get backupAndRestore => '备份与恢复';

  @override
  String get backupAndRestoreDesc => '通过WebDAV或者文件同步数据';

  @override
  String get restore => '恢复';

  @override
  String get restoreSuccess => '恢复成功';

  @override
  String get restoreFromWebDAVDesc => '通过WebDAV恢复数据';

  @override
  String get restoreFromFileDesc => '通过文件恢复数据';

  @override
  String get restoreOnlyConfig => '仅恢复配置文件';

  @override
  String get restoreAllData => '恢复所有数据';

  @override
  String get addProfile => '添加配置';

  @override
  String get delayTest => '延迟测试';

  @override
  String get proxyGroupEmpty => '策略组为空';

  @override
  String get proxyGroupNameEmpty => '策略组名称不能为空';

  @override
  String get proxyGroupNameDuplicate => '策略组名称重复';

  @override
  String get confirmExitWindow => '确定要退出当前窗口吗?';

  @override
  String get dataChangedSave => '检测到数据有更改，是否保存';

  @override
  String get selectProxyProviders => '选择代理集';

  @override
  String get proxyFilter => '节点过滤器';

  @override
  String get optional => '可选';

  @override
  String get maxFailedTimes => '最大失败次数';

  @override
  String get testInterval => '测试间隔';

  @override
  String get excludeProxyFilter => '排除节点过滤器';

  @override
  String get excludeType => '排除类型';

  @override
  String get expectedStatus => '预期状态';

  @override
  String get selectProxies => '选择代理';

  @override
  String get inputProxyGroupName => '输入策略组名称';

  @override
  String get hideFromList => '从列表中隐藏';

  @override
  String get testWhenUsed => '使用时测试';

  @override
  String get disableUDP => '禁用UDP';

  @override
  String get confirmDeleteProxyGroup => '确定要删除当前策略组吗？';

  @override
  String get ruleEmpty => '规则为空';

  @override
  String get inputRuleContent => '输入规则内容';

  @override
  String get ruleSet => '规则集';

  @override
  String get selectRuleSet => '请选择规则集';

  @override
  String get splitStrategy => '分流策略';

  @override
  String get selectSplitStrategy => '请选择分流策略';

  @override
  String get selectSubRule => '请选择子规则';

  @override
  String get noResolveHostname => '不解析主机名';

  @override
  String get matchSourceIp => '匹配来源IP';

  @override
  String get basicInfo => '基础信息';

  @override
  String get additionalParameters => '附加参数';

  @override
  String get proxyType => '代理类型';

  @override
  String get basicStrategy => '基础策略';

  @override
  String get editProxy => '编辑代理';

  @override
  String get includeAllProxyProviders => '包含所有代理集';

  @override
  String get includeAllProxyProvidersTip => '开启后将覆盖引入的代理集';

  @override
  String get addProxyProviders => '添加代理集';

  @override
  String get includeAllProxies => '包含所有代理';

  @override
  String get includeAllProxiesTip => '引入不包含策略组的所有代理，可在下方额外添加策略组';

  @override
  String get proxiesEmpty => '代理为空';

  @override
  String get addProxies => '添加代理';

  @override
  String get addProxyGroup => '添加策略组';

  @override
  String get editProxyGroup => '编辑策略组';

  @override
  String get confirmOverwriteTip => '确定后将会覆盖已有数据';

  @override
  String get configDataDetected => '检测到配置中存在数据';

  @override
  String get quickFill => '一键填入';

  @override
  String get iconUrl => '图标链接';

  @override
  String get iconRecords => '图标记录';

  @override
  String get noRecords => '暂无记录';

  @override
  String get custom => '自定义';

  @override
  String get ruleActionDomainDesc => '匹配完整域名';

  @override
  String get ruleActionDomainSuffixDesc => '匹配域名后缀';

  @override
  String get ruleActionDomainKeywordDesc => '匹配域名关键字';

  @override
  String get ruleActionDomainRegexDesc => '通配符匹配，仅支持*和?通配符';

  @override
  String get ruleActionGeositeDesc => '匹配 Geosite 内的域名';

  @override
  String get ruleActionIpCidrDesc => '匹配 IP 地址范围';

  @override
  String get ruleActionIpCidr6Desc => '匹配 IP 地址范围, IP-CIDR6 只是一个别名';

  @override
  String get ruleActionIpSuffixDesc => '匹配 IP 后缀范围';

  @override
  String get ruleActionIpAsnDesc => '匹配 IP 所属 ASN';

  @override
  String get ruleActionGeoipDesc => '匹配 IP 所属国家代码';

  @override
  String get ruleActionSrcGeoipDesc => '匹配来源 IP 所属国家代码';

  @override
  String get ruleActionSrcIpAsnDesc => '匹配来源 IP 所属 ASN';

  @override
  String get ruleActionSrcIpCidrDesc => '匹配来源 IP 地址范围';

  @override
  String get ruleActionSrcIpSuffixDesc => '匹配来源 IP 后缀范围';

  @override
  String get ruleActionDstPortDesc => '匹配请求目标端口范围';

  @override
  String get ruleActionSrcPortDesc => '匹配请求来源端口范围';

  @override
  String get ruleActionInPortDesc => '匹配入站端口';

  @override
  String get ruleActionInTypeDesc => '匹配入站类型';

  @override
  String get ruleActionInUserDesc => '匹配入站用户名，支持使用 / 分隔多个用户名';

  @override
  String get ruleActionInNameDesc => '匹配入站名称';

  @override
  String get ruleActionProcessPathDesc => '使用完整进程路径匹配';

  @override
  String get ruleActionProcessPathRegexDesc => '使用进程路径正则表达式匹配';

  @override
  String get ruleActionProcessNameDesc => '使用进程匹配，在Android平台可以匹配包名';

  @override
  String get ruleActionProcessNameRegexDesc => '使用进程名称正则表达式匹配，在Android平台可以匹配包名';

  @override
  String get ruleActionUidDesc => '匹配 Linux USER ID';

  @override
  String get ruleActionNetworkDesc => '匹配TCP或者UDP';

  @override
  String get ruleActionDscpDesc => '匹配DSCP标记 (仅限 tproxy udp 入站)';

  @override
  String get ruleActionRuleSetDesc => '引用规则集合，需配置rule-providers';

  @override
  String get ruleActionAndDesc => '逻辑规则 AND';

  @override
  String get ruleActionOrDesc => '逻辑规则 OR';

  @override
  String get ruleActionNotDesc => '逻辑规则 NOT';

  @override
  String get ruleActionSubRuleDesc => '匹配至子规则,需要注意括号的使用';

  @override
  String get ruleActionMatchDesc => '匹配所有请求，无需条件';

  @override
  String get subRuleEmpty => '子规则为空';

  @override
  String get proxyProvidersNotEmpty => '代理集不能为空';

  @override
  String get contentNotEmpty => '内容不能为空';

  @override
  String get subRuleNotEmpty => '子规则不能为空';

  @override
  String get splitStrategyNotEmpty => '分流策略不能为空';

  @override
  String get proxyProvidersEmpty => '代理集为空';

  @override
  String get timeout => '超时';

  @override
  String invalidSubRule(Object subRule) {
    return '$subRule 是一个无效的SUB_RULE';
  }

  @override
  String invalidPolicy(Object target) {
    return '$target 是一个无效的策略';
  }

  @override
  String invalidProxyProvider(Object providerName) {
    return '$providerName 是一个无效的代理集';
  }

  @override
  String invalidProxy(Object proxyName) {
    return '$proxyName 是一个无效的代理';
  }

  @override
  String get proxyGroupDetectedAbnormal => '检测到当前策略组异常';

  @override
  String get proxyProviderDetectedAbnormal => '检测到选中的代理集存在异常';

  @override
  String get proxyDetectedAbnormal => '检测到选中的代理存在异常';

  @override
  String get createProfile => '创建配置';

  @override
  String get locationPermissionRequired => '需要位置权限';

  @override
  String locationPermissionGuide(Object appName) {
    return '1. 打开 系统设置 > 隐私与安全性\n2. 选择 定位服务\n3. 在右侧列表中找到并勾选 $appName\n\n完成设置后，返回应用即可正常使用。感谢您的配合。';
  }

  @override
  String get prerequisites => '前置条件';

  @override
  String get ignoreBatteryOptimization => '忽略电池优化';

  @override
  String get batteryOptimizationDesc => '为保证后台运行，请关闭本应用的电池优化。点击前往设置。';

  @override
  String get batteryOptimizationStatusTip => '受系统影响，不代表一定准确';

  @override
  String get locationPermission => '位置权限';

  @override
  String get locationPermissionDesc => '根据系统要求，获取Wi-Fi名称需要您授予位置权限。';

  @override
  String get excludeSsids => '排除SSIDs';

  @override
  String get excludeSsidsDesc => '连接到被排除SSID的WIFI时，将会自动切换应用运行状态';

  @override
  String get ssidsEmpty => 'SSIDs为空';

  @override
  String get onDemand => '按需运行';

  @override
  String get onDemandDesc => '配置程序特定场景运行状态';

  @override
  String get locationPermissionDeniedMessage =>
      '位置权限已被拒绝，无法获取当前 Wi-Fi 名称。请前往系统设置手动开启位置权限。';

  @override
  String get addSsid => '添加SSID';

  @override
  String get editSsid => '编辑SSID';

  @override
  String get authorized => '已授权';

  @override
  String get tapToAuthorize => '点击授权';

  @override
  String get suspended => '挂起中...';

  @override
  String get signIn => '登录';

  @override
  String get email => '邮箱';

  @override
  String get logIn => '登录';

  @override
  String get noAccountSignUp => '还没有账号？注册';

  @override
  String get signUp => '注册';

  @override
  String get emailRequired => '请输入邮箱。';

  @override
  String get emailInvalid => '请输入有效的邮箱地址。';

  @override
  String emailDomainNotAllowed(Object domains) {
    return '不支持该邮箱域名。可用：$domains';
  }

  @override
  String get passwordRequired => '请输入密码。';

  @override
  String get passwordTooShort => '密码至少为 8 个字符。';

  @override
  String get passwordsDoNotMatch => '两次输入的密码不一致。';

  @override
  String get verificationCodeRequired => '请输入验证码。';

  @override
  String signupConfigError(Object error) {
    return '无法加载注册配置：$error';
  }

  @override
  String get verificationCode => '验证码';

  @override
  String get sendCode => '发送验证码';

  @override
  String get confirmPassword => '确认密码';

  @override
  String get invitationCodeRequired => '请输入邀请码。';

  @override
  String get invitationCode => '邀请码';

  @override
  String get invitationCodeOptional => '邀请码（可选）';

  @override
  String get alreadyHaveAccountSignIn => '已有账号？登录';

  @override
  String get refresh => '刷新';

  @override
  String get retry => '重试';

  @override
  String get buy => '购买';

  @override
  String get renew => '续费';

  @override
  String get currentPlan => '当前套餐';

  @override
  String get resetTraffic => '重置流量';

  @override
  String get noPlansAvailable => '暂无可用套餐。';

  @override
  String get noPaymentMethods => '没有可用的支付方式。';

  @override
  String get completePaymentInBrowser => '请在浏览器中完成支付，然后点击“我已支付”。';

  @override
  String get noActiveSubscriptionYet => '暂未检测到有效订阅，请稍后重试。';

  @override
  String get subscriptionActiveImported => '订阅已激活，配置已导入。';

  @override
  String get subscriptionActive => '订阅有效';

  @override
  String get noSubscription => '无订阅';

  @override
  String get lifetimePlan => '永久套餐';

  @override
  String expiresDate(Object date) {
    return '到期：$date';
  }

  @override
  String get noActivePlanChoose => '暂无有效套餐 — 请在下方选择一个以开始使用。';

  @override
  String get waitingForPayment => '等待支付。支付完成后，点击下方激活。';

  @override
  String get ivePaid => '我已支付';

  @override
  String get checkout => '结算';

  @override
  String get paymentMethod => '支付方式';

  @override
  String get couponCodeOptional => '优惠码（可选）';

  @override
  String get continueToPayment => '继续支付';

  @override
  String get periodMonthly => '月付';

  @override
  String get periodQuarterly => '季付';

  @override
  String get periodHalfYearly => '半年付';

  @override
  String get periodYearly => '年付';

  @override
  String get periodTwoYears => '两年';

  @override
  String get periodThreeYears => '三年';

  @override
  String get periodOneTime => '一次性';

  @override
  String get diagnostics => '诊断';

  @override
  String get diagnosticsDesc => '逐节点的 TCP、DNS 与代理延迟测试';

  @override
  String get copyReport => '复制报告';

  @override
  String get fastTcpPing => '快速 TCP Ping（本机 → 节点）';

  @override
  String get runFullTests => '运行完整测试';

  @override
  String get runTest => '运行';

  @override
  String get recheckExitIp => '重新检测出口 IP';

  @override
  String get stepDnsLookup => 'DNS 解析';

  @override
  String get stepTcpConnectivity => 'TCP 连接';

  @override
  String get stepTlsHandshake => 'TLS / HTTPS 握手';

  @override
  String get stepHttpDelay => 'HTTP 延迟（经代理）';

  @override
  String get verdictTesting => '测试中…';

  @override
  String get verdictNotTested => '尚未测试';

  @override
  String get verdictDnsFailed => '域名解析失败';

  @override
  String get verdictServerNotResponding => '服务器无响应';

  @override
  String get verdictTlsFailed => '安全握手失败';

  @override
  String get verdictCantPassTraffic => '无法传输流量';

  @override
  String get verdictHealthy => '正常';

  @override
  String get verdictIncomplete => '未完成';

  @override
  String get adviceDnsExplanation => '无法解析该服务器的地址。这几乎都是您的网络或 DNS 的问题，而非服务器本身。';

  @override
  String get adviceDnsFix => '请检查网络连接，然后刷新订阅。';

  @override
  String get adviceTcpExplanation => '该服务器在您的网络中没有响应。它可能暂时下线，或被您的 ISP/防火墙拦截。';

  @override
  String get adviceTcpFix => '请切换到其他节点。如果多个节点都失败，请检查网络或联系客服。';

  @override
  String get adviceTlsExplanation =>
      '服务器可达，但安全（TLS/Reality）握手失败。您订阅中的服务器密钥可能已过期。';

  @override
  String get adviceTlsFix => '请刷新订阅。如果仍然失败，请切换节点或联系客服。';

  @override
  String get adviceHttpExplanation => '该节点已连接，但无法通过它访问互联网 — 通常是该节点暂时的服务端路由问题。';

  @override
  String get adviceHttpFix => '请切换到其他节点。如果所有节点都如此，请联系客服。';

  @override
  String get adviceHealthyExplanation => '该节点可达并能正常传输流量。';

  @override
  String get adviceHealthyFix => '一切就绪 — 选择该节点即可连接。';

  @override
  String get adviceIncompleteExplanation => '测试未完成。';

  @override
  String get adviceIncompleteFix => '请重试。';

  @override
  String get exitIpChecking => '正在检测真实出口 IP…';

  @override
  String get exitIpUnavailable => '无法获取出口 IP — 当前节点无法访问互联网';

  @override
  String exitIpValue(Object value) {
    return '出口 IP：$value';
  }

  @override
  String nHealthy(Object count) {
    return '$count 个正常';
  }

  @override
  String nFailing(Object count) {
    return '$count 个异常';
  }

  @override
  String nTotal(Object count) {
    return '共 $count 个';
  }

  @override
  String get tapToTest => '点击 ▶ 开始测试';

  @override
  String get noNodesFound => '当前配置中没有节点。';

  @override
  String get noActiveProfileImport => '没有有效配置，请先导入订阅。';

  @override
  String get profileFileNotFound => '未找到配置文件。';

  @override
  String failedToReadNodes(Object error) {
    return '读取节点失败：$error';
  }

  @override
  String get reportCopied => '诊断报告已复制到剪贴板';

  @override
  String detailReachableMs(Object ms) {
    return '可达 — $ms 毫秒';
  }

  @override
  String detailMsViaProxy(Object ms) {
    return '经代理 $ms 毫秒';
  }

  @override
  String get detailNoResponseProxy => '通过代理无响应';

  @override
  String get detailSkippedFastPing => '已跳过（快速 Ping）';

  @override
  String get detailNoServerAddress => '无服务器地址（基于订阅）';

  @override
  String detailDirectIp(Object server) {
    return '直连 IP（$server）— 无需解析';
  }

  @override
  String detailNoAddressRecords(Object server) {
    return '未找到 $server 的地址记录';
  }

  @override
  String get detailNoHostPort => '无可用的 主机:端口';

  @override
  String get detailTlsSkippedNoTcp => '已跳过 — 服务器未连接';

  @override
  String get detailHandshakeOk => '握手成功';

  @override
  String detailHandshakeOkCert(Object cn) {
    return '握手成功（证书：$cn）';
  }

  @override
  String get timedOut => '已超时';

  @override
  String get dataLabel => '流量';

  @override
  String usedOfTotal(Object used, Object total) {
    return '已用 $used / $total';
  }

  @override
  String amountLeft(Object amount) {
    return '剩余 $amount';
  }

  @override
  String get planLabel => '套餐';

  @override
  String get expires => '到期';

  @override
  String get devices => '设备';

  @override
  String get balance => '余额';

  @override
  String get noExpiry => '永不过期';

  @override
  String get lifetime => '永久';

  @override
  String nDaysLeft(Object count) {
    return '剩余 $count 天';
  }

  @override
  String get daysLeftLabel => '天';

  @override
  String get statusActive => '有效';

  @override
  String get statusExpiringSoon => '即将到期';

  @override
  String get statusExpired => '已过期';

  @override
  String get statusInactive => '未激活';

  @override
  String get renewUpgrade => '续费 / 升级';

  @override
  String get getAPlan => '选购套餐';

  @override
  String get logOut => '退出登录';

  @override
  String get renewNow => '立即续费';

  @override
  String get managePlan => '管理套餐';

  @override
  String get resetData => '重置流量';

  @override
  String get currentVersion => '当前版本';

  @override
  String get latestVersion => '最新版本';

  @override
  String get updateNow => '立即更新';

  @override
  String get downloadingUpdate => '正在下载更新…';

  @override
  String get installerLaunched => '正在更新 LongyunVPN — 应用将自动关闭并重新打开。';

  @override
  String get updateDownloadFailed => '下载失败，已改为打开发布页面。';

  @override
  String get updateVerificationFailed => '更新校验失败，已改为打开发布页面。';

  @override
  String get installPermissionRequired => '请允许 LongyunVPN 安装应用，然后重新点击更新。';

  @override
  String reconnecting(Object current, Object total) {
    return '正在重连… ($current/$total)';
  }

  @override
  String get reconnectFailed => '自动重连失败，点击重试。';

  @override
  String get noActiveSubscription => '无有效订阅';

  @override
  String get noSubscriptionServersMessage =>
      '您还没有有效的 VPN 套餐。\n购买套餐以访问 VPN 服务器。';

  @override
  String get buyPremium => '购买会员';

  @override
  String get nodeStatus => '节点状态';

  @override
  String get refreshStatus => '刷新状态';

  @override
  String get totalNodes => '节点总数';

  @override
  String get onlineNodes => '在线节点';

  @override
  String get offlineNodes => '离线节点';

  @override
  String get online => '在线';

  @override
  String get offline => '离线';

  @override
  String get noNodesAvailable => '暂无可用节点';

  @override
  String get noNodesFoundTitle => '未找到节点';

  @override
  String get refreshSubscriptionHint => '请刷新您的订阅。';

  @override
  String get unknownNodes => '未知节点';

  @override
  String get lastUpdated => '最近更新';

  @override
  String get lastChecked => '最近检测';

  @override
  String get never => '从未';

  @override
  String get refreshing => '正在刷新…';

  @override
  String get completed => '已完成';

  @override
  String checkingProgress(int done, int total) {
    return '检测中…（$done/$total）';
  }

  @override
  String get killSwitch => '断网保护';

  @override
  String get killSwitchDesc => 'VPN 断开时阻断联网（始终开启的 VPN）';

  @override
  String get killSwitchGuide =>
      '在系统设置中为 LongyunVPN 开启“始终开启 VPN”和“禁止在无 VPN 时联网”。这样在 VPN 未连接时会阻断所有流量，防止泄漏。';

  @override
  String get openSettings => '打开设置';

  @override
  String get quickConnect => '快速连接';

  @override
  String quickConnectedTo(Object name) {
    return '已连接到 $name';
  }

  @override
  String get quickConnectNoNode => '没有节点响应';

  @override
  String get close => '关闭';

  @override
  String get whitelistYourIp => '将您的 IP 加入白名单';

  @override
  String get whitelistWhyTitle => '为什么需要验证我的 IP？';

  @override
  String get whitelistInfo =>
      '出于安全和网络优化的考虑，在访问服务器之前，必须将您当前的 IP 地址加入白名单。\n\n验证后：\n✓ 服务器延迟/状态将正确显示\n✓ 所有服务器都可以访问\n✓ 连接速度和稳定性将得到改善\n\n如果您的网络 IP 发生变化，需要重新验证以将新的 IP 地址加入白名单。这不是错误——每次更换网络或 IP 时只需验证一次。';

  @override
  String get reload => '重新加载';

  @override
  String get openInBrowser => '在浏览器中打开';

  @override
  String get openInApp => '在 LongyunVPN 中打开';

  @override
  String get resetSubscribeUrl => '重置访问密钥';

  @override
  String get resetSubscribeUrlTip =>
      '将生成新的设备访问密钥并更新节点凭据。您的其他已登录设备可能需要刷新配置才能继续连接。是否继续？';

  @override
  String get resetSubscribeUrlSuccess => '访问密钥已重置并同步';

  @override
  String get connectAction => '连接';

  @override
  String get disconnectAction => '断开';

  @override
  String get orderHistory => '订单记录';

  @override
  String get noOrders => '暂无订单';

  @override
  String get orderPending => '待支付';

  @override
  String get orderProcessing => '处理中';

  @override
  String get orderCancelled => '已取消';

  @override
  String get orderCompleted => '已完成';

  @override
  String get orderDiscounted => '已折抵';

  @override
  String get cancelOrder => '取消订单';

  @override
  String get orderCancelled_success => '订单已取消';

  @override
  String get payNow => '立即支付';

  @override
  String get orderNotPaidYet => '此订单尚未支付，完成支付后即可开通。';

  @override
  String get orderProcessingHint => '已收到付款，正在开通套餐，请稍候。';

  @override
  String get orderWasCancelled => '此订单已取消。';

  @override
  String get visitWebsite => '访问官网';

  @override
  String get forgotPassword => '忘记密码？';

  @override
  String get resetPassword => '重置密码';

  @override
  String get resetPasswordSubtitle => '我们会向您的邮箱发送验证码。';

  @override
  String get newPassword => '新密码';

  @override
  String get resetPasswordSuccess => '密码已修改，现在可以登录了。';

  @override
  String get backToSignIn => '返回登录';

  @override
  String get rememberMe => '记住我';

  @override
  String get subscriptionApplyFailed => '订阅已下载，但无法应用新配置。请重试。';

  @override
  String get subscriptionDownloadFailed => '无法下载订阅，请检查网络连接后重试。';

  @override
  String get appTranslocatedTitle => '请将 LongyunVPN 移到“应用程序”文件夹';

  @override
  String get appTranslocatedMessage =>
      'LongyunVPN 是直接从下载位置或磁盘映像打开的，因此 macOS 正在从一个临时的只读副本运行它。在这种情况下无法开启 TUN 模式，“开机启动”在重启后也会失效。\n\n请退出，将 LongyunVPN 拖入“应用程序”文件夹，然后从那里打开。';

  @override
  String get quitAndMove => '退出并移动';

  @override
  String get notNow => '暂不';

  @override
  String get proxyOnlyWarning => '仅使用系统代理，WebRTC 可能暴露运营商分配的 IP。';

  @override
  String get tunDnsWarning => 'TUN 未启用严格路由，DNS 请求可能发往运营商。';

  @override
  String get enableStrictTun => '启用 TUN 和严格路由';

  @override
  String get proxyRestoreFailed => '无法还原系统代理，请检查系统代理设置。';

  @override
  String get leakTestMismatch => '与 VPN 出口不同，请检查路由和分流规则。';

  @override
  String get desktopKillSwitchDesc =>
      '仅在 TUN 运行时启用严格路由。在 Windows 上还会限制隧道外的 DNS 请求。TUN 停止后保护即结束。';

  @override
  String get leakTestTitle => '泄漏检测';

  @override
  String get leakTestMenuDesc => '检查流量是否真正通过隧道';

  @override
  String get leakTestIntro =>
      '通过比较出口 IP 与直连 IPv4/IPv6、WebRTC UDP STUN 及 DNS 路径，检查流量是否真正经过 VPN。';

  @override
  String get leakTestRun => '开始检测';

  @override
  String get leakTestRunning => '检测中…';

  @override
  String get leakTestNotConnected => 'VPN 尚未连接。请先连接，然后再运行检测。';

  @override
  String get leakTestVerdictProtected => '已完成的检测未发现地址不一致';

  @override
  String get leakTestVerdictLeak => '检测到泄漏 —— 你的流量没有经过 VPN';

  @override
  String get leakTestVerdictWarn => '可能存在泄漏 —— 请查看下方详情';

  @override
  String get leakTestVerdictError => '无法完成检测（网络错误）';

  @override
  String get leakTestRowExitIp => '出口 IP（经 VPN）';

  @override
  String get leakTestRowRealIp => '不使用 HTTP 代理时的 IP';

  @override
  String get leakTestRowIpv6 => 'IPv6 暴露';

  @override
  String get leakTestRowDns => 'DNS 路径（Fake-IP / UDP:53）';

  @override
  String get leakTestRowStun => 'WebRTC / UDP STUN';

  @override
  String get leakTestDnsTunCaptured => '本次查询返回了 Fake-IP 地址';

  @override
  String get leakTestDnsMatchExit => 'UDP DNS 与 VPN 出口一致';

  @override
  String get leakTestDnsBypassWarn => 'UDP:53 绕过 HTTP 代理 —— 请开启 TUN 模式接管 DNS';

  @override
  String get leakTestStunBlocked => '直连 UDP 已拦截 —— 无 WebRTC STUN 泄漏';

  @override
  String get leakTestStunTunneled => 'STUN UDP 出口与 VPN 一致';

  @override
  String get leakTestStunLeak => 'WebRTC STUN 暴露真实 UDP IP —— 请开启 TUN 模式';

  @override
  String get leakTestSameAsReal => '与真实 IP 相同';

  @override
  String get leakTestDiffersFromReal => '与真实 IP 不同';

  @override
  String get leakTestTunCapturesAll => '本次探测与 VPN 出口一致';

  @override
  String get leakTestIpv6None => '未获得 IPv6 结果';

  @override
  String get leakTestIpv6Exposed => '可访问公网 IPv6 —— 可能绕过隧道';

  @override
  String get leakTestCouldNotDetermine => '无法确定';

  @override
  String get leakTestUdp53Blocked => 'UDP:53 已拦截';

  @override
  String get leakTestUdpStunClosed => 'UDP 19302 已关闭';

  @override
  String get leakTestFootnote =>
      '此检测涵盖出口 IP 遮蔽、直连 IPv4/IPv6、Fake-IP / UDP:53 DNS 与 WebRTC STUN。';

  @override
  String get splitTunnelTitle => '分应用代理';

  @override
  String get splitTunnelMenuDesc => '选择哪些应用走 VPN';

  @override
  String get splitTunnelIntro => '让特定应用绕过 VPN，或仅让特定应用走 VPN。按进程名匹配，仅在桌面端生效。';

  @override
  String get splitTunnelModeOff => '关闭';

  @override
  String get splitTunnelModeExclude => '排除所选应用';

  @override
  String get splitTunnelModeInclude => '仅所选应用';

  @override
  String get splitTunnelModeOffDesc => '所有流量都走 VPN。';

  @override
  String get splitTunnelModeExcludeDesc => '列表中的应用绕过 VPN，其余流量走 VPN。';

  @override
  String get splitTunnelModeIncludeDesc => '仅列表中的应用走 VPN，其余流量直连。';

  @override
  String get splitTunnelAppsHeader => '应用';

  @override
  String get splitTunnelAddTitle => '添加进程';

  @override
  String get splitTunnelAddHint => '进程名，例如 chrome.exe';

  @override
  String get splitTunnelEmptyList => '尚未添加应用。';

  @override
  String get splitTunnelFootnote =>
      '请输入系统显示的准确进程/可执行文件名（例如 Windows 上的 “chrome.exe”，macOS/Linux 上的 “Telegram”）。';

  @override
  String get splitTunnelPickRunningApp => '选择运行中的应用';

  @override
  String get splitTunnelFilterProcessesHint => '筛选运行中的进程…';

  @override
  String get splitTunnelNoMatchingApps => '没有匹配的运行中应用';

  @override
  String get orderCredited => '已作升级抵扣';

  @override
  String get orderCreditedHint => '此订单金额已用于抵扣其他升级订单。';

  @override
  String get orderStatusUnknownHint => '暂时无法确认此订单状态，请稍后重试。';

  @override
  String get statusTrafficExhausted => '流量已用尽';

  @override
  String get trafficExhaustedBannerHint => '本周期流量已用完。请重置流量或升级套餐后重新连接。';

  @override
  String get trafficExhaustedServersMessage =>
      '当前套餐可用流量已用尽。\n请重置流量、等待下次自动重置，或升级套餐后重新连接。';

  @override
  String get deviceLimit => '设备限制';

  @override
  String get unlimited => '无限制';

  @override
  String get resetsToday => '今日重置';

  @override
  String resetsInDays(Object count) {
    return '$count 天后重置';
  }

  @override
  String get resetsInOneDay => '1 天后重置';

  @override
  String get dailyTraffic => '每日流量';

  @override
  String get hideChart => '收起图表';

  @override
  String get announcements => '公告';

  @override
  String get offlineCachedJustNow => '离线 · 刚刚缓存';

  @override
  String offlineCachedMinutesAgo(Object count) {
    return '离线 · 缓存于 $count 分钟前';
  }

  @override
  String offlineCachedHoursAgo(Object count) {
    return '离线 · 缓存于 $count 小时前';
  }

  @override
  String offlineCachedDaysAgo(Object count) {
    return '离线 · 缓存于 $count 天前';
  }

  @override
  String get offlineCachedSnapshot => '离线 · 已缓存数据';

  @override
  String get resumePayment => '继续支付';

  @override
  String get paymentReceivedUpdatingAccess => '已收到付款 · 正在更新访问权限…';

  @override
  String get accessSyncFailedHint => '付款已确认，但您的账号配置尚未同步成功。';

  @override
  String get retrySync => '重试同步';

  @override
  String get planSwitchConfirm => '切换到其他套餐将按升级规则替换当前有效订阅，是否继续？';

  @override
  String get scanWithPaymentApp => '请使用支付应用扫码完成结账：';

  @override
  String get applyCoupon => '应用';

  @override
  String couponApplied(Object name) {
    return '已应用优惠券：$name';
  }

  @override
  String get planPrice => '套餐价格';

  @override
  String get couponDiscount => '优惠券折扣';

  @override
  String get paymentFee => '支付手续费';

  @override
  String paymentFeeLabel(Object fee) {
    return '手续费：$fee';
  }

  @override
  String get totalLabel => '合计';

  @override
  String get commissionLabel => '佣金';

  @override
  String get preferencesSaved => '偏好设置已保存';

  @override
  String get home => '加速主页';

  @override
  String get buyPlan => '购买套餐';

  @override
  String get nodes => '节点状态';

  @override
  String get traffic => '流量详情';

  @override
  String get inviteAndEarn => '邀请推广';

  @override
  String get support => '在线客服';

  @override
  String get notConnected => '未加速';

  @override
  String get ruleMode => '规则模式';

  @override
  String get globalMode => '全局模式';

  @override
  String get tunMode => 'TUN模式';

  @override
  String get switchNode => '切换节点';

  @override
  String get downloadSpeed => '下载速度';

  @override
  String get uploadSpeed => '上传速度';

  @override
  String get smartConnect => '智能连接';

  @override
  String get untested => '未测速';

  @override
  String get noNodeSelected => '未选择节点';

  @override
  String get viewAllNodes => '查看全部节点';

  @override
  String get logOutConfirm => '确定退出登录并移除本设备已同步的订阅配置吗？';

  @override
  String get subscriptionRefreshed => '订阅已刷新';

  @override
  String get dailyUsageHistory => '每日流量明细';

  @override
  String get sessionTraffic => '本次会话流量';

  @override
  String get giftCardTitle => '礼品卡兑换';

  @override
  String get collapseSidebar => '收起侧边栏';

  @override
  String get expandSidebar => '展开侧边栏';

  @override
  String get privacyPolicy => '隐私政策';

  @override
  String get termsOfService => '服务条款';

  @override
  String get legalAndPrivacy => '法律与隐私';

  @override
  String get agreeToPoliciesLabel => '我已阅读并同意';

  @override
  String get andWord => '和';

  @override
  String get pleaseAgreeToPolicies => '请先同意服务条款和隐私政策后再继续。';

  @override
  String get vpnDisclosureTitle => 'VPN 服务与隐私声明';

  @override
  String get vpnDisclosureBody =>
      'LongyunVPN 使用 Android 系统 VpnService 建立设备级加密隧道，以提供安全私密的网络连接。我们不记录您的浏览活动，也不会为广告目的重定向流量。账号邮箱与订阅信息仅用于身份验证和服务交付。';

  @override
  String get deleteAccount => '删除账号';

  @override
  String get deleteAccountSubtitle => '永久删除您的账号及相关数据';

  @override
  String get deleteAccountConfirmTitle => '确认删除账号？';

  @override
  String deleteAccountConfirmBody(Object email) {
    return '此操作将为 $email 提交永久删除账号请求。您的账号资料、活跃会话与订阅数据将在 72 小时内被永久清除，且无法恢复。';
  }

  @override
  String get deleteAccountSubmitted => '已提交账号删除请求，您已退出登录。';

  @override
  String get deleteAccountSubmitFailed => '无法自动提交请求，您可以前往官网删除页面完成操作。';

  @override
  String get openWebDeletionPage => '打开网页删除页面';

  @override
  String get playStorePlanManagementHint =>
      '订阅通过您现有的 LongyunVPN 账号管理。变更后请点击“刷新”同步访问权限。';

  @override
  String get subscriptionStatusTitle => '订阅状态';

  @override
  String get generalSection => '常规设置';

  @override
  String get connectionSection => '连接设置';

  @override
  String get diagnosticsAndMoreSection => '诊断与更多';

  @override
  String get blockQuic => '屏蔽 QUIC (HTTP/3)';

  @override
  String get blockQuicDesc => '在规则模式和全局模式下阻止 UDP 443 端口的流量。应用可能会改用 TCP。';

  @override
  String get accountAndSecuritySection => '账号与安全';

  @override
  String get activeSessions => '活跃设备';

  @override
  String get changePassword => '修改密码';

  @override
  String get expiryEmailReminders => '到期邮件提醒';

  @override
  String get lowTrafficEmailReminders => '低流量邮件提醒';

  @override
  String get subscriptionCountdown => '订阅倒计时';

  @override
  String get countdownDays => '天';

  @override
  String get countdownHours => '小时';

  @override
  String get countdownMinutes => '分钟';

  @override
  String get countdownSeconds => '秒';

  @override
  String get vpnDisclosureBodyDesktop =>
      'LongyunVPN 在您的电脑上建立加密代理或 TUN 隧道，以提供私密安全的网络连接。我们不会记录您的浏览活动或将流量用于广告重定向。账户邮箱与订阅元数据仅用于身份验证和提供服务。';

  @override
  String get systemProxyDescDesktop => '配置系统代理以通过 LongyunVPN 转发流量';

  @override
  String get systemProxyFailed => '启用系统代理失败';

  @override
  String get invalidFormatTip => '格式无效';

  @override
  String get loopbackToolMissing => '未找到回环工具';
}

/// The translations for Chinese, as used in Taiwan (`zh_TW`).
class AppLocalizationsZhTw extends AppLocalizationsZh {
  AppLocalizationsZhTw() : super('zh_TW');

  @override
  String get androidVpnTitle => 'VPN 隱私說明';

  @override
  String get androidTunnelNotice =>
      'LongyunVPN 使用 Android VpnService，透過加密通道將所選應用程式的流量和目的位址傳送到您選擇的 VPN 伺服器。排除的應用程式和直連流量仍使用原有網路。\n\n我們會暫時使用您的 IP 位址來限制連線裝置數量並防止濫用。上傳和下載的位元組數都會計入您的流量額度。\n\n檢查 IP 時，我們會將您的網路或 VPN 出口 IP 位址傳送給 ipwho.is，以顯示連線位置。您可以隨時中斷連線。';

  @override
  String get declineVpn => '拒絕';

  @override
  String get allowVpn => '允許 VPN';

  @override
  String get appListNotice =>
      '為讓您選擇哪些應用程式使用 VPN，LongyunVPN 會讀取裝置啟動器中可見的應用程式清單。此清單在本機處理，用於分流。';

  @override
  String get showApps => '顯示應用程式';

  @override
  String get probeNotice =>
      '測試會連線至 ipify 及 Google 的 DNS 和 STUN 服務。依路由設定而定，這些服務可能會看到您的原始 IP 或 VPN 出口 IP。';

  @override
  String get rule => '規則';

  @override
  String get global => '全域';

  @override
  String get direct => '直連';

  @override
  String get dashboard => '儀表板';

  @override
  String get proxies => '伺服器';

  @override
  String get premium => '會員';

  @override
  String get profile => '設定檔';

  @override
  String get profiles => '設定檔';

  @override
  String get tools => '工具';

  @override
  String get logs => '日誌';

  @override
  String get logsDesc => '日誌擷取紀錄';

  @override
  String get resources => '資源';

  @override
  String get resourcesDesc => '外部資源相關資訊';

  @override
  String get trafficUsage => '流量統計';

  @override
  String get networkSpeed => '網路速度';

  @override
  String get outboundMode => '出站模式';

  @override
  String get networkDetection => '網路偵測';

  @override
  String get upload => '上傳';

  @override
  String get download => '下載';

  @override
  String get nullProfileDesc => '尚無設定檔，請先新增設定檔';

  @override
  String get settings => '設定';

  @override
  String get language => '語言';

  @override
  String get defaultText => '預設';

  @override
  String get more => '更多';

  @override
  String get other => '其他';

  @override
  String get about => '關於';

  @override
  String get en => '英文';

  @override
  String get ja => '日文';

  @override
  String get ru => '俄文';

  @override
  String get zh_CN => '簡體中文';

  @override
  String get zh_TW => '繁體中文';

  @override
  String get ko => '韓文';

  @override
  String get vi => '越南文';

  @override
  String get bn => '孟加拉文';

  @override
  String get theme => '主題';

  @override
  String get themeDesc => '設定深色模式、調整色彩';

  @override
  String get overrideConfig => '覆寫';

  @override
  String get allowLan => '區域網路代理';

  @override
  String get allowLanDesc => '允許透過區域網路存取代理';

  @override
  String get tun => '虛擬網卡';

  @override
  String get tunDesc => '僅在系統管理員模式下生效';

  @override
  String get minimizeOnExit => '結束時最小化';

  @override
  String get minimizeOnExitDesc => '修改系統預設結束事件';

  @override
  String get autoLaunch => '開機自動啟動';

  @override
  String get autoLaunchDesc => '隨系統開機自動啟動';

  @override
  String get silentLaunch => '靜默啟動';

  @override
  String get silentLaunchDesc => '在背景啟動';

  @override
  String get autoRun => '自動執行';

  @override
  String get autoRunDesc => '開啟應用程式時自動執行';

  @override
  String get logcat => '日誌擷取';

  @override
  String get logcatDesc => '停用將會隱藏日誌入口';

  @override
  String get autoCheckUpdate => '自動檢查更新';

  @override
  String get autoCheckUpdateDesc => '應用程式啟動時自動檢查更新';

  @override
  String get accessControl => '存取控制';

  @override
  String get accessControlDesc => '設定應用程式存取代理';

  @override
  String get application => '應用程式';

  @override
  String get applicationDesc => '修改應用程式相關設定';

  @override
  String get edit => '編輯';

  @override
  String get confirm => '確定';

  @override
  String get update => '更新';

  @override
  String get add => '新增';

  @override
  String get save => '儲存';

  @override
  String get delete => '刪除';

  @override
  String get seconds => '秒';

  @override
  String get qrcode => 'QR Code';

  @override
  String get qrcodeDesc => '掃描 QR Code 取得設定檔';

  @override
  String get url => 'URL';

  @override
  String get urlDesc => '透過 URL 取得設定檔';

  @override
  String get file => '檔案';

  @override
  String get fileDesc => '直接上傳設定檔';

  @override
  String get name => '名稱';

  @override
  String get profileNameNullValidationDesc => '請輸入設定檔名稱';

  @override
  String get profileUrlNullValidationDesc => '請輸入設定檔 URL';

  @override
  String get profileUrlInvalidValidationDesc => '請輸入有效的設定檔 URL';

  @override
  String get autoUpdate => '自動更新';

  @override
  String get autoUpdateInterval => '自動更新間隔（分鐘）';

  @override
  String get profileAutoUpdateIntervalNullValidationDesc => '請輸入自動更新間隔時間';

  @override
  String get profileAutoUpdateIntervalInvalidValidationDesc => '請輸入有效的間隔時間格式';

  @override
  String get themeMode => '主題模式';

  @override
  String get themeColor => '主題色彩';

  @override
  String get preview => '預覽';

  @override
  String get auto => '自動';

  @override
  String get light => '淺色';

  @override
  String get dark => '深色';

  @override
  String get importFromURL => '從 URL 匯入';

  @override
  String get submit => '送出';

  @override
  String get doYouWantToPass => '是否要通過';

  @override
  String get create => '建立';

  @override
  String get pleaseUploadValidQrcode => '請上傳有效的 QR Code';

  @override
  String get blacklistMode => '黑名單模式';

  @override
  String get whitelistMode => '白名單模式';

  @override
  String get selectAll => '全選';

  @override
  String get cancelSelectAll => '取消全選';

  @override
  String get appAccessControl => '應用程式存取控制';

  @override
  String get accessControlAllowDesc => '僅允許選取的應用程式使用 VPN';

  @override
  String get accessControlNotAllowDesc => '選取的應用程式將會被排除在 VPN 之外';

  @override
  String get selected => '已選取';

  @override
  String get proxyPort => '代理連接埠';

  @override
  String get port => '連接埠';

  @override
  String get logLevel => '日誌等級';

  @override
  String get show => '顯示';

  @override
  String get hide => '隱藏';

  @override
  String get exit => '結束';

  @override
  String get systemProxy => '系統代理';

  @override
  String get project => '專案';

  @override
  String get core => '核心';

  @override
  String get tabAnimation => '分頁動畫';

  @override
  String get desc =>
      'LongyunVPN 提供快速、安全、可靠的 VPN 服務，保護您的線上隱私並提升上網體驗。憑藉最佳化的伺服器與現代安全技術，我們協助使用者在任何地方都能安全連線、自由存取網際網路。\n\n我們的目標是提供簡單、穩定、值得信賴的 VPN 解決方案，並持續改進，帶來更優質的上網體驗。';

  @override
  String get startVpn => '正在啟動 VPN...';

  @override
  String get stopVpn => '正在停止 VPN...';

  @override
  String get compatible => '相容模式';

  @override
  String get notSelectedTip => '目前的代理群組無法選取。';

  @override
  String get tip => '提示';

  @override
  String get account => '帳號';

  @override
  String get backup => '備份';

  @override
  String get backupSuccess => '備份成功';

  @override
  String get noInfo => '尚無資訊';

  @override
  String get pleaseBindWebDAV => '請綁定 WebDAV';

  @override
  String get bind => '綁定';

  @override
  String get connectivity => '連線能力：';

  @override
  String get webDAVConfiguration => 'WebDAV 設定';

  @override
  String get address => '位址';

  @override
  String get addressHelp => 'WebDAV 伺服器位址';

  @override
  String get addressTip => '請輸入有效的 WebDAV 位址';

  @override
  String get password => '密碼';

  @override
  String get checkUpdate => '檢查更新';

  @override
  String get rateUs => '為我們評分';

  @override
  String get googlePlayUnavailable => '無法開啟 Google Play，請再試一次。';

  @override
  String get discoverNewVersion => '發現新版本';

  @override
  String get checkUpdateError => '目前的應用程式已是最新版本';

  @override
  String get checkUpdateFailed => '無法檢查更新';

  @override
  String get pruneCacheDone => '快取已清理';

  @override
  String get logsTestDone => '已新增測試日誌';

  @override
  String get goDownload => '前往下載';

  @override
  String get unknown => '未知';

  @override
  String get country => '地區';

  @override
  String get search => '搜尋';

  @override
  String get allowBypass => '允許應用程式繞過 VPN';

  @override
  String get allowBypassDesc => '開啟後部分應用程式可繞過 VPN';

  @override
  String get externalController => '外部控制器';

  @override
  String get externalControllerDesc => '開啟後將可透過 9090 連接埠控制 Clash 核心';

  @override
  String get ipv6Desc => '開啟後將可接收 IPv6 流量';

  @override
  String get app => '應用程式';

  @override
  String get general => '一般';

  @override
  String get systemProxyDesc => '設定系統代理';

  @override
  String get unifiedDelay => '統一延遲';

  @override
  String get unifiedDelayDesc => '移除交握等額外延遲';

  @override
  String get tcpConcurrent => 'TCP 併發';

  @override
  String get tcpConcurrentDesc => '開啟後允許 TCP 併發';

  @override
  String get geodataLoader => 'Geo 低記憶體模式';

  @override
  String get geodataLoaderDesc => '開啟後將使用 Geo 低記憶體載入器';

  @override
  String get requests => '請求';

  @override
  String get requestsDesc => '檢視最近的請求紀錄';

  @override
  String get findProcessMode => '尋找處理程序';

  @override
  String get init => '初始化';

  @override
  String get infiniteTime => '長期有效';

  @override
  String get connections => '連線';

  @override
  String get connectionsDesc => '檢視目前連線資料';

  @override
  String get intranetIP => '內網 IP';

  @override
  String get view => '檢視';

  @override
  String get cut => '剪下';

  @override
  String get copy => '複製';

  @override
  String get paste => '貼上';

  @override
  String get testUrl => '測速連結';

  @override
  String get sync => '同步';

  @override
  String get exclude => '從最近工作中隱藏';

  @override
  String get excludeDesc => '應用程式在背景執行時，從最近使用清單中隱藏';

  @override
  String get expand => '標準';

  @override
  String get shrink => '精簡';

  @override
  String get min => '最小';

  @override
  String get tab => '分頁';

  @override
  String get list => '清單';

  @override
  String get delay => '延遲';

  @override
  String get style => '樣式';

  @override
  String get size => '大小';

  @override
  String get sort => '排序';

  @override
  String get columns => '欄數';

  @override
  String get proxyGroup => '代理群組';

  @override
  String get go => '前往';

  @override
  String get externalLink => '外部連結';

  @override
  String get otherContributors => '其他貢獻者';

  @override
  String get autoCloseConnections => '自動關閉連線';

  @override
  String get autoCloseConnectionsDesc => '切換節點後自動關閉連線';

  @override
  String get onlyStatisticsProxy => '僅統計代理流量';

  @override
  String get onlyStatisticsProxyDesc => '開啟後，僅統計代理流量';

  @override
  String get pureBlackMode => '純黑模式';

  @override
  String get keepAliveIntervalDesc => 'TCP 保持連線間隔';

  @override
  String get entries => ' 個項目';

  @override
  String get local => '本機';

  @override
  String get remote => '遠端';

  @override
  String get remoteBackupDesc => '將本機資料備份至 WebDAV';

  @override
  String get localBackupDesc => '將本機資料備份至本機';

  @override
  String get mode => '模式';

  @override
  String get time => '時間';

  @override
  String get source => '來源';

  @override
  String get action => '操作';

  @override
  String get intelligentSelected => '智慧選取';

  @override
  String get clipboardImport => '剪貼簿匯入';

  @override
  String get clipboardExport => '匯出至剪貼簿';

  @override
  String get layout => '版面配置';

  @override
  String get tight => '緊湊';

  @override
  String get standard => '標準';

  @override
  String get loose => '寬鬆';

  @override
  String get profilesSort => '設定檔排序';

  @override
  String get start => '啟動';

  @override
  String get stop => '停止';

  @override
  String get dnsDesc => '更新 DNS 相關設定';

  @override
  String get key => '鍵';

  @override
  String get value => '值';

  @override
  String get hostsDesc => '新增 Hosts';

  @override
  String get vpnTip => '重新啟動 VPN 後變更生效';

  @override
  String get vpnEnableDesc => '透過 VpnService 自動路由所有系統流量';

  @override
  String get options => '選項';

  @override
  String get loopback => '迴環解鎖工具';

  @override
  String get loopbackDesc => '用於 UWP 迴環解鎖';

  @override
  String get providers => '提供者';

  @override
  String get proxyProviders => '代理集';

  @override
  String get ruleProviders => '規則集';

  @override
  String get overrideDns => '覆寫 DNS';

  @override
  String get overrideDnsDesc => '開啟後將覆寫設定檔中的 DNS 選項';

  @override
  String get status => '狀態';

  @override
  String get statusDesc => '關閉後將使用系統 DNS';

  @override
  String get preferH3Desc => '優先使用 DoH 的 HTTP/3';

  @override
  String get respectRules => '遵循規則';

  @override
  String get respectRulesDesc => 'DNS 連線遵循規則，需設定 proxy-server-nameserver';

  @override
  String get dnsMode => 'DNS 模式';

  @override
  String get fakeipRange => 'Fake-IP 範圍';

  @override
  String get fakeipFilter => 'Fake-IP 過濾';

  @override
  String get defaultNameserver => '預設網域名稱伺服器';

  @override
  String get defaultNameserverDesc => '用於解析 DNS 伺服器';

  @override
  String get nameserver => '網域名稱伺服器';

  @override
  String get nameserverDesc => '用於解析網域';

  @override
  String get useHosts => '使用 Hosts';

  @override
  String get useSystemHosts => '使用系統 Hosts';

  @override
  String get nameserverPolicy => '網域名稱伺服器策略';

  @override
  String get nameserverPolicyDesc => '指定對應的網域名稱伺服器策略';

  @override
  String get proxyNameserver => '代理網域名稱伺服器';

  @override
  String get proxyNameserverDesc => '用於解析代理節點的網域';

  @override
  String get fallback => 'Fallback';

  @override
  String get fallbackDesc => '一般情況下使用境外 DNS';

  @override
  String get fallbackFilter => 'Fallback 過濾';

  @override
  String get geoipCode => 'GeoIP 代碼';

  @override
  String get ipcidr => 'IP/遮罩';

  @override
  String get domain => '網域';

  @override
  String get reset => '重設';

  @override
  String get action_view => '顯示/隱藏';

  @override
  String get action_start => '啟動/停止';

  @override
  String get action_mode => '切換模式';

  @override
  String get action_proxy => '系統代理';

  @override
  String get action_tun => '虛擬網卡';

  @override
  String get disclaimer => '免責聲明';

  @override
  String get disclaimerDesc =>
      'LongyunVPN 是一項旨在為使用者提供安全、私密且可靠的網際網路存取之 VPN 服務。本服務僅供合法用途使用，包括隱私保護、安全瀏覽以及改善網路連線品質。\n\n使用者在使用 LongyunVPN 時，須自行遵守所在國家或地區的法律法規。LongyunVPN 不鼓勵也不支援任何違法活動、濫用行為或違反適用法律的行為。\n\n對於使用者濫用本服務的行為，以及透過 VPN 連線所進行活動產生的任何後果，LongyunVPN 概不負責。使用本服務即表示使用者同意遵守服務條款並負責任地使用 VPN。';

  @override
  String get agree => '同意';

  @override
  String get hotkeyManagement => '快捷鍵管理';

  @override
  String get hotkeyManagementDesc => '使用鍵盤控制應用程式';

  @override
  String get pressKeyboard => '請按下按鍵';

  @override
  String get inputCorrectHotkey => '請輸入正確的快捷鍵';

  @override
  String get hotkeyConflict => '快捷鍵衝突';

  @override
  String get remove => '移除';

  @override
  String get noHotKey => '尚無快捷鍵';

  @override
  String get noNetwork => '無網路';

  @override
  String get ipv6InboundDesc => '允許 IPv6 入站';

  @override
  String get exportLogs => '匯出日誌';

  @override
  String get copyEffectiveConfig => '複製生效設定';

  @override
  String get exportEffectiveConfig => '匯出生效設定';

  @override
  String get exportCrashLog => '匯出當機日誌';

  @override
  String get noCrashLog => '尚無當機日誌';

  @override
  String get exportSuccess => '匯出成功';

  @override
  String get iconStyle => '圖示樣式';

  @override
  String get onlyIcon => '僅圖示';

  @override
  String get stackMode => '堆疊模式';

  @override
  String get network => '網路';

  @override
  String get networkDesc => '修改網路相關設定';

  @override
  String get bypassDomain => '排除網域';

  @override
  String get bypassDomainDesc => '僅在系統代理啟用時生效';

  @override
  String get resetTip => '確定要重設嗎？';

  @override
  String get icon => '圖示';

  @override
  String get noData => '尚無資料';

  @override
  String get fontFamily => '字型';

  @override
  String get toggle => '切換';

  @override
  String get system => '系統';

  @override
  String get routeMode => '路由模式';

  @override
  String get routeMode_bypassPrivate => '繞過私有路由位址';

  @override
  String get routeMode_config => '使用設定';

  @override
  String get routeAddress => '路由位址';

  @override
  String get routeAddressDesc => '設定監聽路由位址';

  @override
  String get pleaseInputAdminPassword => '請輸入系統管理員密碼';

  @override
  String get copyEnvVar => '複製環境變數';

  @override
  String get memoryInfo => '記憶體資訊';

  @override
  String get cancel => '取消';

  @override
  String get fileIsUpdate => '檔案已修改，是否儲存變更？';

  @override
  String get profileHasUpdate => '設定檔已修改，是否停用自動更新？';

  @override
  String get hasCacheChange => '是否快取變更？';

  @override
  String get copySuccess => '複製成功';

  @override
  String get copyLink => '複製連結';

  @override
  String get exportFile => '匯出檔案';

  @override
  String get cacheCorrupt => '快取已損毀，是否清除？';

  @override
  String get detectionTip => '依賴第三方 API，僅供參考';

  @override
  String get listen => '監聽';

  @override
  String get undo => '復原';

  @override
  String get redo => '重做';

  @override
  String get none => '無';

  @override
  String get basicConfig => '基本設定';

  @override
  String get basicConfigDesc => '全域修改基本設定';

  @override
  String get advancedConfig => '進階設定';

  @override
  String get advancedConfigDesc => '提供多樣化的設定選項';

  @override
  String selectedCountTitle(Object count) {
    return '已選取 $count 個項目';
  }

  @override
  String get addRule => '新增規則';

  @override
  String get ruleName => '規則名稱';

  @override
  String get content => '內容';

  @override
  String get subRule => '子規則';

  @override
  String get ruleTarget => '規則目標';

  @override
  String get sourceIp => '來源 IP';

  @override
  String get noResolve => '不解析 IP';

  @override
  String get saveChanges => '是否儲存變更？';

  @override
  String get findProcessModeDesc => '開啟後會產生一定的效能損耗';

  @override
  String get tabAnimationDesc => '僅在行動裝置檢視中有效';

  @override
  String get colorSchemes => '配色方案';

  @override
  String get palette => '調色盤';

  @override
  String get tonalSpotScheme => '色調點綴';

  @override
  String get fidelityScheme => '高傳真';

  @override
  String get monochromeScheme => '單色';

  @override
  String get neutralScheme => '中性';

  @override
  String get vibrantScheme => '鮮明';

  @override
  String get expressiveScheme => '表現力';

  @override
  String get contentScheme => '內容主題';

  @override
  String get rainbowScheme => '彩虹';

  @override
  String get fruitSaladScheme => '水果沙拉';

  @override
  String get developerMode => '開發人員模式';

  @override
  String get developerModeEnableTip => '開發人員模式已啟用。';

  @override
  String get messageTest => '訊息測試';

  @override
  String get messageTestTip => '這是一則測試訊息。';

  @override
  String get clearData => '清除資料';

  @override
  String get textScale => '文字縮放';

  @override
  String get internet => '網際網路';

  @override
  String get systemApp => '系統應用程式';

  @override
  String get noNetworkApp => '無網路應用程式';

  @override
  String get restoreStrategy => '還原策略';

  @override
  String get restoreStrategy_override => '覆寫';

  @override
  String get restoreStrategy_compatible => '相容';

  @override
  String get logsTest => '日誌測試';

  @override
  String emptyTip(Object label) {
    return '$label不可為空';
  }

  @override
  String urlTip(Object label) {
    return '$label必須為 URL';
  }

  @override
  String numberTip(Object label) {
    return '$label必須為數字';
  }

  @override
  String get interval => '間隔';

  @override
  String existsTip(Object label) {
    return '目前的$label已存在';
  }

  @override
  String deleteTip(Object label) {
    return '確定要刪除目前的$label嗎？';
  }

  @override
  String deleteMultipTip(Object label) {
    return '確定要刪除選取的$label嗎？';
  }

  @override
  String nullTip(Object label) {
    return '尚無$label';
  }

  @override
  String get script => '腳本';

  @override
  String get color => '顏色';

  @override
  String get rename => '重新命名';

  @override
  String get unnamed => '未命名';

  @override
  String get pleaseEnterScriptName => '請輸入腳本名稱';

  @override
  String get mixedPort => '混合連接埠';

  @override
  String get socksPort => 'Socks 連接埠';

  @override
  String get redirPort => 'Redir 連接埠';

  @override
  String get tproxyPort => 'Tproxy 連接埠';

  @override
  String portTip(Object label) {
    return '$label 必須介於 1024 到 65535 之間';
  }

  @override
  String get portConflictTip => '請輸入不同的連接埠';

  @override
  String get import => '匯入';

  @override
  String get importFile => '從檔案匯入';

  @override
  String get importUrl => '從 URL 匯入';

  @override
  String get autoSetSystemDns => '自動設定系統 DNS';

  @override
  String details(Object label) {
    return '$label詳情';
  }

  @override
  String get creationTime => '建立時間';

  @override
  String get process => '處理程序';

  @override
  String get host => '主機';

  @override
  String get destination => '目標位址';

  @override
  String get destinationGeoIP => '目標 GeoIP';

  @override
  String get destinationIPASN => '目標 IP ASN';

  @override
  String get specialProxy => '特殊代理';

  @override
  String get specialRules => '特殊規則';

  @override
  String get remoteDestination => '遠端目標';

  @override
  String get networkType => '網路類型';

  @override
  String get proxyChains => '代理鏈';

  @override
  String get log => '日誌';

  @override
  String get connection => '連線';

  @override
  String get request => '請求';

  @override
  String get connected => '已連線';

  @override
  String get disconnected => '已中斷連線';

  @override
  String get connecting => '正在連線...';

  @override
  String get restartCoreTip => '確定要重新啟動核心嗎？';

  @override
  String get forceRestartCoreTip => '確定要強制重新啟動核心嗎？';

  @override
  String get dnsHijacking => 'DNS 劫持';

  @override
  String get coreStatus => '核心狀態';

  @override
  String get coreStartFailed => '無法啟動 VPN 核心，請再試一次。';

  @override
  String get appendSystemDns => '附加系統 DNS';

  @override
  String get appendSystemDnsTip => '強制為設定附加系統 DNS';

  @override
  String get editRule => '編輯規則';

  @override
  String get overrideMode => '覆寫模式';

  @override
  String get standardModeDesc => '標準模式，覆寫基本設定，提供簡易的新增規則功能';

  @override
  String get scriptModeDesc => '腳本模式，使用外部擴充腳本，提供一鍵覆寫設定功能';

  @override
  String get addedRules => '附加規則';

  @override
  String get controlGlobalAddedRules => '控制全域附加規則';

  @override
  String get overrideScript => '覆寫腳本';

  @override
  String get goToConfigureScript => '前往設定腳本';

  @override
  String get editGlobalRules => '編輯全域規則';

  @override
  String get externalFetch => '外部取得';

  @override
  String get confirmClearAllData => '確定要清除所有資料嗎？';

  @override
  String get loading => '載入中...';

  @override
  String get loadTest => '載入測試';

  @override
  String yearsAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 年前',
      one: '1 年前',
    );
    return '$_temp0';
  }

  @override
  String monthsAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個月前',
      one: '1 個月前',
    );
    return '$_temp0';
  }

  @override
  String daysAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天前',
      one: '1 天前',
    );
    return '$_temp0';
  }

  @override
  String hoursAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 小時前',
      one: '1 小時前',
    );
    return '$_temp0';
  }

  @override
  String minutesAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 分鐘前',
      one: '1 分鐘前',
    );
    return '$_temp0';
  }

  @override
  String get justNow => '剛剛';

  @override
  String get noLongerRemind => '不再提醒';

  @override
  String get skipThisVersion => '略過此版本';

  @override
  String get accessControlSettings => '存取控制設定';

  @override
  String get turnOn => '開啟';

  @override
  String get turnOff => '關閉';

  @override
  String get vpnConfigChangeDetected => '偵測到 VPN 設定變更';

  @override
  String get restart => '重新啟動';

  @override
  String get speedStatistics => '網速統計';

  @override
  String get resetPageChangesTip => '目前頁面有未儲存的變更，確定要重設嗎？';

  @override
  String get overwriteTypeCustom => '自訂';

  @override
  String get overwriteTypeCustomDesc => '自訂模式，支援完全自訂修改代理群組與規則';

  @override
  String get unknownNetworkError => '未知的網路錯誤';

  @override
  String get restoreException => '還原異常';

  @override
  String get networkException => '網路異常，請檢查連線後重試';

  @override
  String get invalidBackupFile => '無效的備份檔案';

  @override
  String get pruneCache => '清理快取';

  @override
  String get backupAndRestore => '備份與還原';

  @override
  String get backupAndRestoreDesc => '透過 WebDAV 或檔案同步資料';

  @override
  String get restore => '還原';

  @override
  String get restoreSuccess => '還原成功';

  @override
  String get restoreFromWebDAVDesc => '透過 WebDAV 還原資料';

  @override
  String get restoreFromFileDesc => '透過檔案還原資料';

  @override
  String get restoreOnlyConfig => '僅還原設定檔';

  @override
  String get restoreAllData => '還原所有資料';

  @override
  String get addProfile => '新增設定檔';

  @override
  String get delayTest => '延遲測試';

  @override
  String get proxyGroupEmpty => '代理群組為空';

  @override
  String get proxyGroupNameEmpty => '代理群組名稱不可為空';

  @override
  String get proxyGroupNameDuplicate => '代理群組名稱重複';

  @override
  String get confirmExitWindow => '確定要關閉目前視窗嗎？';

  @override
  String get dataChangedSave => '偵測到資料有變更，是否儲存？';

  @override
  String get selectProxyProviders => '選擇代理集';

  @override
  String get proxyFilter => '節點篩選器';

  @override
  String get optional => '選填';

  @override
  String get maxFailedTimes => '最大失敗次數';

  @override
  String get testInterval => '測試間隔';

  @override
  String get excludeProxyFilter => '排除節點篩選器';

  @override
  String get excludeType => '排除類型';

  @override
  String get expectedStatus => '預期狀態';

  @override
  String get selectProxies => '選擇代理';

  @override
  String get inputProxyGroupName => '輸入代理群組名稱';

  @override
  String get hideFromList => '從清單中隱藏';

  @override
  String get testWhenUsed => '使用時測試';

  @override
  String get disableUDP => '停用 UDP';

  @override
  String get confirmDeleteProxyGroup => '確定要刪除目前的代理群組嗎？';

  @override
  String get ruleEmpty => '規則為空';

  @override
  String get inputRuleContent => '輸入規則內容';

  @override
  String get ruleSet => '規則集';

  @override
  String get selectRuleSet => '請選擇規則集';

  @override
  String get splitStrategy => '分流策略';

  @override
  String get selectSplitStrategy => '請選擇分流策略';

  @override
  String get selectSubRule => '請選擇子規則';

  @override
  String get noResolveHostname => '不解析主機名稱';

  @override
  String get matchSourceIp => '比對來源 IP';

  @override
  String get basicInfo => '基本資訊';

  @override
  String get additionalParameters => '附加參數';

  @override
  String get proxyType => '代理類型';

  @override
  String get basicStrategy => '基本策略';

  @override
  String get editProxy => '編輯代理';

  @override
  String get includeAllProxyProviders => '包含所有代理集';

  @override
  String get includeAllProxyProvidersTip => '開啟後將覆寫匯入的代理集';

  @override
  String get addProxyProviders => '新增代理集';

  @override
  String get includeAllProxies => '包含所有代理';

  @override
  String get includeAllProxiesTip => '匯入不包含代理群組的所有代理，可在下方額外新增代理群組';

  @override
  String get proxiesEmpty => '代理為空';

  @override
  String get addProxies => '新增代理';

  @override
  String get addProxyGroup => '新增代理群組';

  @override
  String get editProxyGroup => '編輯代理群組';

  @override
  String get confirmOverwriteTip => '確認後將會覆寫現有資料';

  @override
  String get configDataDetected => '偵測到設定中已有資料';

  @override
  String get quickFill => '一鍵填入';

  @override
  String get iconUrl => '圖示 URL';

  @override
  String get iconRecords => '圖示紀錄';

  @override
  String get noRecords => '尚無紀錄';

  @override
  String get custom => '自訂';

  @override
  String get ruleActionDomainDesc => '比對完整網域';

  @override
  String get ruleActionDomainSuffixDesc => '比對網域字尾';

  @override
  String get ruleActionDomainKeywordDesc => '比對網域關鍵字';

  @override
  String get ruleActionDomainRegexDesc => '萬用字元比對，僅支援 * 與 ? 萬用字元';

  @override
  String get ruleActionGeositeDesc => '比對 GeoSite 內的網域';

  @override
  String get ruleActionIpCidrDesc => '比對 IP 位址範圍';

  @override
  String get ruleActionIpCidr6Desc => '比對 IP 位址範圍，IP-CIDR6 僅為別名';

  @override
  String get ruleActionIpSuffixDesc => '比對 IP 字尾範圍';

  @override
  String get ruleActionIpAsnDesc => '比對 IP 所屬 ASN';

  @override
  String get ruleActionGeoipDesc => '比對 IP 所屬國家代碼';

  @override
  String get ruleActionSrcGeoipDesc => '比對來源 IP 所屬國家代碼';

  @override
  String get ruleActionSrcIpAsnDesc => '比對來源 IP 所屬 ASN';

  @override
  String get ruleActionSrcIpCidrDesc => '比對來源 IP 位址範圍';

  @override
  String get ruleActionSrcIpSuffixDesc => '比對來源 IP 字尾範圍';

  @override
  String get ruleActionDstPortDesc => '比對請求目標連接埠範圍';

  @override
  String get ruleActionSrcPortDesc => '比對請求來源連接埠範圍';

  @override
  String get ruleActionInPortDesc => '比對入站連接埠';

  @override
  String get ruleActionInTypeDesc => '比對入站類型';

  @override
  String get ruleActionInUserDesc => '比對入站使用者名稱，支援使用 / 分隔多個使用者名稱';

  @override
  String get ruleActionInNameDesc => '比對入站名稱';

  @override
  String get ruleActionProcessPathDesc => '使用完整處理程序路徑比對';

  @override
  String get ruleActionProcessPathRegexDesc => '使用處理程序路徑正規表示式比對';

  @override
  String get ruleActionProcessNameDesc => '使用處理程序名稱比對，在 Android 平台可比對套件名稱';

  @override
  String get ruleActionProcessNameRegexDesc =>
      '使用處理程序名稱正規表示式比對，在 Android 平台可比對套件名稱';

  @override
  String get ruleActionUidDesc => '比對 Linux USER ID';

  @override
  String get ruleActionNetworkDesc => '比對 TCP 或 UDP';

  @override
  String get ruleActionDscpDesc => '比對 DSCP 標記（僅限 tproxy udp 入站）';

  @override
  String get ruleActionRuleSetDesc => '引用規則集，需設定 rule-providers';

  @override
  String get ruleActionAndDesc => '邏輯規則 AND';

  @override
  String get ruleActionOrDesc => '邏輯規則 OR';

  @override
  String get ruleActionNotDesc => '邏輯規則 NOT';

  @override
  String get ruleActionSubRuleDesc => '比對至子規則，請注意括號的使用';

  @override
  String get ruleActionMatchDesc => '比對所有請求，無需條件';

  @override
  String get subRuleEmpty => '子規則為空';

  @override
  String get proxyProvidersNotEmpty => '代理集不可為空';

  @override
  String get contentNotEmpty => '內容不可為空';

  @override
  String get subRuleNotEmpty => '子規則不可為空';

  @override
  String get splitStrategyNotEmpty => '分流策略不可為空';

  @override
  String get proxyProvidersEmpty => '代理集為空';

  @override
  String get timeout => '逾時';

  @override
  String invalidSubRule(Object subRule) {
    return '$subRule 是無效的 SUB_RULE';
  }

  @override
  String invalidPolicy(Object target) {
    return '$target 是無效的策略';
  }

  @override
  String invalidProxyProvider(Object providerName) {
    return '$providerName 是無效的代理集';
  }

  @override
  String invalidProxy(Object proxyName) {
    return '$proxyName 是無效的代理';
  }

  @override
  String get proxyGroupDetectedAbnormal => '偵測到目前的代理群組異常';

  @override
  String get proxyProviderDetectedAbnormal => '偵測到選取的代理集異常';

  @override
  String get proxyDetectedAbnormal => '偵測到選取的代理異常';

  @override
  String get createProfile => '建立設定檔';

  @override
  String get locationPermissionRequired => '需要位置權限';

  @override
  String locationPermissionGuide(Object appName) {
    return '1. 開啟 系統設定 > 隱私權與安全性\n2. 選擇 定位服務\n3. 在右側清單中找到並勾選 $appName\n\n完成設定後，返回應用程式即可正常使用。感謝您的配合。';
  }

  @override
  String get prerequisites => '前置條件';

  @override
  String get ignoreBatteryOptimization => '忽略電池最佳化';

  @override
  String get batteryOptimizationDesc => '為確保背景正常執行，請關閉本應用程式的電池最佳化。點擊前往設定。';

  @override
  String get batteryOptimizationStatusTip => '受系統影響，此狀態不一定完全準確。';

  @override
  String get locationPermission => '位置權限';

  @override
  String get locationPermissionDesc => '依據系統要求，取得 Wi-Fi 名稱需要您授予位置權限。';

  @override
  String get excludeSsids => '排除 SSID';

  @override
  String get excludeSsidsDesc => '連線至已排除的 SSID Wi-Fi 時，將會自動切換應用程式執行狀態';

  @override
  String get ssidsEmpty => 'SSID 為空';

  @override
  String get onDemand => '按需連線';

  @override
  String get onDemandDesc => '設定應用程式在特定情境下的執行狀態';

  @override
  String get locationPermissionDeniedMessage =>
      '位置權限已被拒絕，無法取得目前的 Wi-Fi 名稱。請前往系統設定手動開啟位置權限。';

  @override
  String get addSsid => '新增 SSID';

  @override
  String get editSsid => '編輯 SSID';

  @override
  String get authorized => '已授權';

  @override
  String get tapToAuthorize => '點擊授權';

  @override
  String get suspended => '已暫停...';

  @override
  String get signIn => '登入';

  @override
  String get email => '電子郵件';

  @override
  String get logIn => '登入';

  @override
  String get noAccountSignUp => '還沒有帳號？註冊';

  @override
  String get signUp => '註冊';

  @override
  String get emailRequired => '請輸入電子郵件。';

  @override
  String get emailInvalid => '請輸入有效的電子郵件地址。';

  @override
  String emailDomainNotAllowed(Object domains) {
    return '不支援此電子郵件網域。可用網域：$domains';
  }

  @override
  String get passwordRequired => '請輸入密碼。';

  @override
  String get passwordTooShort => '密碼至少須為 8 個字元。';

  @override
  String get passwordsDoNotMatch => '兩次輸入的密碼不相符。';

  @override
  String get verificationCodeRequired => '請輸入驗證碼。';

  @override
  String signupConfigError(Object error) {
    return '無法載入註冊設定：$error';
  }

  @override
  String get verificationCode => '驗證碼';

  @override
  String get sendCode => '傳送驗證碼';

  @override
  String get confirmPassword => '確認密碼';

  @override
  String get invitationCodeRequired => '請輸入邀請碼。';

  @override
  String get invitationCode => '邀請碼';

  @override
  String get invitationCodeOptional => '邀請碼（選填）';

  @override
  String get alreadyHaveAccountSignIn => '已有帳號？登入';

  @override
  String get refresh => '重新整理';

  @override
  String get retry => '重試';

  @override
  String get buy => '購買';

  @override
  String get renew => '續訂';

  @override
  String get currentPlan => '目前方案';

  @override
  String get resetTraffic => '重設流量';

  @override
  String get noPlansAvailable => '尚無可用方案。';

  @override
  String get noPaymentMethods => '目前沒有可用的付款方式。';

  @override
  String get completePaymentInBrowser => '請在瀏覽器中完成付款，然後點擊「我已付款」。';

  @override
  String get noActiveSubscriptionYet => '尚未偵測到有效訂閱，請稍後再試。';

  @override
  String get subscriptionActiveImported => '訂閱已啟用，設定檔已匯入。';

  @override
  String get subscriptionActive => '訂閱有效';

  @override
  String get noSubscription => '無訂閱';

  @override
  String get lifetimePlan => '終身方案';

  @override
  String expiresDate(Object date) {
    return '到期日：$date';
  }

  @override
  String get noActivePlanChoose => '尚無有效方案 — 請在下方選擇一個方案以開始連線。';

  @override
  String get waitingForPayment => '等待付款中。付款完成後，請點擊下方按鈕啟用。';

  @override
  String get ivePaid => '我已付款';

  @override
  String get checkout => '結帳';

  @override
  String get paymentMethod => '付款方式';

  @override
  String get couponCodeOptional => '優惠碼（選填）';

  @override
  String get continueToPayment => '繼續付款';

  @override
  String get periodMonthly => '月繳';

  @override
  String get periodQuarterly => '季繳';

  @override
  String get periodHalfYearly => '半年繳';

  @override
  String get periodYearly => '年繳';

  @override
  String get periodTwoYears => '兩年繳';

  @override
  String get periodThreeYears => '三年繳';

  @override
  String get periodOneTime => '單次購買';

  @override
  String get diagnostics => '診斷';

  @override
  String get diagnosticsDesc => '逐節點的 TCP、DNS 與代理延遲測試';

  @override
  String get copyReport => '複製報告';

  @override
  String get fastTcpPing => '快速 TCP Ping（本機 → 節點）';

  @override
  String get runFullTests => '執行完整測試';

  @override
  String get runTest => '執行';

  @override
  String get recheckExitIp => '重新檢測出口 IP';

  @override
  String get stepDnsLookup => 'DNS 解析';

  @override
  String get stepTcpConnectivity => 'TCP 連線';

  @override
  String get stepTlsHandshake => 'TLS / HTTPS 交握';

  @override
  String get stepHttpDelay => 'HTTP 延遲（經代理）';

  @override
  String get verdictTesting => '測試中…';

  @override
  String get verdictNotTested => '尚未測試';

  @override
  String get verdictDnsFailed => '網域名稱解析失敗';

  @override
  String get verdictServerNotResponding => '伺服器無回應';

  @override
  String get verdictTlsFailed => '安全交握失敗';

  @override
  String get verdictCantPassTraffic => '無法傳輸流量';

  @override
  String get verdictHealthy => '正常';

  @override
  String get verdictIncomplete => '未完成';

  @override
  String get adviceDnsExplanation => '無法解析此伺服器的位址。這幾乎都是您的網路或 DNS 的問題，而非伺服器本身。';

  @override
  String get adviceDnsFix => '請檢查您的網路連線，然後重新整理訂閱。';

  @override
  String get adviceTcpExplanation => '此伺服器在您的網路中沒有回應。它可能暫時離線，或被您的 ISP／防火牆阻擋。';

  @override
  String get adviceTcpFix => '請切換至其他節點。若多個節點皆失敗，請檢查您的網路或聯絡客服。';

  @override
  String get adviceTlsExplanation =>
      '伺服器可連線，但安全（TLS/Reality）交握失敗。您訂閱中的伺服器金鑰可能已過期。';

  @override
  String get adviceTlsFix => '請重新整理訂閱。若仍然失敗，請切換節點或聯絡客服。';

  @override
  String get adviceHttpExplanation =>
      '此節點可連線，但無法透過它存取網際網路 — 通常是該節點暫時的伺服器端路由問題。';

  @override
  String get adviceHttpFix => '請切換至其他節點。若所有節點皆如此，請聯絡客服。';

  @override
  String get adviceHealthyExplanation => '此節點可連線且可正常傳輸流量。';

  @override
  String get adviceHealthyFix => '一切就緒 — 選擇此節點即可連線。';

  @override
  String get adviceIncompleteExplanation => '測試未完成。';

  @override
  String get adviceIncompleteFix => '請再試一次。';

  @override
  String get exitIpChecking => '正在檢測真實出口 IP…';

  @override
  String get exitIpUnavailable => '無法取得出口 IP — 目前節點無法連線至網際網路';

  @override
  String exitIpValue(Object value) {
    return '出口 IP：$value';
  }

  @override
  String nHealthy(Object count) {
    return '$count 個正常';
  }

  @override
  String nFailing(Object count) {
    return '$count 個異常';
  }

  @override
  String nTotal(Object count) {
    return '共 $count 個';
  }

  @override
  String get tapToTest => '點擊 ▶ 開始測試';

  @override
  String get noNodesFound => '目前的設定檔中找不到任何節點。';

  @override
  String get noActiveProfileImport => '尚無啟用的設定檔，請先匯入訂閱。';

  @override
  String get profileFileNotFound => '找不到設定檔。';

  @override
  String failedToReadNodes(Object error) {
    return '讀取節點失敗：$error';
  }

  @override
  String get reportCopied => '診斷報告已複製到剪貼簿';

  @override
  String detailReachableMs(Object ms) {
    return '可連線 — $ms 毫秒';
  }

  @override
  String detailMsViaProxy(Object ms) {
    return '經代理 $ms 毫秒';
  }

  @override
  String get detailNoResponseProxy => '經代理無回應';

  @override
  String get detailSkippedFastPing => '已略過（快速 Ping）';

  @override
  String get detailNoServerAddress => '無伺服器位址（由提供者提供）';

  @override
  String detailDirectIp(Object server) {
    return '直連 IP（$server）— 無需解析';
  }

  @override
  String detailNoAddressRecords(Object server) {
    return '找不到 $server 的位址紀錄';
  }

  @override
  String get detailNoHostPort => '無可用的 主機:連接埠';

  @override
  String get detailTlsSkippedNoTcp => '已略過 — 伺服器未連線';

  @override
  String get detailHandshakeOk => '交握成功';

  @override
  String detailHandshakeOkCert(Object cn) {
    return '交握成功（憑證：$cn）';
  }

  @override
  String get timedOut => '連線逾時';

  @override
  String get dataLabel => '流量';

  @override
  String usedOfTotal(Object used, Object total) {
    return '已使用 $used / $total';
  }

  @override
  String amountLeft(Object amount) {
    return '剩餘 $amount';
  }

  @override
  String get planLabel => '方案';

  @override
  String get expires => '到期時間';

  @override
  String get devices => '裝置數';

  @override
  String get balance => '餘額';

  @override
  String get noExpiry => '永不到期';

  @override
  String get lifetime => '終身';

  @override
  String nDaysLeft(Object count) {
    return '剩餘 $count 天';
  }

  @override
  String get daysLeftLabel => '天';

  @override
  String get statusActive => '使用中';

  @override
  String get statusExpiringSoon => '即將到期';

  @override
  String get statusExpired => '已過期';

  @override
  String get statusInactive => '未啟用';

  @override
  String get renewUpgrade => '續訂 / 升級';

  @override
  String get getAPlan => '選購方案';

  @override
  String get logOut => '登出';

  @override
  String get renewNow => '立即續訂';

  @override
  String get managePlan => '管理方案';

  @override
  String get resetData => '重設流量';

  @override
  String get currentVersion => '目前版本';

  @override
  String get latestVersion => '最新版本';

  @override
  String get updateNow => '立即更新';

  @override
  String get downloadingUpdate => '正在下載更新…';

  @override
  String get installerLaunched => '正在更新 LongyunVPN — 應用程式將自動關閉並重新開啟。';

  @override
  String get updateDownloadFailed => '下載失敗，改為開啟發佈頁面。';

  @override
  String get updateVerificationFailed => '更新驗證失敗，改為開啟發佈頁面。';

  @override
  String get installPermissionRequired => '請允許 LongyunVPN 安裝應用程式，然後再次點擊更新。';

  @override
  String reconnecting(Object current, Object total) {
    return '正在重新連線… ($current/$total)';
  }

  @override
  String get reconnectFailed => '無法自動重新連線，點擊以重試。';

  @override
  String get noActiveSubscription => '尚無有效訂閱';

  @override
  String get noSubscriptionServersMessage =>
      '您目前沒有有效的 VPN 方案。\n購買方案即可存取 VPN 伺服器。';

  @override
  String get buyPremium => '購買會員';

  @override
  String get nodeStatus => '節點狀態';

  @override
  String get refreshStatus => '重新整理狀態';

  @override
  String get totalNodes => '節點總數';

  @override
  String get onlineNodes => '線上節點';

  @override
  String get offlineNodes => '離線節點';

  @override
  String get online => '線上';

  @override
  String get offline => '離線';

  @override
  String get noNodesAvailable => '尚無可用節點';

  @override
  String get noNodesFoundTitle => '找不到節點';

  @override
  String get refreshSubscriptionHint => '請重新整理您的訂閱。';

  @override
  String get unknownNodes => '未知節點';

  @override
  String get lastUpdated => '最後更新';

  @override
  String get lastChecked => '最後檢查';

  @override
  String get never => '從未';

  @override
  String get refreshing => '正在重新整理…';

  @override
  String get completed => '已完成';

  @override
  String checkingProgress(int done, int total) {
    return '檢查中…（$done/$total）';
  }

  @override
  String get killSwitch => '斷線保護';

  @override
  String get killSwitchDesc => 'VPN 斷線時阻斷網路連線（永遠開啟 VPN）';

  @override
  String get killSwitchGuide =>
      '請在系統設定中為 LongyunVPN 開啟「永遠開啟的 VPN」與「封鎖未使用 VPN 的連線」。這樣在 VPN 未連線時會阻斷所有流量，防止資料洩漏。';

  @override
  String get openSettings => '開啟設定';

  @override
  String get quickConnect => '快速連線';

  @override
  String quickConnectedTo(Object name) {
    return '已連線至 $name';
  }

  @override
  String get quickConnectNoNode => '沒有節點回應';

  @override
  String get close => '關閉';

  @override
  String get whitelistYourIp => '將您的 IP 加入白名單';

  @override
  String get whitelistWhyTitle => '為什麼需要驗證我的 IP？';

  @override
  String get whitelistInfo =>
      '基於安全性與網路最佳化考量，在存取伺服器之前，必須將您目前的 IP 位址加入白名單。\n\n驗證完成後：\n✓ 伺服器延遲與狀態將正確顯示\n✓ 所有伺服器皆可正常存取\n✓ 連線速度與穩定性將獲得提升\n\n如果您的網路 IP 發生變更，需要重新驗證以將新的 IP 位址加入白名單。這並非錯誤——每次更換網路或 IP 時只需驗證一次即可。';

  @override
  String get reload => '重新載入';

  @override
  String get openInBrowser => '在瀏覽器中開啟';

  @override
  String get openInApp => '在 LongyunVPN 中開啟';

  @override
  String get resetSubscribeUrl => '重設存取金鑰';

  @override
  String get resetSubscribeUrlTip =>
      '這將產生新的裝置存取金鑰與節點憑證。您的其他已登入裝置可能需要重新整理設定才能保持連線。是否繼續？';

  @override
  String get resetSubscribeUrlSuccess => '存取金鑰已重設並同步';

  @override
  String get connectAction => '連線';

  @override
  String get disconnectAction => '中斷連線';

  @override
  String get orderHistory => '訂單紀錄';

  @override
  String get noOrders => '尚無訂單';

  @override
  String get orderPending => '待付款';

  @override
  String get orderProcessing => '處理中';

  @override
  String get orderCancelled => '已取消';

  @override
  String get orderCompleted => '已完成';

  @override
  String get orderDiscounted => '已折抵';

  @override
  String get cancelOrder => '取消訂單';

  @override
  String get orderCancelled_success => '訂單已取消';

  @override
  String get payNow => '立即付款';

  @override
  String get orderNotPaidYet => '此訂單尚未付款，完成付款後即可啟用。';

  @override
  String get orderProcessingHint => '已收到款項，正在啟用您的方案 — 通常只需片刻。';

  @override
  String get orderWasCancelled => '此訂單已取消。';

  @override
  String get visitWebsite => '造訪官網';

  @override
  String get forgotPassword => '忘記密碼？';

  @override
  String get resetPassword => '重設密碼';

  @override
  String get resetPasswordSubtitle => '我們會寄送驗證碼至您的電子郵件。';

  @override
  String get newPassword => '新密碼';

  @override
  String get resetPasswordSuccess => '密碼已變更，現在可以登入了。';

  @override
  String get backToSignIn => '返回登入';

  @override
  String get rememberMe => '記住我';

  @override
  String get subscriptionApplyFailed => '訂閱已下載，但無法套用新設定。請重試。';

  @override
  String get subscriptionDownloadFailed => '無法下載訂閱，請檢查網路連線後再試一次。';

  @override
  String get appTranslocatedTitle => '請將 LongyunVPN 移至「應用程式」資料夾';

  @override
  String get appTranslocatedMessage =>
      'LongyunVPN 是直接從下載位置或磁碟映像檔開啟的，因此 macOS 正在從暫時的唯讀副本執行它。在此狀態下無法開啟 TUN 模式，「開機自動啟動」在重新開機後也會失效。\n\n請先結束程式，將 LongyunVPN 拖曳至「應用程式」資料夾，再從該處開啟。';

  @override
  String get quitAndMove => '結束並移動';

  @override
  String get notNow => '稍後再說';

  @override
  String get proxyOnlyWarning => '僅使用系統代理，WebRTC 可能暴露電信業者分配的 IP。';

  @override
  String get tunDnsWarning => 'TUN 未啟用嚴格路由，DNS 請求可能傳至電信業者。';

  @override
  String get enableStrictTun => '啟用 TUN 和嚴格路由';

  @override
  String get proxyRestoreFailed => '無法還原系統代理，請檢查系統代理設定。';

  @override
  String get leakTestMismatch => '與 VPN 出口不同，請檢查路由和分流規則。';

  @override
  String get desktopKillSwitchDesc =>
      '僅在 TUN 運作時啟用嚴格路由。在 Windows 上也會限制通道外的 DNS 請求。TUN 停止後保護即結束。';

  @override
  String get leakTestTitle => '洩漏檢測';

  @override
  String get leakTestMenuDesc => '檢查您的流量是否真正經過 VPN 通道';

  @override
  String get leakTestIntro =>
      '透過比對出口 IP 與直連 IPv4/IPv6、WebRTC UDP STUN 及 DNS 探測結果，檢查您的流量是否真正經過 VPN。';

  @override
  String get leakTestRun => '開始檢測';

  @override
  String get leakTestRunning => '檢測中…';

  @override
  String get leakTestNotConnected => 'VPN 尚未連線。請先連線後再執行檢測。';

  @override
  String get leakTestVerdictProtected => '已完成的檢測未發現位址不一致';

  @override
  String get leakTestVerdictLeak => '偵測到洩漏 — 您的流量未經過 VPN';

  @override
  String get leakTestVerdictWarn => '可能存在洩漏 — 請檢視下方詳情';

  @override
  String get leakTestVerdictError => '無法完成檢測（網路錯誤）';

  @override
  String get leakTestRowExitIp => '出口 IP（經 VPN）';

  @override
  String get leakTestRowRealIp => '未使用 HTTP 代理時的 IP';

  @override
  String get leakTestRowIpv6 => 'IPv6 暴露';

  @override
  String get leakTestRowDns => 'DNS 路徑（Fake-IP / UDP:53）';

  @override
  String get leakTestRowStun => 'WebRTC / UDP STUN';

  @override
  String get leakTestDnsTunCaptured => '本次查詢傳回 Fake-IP 位址';

  @override
  String get leakTestDnsMatchExit => 'UDP DNS 與 VPN 出口一致';

  @override
  String get leakTestDnsBypassWarn =>
      'UDP:53 暴露在 HTTP 代理之外 — 請啟用 TUN 模式以接管 DNS';

  @override
  String get leakTestStunBlocked => '直連 UDP 已阻擋 — 無 WebRTC STUN 洩漏';

  @override
  String get leakTestStunTunneled => 'STUN UDP 出口與 VPN 一致';

  @override
  String get leakTestStunLeak => 'WebRTC STUN 透過 UDP 暴露了您的真實 IP — 請啟用 TUN 模式';

  @override
  String get leakTestSameAsReal => '與您的真實 IP 相同';

  @override
  String get leakTestDiffersFromReal => '與您的真實 IP 不同';

  @override
  String get leakTestTunCapturesAll => '本次探測與 VPN 出口一致';

  @override
  String get leakTestIpv6None => '未取得 IPv6 結果';

  @override
  String get leakTestIpv6Exposed => '公開 IPv6 可連線 — 可能繞過 VPN 通道';

  @override
  String get leakTestCouldNotDetermine => '無法判斷';

  @override
  String get leakTestUdp53Blocked => 'UDP:53 已阻擋';

  @override
  String get leakTestUdpStunClosed => 'UDP 19302 已關閉';

  @override
  String get leakTestFootnote =>
      '檢查項目包含出口 IP 遮蔽、直連 IPv4/IPv6、Fake-IP／UDP:53 DNS 路徑及 WebRTC STUN UDP 可達性。';

  @override
  String get splitTunnelTitle => '分割通道';

  @override
  String get splitTunnelMenuDesc => '選擇哪些應用程式使用 VPN';

  @override
  String get splitTunnelIntro =>
      '讓特定應用程式繞過 VPN，或僅讓特定應用程式透過 VPN 連線。依處理程序名稱比對，僅適用於桌面版。';

  @override
  String get splitTunnelModeOff => '關閉';

  @override
  String get splitTunnelModeExclude => '排除選取的應用程式';

  @override
  String get splitTunnelModeInclude => '僅限選取的應用程式';

  @override
  String get splitTunnelModeOffDesc => '所有流量皆透過 VPN 傳輸。';

  @override
  String get splitTunnelModeExcludeDesc => '清單中的應用程式繞過 VPN，其餘流量皆透過通道傳輸。';

  @override
  String get splitTunnelModeIncludeDesc => '僅清單中的應用程式透過通道傳輸，其餘流量皆為直連。';

  @override
  String get splitTunnelAppsHeader => '應用程式';

  @override
  String get splitTunnelAddTitle => '新增處理程序';

  @override
  String get splitTunnelAddHint => '處理程序名稱，例如 chrome.exe';

  @override
  String get splitTunnelEmptyList => '尚未新增任何應用程式。';

  @override
  String get splitTunnelFootnote =>
      '請輸入系統回報的準確處理程序／執行檔名稱（例如 Windows 上的「chrome.exe」，macOS／Linux 上的「Telegram」）。';

  @override
  String get splitTunnelPickRunningApp => '選取執行中的應用程式';

  @override
  String get splitTunnelFilterProcessesHint => '篩選執行中的處理程序…';

  @override
  String get splitTunnelNoMatchingApps => '找不到符合的執行中應用程式';

  @override
  String get orderCredited => '已作升級折抵';

  @override
  String get orderCreditedHint => '此訂單金額已用於折抵其他升級訂單。';

  @override
  String get orderStatusUnknownHint => '暫時無法確認此訂單狀態，請稍後重試。';

  @override
  String get statusTrafficExhausted => '流量已用盡';

  @override
  String get trafficExhaustedBannerHint => '本週期流量已用完。請重置流量或升級方案後重新連線。';

  @override
  String get trafficExhaustedServersMessage =>
      '目前方案可用流量已用盡。\n請重置流量、等待下次自動重置，或升級方案後重新連線。';

  @override
  String get deviceLimit => '裝置限制';

  @override
  String get unlimited => '無限制';

  @override
  String get resetsToday => '今日重置';

  @override
  String resetsInDays(Object count) {
    return '$count 天後重置';
  }

  @override
  String get resetsInOneDay => '1 天後重置';

  @override
  String get dailyTraffic => '每日流量';

  @override
  String get hideChart => '收起圖表';

  @override
  String get announcements => '公告';

  @override
  String get offlineCachedJustNow => '離線 · 剛剛快取';

  @override
  String offlineCachedMinutesAgo(Object count) {
    return '離線 · 快取於 $count 分鐘前';
  }

  @override
  String offlineCachedHoursAgo(Object count) {
    return '離線 · 快取於 $count 小時前';
  }

  @override
  String offlineCachedDaysAgo(Object count) {
    return '離線 · 快取於 $count 天前';
  }

  @override
  String get offlineCachedSnapshot => '離線 · 已快取資料';

  @override
  String get resumePayment => '繼續付款';

  @override
  String get paymentReceivedUpdatingAccess => '已收到付款 · 正在更新存取權限…';

  @override
  String get accessSyncFailedHint => '付款已確認，但您的帳號設定檔尚未同步成功。';

  @override
  String get retrySync => '重試同步';

  @override
  String get planSwitchConfirm => '切換至其他方案將依升級規則取代目前有效訂閱，是否繼續？';

  @override
  String get scanWithPaymentApp => '請使用付款應用程式掃描條碼完成結帳：';

  @override
  String get applyCoupon => '套用';

  @override
  String couponApplied(Object name) {
    return '已套用優惠券：$name';
  }

  @override
  String get planPrice => '方案價格';

  @override
  String get couponDiscount => '優惠券折扣';

  @override
  String get paymentFee => '付款手續費';

  @override
  String paymentFeeLabel(Object fee) {
    return '手續費：$fee';
  }

  @override
  String get totalLabel => '總計';

  @override
  String get commissionLabel => '佣金';

  @override
  String get preferencesSaved => '偏好設定已儲存';

  @override
  String get home => '加速主頁';

  @override
  String get buyPlan => '購買方案';

  @override
  String get nodes => '節點狀態';

  @override
  String get traffic => '流量詳情';

  @override
  String get inviteAndEarn => '邀請推廣';

  @override
  String get support => '線上客服';

  @override
  String get notConnected => '未連線';

  @override
  String get ruleMode => '規則模式';

  @override
  String get globalMode => '全域模式';

  @override
  String get tunMode => 'TUN 模式';

  @override
  String get switchNode => '切換節點';

  @override
  String get downloadSpeed => '下載速度';

  @override
  String get uploadSpeed => '上傳速度';

  @override
  String get smartConnect => '智慧連線';

  @override
  String get untested => '未測速';

  @override
  String get noNodeSelected => '未選擇節點';

  @override
  String get viewAllNodes => '檢視全部節點';

  @override
  String get logOutConfirm => '確定登出帳號並移除此裝置已同步的訂閱設定檔嗎？';

  @override
  String get subscriptionRefreshed => '訂閱已重新整理';

  @override
  String get dailyUsageHistory => '每日流量明細';

  @override
  String get sessionTraffic => '本次工作階段流量';

  @override
  String get giftCardTitle => '禮品卡兌換';

  @override
  String get collapseSidebar => '收合側邊欄';

  @override
  String get expandSidebar => '展開側邊欄';

  @override
  String get privacyPolicy => '隱私權政策';

  @override
  String get termsOfService => '服務條款';

  @override
  String get legalAndPrivacy => '法律與隱私';

  @override
  String get agreeToPoliciesLabel => '我已閱讀並同意';

  @override
  String get andWord => '與';

  @override
  String get pleaseAgreeToPolicies => '請先同意服務條款與隱私權政策後再繼續。';

  @override
  String get vpnDisclosureTitle => 'VPN 服務與隱私聲明';

  @override
  String get vpnDisclosureBody =>
      'LongyunVPN 使用 Android 系統 VpnService 建立裝置層級的加密通道，以提供安全私密的網路連線。我們不會記錄您的瀏覽活動，也不會為廣告目的重新導向流量。帳號電子郵件與訂閱資訊僅用於身分驗證與服務提供。';

  @override
  String get deleteAccount => '刪除帳號';

  @override
  String get deleteAccountSubtitle => '永久刪除您的帳號與相關資料';

  @override
  String get deleteAccountConfirmTitle => '確定刪除帳號？';

  @override
  String deleteAccountConfirmBody(Object email) {
    return '此操作將為 $email 提交永久刪除帳號申請。您的帳號資料、作用中工作階段與訂閱資料將在 72 小時內永久清除，且無法復原。';
  }

  @override
  String get deleteAccountSubmitted => '已提交帳號刪除申請，您已登出。';

  @override
  String get deleteAccountSubmitFailed => '無法自動提交申請，您可以前往官方網站的刪除頁面完成操作。';

  @override
  String get openWebDeletionPage => '開啟網頁刪除頁面';

  @override
  String get playStorePlanManagementHint =>
      '訂閱透過您現有的 LongyunVPN 帳號管理。變更後請點擊「重新整理」以同步存取權限。';

  @override
  String get subscriptionStatusTitle => '訂閱狀態';

  @override
  String get generalSection => '一般設定';

  @override
  String get connectionSection => '連線設定';

  @override
  String get diagnosticsAndMoreSection => '診斷與更多';

  @override
  String get blockQuic => '封鎖 QUIC (HTTP/3)';

  @override
  String get blockQuicDesc => '在規則模式和全域模式下封鎖 UDP 443 連接埠的流量。應用程式可能會改用 TCP。';

  @override
  String get accountAndSecuritySection => '帳號與安全';

  @override
  String get activeSessions => '作用中工作階段';

  @override
  String get changePassword => '變更密碼';

  @override
  String get expiryEmailReminders => '到期電子郵件提醒';

  @override
  String get lowTrafficEmailReminders => '低流量電子郵件提醒';

  @override
  String get subscriptionCountdown => '訂閱倒數計時';

  @override
  String get countdownDays => '天';

  @override
  String get countdownHours => '小時';

  @override
  String get countdownMinutes => '分鐘';

  @override
  String get countdownSeconds => '秒';

  @override
  String get vpnDisclosureBodyDesktop =>
      'LongyunVPN 在您的電腦上建立加密代理或 TUN 隧道，以提供私密安全的網路連線。我們不會記錄您的瀏覽活動或將流量用於廣告重新導向。帳戶電子郵件與訂閱中繼資料僅用於身分驗證和提供服務。';

  @override
  String get systemProxyDescDesktop => '設定系統代理以透過 LongyunVPN 轉發流量';

  @override
  String get systemProxyFailed => '啟用系統代理失敗';

  @override
  String get invalidFormatTip => '格式無效';

  @override
  String get loopbackToolMissing => '找不到迴圈工具';
}
