// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get androidVpnTitle => 'VPN とプライバシー';

  @override
  String get androidTunnelNotice =>
      'LongyunVPN は Android の VpnService を使い、対象アプリの通信と宛先アドレスを暗号化されたトンネル経由で選択した VPN サーバーに送信します。対象外のアプリと直接接続には通常のネットワークを使います。\n\n接続台数の制限と不正利用の防止のため、IP アドレスを一時的に使用します。アップロードとダウンロードの両方を通信量に算入します。\n\n接続地域を表示するため、IP 確認時にネットワークまたは VPN の IP アドレスを ipwho.is に送信します。接続はいつでも解除できます。';

  @override
  String get declineVpn => '拒否';

  @override
  String get allowVpn => 'VPN を許可';

  @override
  String get appListNotice =>
      'VPN を使うアプリの選択のため、LongyunVPN はランチャーに表示されるアプリの一覧を読み取ります。一覧は端末内で経路設定に使用します。';

  @override
  String get showApps => 'アプリを表示';

  @override
  String get probeNotice =>
      'このテストでは ipify と Google の DNS および STUN サービスに接続します。経路により、通常の IP または VPN の出口 IP が相手に伝わります。';

  @override
  String get rule => 'ルール';

  @override
  String get global => 'グローバル';

  @override
  String get direct => 'ダイレクト';

  @override
  String get dashboard => 'ダッシュボード';

  @override
  String get proxies => 'サーバー';

  @override
  String get premium => 'プレミアム';

  @override
  String get profile => 'プロファイル';

  @override
  String get profiles => 'プロファイル一覧';

  @override
  String get tools => 'ツール';

  @override
  String get logs => 'ログ';

  @override
  String get logsDesc => 'ログキャプチャ記録';

  @override
  String get resources => 'リソース';

  @override
  String get resourcesDesc => '外部リソース関連情報';

  @override
  String get trafficUsage => 'トラフィック使用量';

  @override
  String get networkSpeed => 'ネットワーク速度';

  @override
  String get outboundMode => 'アウトバウンドモード';

  @override
  String get networkDetection => 'ネットワーク検出';

  @override
  String get upload => 'アップロード';

  @override
  String get download => 'ダウンロード';

  @override
  String get nullProfileDesc => 'プロファイルがありません。追加してください';

  @override
  String get settings => '設定';

  @override
  String get language => '言語';

  @override
  String get defaultText => 'デフォルト';

  @override
  String get more => '詳細';

  @override
  String get other => 'その他';

  @override
  String get about => 'について';

  @override
  String get en => '英語';

  @override
  String get ja => '日本語';

  @override
  String get ru => 'ロシア語';

  @override
  String get zh_CN => '簡体字中国語';

  @override
  String get zh_TW => '繁体字中国語';

  @override
  String get ko => '韓国語';

  @override
  String get vi => 'ベトナム語';

  @override
  String get bn => 'ベンガル語';

  @override
  String get theme => 'テーマ';

  @override
  String get themeDesc => 'ダークモードの設定、色の調整';

  @override
  String get overrideConfig => '上書き';

  @override
  String get allowLan => 'LANを許可';

  @override
  String get allowLanDesc => 'LAN経由でのプロキシアクセスを許可';

  @override
  String get tun => 'TUN';

  @override
  String get tunDesc => '管理者モードでのみ有効';

  @override
  String get minimizeOnExit => '終了時に最小化';

  @override
  String get minimizeOnExitDesc => 'システムの終了イベントを変更';

  @override
  String get autoLaunch => '自動起動';

  @override
  String get autoLaunchDesc => 'システムの自動起動に従う';

  @override
  String get silentLaunch => 'バックグラウンド起動';

  @override
  String get silentLaunchDesc => 'バックグラウンドで起動';

  @override
  String get autoRun => '自動実行';

  @override
  String get autoRunDesc => 'アプリ起動時に自動実行';

  @override
  String get logcat => 'ログキャット';

  @override
  String get logcatDesc => '無効化するとログエントリを非表示';

  @override
  String get autoCheckUpdate => '自動更新チェック';

  @override
  String get autoCheckUpdateDesc => '起動時に更新を自動チェック';

  @override
  String get accessControl => 'アクセス制御';

  @override
  String get accessControlDesc => 'アプリケーションのプロキシアクセスを設定';

  @override
  String get application => 'アプリケーション';

  @override
  String get applicationDesc => 'アプリ関連設定を変更';

  @override
  String get edit => '編集';

  @override
  String get confirm => '確認';

  @override
  String get update => '更新';

  @override
  String get add => '追加';

  @override
  String get save => '保存';

  @override
  String get delete => '削除';

  @override
  String get seconds => '秒';

  @override
  String get qrcode => 'QRコード';

  @override
  String get qrcodeDesc => 'QRコードをスキャンしてプロファイルを取得';

  @override
  String get url => 'URL';

  @override
  String get urlDesc => 'URL経由でプロファイルを取得';

  @override
  String get file => 'ファイル';

  @override
  String get fileDesc => 'プロファイルを直接アップロード';

  @override
  String get name => '名前';

  @override
  String get profileNameNullValidationDesc => 'プロファイル名を入力してください';

  @override
  String get profileUrlNullValidationDesc => 'プロファイルURLを入力してください';

  @override
  String get profileUrlInvalidValidationDesc => '有効なプロファイルURLを入力してください';

  @override
  String get autoUpdate => '自動更新';

  @override
  String get autoUpdateInterval => '自動更新間隔（分）';

  @override
  String get profileAutoUpdateIntervalNullValidationDesc => '自動更新間隔を入力してください';

  @override
  String get profileAutoUpdateIntervalInvalidValidationDesc =>
      '有効な間隔形式を入力してください';

  @override
  String get themeMode => 'テーマモード';

  @override
  String get themeColor => 'テーマカラー';

  @override
  String get preview => 'プレビュー';

  @override
  String get auto => '自動';

  @override
  String get light => 'ライト';

  @override
  String get dark => 'ダーク';

  @override
  String get importFromURL => 'URLからインポート';

  @override
  String get submit => '送信';

  @override
  String get doYouWantToPass => '通過させますか？';

  @override
  String get create => '作成';

  @override
  String get pleaseUploadValidQrcode => '有効なQRコードをアップロードしてください';

  @override
  String get blacklistMode => 'ブラックリストモード';

  @override
  String get whitelistMode => 'ホワイトリストモード';

  @override
  String get selectAll => 'すべて選択';

  @override
  String get cancelSelectAll => '全選択解除';

  @override
  String get appAccessControl => 'アプリアクセス制御';

  @override
  String get accessControlAllowDesc => '選択したアプリのみVPNを許可';

  @override
  String get accessControlNotAllowDesc => '選択したアプリをVPNから除外';

  @override
  String get selected => '選択済み';

  @override
  String get proxyPort => 'プロキシポート';

  @override
  String get port => 'ポート';

  @override
  String get logLevel => 'ログレベル';

  @override
  String get show => '表示';

  @override
  String get hide => '非表示';

  @override
  String get exit => '終了';

  @override
  String get systemProxy => 'システムプロキシ';

  @override
  String get project => 'プロジェクト';

  @override
  String get core => 'コア';

  @override
  String get tabAnimation => 'タブアニメーション';

  @override
  String get desc =>
      'LongyunVPN は、オンラインプライバシーを保護し、インターネット体験を向上させるため、高速で安全かつ信頼性の高い VPN サービスを提供します。最適化されたサーバーと最新のセキュリティ技術により、どこからでも安全に接続し、自由にインターネットへアクセスできます。\n\n私たちの目標は、シンプルで安定した信頼できる VPN を提供し、より良いオンライン体験のために改善を続けることです。';

  @override
  String get startVpn => 'VPNを開始中...';

  @override
  String get stopVpn => 'VPNを停止中...';

  @override
  String get compatible => '互換モード';

  @override
  String get notSelectedTip => '現在のプロキシグループは選択できません';

  @override
  String get tip => 'ヒント';

  @override
  String get account => 'アカウント';

  @override
  String get backup => 'バックアップ';

  @override
  String get backupSuccess => 'バックアップ成功';

  @override
  String get noInfo => '情報なし';

  @override
  String get pleaseBindWebDAV => 'WebDAVをバインドしてください';

  @override
  String get bind => 'バインド';

  @override
  String get connectivity => '接続性：';

  @override
  String get webDAVConfiguration => 'WebDAV設定';

  @override
  String get address => 'アドレス';

  @override
  String get addressHelp => 'WebDAVサーバーアドレス';

  @override
  String get addressTip => '有効なWebDAVアドレスを入力';

  @override
  String get password => 'パスワード';

  @override
  String get checkUpdate => '更新を確認';

  @override
  String get rateUs => 'アプリを評価する';

  @override
  String get googlePlayUnavailable => 'Google Play を開けませんでした。もう一度お試しください。';

  @override
  String get discoverNewVersion => '新バージョンを発見';

  @override
  String get checkUpdateError => 'アプリは最新版です';

  @override
  String get checkUpdateFailed => 'アップデートを確認できませんでした';

  @override
  String get pruneCacheDone => 'キャッシュを整理しました';

  @override
  String get logsTestDone => 'テストログを追加しました';

  @override
  String get goDownload => 'ダウンロードへ';

  @override
  String get unknown => '不明';

  @override
  String get country => '国';

  @override
  String get search => '検索';

  @override
  String get allowBypass => 'アプリがVPNをバイパスすることを許可';

  @override
  String get allowBypassDesc => '有効化すると一部アプリがVPNをバイパス';

  @override
  String get externalController => '外部コントローラー';

  @override
  String get externalControllerDesc => '有効化するとClashコアをポート9090で制御可能';

  @override
  String get ipv6Desc => '有効化するとIPv6トラフィックを受信可能';

  @override
  String get app => 'アプリ';

  @override
  String get general => '一般';

  @override
  String get systemProxyDesc => 'HTTPプロキシをVpnServiceに接続';

  @override
  String get unifiedDelay => '統一遅延';

  @override
  String get unifiedDelayDesc => 'ハンドシェイクなどの余分な遅延を削除';

  @override
  String get tcpConcurrent => 'TCP並列処理';

  @override
  String get tcpConcurrentDesc => 'TCP並列処理を許可';

  @override
  String get geodataLoader => 'Geo低メモリモード';

  @override
  String get geodataLoaderDesc => '有効化するとGeo低メモリローダーを使用';

  @override
  String get requests => 'リクエスト';

  @override
  String get requestsDesc => '最近のリクエスト記録を表示';

  @override
  String get findProcessMode => 'プロセス検出';

  @override
  String get init => '初期化';

  @override
  String get infiniteTime => '長期有効';

  @override
  String get connections => '接続';

  @override
  String get connectionsDesc => '現在の接続データを表示';

  @override
  String get intranetIP => 'イントラネットIP';

  @override
  String get view => '表示';

  @override
  String get cut => '切り取り';

  @override
  String get copy => 'コピー';

  @override
  String get paste => '貼り付け';

  @override
  String get testUrl => 'URLテスト';

  @override
  String get sync => '同期';

  @override
  String get exclude => '最近のタスクから非表示';

  @override
  String get excludeDesc => 'アプリがバックグラウンド時に最近のタスクから非表示';

  @override
  String get expand => '標準';

  @override
  String get shrink => '縮小';

  @override
  String get min => '最小化';

  @override
  String get tab => 'タブ';

  @override
  String get list => 'リスト';

  @override
  String get delay => '遅延';

  @override
  String get style => 'スタイル';

  @override
  String get size => 'サイズ';

  @override
  String get sort => '並び替え';

  @override
  String get columns => '列';

  @override
  String get proxyGroup => 'プロキシグループ';

  @override
  String get go => '移動';

  @override
  String get externalLink => '外部リンク';

  @override
  String get otherContributors => 'その他の貢献者';

  @override
  String get autoCloseConnections => '接続を自動閉じる';

  @override
  String get autoCloseConnectionsDesc => 'ノード変更後に接続を自動閉じる';

  @override
  String get onlyStatisticsProxy => 'プロキシのみ統計';

  @override
  String get onlyStatisticsProxyDesc => '有効化するとプロキシトラフィックのみ統計';

  @override
  String get pureBlackMode => '純黒モード';

  @override
  String get keepAliveIntervalDesc => 'TCPキープアライブ間隔';

  @override
  String get entries => ' エントリ';

  @override
  String get local => 'ローカル';

  @override
  String get remote => 'リモート';

  @override
  String get remoteBackupDesc => 'WebDAVにデータをバックアップ';

  @override
  String get localBackupDesc => 'ローカルにデータをバックアップ';

  @override
  String get mode => 'モード';

  @override
  String get time => '時間';

  @override
  String get source => 'ソース';

  @override
  String get action => 'アクション';

  @override
  String get intelligentSelected => 'インテリジェント選択';

  @override
  String get clipboardImport => 'クリップボードからインポート';

  @override
  String get clipboardExport => 'クリップボードにエクスポート';

  @override
  String get layout => 'レイアウト';

  @override
  String get tight => '密';

  @override
  String get standard => '標準';

  @override
  String get loose => '疎';

  @override
  String get profilesSort => 'プロファイルの並び替え';

  @override
  String get start => '開始';

  @override
  String get stop => '停止';

  @override
  String get dnsDesc => 'DNS関連設定の更新';

  @override
  String get key => 'キー';

  @override
  String get value => '値';

  @override
  String get hostsDesc => 'ホストを追加';

  @override
  String get vpnTip => '変更はVPN再起動後に有効';

  @override
  String get vpnEnableDesc => 'VpnService経由で全システムトラフィックをルーティング';

  @override
  String get options => 'オプション';

  @override
  String get loopback => 'ループバック解除ツール';

  @override
  String get loopbackDesc => 'UWPループバック解除用';

  @override
  String get providers => 'プロバイダー';

  @override
  String get proxyProviders => 'プロキシプロバイダー';

  @override
  String get ruleProviders => 'ルールプロバイダー';

  @override
  String get overrideDns => 'DNS上書き';

  @override
  String get overrideDnsDesc => '有効化するとプロファイルのDNS設定を上書き';

  @override
  String get status => 'ステータス';

  @override
  String get statusDesc => '無効時はシステムDNSを使用';

  @override
  String get preferH3Desc => 'DOHのHTTP/3を優先使用';

  @override
  String get respectRules => 'ルール尊重';

  @override
  String get respectRulesDesc => 'DNS接続がルールに従う（proxy-server-nameserverの設定が必要）';

  @override
  String get dnsMode => 'DNSモード';

  @override
  String get fakeipRange => 'Fakeip範囲';

  @override
  String get fakeipFilter => 'Fakeipフィルター';

  @override
  String get defaultNameserver => 'デフォルトネームサーバー';

  @override
  String get defaultNameserverDesc => 'DNSサーバーの解決用';

  @override
  String get nameserver => 'ネームサーバー';

  @override
  String get nameserverDesc => 'ドメイン解決用';

  @override
  String get useHosts => 'ホストを使用';

  @override
  String get useSystemHosts => 'システムホストを使用';

  @override
  String get nameserverPolicy => 'ネームサーバーポリシー';

  @override
  String get nameserverPolicyDesc => '対応するネームサーバーポリシーを指定';

  @override
  String get proxyNameserver => 'プロキシネームサーバー';

  @override
  String get proxyNameserverDesc => 'プロキシノード解決用ドメイン';

  @override
  String get fallback => 'フォールバック';

  @override
  String get fallbackDesc => '通常はオフショアDNSを使用';

  @override
  String get fallbackFilter => 'フォールバックフィルター';

  @override
  String get geoipCode => 'GeoIPコード';

  @override
  String get ipcidr => 'IPCIDR';

  @override
  String get domain => 'ドメイン';

  @override
  String get reset => 'リセット';

  @override
  String get action_view => '表示/非表示';

  @override
  String get action_start => '開始/停止';

  @override
  String get action_mode => 'モード切替';

  @override
  String get action_proxy => 'システムプロキシ';

  @override
  String get action_tun => 'TUN';

  @override
  String get disclaimer => '免責事項';

  @override
  String get disclaimerDesc =>
      'LongyunVPN は、安全でプライベート、かつ信頼性の高いインターネット接続を提供するために設計された VPN サービスです。本サービスは、プライバシー保護、安全なブラウジング、通信品質の向上など、適法な目的での利用を想定しています。\n\n利用者は、LongyunVPN の利用にあたり、自身の国または地域の法令を遵守する責任を負います。LongyunVPN は、違法行為、不正利用、法令違反を推奨も支援もしません。\n\nLongyunVPN は、利用者による本サービスの不正利用、および VPN 接続を通じて行われた行為に起因するいかなる結果についても責任を負いません。本サービスを利用することにより、利用者は利用規約に従い、責任をもって VPN を利用することに同意したものとみなされます。';

  @override
  String get agree => '同意';

  @override
  String get hotkeyManagement => 'ホットキー管理';

  @override
  String get hotkeyManagementDesc => 'キーボードでアプリを制御';

  @override
  String get pressKeyboard => 'キーボードを押してください';

  @override
  String get inputCorrectHotkey => '正しいホットキーを入力';

  @override
  String get hotkeyConflict => 'ホットキー競合';

  @override
  String get remove => '削除';

  @override
  String get noHotKey => 'ホットキーなし';

  @override
  String get noNetwork => 'ネットワークなし';

  @override
  String get ipv6InboundDesc => 'IPv6インバウンドを許可';

  @override
  String get exportLogs => 'ログをエクスポート';

  @override
  String get copyEffectiveConfig => '有効な設定をコピー';

  @override
  String get exportEffectiveConfig => '有効な設定をエクスポート';

  @override
  String get exportCrashLog => 'クラッシュログをエクスポート';

  @override
  String get noCrashLog => 'クラッシュログはありません';

  @override
  String get exportSuccess => 'エクスポート成功';

  @override
  String get iconStyle => 'アイコンスタイル';

  @override
  String get onlyIcon => 'アイコンのみ';

  @override
  String get stackMode => 'スタックモード';

  @override
  String get network => 'ネットワーク';

  @override
  String get networkDesc => 'ネットワーク関連設定の変更';

  @override
  String get bypassDomain => 'バイパスドメイン';

  @override
  String get bypassDomainDesc => 'システムプロキシ有効時のみ適用';

  @override
  String get resetTip => 'リセットを確定';

  @override
  String get icon => 'アイコン';

  @override
  String get noData => 'データなし';

  @override
  String get fontFamily => 'フォントファミリー';

  @override
  String get toggle => 'トグル';

  @override
  String get system => 'システム';

  @override
  String get routeMode => 'ルートモード';

  @override
  String get routeMode_bypassPrivate => 'プライベートルートをバイパス';

  @override
  String get routeMode_config => '設定を使用';

  @override
  String get routeAddress => 'ルートアドレス';

  @override
  String get routeAddressDesc => 'ルートアドレスを設定';

  @override
  String get pleaseInputAdminPassword => '管理者パスワードを入力';

  @override
  String get copyEnvVar => '環境変数をコピー';

  @override
  String get memoryInfo => 'メモリ情報';

  @override
  String get cancel => 'キャンセル';

  @override
  String get fileIsUpdate => 'ファイルが変更されました。保存しますか？';

  @override
  String get profileHasUpdate => 'プロファイルが変更されました。自動更新を無効化しますか？';

  @override
  String get hasCacheChange => '変更をキャッシュしますか？';

  @override
  String get copySuccess => 'コピー成功';

  @override
  String get copyLink => 'リンクをコピー';

  @override
  String get exportFile => 'ファイルをエクスポート';

  @override
  String get cacheCorrupt => 'キャッシュが破損しています。クリアしますか？';

  @override
  String get detectionTip => 'サードパーティAPIに依存（参考値）';

  @override
  String get listen => 'リスン';

  @override
  String get undo => '元に戻す';

  @override
  String get redo => 'やり直す';

  @override
  String get none => 'なし';

  @override
  String get basicConfig => '基本設定';

  @override
  String get basicConfigDesc => '基本設定をグローバルに変更';

  @override
  String get advancedConfig => '高度な設定';

  @override
  String get advancedConfigDesc => '多様な設定を提供';

  @override
  String selectedCountTitle(Object count) {
    return '$count 項目が選択されています';
  }

  @override
  String get addRule => 'ルールを追加';

  @override
  String get ruleName => 'ルール名';

  @override
  String get content => '内容';

  @override
  String get subRule => 'サブルール';

  @override
  String get ruleTarget => 'ルール対象';

  @override
  String get sourceIp => '送信元IP';

  @override
  String get noResolve => 'IPを解決しない';

  @override
  String get saveChanges => '変更を保存しますか？';

  @override
  String get findProcessModeDesc => '有効化するとパフォーマンスが若干低下します';

  @override
  String get tabAnimationDesc => 'モバイル表示でのみ有効';

  @override
  String get colorSchemes => 'カラースキーム';

  @override
  String get palette => 'パレット';

  @override
  String get tonalSpotScheme => 'トーンスポット';

  @override
  String get fidelityScheme => 'ハイファイデリティー';

  @override
  String get monochromeScheme => 'モノクローム';

  @override
  String get neutralScheme => 'ニュートラル';

  @override
  String get vibrantScheme => 'ビブラント';

  @override
  String get expressiveScheme => 'エクスプレッシブ';

  @override
  String get contentScheme => 'コンテンツテーマ';

  @override
  String get rainbowScheme => 'レインボー';

  @override
  String get fruitSaladScheme => 'フルーツサラダ';

  @override
  String get developerMode => 'デベロッパーモード';

  @override
  String get developerModeEnableTip => 'デベロッパーモードが有効になりました。';

  @override
  String get messageTest => 'メッセージテスト';

  @override
  String get messageTestTip => 'これはメッセージです。';

  @override
  String get clearData => 'データを消去';

  @override
  String get textScale => 'テキストスケーリング';

  @override
  String get internet => 'インターネット';

  @override
  String get systemApp => 'システムアプリ';

  @override
  String get noNetworkApp => 'ネットワークなしアプリ';

  @override
  String get restoreStrategy => '復元ストラテジー';

  @override
  String get restoreStrategy_override => '上書き';

  @override
  String get restoreStrategy_compatible => '互換';

  @override
  String get logsTest => 'ログテスト';

  @override
  String emptyTip(Object label) {
    return '$labelは空欄にできません';
  }

  @override
  String urlTip(Object label) {
    return '$labelはURLである必要があります';
  }

  @override
  String numberTip(Object label) {
    return '$labelは数字でなければなりません';
  }

  @override
  String get interval => 'インターバル';

  @override
  String existsTip(Object label) {
    return '現在の$labelは既に存在しています';
  }

  @override
  String deleteTip(Object label) {
    return '現在の$labelを削除してもよろしいですか？';
  }

  @override
  String deleteMultipTip(Object label) {
    return '選択された$labelを削除してもよろしいですか？';
  }

  @override
  String nullTip(Object label) {
    return 'まだ$labelはありません';
  }

  @override
  String get script => 'スクリプト';

  @override
  String get color => 'カラー';

  @override
  String get rename => 'リネーム';

  @override
  String get unnamed => '無題';

  @override
  String get pleaseEnterScriptName => 'スクリプト名を入力してください';

  @override
  String get mixedPort => '混合ポート';

  @override
  String get socksPort => 'Socksポート';

  @override
  String get redirPort => 'Redirポート';

  @override
  String get tproxyPort => 'Tproxyポート';

  @override
  String portTip(Object label) {
    return '$label は 1024 から 65535 の間でなければなりません';
  }

  @override
  String get portConflictTip => '別のポートを入力してください';

  @override
  String get import => 'インポート';

  @override
  String get importFile => 'ファイルからインポート';

  @override
  String get importUrl => 'URLからインポート';

  @override
  String get autoSetSystemDns => 'オートセットシステムDNS';

  @override
  String details(Object label) {
    return '$label詳細';
  }

  @override
  String get creationTime => '作成時間';

  @override
  String get process => 'プロセス';

  @override
  String get host => 'ホスト';

  @override
  String get destination => '宛先';

  @override
  String get destinationGeoIP => '宛先地理情報';

  @override
  String get destinationIPASN => '宛先IP ASN';

  @override
  String get specialProxy => '特殊プロキシ';

  @override
  String get specialRules => '特殊ルール';

  @override
  String get remoteDestination => 'リモート宛先';

  @override
  String get networkType => 'ネットワーク種別';

  @override
  String get proxyChains => 'プロキシチェーン';

  @override
  String get log => 'ログ';

  @override
  String get connection => '接続';

  @override
  String get request => 'リクエスト';

  @override
  String get connected => '接続済み';

  @override
  String get disconnected => '切断済み';

  @override
  String get connecting => '接続中...';

  @override
  String get restartCoreTip => 'コアを再起動してもよろしいですか？';

  @override
  String get forceRestartCoreTip => 'コアを強制再起動してもよろしいですか？';

  @override
  String get dnsHijacking => 'DNSハイジャッキング';

  @override
  String get coreStatus => 'コアステータス';

  @override
  String get coreStartFailed => 'VPNコアを起動できませんでした。もう一度お試しください。';

  @override
  String get appendSystemDns => 'システムDNSを追加';

  @override
  String get appendSystemDnsTip => '設定にシステムDNSを強制的に追加します';

  @override
  String get editRule => 'ルールを編集';

  @override
  String get overrideMode => '上書きモード';

  @override
  String get standardModeDesc => '標準モード、基本設定を上書きし、シンプルなルール追加機能を提供';

  @override
  String get scriptModeDesc => 'スクリプトモード、外部拡張スクリプトを使用し、ワンクリックで設定を上書きする機能を提供';

  @override
  String get addedRules => '追加ルール';

  @override
  String get controlGlobalAddedRules => 'グローバル追加ルールを制御';

  @override
  String get overrideScript => '上書きスクリプト';

  @override
  String get goToConfigureScript => 'スクリプト設定に移動';

  @override
  String get editGlobalRules => 'グローバルルールを編集';

  @override
  String get externalFetch => '外部取得';

  @override
  String get confirmClearAllData => 'すべてのデータをクリアしてもよろしいですか？';

  @override
  String get loading => '読み込み中...';

  @override
  String get loadTest => '読み込みテスト';

  @override
  String yearsAgo(num count) {
    return '$count年前';
  }

  @override
  String monthsAgo(num count) {
    return '$countヶ月前';
  }

  @override
  String daysAgo(num count) {
    return '$count日前';
  }

  @override
  String hoursAgo(num count) {
    return '$count時間前';
  }

  @override
  String minutesAgo(num count) {
    return '$count分前';
  }

  @override
  String get justNow => 'たった今';

  @override
  String get noLongerRemind => '今後表示しない';

  @override
  String get skipThisVersion => 'このバージョンをスキップ';

  @override
  String get accessControlSettings => 'アクセス制御設定';

  @override
  String get turnOn => 'オン';

  @override
  String get turnOff => 'オフ';

  @override
  String get vpnConfigChangeDetected => 'VPN設定の変更が検出されました';

  @override
  String get restart => '再起動';

  @override
  String get speedStatistics => '速度統計';

  @override
  String get resetPageChangesTip => '現在のページに変更があります。リセットしてもよろしいですか？';

  @override
  String get overwriteTypeCustom => 'カスタム';

  @override
  String get overwriteTypeCustomDesc => 'カスタムモード、プロキシグループとルールを完全にカスタマイズ可能';

  @override
  String get unknownNetworkError => '不明なネットワークエラー';

  @override
  String get restoreException => '復元例外';

  @override
  String get networkException => 'ネットワーク例外、接続を確認してもう一度お試しください';

  @override
  String get invalidBackupFile => '無効なバックアップファイル';

  @override
  String get pruneCache => 'キャッシュの削除';

  @override
  String get backupAndRestore => 'バックアップと復元';

  @override
  String get backupAndRestoreDesc => 'WebDAVまたはファイルを介してデータを同期する';

  @override
  String get restore => '復元';

  @override
  String get restoreSuccess => '復元に成功しました';

  @override
  String get restoreFromWebDAVDesc => 'WebDAVを介してデータを復元する';

  @override
  String get restoreFromFileDesc => 'ファイルを介してデータを復元する';

  @override
  String get restoreOnlyConfig => '設定ファイルのみを復元する';

  @override
  String get restoreAllData => 'すべてのデータを復元する';

  @override
  String get addProfile => 'プロファイルを追加';

  @override
  String get delayTest => '遅延テスト';

  @override
  String get proxyGroupEmpty => 'プロキシグループが空です';

  @override
  String get proxyGroupNameEmpty => 'プロキシグループ名は空にできません';

  @override
  String get proxyGroupNameDuplicate => 'プロキシグループ名が重複しています';

  @override
  String get confirmExitWindow => '現在のウィンドウを閉じてもよろしいですか？';

  @override
  String get dataChangedSave => 'データの変更が検出されました。保存しますか？';

  @override
  String get selectProxyProviders => 'プロキシプロバイダーを選択';

  @override
  String get proxyFilter => 'プロキシフィルター';

  @override
  String get optional => 'オプション';

  @override
  String get maxFailedTimes => '最大失敗回数';

  @override
  String get testInterval => 'テスト間隔';

  @override
  String get excludeProxyFilter => '除外プロキシフィルター';

  @override
  String get excludeType => '除外タイプ';

  @override
  String get expectedStatus => '期待されるステータス';

  @override
  String get selectProxies => 'プロキシを選択';

  @override
  String get inputProxyGroupName => 'プロキシグループ名を入力';

  @override
  String get hideFromList => 'リストから隠す';

  @override
  String get testWhenUsed => '使用時にテスト';

  @override
  String get disableUDP => 'UDPを無効化';

  @override
  String get confirmDeleteProxyGroup => '現在のプロキシグループを削除してもよろしいですか？';

  @override
  String get ruleEmpty => 'ルールが空です';

  @override
  String get inputRuleContent => 'ルール内容を入力';

  @override
  String get ruleSet => 'ルールセット';

  @override
  String get selectRuleSet => 'ルールセットを選択してください';

  @override
  String get splitStrategy => '分流戦略';

  @override
  String get selectSplitStrategy => '分流戦略を選択してください';

  @override
  String get selectSubRule => 'サブルールを選択してください';

  @override
  String get noResolveHostname => 'ホスト名を解決しない';

  @override
  String get matchSourceIp => '送信元IPをマッチング';

  @override
  String get basicInfo => '基本情報';

  @override
  String get additionalParameters => '追加パラメータ';

  @override
  String get proxyType => 'プロキシタイプ';

  @override
  String get basicStrategy => '基本戦略';

  @override
  String get editProxy => 'プロキシを編集';

  @override
  String get includeAllProxyProviders => 'すべてのプロキシプロバイダーを含める';

  @override
  String get includeAllProxyProvidersTip => '有効にすると、インポートされたプロキシプロバイダーを上書きします';

  @override
  String get addProxyProviders => 'プロキシプロバイダーを追加';

  @override
  String get includeAllProxies => 'すべてのプロキシを含める';

  @override
  String get includeAllProxiesTip =>
      'プロキシグループに含まれないすべてのプロキシをインポートします。下でさらにプロキシグループを追加できます';

  @override
  String get proxiesEmpty => 'プロキシが空です';

  @override
  String get addProxies => 'プロキシを追加';

  @override
  String get addProxyGroup => 'プロキシグループを追加';

  @override
  String get editProxyGroup => 'プロキシグループを編集';

  @override
  String get confirmOverwriteTip => '確認後、既存のデータは上書きされます';

  @override
  String get configDataDetected => '設定内にデータが検出されました';

  @override
  String get quickFill => 'クイック入力';

  @override
  String get iconUrl => 'アイコンURL';

  @override
  String get iconRecords => 'アイコン履歴';

  @override
  String get noRecords => '履歴なし';

  @override
  String get custom => 'カスタム';

  @override
  String get ruleActionDomainDesc => '完全なドメインをマッチング';

  @override
  String get ruleActionDomainSuffixDesc => 'ドメイン接尾辞をマッチング';

  @override
  String get ruleActionDomainKeywordDesc => 'ドメインキーワードをマッチング';

  @override
  String get ruleActionDomainRegexDesc => 'ワイルドカードマッチング（*と?のみサポート）';

  @override
  String get ruleActionGeositeDesc => 'Match domains within Geosite';

  @override
  String get ruleActionIpCidrDesc => 'IPアドレス範囲をマッチング';

  @override
  String get ruleActionIpCidr6Desc => 'IPアドレス範囲をマッチング（IP-CIDR6はエイリアスです）';

  @override
  String get ruleActionIpSuffixDesc => 'IP接尾辞範囲をマッチング';

  @override
  String get ruleActionIpAsnDesc => 'IPのASNをマッチング';

  @override
  String get ruleActionGeoipDesc => 'IPの国コードをマッチング';

  @override
  String get ruleActionSrcGeoipDesc => '送信元IPの国コードをマッチング';

  @override
  String get ruleActionSrcIpAsnDesc => '送信元IPのASNをマッチング';

  @override
  String get ruleActionSrcIpCidrDesc => '送信元IPアドレス範囲をマッチング';

  @override
  String get ruleActionSrcIpSuffixDesc => '送信元IP接尾辞範囲をマッチング';

  @override
  String get ruleActionDstPortDesc => '宛先ポート範囲をマッチング';

  @override
  String get ruleActionSrcPortDesc => '送信元ポート範囲をマッチング';

  @override
  String get ruleActionInPortDesc => 'インバウンドポートをマッチング';

  @override
  String get ruleActionInTypeDesc => 'インバウンドタイプをマッチング';

  @override
  String get ruleActionInUserDesc => 'インバウンドユーザー名をマッチング（/で複数指定可）';

  @override
  String get ruleActionInNameDesc => 'インバウンド名をマッチング';

  @override
  String get ruleActionProcessPathDesc => 'フルプロセスパスでマッチング';

  @override
  String get ruleActionProcessPathRegexDesc => 'プロセスパス正規表現でマッチング';

  @override
  String get ruleActionProcessNameDesc => 'プロセス名でマッチング（Androidではパッケージ名）';

  @override
  String get ruleActionProcessNameRegexDesc =>
      'プロセス名正規表現でマッチング（Androidではパッケージ名）';

  @override
  String get ruleActionUidDesc => 'Linux USER IDをマッチング';

  @override
  String get ruleActionNetworkDesc => 'TCPまたはUDPをマッチング';

  @override
  String get ruleActionDscpDesc => 'DSCPマークをマッチング (tproxy udp inboundのみ)';

  @override
  String get ruleActionRuleSetDesc => 'ルールセットを参照。rule-providersの設定が必要';

  @override
  String get ruleActionAndDesc => '論理ルール AND';

  @override
  String get ruleActionOrDesc => '論理ルール OR';

  @override
  String get ruleActionNotDesc => '論理ルール NOT';

  @override
  String get ruleActionSubRuleDesc => 'サブルールにマッチング。括弧の使用に注意';

  @override
  String get ruleActionMatchDesc => 'すべてのリクエストにマッチ（条件なし）';

  @override
  String get subRuleEmpty => 'サブルールが空です';

  @override
  String get proxyProvidersNotEmpty => 'プロキシプロバイダーは空にできません';

  @override
  String get contentNotEmpty => '内容は空にできません';

  @override
  String get subRuleNotEmpty => 'サブルールは空にできません';

  @override
  String get splitStrategyNotEmpty => '分流戦略は空にできません';

  @override
  String get proxyProvidersEmpty => 'プロキシプロバイダーが空です';

  @override
  String get timeout => 'タイムアウト';

  @override
  String invalidSubRule(Object subRule) {
    return '$subRule は無効なSUB_RULEです';
  }

  @override
  String invalidPolicy(Object target) {
    return '$target は無効なポリシーです';
  }

  @override
  String invalidProxyProvider(Object providerName) {
    return '$providerName は無効なプロキシプロバイダーです';
  }

  @override
  String invalidProxy(Object proxyName) {
    return '$proxyName は無効なプロキシです';
  }

  @override
  String get proxyGroupDetectedAbnormal => '現在のプロキシグループが異常であることを検出しました';

  @override
  String get proxyProviderDetectedAbnormal => '選択されたプロキシプロバイダーに異常があることを検出しました';

  @override
  String get proxyDetectedAbnormal => '選択されたプロキシに異常があることを検出しました';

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
  String get batteryOptimizationStatusTip => 'システムの影響により、この状態は必ずしも正確とは限りません。';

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
      '位置情報の権限が拒否されたため、現在の Wi-Fi 名を取得できません。システム設定で位置情報の権限を手動で有効にしてください。';

  @override
  String get addSsid => 'SSIDを追加';

  @override
  String get editSsid => 'SSIDを編集';

  @override
  String get authorized => '許可済み';

  @override
  String get tapToAuthorize => 'タップして許可';

  @override
  String get suspended => '一時停止中...';

  @override
  String get signIn => 'サインイン';

  @override
  String get email => 'メールアドレス';

  @override
  String get logIn => 'ログイン';

  @override
  String get noAccountSignUp => 'アカウントをお持ちでないですか？登録';

  @override
  String get signUp => '登録';

  @override
  String get emailRequired => 'メールアドレスを入力してください。';

  @override
  String get emailInvalid => '有効なメールアドレスを入力してください。';

  @override
  String emailDomainNotAllowed(Object domains) {
    return 'このメールドメインは使用できません。利用可能：$domains';
  }

  @override
  String get passwordRequired => 'パスワードを入力してください。';

  @override
  String get passwordTooShort => 'パスワードは8文字以上で入力してください。';

  @override
  String get passwordsDoNotMatch => 'パスワードが一致しません。';

  @override
  String get verificationCodeRequired => '認証コードを入力してください。';

  @override
  String signupConfigError(Object error) {
    return '登録設定を読み込めませんでした：$error';
  }

  @override
  String get verificationCode => '認証コード';

  @override
  String get sendCode => 'コードを送信';

  @override
  String get confirmPassword => 'パスワード（確認）';

  @override
  String get invitationCodeRequired => '招待コードを入力してください。';

  @override
  String get invitationCode => '招待コード';

  @override
  String get invitationCodeOptional => '招待コード（任意）';

  @override
  String get alreadyHaveAccountSignIn => 'すでにアカウントをお持ちですか？サインイン';

  @override
  String get refresh => '更新';

  @override
  String get retry => '再試行';

  @override
  String get buy => '購入';

  @override
  String get renew => '継続';

  @override
  String get currentPlan => '現在のプラン';

  @override
  String get resetTraffic => '通信量をリセット';

  @override
  String get noPlansAvailable => '利用可能なプランがありません。';

  @override
  String get noPaymentMethods => '利用可能な支払い方法がありません。';

  @override
  String get completePaymentInBrowser => 'ブラウザで支払いを完了し、「支払い済み」をタップしてください。';

  @override
  String get noActiveSubscriptionYet => '有効なサブスクリプションがまだありません。しばらくしてからお試しください。';

  @override
  String get subscriptionActiveImported => 'サブスクリプションが有効になり、プロファイルをインポートしました。';

  @override
  String get subscriptionActive => 'サブスクリプション有効';

  @override
  String get noSubscription => 'サブスクリプションなし';

  @override
  String get lifetimePlan => '永久プラン';

  @override
  String expiresDate(Object date) {
    return '有効期限：$date';
  }

  @override
  String get noActivePlanChoose => '有効なプランがありません — 下から選択して接続してください。';

  @override
  String get waitingForPayment => '支払いを待っています。支払い後、下をタップして有効化してください。';

  @override
  String get ivePaid => '支払い済み';

  @override
  String get checkout => 'お支払い';

  @override
  String get paymentMethod => '支払い方法';

  @override
  String get couponCodeOptional => 'クーポンコード（任意）';

  @override
  String get continueToPayment => '支払いに進む';

  @override
  String get periodMonthly => '月額';

  @override
  String get periodQuarterly => '3か月';

  @override
  String get periodHalfYearly => '半年';

  @override
  String get periodYearly => '年額';

  @override
  String get periodTwoYears => '2年';

  @override
  String get periodThreeYears => '3年';

  @override
  String get periodOneTime => '買い切り';

  @override
  String get diagnostics => '診断';

  @override
  String get diagnosticsDesc => 'ノードごとの TCP・DNS・プロキシ遅延テスト';

  @override
  String get copyReport => 'レポートをコピー';

  @override
  String get fastTcpPing => '高速 TCP Ping（端末 → ノード）';

  @override
  String get runFullTests => '完全テストを実行';

  @override
  String get runTest => '実行';

  @override
  String get recheckExitIp => '出口 IP を再確認';

  @override
  String get stepDnsLookup => 'DNS 解決';

  @override
  String get stepTcpConnectivity => 'TCP 接続';

  @override
  String get stepTlsHandshake => 'TLS / HTTPS ハンドシェイク';

  @override
  String get stepHttpDelay => 'HTTP 遅延（プロキシ経由）';

  @override
  String get verdictTesting => 'テスト中…';

  @override
  String get verdictNotTested => '未テスト';

  @override
  String get verdictDnsFailed => '名前解決に失敗';

  @override
  String get verdictServerNotResponding => 'サーバー応答なし';

  @override
  String get verdictTlsFailed => 'セキュアハンドシェイク失敗';

  @override
  String get verdictCantPassTraffic => '通信できません';

  @override
  String get verdictHealthy => '正常';

  @override
  String get verdictIncomplete => '未完了';

  @override
  String get adviceDnsExplanation =>
      'このサーバーのアドレスを解決できませんでした。これはほぼ常に、サーバーではなくご利用のネットワークまたは DNS の問題です。';

  @override
  String get adviceDnsFix => 'ネットワーク接続を確認してから、サブスクリプションを更新してください。';

  @override
  String get adviceTcpExplanation =>
      'このサーバーはご利用のネットワークから応答しません。一時的に停止しているか、ISP/ファイアウォールによってブロックされている可能性があります。';

  @override
  String get adviceTcpFix =>
      '別のノードに切り替えてください。多くのノードが失敗する場合は、ネットワークを確認するかサポートにお問い合わせください。';

  @override
  String get adviceTlsExplanation =>
      'サーバーには到達できますが、セキュア（TLS/Reality）ハンドシェイクに失敗しました。サブスクリプション内のサーバーキーが古い可能性があります。';

  @override
  String get adviceTlsFix =>
      'サブスクリプションを更新してください。それでも失敗する場合は、ノードを切り替えるかサポートにお問い合わせください。';

  @override
  String get adviceHttpExplanation =>
      'このノードは接続できますが、経由してインターネットに到達できません。通常はそのノードの一時的なサーバー側ルーティングの問題です。';

  @override
  String get adviceHttpFix => '別のノードに切り替えてください。すべてのノードで続く場合は、サポートにお問い合わせください。';

  @override
  String get adviceHealthyExplanation => 'このノードは到達可能で、正常に通信できています。';

  @override
  String get adviceHealthyFix => '準備完了です — このノードを選択して接続してください。';

  @override
  String get adviceIncompleteExplanation => 'テストが完了しませんでした。';

  @override
  String get adviceIncompleteFix => 'もう一度実行してください。';

  @override
  String get exitIpChecking => '実際の出口 IP を確認中…';

  @override
  String get exitIpUnavailable => '出口 IP を取得できません — 現在のノードがインターネットに到達できません';

  @override
  String exitIpValue(Object value) {
    return '出口 IP：$value';
  }

  @override
  String nHealthy(Object count) {
    return '正常 $count 件';
  }

  @override
  String nFailing(Object count) {
    return '異常 $count 件';
  }

  @override
  String nTotal(Object count) {
    return '合計 $count 件';
  }

  @override
  String get tapToTest => '▶ をタップしてテスト';

  @override
  String get noNodesFound => '有効なプロファイルにノードがありません。';

  @override
  String get noActiveProfileImport =>
      '有効なプロファイルがありません。まずサブスクリプションをインポートしてください。';

  @override
  String get profileFileNotFound => 'プロファイルファイルが見つかりません。';

  @override
  String failedToReadNodes(Object error) {
    return 'ノードの読み込みに失敗しました：$error';
  }

  @override
  String get reportCopied => '診断レポートをクリップボードにコピーしました';

  @override
  String detailReachableMs(Object ms) {
    return '到達可能 — $ms ミリ秒';
  }

  @override
  String detailMsViaProxy(Object ms) {
    return 'プロキシ経由 $ms ミリ秒';
  }

  @override
  String get detailNoResponseProxy => 'プロキシ経由で応答なし';

  @override
  String get detailSkippedFastPing => 'スキップ（高速 Ping）';

  @override
  String get detailNoServerAddress => 'サーバーアドレスなし（プロバイダー型）';

  @override
  String detailDirectIp(Object server) {
    return '直接 IP（$server）— 解決不要';
  }

  @override
  String detailNoAddressRecords(Object server) {
    return '$server のアドレスレコードが見つかりません';
  }

  @override
  String get detailNoHostPort => 'ホスト:ポートがありません';

  @override
  String get detailTlsSkippedNoTcp => 'スキップ — サーバーに接続できませんでした';

  @override
  String get detailHandshakeOk => 'ハンドシェイク成功';

  @override
  String detailHandshakeOkCert(Object cn) {
    return 'ハンドシェイク成功（証明書：$cn）';
  }

  @override
  String get timedOut => 'タイムアウト';

  @override
  String get dataLabel => '通信量';

  @override
  String usedOfTotal(Object used, Object total) {
    return '$total 中 $used 使用';
  }

  @override
  String amountLeft(Object amount) {
    return '残り $amount';
  }

  @override
  String get planLabel => 'プラン';

  @override
  String get expires => '有効期限';

  @override
  String get devices => 'デバイス';

  @override
  String get balance => '残高';

  @override
  String get noExpiry => '無期限';

  @override
  String get lifetime => '永久';

  @override
  String nDaysLeft(Object count) {
    return '残り $count 日';
  }

  @override
  String get daysLeftLabel => '日';

  @override
  String get statusActive => '有効';

  @override
  String get statusExpiringSoon => 'まもなく期限切れ';

  @override
  String get statusExpired => '期限切れ';

  @override
  String get statusInactive => '無効';

  @override
  String get renewUpgrade => '継続 / アップグレード';

  @override
  String get getAPlan => 'プランを購入';

  @override
  String get logOut => 'ログアウト';

  @override
  String get renewNow => '今すぐ継続';

  @override
  String get managePlan => 'プランを管理';

  @override
  String get resetData => '通信量をリセット';

  @override
  String get currentVersion => '現在のバージョン';

  @override
  String get latestVersion => '最新バージョン';

  @override
  String get updateNow => '今すぐ更新';

  @override
  String get downloadingUpdate => '更新をダウンロード中…';

  @override
  String get installerLaunched => 'LongyunVPN を更新しています — アプリは自動的に再起動します。';

  @override
  String get updateDownloadFailed => 'ダウンロードに失敗しました。リリースページを開きます。';

  @override
  String get updateVerificationFailed => '更新の検証に失敗しました。リリースページを開きます。';

  @override
  String get installPermissionRequired =>
      '「不明なアプリのインストール」を許可してから、もう一度更新してください。';

  @override
  String reconnecting(Object current, Object total) {
    return '再接続中… ($current/$total)';
  }

  @override
  String get reconnectFailed => '自動再接続に失敗しました。タップして再試行します。';

  @override
  String get noActiveSubscription => '有効なサブスクリプションがありません';

  @override
  String get noSubscriptionServersMessage =>
      '有効な VPN プランがありません。\nプランを購入して VPN サーバーにアクセスしてください。';

  @override
  String get buyPremium => 'プレミアムを購入';

  @override
  String get nodeStatus => 'ノード状態';

  @override
  String get refreshStatus => '状態を更新';

  @override
  String get totalNodes => 'ノード総数';

  @override
  String get onlineNodes => 'オンラインノード';

  @override
  String get offlineNodes => 'オフラインノード';

  @override
  String get online => 'オンライン';

  @override
  String get offline => 'オフライン';

  @override
  String get noNodesAvailable => '利用可能なノードがありません';

  @override
  String get noNodesFoundTitle => 'ノードが見つかりません';

  @override
  String get refreshSubscriptionHint => 'サブスクリプションを更新してください。';

  @override
  String get unknownNodes => '不明なノード';

  @override
  String get lastUpdated => '最終更新';

  @override
  String get lastChecked => '最終チェック';

  @override
  String get never => 'なし';

  @override
  String get refreshing => '更新中…';

  @override
  String get completed => '完了';

  @override
  String checkingProgress(int done, int total) {
    return 'チェック中…（$done/$total）';
  }

  @override
  String get killSwitch => 'キルスイッチ';

  @override
  String get killSwitchDesc => 'VPN切断時に通信を遮断（常時接続VPN）';

  @override
  String get killSwitchGuide =>
      'システム設定で LongyunVPN の「常時接続VPN」と「VPNなしでは接続しない」を有効にしてください。VPN未接続時に全通信を遮断し、漏洩を防ぎます。';

  @override
  String get openSettings => '設定を開く';

  @override
  String get quickConnect => 'クイック接続';

  @override
  String quickConnectedTo(Object name) {
    return '$name に接続しました';
  }

  @override
  String get quickConnectNoNode => '応答するノードがありません';

  @override
  String get close => '閉じる';

  @override
  String get whitelistYourIp => 'IP をホワイトリストに登録';

  @override
  String get whitelistWhyTitle => 'なぜ IP の確認が必要ですか？';

  @override
  String get whitelistInfo =>
      'セキュリティとネットワーク最適化のため、サーバーへ接続する前に現在の IP アドレスをホワイトリストに登録する必要があります。\n\n登録後：\n✓ サーバーの Ping／状態が正しく表示されます\n✓ すべてのサーバーに接続できます\n✓ 接続速度と安定性が向上します\n\nネットワークの IP が変わった場合は、新しい IP アドレスを再度登録してください。これはエラーではありません。ネットワークまたは IP が変わるたびに一度だけ登録すれば十分です。';

  @override
  String get reload => '再読み込み';

  @override
  String get openInBrowser => 'ブラウザで開く';

  @override
  String get openInApp => 'LongyunVPN で開く';

  @override
  String get resetSubscribeUrl => 'アクセスキーをリセット';

  @override
  String get resetSubscribeUrlTip =>
      '新しいデバイスアクセスキーとサーバー認証情報が生成されます。他のログイン済み端末では、接続を維持するために再読み込みが必要になる場合があります。続行しますか？';

  @override
  String get resetSubscribeUrlSuccess => 'アクセスキーをリセットして同期しました';

  @override
  String get connectAction => '接続';

  @override
  String get disconnectAction => '切断';

  @override
  String get orderHistory => '注文履歴';

  @override
  String get noOrders => '注文はありません';

  @override
  String get orderPending => '未払い';

  @override
  String get orderProcessing => '処理中';

  @override
  String get orderCancelled => 'キャンセル済み';

  @override
  String get orderCompleted => '完了';

  @override
  String get orderDiscounted => '割引適用';

  @override
  String get cancelOrder => '注文をキャンセル';

  @override
  String get orderCancelled_success => '注文をキャンセルしました';

  @override
  String get payNow => '支払う';

  @override
  String get orderNotPaidYet => 'この注文はまだ支払われていません。支払いを完了すると有効になります。';

  @override
  String get orderProcessingHint => '支払いを確認しました。プランを有効化しています。少々お待ちください。';

  @override
  String get orderWasCancelled => 'この注文はキャンセルされました。';

  @override
  String get visitWebsite => '公式サイトを見る';

  @override
  String get forgotPassword => 'パスワードをお忘れですか？';

  @override
  String get resetPassword => 'パスワードを再設定';

  @override
  String get resetPasswordSubtitle => '確認コードをメールでお送りします。';

  @override
  String get newPassword => '新しいパスワード';

  @override
  String get resetPasswordSuccess => 'パスワードを変更しました。ログインできます。';

  @override
  String get backToSignIn => 'ログインに戻る';

  @override
  String get rememberMe => 'ログイン状態を保持';

  @override
  String get subscriptionApplyFailed =>
      'サブスクリプションをダウンロードしましたが、新しい設定を適用できませんでした。もう一度お試しください。';

  @override
  String get subscriptionDownloadFailed =>
      'サブスクリプションをダウンロードできませんでした。ネットワーク接続を確認して、もう一度お試しください。';

  @override
  String get appTranslocatedTitle => 'LongyunVPN を「アプリケーション」フォルダへ移動してください';

  @override
  String get appTranslocatedMessage =>
      'LongyunVPN がダウンロード先またはディスクイメージから直接開かれたため、macOS は一時的な読み取り専用のコピーから実行しています。この状態では TUN モードを有効にできず、「ログイン時に起動」も再起動後に機能しなくなります。\n\n終了して LongyunVPN を「アプリケーション」フォルダへドラッグし、そこから開いてください。';

  @override
  String get quitAndMove => '終了して移動';

  @override
  String get notNow => '後で';

  @override
  String get proxyOnlyWarning =>
      'プロキシのみ使用中です。WebRTC で ISP の IP が公開される可能性があります。';

  @override
  String get tunDnsWarning => 'TUN の厳密なルーティングが無効です。DNS が ISP に届く可能性があります。';

  @override
  String get enableStrictTun => 'TUN と厳密なルーティングを有効にする';

  @override
  String get proxyRestoreFailed => 'システムプロキシを復元できません。プロキシ設定を確認してください。';

  @override
  String get leakTestMismatch => 'VPN の出口と異なります。ルーティングと振り分けルールを確認してください。';

  @override
  String get desktopKillSwitchDesc =>
      'TUN の動作中のみ厳密なルーティングを適用します。Windows では TUN 外の DNS も制限します。TUN 停止時に保護は終了します。';

  @override
  String get leakTestTitle => 'リークテスト';

  @override
  String get leakTestMenuDesc => '通信が本当にトンネルを経由しているか確認';

  @override
  String get leakTestIntro =>
      '出口 IP と直接 IPv4/IPv6・WebRTC UDP STUN・DNS 経路を比較し、通信が本当に VPN を経由しているか確認します。';

  @override
  String get leakTestRun => 'テストを実行';

  @override
  String get leakTestRunning => 'テスト中…';

  @override
  String get leakTestNotConnected => 'VPN が接続されていません。先に接続してからテストを実行してください。';

  @override
  String get leakTestVerdictProtected => '完了したチェックで不一致はありません';

  @override
  String get leakTestVerdictLeak => 'リークを検出 —— 通信が VPN を経由していません';

  @override
  String get leakTestVerdictWarn => 'リークの可能性 —— 下の詳細を確認してください';

  @override
  String get leakTestVerdictError => 'テストを完了できませんでした（ネットワークエラー）';

  @override
  String get leakTestRowExitIp => '出口 IP（VPN 経由）';

  @override
  String get leakTestRowRealIp => 'HTTP プロキシを使わない場合の IP';

  @override
  String get leakTestRowIpv6 => 'IPv6 の露出';

  @override
  String get leakTestRowDns => 'DNS 経路 (Fake-IP / UDP:53)';

  @override
  String get leakTestRowStun => 'WebRTC / UDP STUN';

  @override
  String get leakTestDnsTunCaptured => 'この検索で Fake-IP が返されました';

  @override
  String get leakTestDnsMatchExit => 'UDP DNS が VPN の出口と一致しました';

  @override
  String get leakTestDnsBypassWarn =>
      'UDP:53 が HTTP プロキシ外に露出 — TUN モードを有効にしてください';

  @override
  String get leakTestStunBlocked => '直接 UDP は遮断 — WebRTC STUN リークなし';

  @override
  String get leakTestStunTunneled => 'STUN UDP 経路は VPN 出口と一致';

  @override
  String get leakTestStunLeak => 'WebRTC STUN で実際の IP が露出 — TUN モードを有効にしてください';

  @override
  String get leakTestSameAsReal => '実際の IP と同じ';

  @override
  String get leakTestDiffersFromReal => '実際の IP と異なる';

  @override
  String get leakTestTunCapturesAll => 'この結果は VPN の出口と一致しました';

  @override
  String get leakTestIpv6None => 'IPv6 の結果なし';

  @override
  String get leakTestIpv6Exposed => '公開 IPv6 に到達可能 —— トンネルを迂回する可能性';

  @override
  String get leakTestCouldNotDetermine => '判定できません';

  @override
  String get leakTestUdp53Blocked => 'UDP:53 遮断';

  @override
  String get leakTestUdpStunClosed => 'UDP 19302 閉鎖';

  @override
  String get leakTestFootnote =>
      '出口 IP マスキング・IPv4/IPv6・Fake-IP / UDP:53 DNS・WebRTC STUN を確認します。';

  @override
  String get splitTunnelTitle => 'アプリ別トンネル';

  @override
  String get splitTunnelMenuDesc => 'どのアプリが VPN を使うか選択';

  @override
  String get splitTunnelIntro =>
      '特定のアプリを VPN から除外したり、特定のアプリだけを VPN 経由にできます。プロセス名で判定し、デスクトップで有効です。';

  @override
  String get splitTunnelModeOff => 'オフ';

  @override
  String get splitTunnelModeExclude => '選択したアプリを除外';

  @override
  String get splitTunnelModeInclude => '選択したアプリのみ';

  @override
  String get splitTunnelModeOffDesc => 'すべての通信が VPN を経由します。';

  @override
  String get splitTunnelModeExcludeDesc => '一覧のアプリは VPN を迂回し、その他は VPN 経由になります。';

  @override
  String get splitTunnelModeIncludeDesc => '一覧のアプリのみ VPN 経由になり、その他は直接接続します。';

  @override
  String get splitTunnelAppsHeader => 'アプリ';

  @override
  String get splitTunnelAddTitle => 'プロセスを追加';

  @override
  String get splitTunnelAddHint => 'プロセス名（例：chrome.exe）';

  @override
  String get splitTunnelEmptyList => 'まだアプリが追加されていません。';

  @override
  String get splitTunnelFootnote =>
      'システムが表示する正確なプロセス／実行ファイル名を入力してください（例：Windows は「chrome.exe」、macOS/Linux は「Telegram」）。';

  @override
  String get splitTunnelPickRunningApp => '実行中のアプリを選択';

  @override
  String get splitTunnelFilterProcessesHint => '実行中のプロセスを絞り込む…';

  @override
  String get splitTunnelNoMatchingApps => '一致する実行中のアプリはありません';

  @override
  String get orderCredited => 'アップグレード充当済み';

  @override
  String get orderCreditedHint => 'この注文は別のアップグレードへのクレジットとして充当されました。';

  @override
  String get orderStatusUnknownHint => 'この注文の状態を確認できませんでした。もう一度お試しください。';

  @override
  String get statusTrafficExhausted => '通信量上限到達';

  @override
  String get trafficExhaustedBannerHint =>
      'この期間の通信量を使い切りました。通信量をリセットするかプランをアップグレードしてください。';

  @override
  String get trafficExhaustedServersMessage =>
      '現在のプランの利用可能な通信量を使い切りました。\n通信量をリセットするか、次回のリセットを待つか、プランをアップグレードして再接続してください。';

  @override
  String get deviceLimit => 'デバイス上限';

  @override
  String get unlimited => '無制限';

  @override
  String get resetsToday => '本日リセット';

  @override
  String resetsInDays(Object count) {
    return '$count日後にリセット';
  }

  @override
  String get resetsInOneDay => '1日後にリセット';

  @override
  String get dailyTraffic => '日別通信量';

  @override
  String get hideChart => 'グラフを隠す';

  @override
  String get announcements => 'お知らせ';

  @override
  String get offlineCachedJustNow => 'オフライン · たった今キャッシュ';

  @override
  String offlineCachedMinutesAgo(Object count) {
    return 'オフライン · $count分前にキャッシュ';
  }

  @override
  String offlineCachedHoursAgo(Object count) {
    return 'オフライン · $count時間前にキャッシュ';
  }

  @override
  String offlineCachedDaysAgo(Object count) {
    return 'オフライン · $count日前にキャッシュ';
  }

  @override
  String get offlineCachedSnapshot => 'オフライン · キャッシュ済みデータ';

  @override
  String get resumePayment => '支払いを再開';

  @override
  String get paymentReceivedUpdatingAccess => 'お支払いを確認しました · アクセス権を更新中…';

  @override
  String get accessSyncFailedHint => 'お支払いは確認されましたが、アカウントプロファイルの更新がまだ完了していません。';

  @override
  String get retrySync => '同期を再試行';

  @override
  String get planSwitchConfirm =>
      '別のプランに切り替えると、アップグレード規則に従って現在の有効なサブスクリプションが置き換わります。続行しますか？';

  @override
  String get scanWithPaymentApp => '決済アプリでスキャンして支払いを完了してください：';

  @override
  String get applyCoupon => '適用';

  @override
  String couponApplied(Object name) {
    return 'クーポン適用済み：$name';
  }

  @override
  String get planPrice => 'プラン料金';

  @override
  String get couponDiscount => 'クーポン割引';

  @override
  String get paymentFee => '決済手数料';

  @override
  String paymentFeeLabel(Object fee) {
    return '手数料：$fee';
  }

  @override
  String get totalLabel => '合計';

  @override
  String get commissionLabel => 'コミッション';

  @override
  String get preferencesSaved => '設定を保存しました';

  @override
  String get home => 'ホーム';

  @override
  String get buyPlan => 'プラン購入';

  @override
  String get nodes => 'ノード';

  @override
  String get traffic => '通信量';

  @override
  String get inviteAndEarn => '招待・報酬';

  @override
  String get support => 'サポート';

  @override
  String get notConnected => '未接続';

  @override
  String get ruleMode => 'ルールモード';

  @override
  String get globalMode => 'グローバルモード';

  @override
  String get tunMode => 'TUNモード';

  @override
  String get switchNode => 'ノード切替';

  @override
  String get downloadSpeed => 'ダウンロード速度';

  @override
  String get uploadSpeed => 'アップロード速度';

  @override
  String get smartConnect => 'スマート接続';

  @override
  String get untested => '未計測';

  @override
  String get noNodeSelected => 'ノード未選択';

  @override
  String get viewAllNodes => 'すべてのノードを見る';

  @override
  String get logOutConfirm => 'ログアウトしてこの端末に同期されたプロファイルを削除しますか？';

  @override
  String get subscriptionRefreshed => 'サブスクリプションを更新しました';

  @override
  String get dailyUsageHistory => '日別通信量履歴';

  @override
  String get sessionTraffic => 'セッション通信量';

  @override
  String get giftCardTitle => 'ギフトカード';

  @override
  String get collapseSidebar => 'サイドバーを折りたたむ';

  @override
  String get expandSidebar => 'サイドバーを展開';

  @override
  String get privacyPolicy => 'プライバシーポリシー';

  @override
  String get termsOfService => '利用規約';

  @override
  String get legalAndPrivacy => '法的情報とプライバシー';

  @override
  String get agreeToPoliciesLabel => '次に同意します：';

  @override
  String get andWord => 'および';

  @override
  String get pleaseAgreeToPolicies => '続行するには利用規約とプライバシーポリシーに同意してください。';

  @override
  String get vpnDisclosureTitle => 'VPNサービスとプライバシーのお知らせ';

  @override
  String get vpnDisclosureBody =>
      'LongyunVPNは安全で暗号化された端末レベルのトンネルを確立するためにAndroidのVpnServiceを使用します。閲覧履歴の記録や広告目的のトラフィック転送は行いません。メールアドレスとサブスクリプション情報はアカウント認証とサービス提供のためにのみ処理されます。';

  @override
  String get deleteAccount => 'アカウントを削除';

  @override
  String get deleteAccountSubtitle => 'アカウントと関連データを完全に削除します';

  @override
  String get deleteAccountConfirmTitle => 'アカウントを削除しますか？';

  @override
  String deleteAccountConfirmBody(Object email) {
    return '$email の永久アカウント削除リクエストを送信します。プロフィール、有効なセッション、サブスクリプションデータは72時間以内に完全に削除され、元に戻せません。';
  }

  @override
  String get deleteAccountSubmitted => 'アカウント削除リクエストを送信しました。ログアウトされました。';

  @override
  String get deleteAccountSubmitFailed =>
      'リクエストを自動送信できませんでした。Webサイトの削除ページから手続きできます。';

  @override
  String get openWebDeletionPage => 'Web削除ページを開く';

  @override
  String get playStorePlanManagementHint =>
      'サブスクリプションは既存のLongyunVPNアカウントで管理されています。変更後にアクセスを同期するには「更新」をタップしてください。';

  @override
  String get subscriptionStatusTitle => 'サブスクリプション状態';

  @override
  String get generalSection => '一般';

  @override
  String get connectionSection => '接続';

  @override
  String get diagnosticsAndMoreSection => '診断・その他';

  @override
  String get blockQuic => 'QUIC (HTTP/3) をブロック';

  @override
  String get blockQuicDesc =>
      'ルールモードとグローバルモードで UDP ポート 443 をブロックします。アプリが TCP に切り替わる場合があります。';

  @override
  String get accountAndSecuritySection => 'アカウントとセキュリティ';

  @override
  String get activeSessions => 'アクティブなセッション';

  @override
  String get changePassword => 'パスワードを変更';

  @override
  String get expiryEmailReminders => '有効期限メール通知';

  @override
  String get lowTrafficEmailReminders => '残量低下メール通知';

  @override
  String get subscriptionCountdown => 'プラン残り時間';

  @override
  String get countdownDays => '日';

  @override
  String get countdownHours => '時間';

  @override
  String get countdownMinutes => '分';

  @override
  String get countdownSeconds => '秒';

  @override
  String get vpnDisclosureBodyDesktop =>
      'LongyunVPN はプライバシーとセキュリティを確保するため、お使いのコンピューター上に暗号化されたプロキシまたは TUN トンネルを作成します。閲覧履歴の記録や広告目的のトラフィック誘導は行いません。';

  @override
  String get systemProxyDescDesktop => 'OS のシステムプロキシを設定して LongyunVPN 経由で通信します';

  @override
  String get systemProxyFailed => 'システムプロキシの有効化に失敗しました';

  @override
  String get invalidFormatTip => '形式が無効です';

  @override
  String get loopbackToolMissing => 'ループバックツールが見つかりません';
}
