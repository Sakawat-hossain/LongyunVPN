// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get androidVpnTitle => 'VPN 개인정보 안내';

  @override
  String get androidTunnelNotice =>
      'LongyunVPN은 Android의 VpnService를 사용해 선택한 앱의 트래픽과 목적지 주소를 암호화된 터널을 통해 선택한 VPN 서버로 전송합니다. 제외된 앱과 직접 연결에는 기존 네트워크를 사용합니다.\n\n연결 기기 수를 제한하고 부정 사용을 방지하기 위해 IP 주소를 일시적으로 사용합니다. 업로드 및 다운로드한 데이터는 모두 사용량에 포함됩니다.\n\nIP 확인 시 연결 위치를 표시하기 위해 네트워크 또는 VPN의 IP 주소를 ipwho.is에 전송합니다. 언제든지 연결을 해제할 수 있습니다.';

  @override
  String get declineVpn => '거부';

  @override
  String get allowVpn => 'VPN 허용';

  @override
  String get appListNotice =>
      'VPN을 사용할 앱을 선택할 수 있도록 LongyunVPN은 기기 런처에 표시되는 앱 목록을 읽습니다. 이 목록은 기기 내에서 라우팅에 사용됩니다.';

  @override
  String get showApps => '앱 표시';

  @override
  String get probeNotice =>
      '이 테스트는 ipify와 Google DNS 및 STUN 서비스에 연결합니다. 경로에 따라 일반 IP 또는 VPN 출구 IP가 표시될 수 있습니다.';

  @override
  String get rule => '규칙';

  @override
  String get global => '글로벌';

  @override
  String get direct => '직접 연결';

  @override
  String get dashboard => '대시보드';

  @override
  String get proxies => '서버';

  @override
  String get premium => '프리미엄';

  @override
  String get profile => '프로필';

  @override
  String get profiles => '프로필';

  @override
  String get tools => '도구';

  @override
  String get logs => '로그';

  @override
  String get logsDesc => '로그 캡처 기록';

  @override
  String get resources => '리소스';

  @override
  String get resourcesDesc => '외부 리소스 관련 정보';

  @override
  String get trafficUsage => '트래픽 사용량';

  @override
  String get networkSpeed => '네트워크 속도';

  @override
  String get outboundMode => '아웃바운드 모드';

  @override
  String get networkDetection => '네트워크 감지';

  @override
  String get upload => '업로드';

  @override
  String get download => '다운로드';

  @override
  String get nullProfileDesc => '프로필이 없습니다. 프로필을 추가해 주세요.';

  @override
  String get settings => '설정';

  @override
  String get language => '언어';

  @override
  String get defaultText => '기본값';

  @override
  String get more => '더보기';

  @override
  String get other => '기타';

  @override
  String get about => '정보';

  @override
  String get en => '영어';

  @override
  String get ja => '일본어';

  @override
  String get ru => '러시아어';

  @override
  String get zh_CN => '중국어(간체)';

  @override
  String get zh_TW => '중국어(번체)';

  @override
  String get ko => '한국어';

  @override
  String get vi => '베트남어';

  @override
  String get bn => '벵골어';

  @override
  String get theme => '테마';

  @override
  String get themeDesc => '다크 모드 설정 및 색상 조정';

  @override
  String get overrideConfig => '재정의';

  @override
  String get allowLan => 'LAN 허용';

  @override
  String get allowLanDesc => 'LAN을 통한 프록시 액세스 허용';

  @override
  String get tun => 'TUN';

  @override
  String get tunDesc => '관리자 모드에서만 유효함';

  @override
  String get minimizeOnExit => '종료 시 최소화';

  @override
  String get minimizeOnExitDesc => '기본 시스템 종료 동작 변경';

  @override
  String get autoLaunch => '자동 시작';

  @override
  String get autoLaunchDesc => '시스템 시작 시 자동 실행';

  @override
  String get silentLaunch => '백그라운드 시작';

  @override
  String get silentLaunchDesc => '백그라운드에서 시작';

  @override
  String get autoRun => '자동 실행';

  @override
  String get autoRunDesc => '앱 실행 시 자동으로 연결 시작';

  @override
  String get logcat => '로그 기록';

  @override
  String get logcatDesc => '비활성화하면 로그 항목이 숨겨집니다';

  @override
  String get autoCheckUpdate => '자동 업데이트 확인';

  @override
  String get autoCheckUpdateDesc => '앱 시작 시 업데이트를 자동으로 확인';

  @override
  String get accessControl => '액세스 제어';

  @override
  String get accessControlDesc => '앱별 프록시 액세스 구성';

  @override
  String get application => '애플리케이션';

  @override
  String get applicationDesc => '애플리케이션 관련 설정 수정';

  @override
  String get edit => '편집';

  @override
  String get confirm => '확인';

  @override
  String get update => '업데이트';

  @override
  String get add => '추가';

  @override
  String get save => '저장';

  @override
  String get delete => '삭제';

  @override
  String get seconds => '초';

  @override
  String get qrcode => 'QR 코드';

  @override
  String get qrcodeDesc => 'QR 코드를 스캔하여 프로필 가져오기';

  @override
  String get url => 'URL';

  @override
  String get urlDesc => 'URL을 통해 프로필 가져오기';

  @override
  String get file => '파일';

  @override
  String get fileDesc => '프로필 파일 직접 업로드';

  @override
  String get name => '이름';

  @override
  String get profileNameNullValidationDesc => '프로필 이름을 입력해 주세요';

  @override
  String get profileUrlNullValidationDesc => '프로필 URL을 입력해 주세요';

  @override
  String get profileUrlInvalidValidationDesc => '유효한 프로필 URL을 입력해 주세요';

  @override
  String get autoUpdate => '자동 업데이트';

  @override
  String get autoUpdateInterval => '자동 업데이트 간격(분)';

  @override
  String get profileAutoUpdateIntervalNullValidationDesc =>
      '자동 업데이트 간격을 입력해 주세요';

  @override
  String get profileAutoUpdateIntervalInvalidValidationDesc =>
      '유효한 간격 시간 형식을 입력해 주세요';

  @override
  String get themeMode => '테마 모드';

  @override
  String get themeColor => '테마 색상';

  @override
  String get preview => '미리보기';

  @override
  String get auto => '자동';

  @override
  String get light => '라이트';

  @override
  String get dark => '다크';

  @override
  String get importFromURL => 'URL에서 가져오기';

  @override
  String get submit => '제출';

  @override
  String get doYouWantToPass => '적용하시겠습니까?';

  @override
  String get create => '생성';

  @override
  String get pleaseUploadValidQrcode => '유효한 QR 코드를 업로드해 주세요';

  @override
  String get blacklistMode => '블랙리스트 모드';

  @override
  String get whitelistMode => '화이트리스트 모드';

  @override
  String get selectAll => '모두 선택';

  @override
  String get cancelSelectAll => '전체 선택 해제';

  @override
  String get appAccessControl => '앱 액세스 제어';

  @override
  String get accessControlAllowDesc => '선택한 앱만 VPN을 사용하도록 허용';

  @override
  String get accessControlNotAllowDesc => '선택한 앱을 VPN에서 제외';

  @override
  String get selected => '선택됨';

  @override
  String get proxyPort => '프록시 포트';

  @override
  String get port => '포트';

  @override
  String get logLevel => '로그 수준';

  @override
  String get show => '표시';

  @override
  String get hide => '숨기기';

  @override
  String get exit => '종료';

  @override
  String get systemProxy => '시스템 프록시';

  @override
  String get project => '프로젝트';

  @override
  String get core => '코어';

  @override
  String get tabAnimation => '탭 애니메이션';

  @override
  String get desc =>
      'LongyunVPN은 온라인 개인정보를 보호하고 인터넷 환경을 향상시키기 위해 빠르고 안전하며 신뢰할 수 있는 VPN 서비스를 제공합니다. 최적화된 서버와 최신 보안 기술을 통해 사용자가 어디서나 안전하게 연결하고 자유롭게 인터넷에 접속할 수 있도록 지원합니다.\n\n우리의 목표는 지속적인 개선을 통해 더 나은 온라인 경험을 제공하는 간단하고 안정적이며 신뢰할 수 있는 VPN 솔루션을 제공하는 것입니다.';

  @override
  String get startVpn => 'VPN 시작 중...';

  @override
  String get stopVpn => 'VPN 중지 중...';

  @override
  String get compatible => '호환 모드';

  @override
  String get notSelectedTip => '현재 프록시 그룹은 선택할 수 없습니다.';

  @override
  String get tip => '팁';

  @override
  String get account => '계정';

  @override
  String get backup => '백업';

  @override
  String get backupSuccess => '백업 성공';

  @override
  String get noInfo => '정보 없음';

  @override
  String get pleaseBindWebDAV => 'WebDAV를 연결해 주세요';

  @override
  String get bind => '연결';

  @override
  String get connectivity => '연결 상태:';

  @override
  String get webDAVConfiguration => 'WebDAV 설정';

  @override
  String get address => '주소';

  @override
  String get addressHelp => 'WebDAV 서버 주소';

  @override
  String get addressTip => '유효한 WebDAV 주소를 입력해 주세요';

  @override
  String get password => '비밀번호';

  @override
  String get checkUpdate => '업데이트 확인';

  @override
  String get rateUs => '앱 평가하기';

  @override
  String get googlePlayUnavailable => 'Google Play를 열 수 없습니다. 다시 시도해 주세요.';

  @override
  String get discoverNewVersion => '새 버전이 발견되었습니다';

  @override
  String get checkUpdateError => '현재 애플리케이션이 이미 최신 버전입니다';

  @override
  String get checkUpdateFailed => '업데이트를 확인할 수 없습니다';

  @override
  String get pruneCacheDone => '캐시 정리 완료';

  @override
  String get logsTestDone => '테스트 로그가 추가되었습니다';

  @override
  String get goDownload => '다운로드하러 가기';

  @override
  String get unknown => '알 수 없음';

  @override
  String get country => '국가';

  @override
  String get search => '검색';

  @override
  String get allowBypass => '앱의 VPN 우회 허용';

  @override
  String get allowBypassDesc => '켜면 일부 앱이 VPN을 우회할 수 있습니다';

  @override
  String get externalController => '외부 컨트롤러';

  @override
  String get externalControllerDesc => '활성화하면 9090 포트에서 코어를 제어할 수 있습니다';

  @override
  String get ipv6Desc => '켜면 IPv6 트래픽을 수신할 수 있습니다';

  @override
  String get app => '앱';

  @override
  String get general => '일반';

  @override
  String get systemProxyDesc => 'VpnService에 HTTP 프록시 연결';

  @override
  String get unifiedDelay => '통합 지연 시간';

  @override
  String get unifiedDelayDesc => '핸드셰이크 등의 추가 지연 시간 제거';

  @override
  String get tcpConcurrent => 'TCP 동시 연결';

  @override
  String get tcpConcurrentDesc => '활성화하면 TCP 동시 연결을 허용합니다';

  @override
  String get geodataLoader => 'Geo 저메모리 모드';

  @override
  String get geodataLoaderDesc => '활성화하면 Geo 저메모리 로더를 사용합니다';

  @override
  String get requests => '요청';

  @override
  String get requestsDesc => '최근 요청 기록 보기';

  @override
  String get findProcessMode => '프로세스 찾기';

  @override
  String get init => '초기화';

  @override
  String get infiniteTime => '장기 유효';

  @override
  String get connections => '연결';

  @override
  String get connectionsDesc => '현재 연결 데이터 보기';

  @override
  String get intranetIP => '내부망 IP';

  @override
  String get view => '보기';

  @override
  String get cut => '잘라내기';

  @override
  String get copy => '복사';

  @override
  String get paste => '붙여넣기';

  @override
  String get testUrl => '테스트 URL';

  @override
  String get sync => '동기화';

  @override
  String get exclude => '최근 작업에서 숨기기';

  @override
  String get excludeDesc => '앱이 백그라운드에 있을 때 최근 작업 목록에서 숨깁니다';

  @override
  String get expand => '표준';

  @override
  String get shrink => '축소';

  @override
  String get min => '최소';

  @override
  String get tab => '탭';

  @override
  String get list => '목록';

  @override
  String get delay => '지연 시간';

  @override
  String get style => '스타일';

  @override
  String get size => '크기';

  @override
  String get sort => '정렬';

  @override
  String get columns => '열';

  @override
  String get proxyGroup => '프록시 그룹';

  @override
  String get go => '이동';

  @override
  String get externalLink => '외부 링크';

  @override
  String get otherContributors => '기타 기여자';

  @override
  String get autoCloseConnections => '연결 자동 종료';

  @override
  String get autoCloseConnectionsDesc => '노드 변경 후 기존 연결 자동 종료';

  @override
  String get onlyStatisticsProxy => '프록시 트래픽만 통계';

  @override
  String get onlyStatisticsProxyDesc => '켜면 프록시 트래픽만 통계에 포함합니다';

  @override
  String get pureBlackMode => '퓨어 블랙 모드';

  @override
  String get keepAliveIntervalDesc => 'TCP Keep-Alive 간격';

  @override
  String get entries => '개 항목';

  @override
  String get local => '로컬';

  @override
  String get remote => '원격';

  @override
  String get remoteBackupDesc => '로컬 데이터를 WebDAV에 백업';

  @override
  String get localBackupDesc => '로컬 데이터를 기기에 백업';

  @override
  String get mode => '모드';

  @override
  String get time => '시간';

  @override
  String get source => '소스';

  @override
  String get action => '동작';

  @override
  String get intelligentSelected => '지능형 선택';

  @override
  String get clipboardImport => '클립보드에서 가져오기';

  @override
  String get clipboardExport => '클립보드로 내보내기';

  @override
  String get layout => '레이아웃';

  @override
  String get tight => '좁게';

  @override
  String get standard => '표준';

  @override
  String get loose => '넓게';

  @override
  String get profilesSort => '프로필 정렬';

  @override
  String get start => '시작';

  @override
  String get stop => '중지';

  @override
  String get dnsDesc => 'DNS 관련 설정 업데이트';

  @override
  String get key => '키';

  @override
  String get value => '값';

  @override
  String get hostsDesc => 'Hosts 추가';

  @override
  String get vpnTip => '변경 사항은 VPN을 재시작한 후 적용됩니다';

  @override
  String get vpnEnableDesc => '모든 시스템 트래픽을 VpnService를 통해 자동 라우팅';

  @override
  String get options => '옵션';

  @override
  String get loopback => '루프백 잠금 해제 도구';

  @override
  String get loopbackDesc => 'UWP 루프백 잠금 해제에 사용';

  @override
  String get providers => '공급자';

  @override
  String get proxyProviders => '프록시 공급자';

  @override
  String get ruleProviders => '규칙 공급자';

  @override
  String get overrideDns => 'DNS 재정의';

  @override
  String get overrideDnsDesc => '켜면 프로필의 DNS 옵션을 재정의합니다';

  @override
  String get status => '상태';

  @override
  String get statusDesc => '끄면 시스템 DNS가 사용됩니다';

  @override
  String get preferH3Desc => 'DoH의 HTTP/3 사용 우선 적용';

  @override
  String get respectRules => '규칙 준수';

  @override
  String get respectRulesDesc =>
      'DNS 연결이 규칙을 따르며 proxy-server-nameserver 설정이 필요합니다';

  @override
  String get dnsMode => 'DNS 모드';

  @override
  String get fakeipRange => 'Fake-IP 범위';

  @override
  String get fakeipFilter => 'Fake-IP 필터';

  @override
  String get defaultNameserver => '기본 네임서버';

  @override
  String get defaultNameserverDesc => 'DNS 서버 주소 확인용';

  @override
  String get nameserver => '네임서버';

  @override
  String get nameserverDesc => '도메인 주소 확인용';

  @override
  String get useHosts => 'Hosts 사용';

  @override
  String get useSystemHosts => '시스템 Hosts 사용';

  @override
  String get nameserverPolicy => '네임서버 정책';

  @override
  String get nameserverPolicyDesc => '해당 네임서버 정책 지정';

  @override
  String get proxyNameserver => '프록시 네임서버';

  @override
  String get proxyNameserverDesc => '프록시 노드의 도메인을 확인하는 데 사용';

  @override
  String get fallback => '폴백';

  @override
  String get fallbackDesc => '일반적으로 해외 DNS 사용';

  @override
  String get fallbackFilter => '폴백 필터';

  @override
  String get geoipCode => 'GeoIP 코드';

  @override
  String get ipcidr => 'IP CIDR';

  @override
  String get domain => '도메인';

  @override
  String get reset => '초기화';

  @override
  String get action_view => '표시/숨기기';

  @override
  String get action_start => '시작/중지';

  @override
  String get action_mode => '모드 전환';

  @override
  String get action_proxy => '시스템 프록시';

  @override
  String get action_tun => 'TUN';

  @override
  String get disclaimer => '면책 조항';

  @override
  String get disclaimerDesc =>
      'LongyunVPN은 사용자에게 안전하고 프라이빗하며 신뢰할 수 있는 인터넷 접속을 제공하기 위해 설계된 VPN 서비스입니다. 본 서비스는 개인정보 보호, 안전한 브라우징, 온라인 연결성 향상을 포함한 합법적인 목적을 위해 제공됩니다.\n\n사용자는 LongyunVPN을 이용하는 동안 해당 국가 또는 지역의 법률과 규정을 준수할 책임이 있습니다. LongyunVPN은 불법 행위, 오용 또는 관련 법률 위반을 조장하거나 지원하지 않습니다.\n\nLongyunVPN은 사용자의 서비스 오용이나 VPN 연결을 통해 수행된 활동으로 인해 발생하는 결과에 대해 책임을 지지 않습니다. 본 서비스를 이용함으로써 사용자는 서비스 약관을 준수하고 책임감 있게 VPN을 사용하는 데 동의하게 됩니다.';

  @override
  String get agree => '동의';

  @override
  String get hotkeyManagement => '단축키 관리';

  @override
  String get hotkeyManagementDesc => '키보드로 애플리케이션 제어';

  @override
  String get pressKeyboard => '키를 눌러 주세요.';

  @override
  String get inputCorrectHotkey => '올바른 단축키를 입력해 주세요';

  @override
  String get hotkeyConflict => '단축키가 충돌합니다';

  @override
  String get remove => '제거';

  @override
  String get noHotKey => '단축키 없음';

  @override
  String get noNetwork => '네트워크 없음';

  @override
  String get ipv6InboundDesc => 'IPv6 인바운드 허용';

  @override
  String get exportLogs => '로그 내보내기';

  @override
  String get copyEffectiveConfig => '적용된 설정 복사';

  @override
  String get exportEffectiveConfig => '적용된 설정 내보내기';

  @override
  String get exportCrashLog => '충돌 로그 내보내기';

  @override
  String get noCrashLog => '아직 충돌 로그가 없습니다';

  @override
  String get exportSuccess => '내보내기 성공';

  @override
  String get iconStyle => '아이콘 스타일';

  @override
  String get onlyIcon => '아이콘';

  @override
  String get stackMode => '스택 모드';

  @override
  String get network => '네트워크';

  @override
  String get networkDesc => '네트워크 관련 설정 수정';

  @override
  String get bypassDomain => '우회 도메인';

  @override
  String get bypassDomainDesc => '시스템 프록시가 활성화된 경우에만 적용됩니다';

  @override
  String get resetTip => '정말 초기화하시겠습니까?';

  @override
  String get icon => '아이콘';

  @override
  String get noData => '데이터 없음';

  @override
  String get fontFamily => '글꼴';

  @override
  String get toggle => '전환';

  @override
  String get system => '시스템';

  @override
  String get routeMode => '라우팅 모드';

  @override
  String get routeMode_bypassPrivate => '사설 라우트 주소 우회';

  @override
  String get routeMode_config => '설정 사용';

  @override
  String get routeAddress => '라우트 주소';

  @override
  String get routeAddressDesc => '수신 대기 라우트 주소 설정';

  @override
  String get pleaseInputAdminPassword => '관리자 비밀번호를 입력해 주세요';

  @override
  String get copyEnvVar => '환경 변수 복사';

  @override
  String get memoryInfo => '메모리 정보';

  @override
  String get cancel => '취소';

  @override
  String get fileIsUpdate => '파일이 수정되었습니다. 변경 사항을 저장하시겠습니까?';

  @override
  String get profileHasUpdate => '프로필이 수정되었습니다. 자동 업데이트를 비활성화하시겠습니까?';

  @override
  String get hasCacheChange => '변경 사항을 캐시에 저장하시겠습니까?';

  @override
  String get copySuccess => '복사 성공';

  @override
  String get copyLink => '링크 복사';

  @override
  String get exportFile => '파일 내보내기';

  @override
  String get cacheCorrupt => '캐시가 손상되었습니다. 캐시를 지우시겠습니까?';

  @override
  String get detectionTip => '타사 API에 의존하므로 참고용으로만 사용하세요';

  @override
  String get listen => '수신 대기';

  @override
  String get undo => '실행 취소';

  @override
  String get redo => '다시 실행';

  @override
  String get none => '없음';

  @override
  String get basicConfig => '기본 설정';

  @override
  String get basicConfigDesc => '전역 기본 설정 수정';

  @override
  String get advancedConfig => '고급 설정';

  @override
  String get advancedConfigDesc => '다양한 세부 설정 옵션 제공';

  @override
  String selectedCountTitle(Object count) {
    return '$count개 항목이 선택되었습니다';
  }

  @override
  String get addRule => '규칙 추가';

  @override
  String get ruleName => '규칙 이름';

  @override
  String get content => '내용';

  @override
  String get subRule => '하위 규칙';

  @override
  String get ruleTarget => '규칙 대상';

  @override
  String get sourceIp => '소스 IP';

  @override
  String get noResolve => 'IP 확인 안 함';

  @override
  String get saveChanges => '변경 사항을 저장하시겠습니까?';

  @override
  String get findProcessModeDesc => '활성화하면 성능 저하가 발생할 수 있습니다';

  @override
  String get tabAnimationDesc => '모바일 화면에서만 적용됩니다';

  @override
  String get colorSchemes => '색상 테마';

  @override
  String get palette => '팔레트';

  @override
  String get tonalSpotScheme => '토널 스팟';

  @override
  String get fidelityScheme => '피델리티';

  @override
  String get monochromeScheme => '모노크롬';

  @override
  String get neutralScheme => '뉴트럴';

  @override
  String get vibrantScheme => '바이브런트';

  @override
  String get expressiveScheme => '익스프레시브';

  @override
  String get contentScheme => '콘텐츠';

  @override
  String get rainbowScheme => '레인보우';

  @override
  String get fruitSaladScheme => '프루트 샐러드';

  @override
  String get developerMode => '개발자 모드';

  @override
  String get developerModeEnableTip => '개발자 모드가 활성화되었습니다.';

  @override
  String get messageTest => '메시지 테스트';

  @override
  String get messageTestTip => '테스트 메시지입니다.';

  @override
  String get clearData => '데이터 지우기';

  @override
  String get textScale => '텍스트 크기 조정';

  @override
  String get internet => '인터넷';

  @override
  String get systemApp => '시스템 앱';

  @override
  String get noNetworkApp => '네트워크 미사용 앱';

  @override
  String get restoreStrategy => '복원 전략';

  @override
  String get restoreStrategy_override => '덮어쓰기';

  @override
  String get restoreStrategy_compatible => '호환';

  @override
  String get logsTest => '로그 테스트';

  @override
  String emptyTip(Object label) {
    return '$label은(는) 비워 둘 수 없습니다';
  }

  @override
  String urlTip(Object label) {
    return '$label은(는) URL 형식이어야 합니다';
  }

  @override
  String numberTip(Object label) {
    return '$label은(는) 숫자여야 합니다';
  }

  @override
  String get interval => '간격';

  @override
  String existsTip(Object label) {
    return '현재 $label이(가) 이미 존재합니다';
  }

  @override
  String deleteTip(Object label) {
    return '현재 $label을(를) 삭제하시겠습니까?';
  }

  @override
  String deleteMultipTip(Object label) {
    return '선택한 $label을(를) 삭제하시겠습니까?';
  }

  @override
  String nullTip(Object label) {
    return '아직 $label이(가) 없습니다';
  }

  @override
  String get script => '스크립트';

  @override
  String get color => '색상';

  @override
  String get rename => '이름 변경';

  @override
  String get unnamed => '이름 없음';

  @override
  String get pleaseEnterScriptName => '스크립트 이름을 입력해 주세요';

  @override
  String get mixedPort => 'Mixed 포트';

  @override
  String get socksPort => 'SOCKS 포트';

  @override
  String get redirPort => 'Redir 포트';

  @override
  String get tproxyPort => 'TProxy 포트';

  @override
  String portTip(Object label) {
    return '$label은(는) 1024에서 65535 사이여야 합니다';
  }

  @override
  String get portConflictTip => '다른 포트를 입력해 주세요';

  @override
  String get import => '가져오기';

  @override
  String get importFile => '파일에서 가져오기';

  @override
  String get importUrl => 'URL에서 가져오기';

  @override
  String get autoSetSystemDns => '시스템 DNS 자동 설정';

  @override
  String details(Object label) {
    return '$label 세부 정보';
  }

  @override
  String get creationTime => '생성 시간';

  @override
  String get process => '프로세스';

  @override
  String get host => '호스트';

  @override
  String get destination => '대상';

  @override
  String get destinationGeoIP => '대상 GeoIP';

  @override
  String get destinationIPASN => '대상 IP ASN';

  @override
  String get specialProxy => '특수 프록시';

  @override
  String get specialRules => '특수 규칙';

  @override
  String get remoteDestination => '원격 대상';

  @override
  String get networkType => '네트워크 유형';

  @override
  String get proxyChains => '프록시 체인';

  @override
  String get log => '로그';

  @override
  String get connection => '연결';

  @override
  String get request => '요청';

  @override
  String get connected => '연결됨';

  @override
  String get disconnected => '연결 해제됨';

  @override
  String get connecting => '연결 중...';

  @override
  String get restartCoreTip => '코어를 재시작하시겠습니까?';

  @override
  String get forceRestartCoreTip => '코어를 강제 재시작하시겠습니까?';

  @override
  String get dnsHijacking => 'DNS 하이재킹';

  @override
  String get coreStatus => '코어 상태';

  @override
  String get coreStartFailed => 'VPN 코어를 시작하지 못했습니다. 다시 시도해 주세요.';

  @override
  String get appendSystemDns => '시스템 DNS 추가';

  @override
  String get appendSystemDnsTip => '설정에 시스템 DNS를 강제로 추가';

  @override
  String get editRule => '규칙 편집';

  @override
  String get overrideMode => '재정의 모드';

  @override
  String get standardModeDesc => '표준 모드: 기본 설정을 재정의하고 간단한 규칙 추가 기능을 제공합니다';

  @override
  String get scriptModeDesc => '스크립트 모드: 외부 확장 스크립트를 사용하여 원클릭 설정 재정의 기능을 제공합니다';

  @override
  String get addedRules => '추가된 규칙';

  @override
  String get controlGlobalAddedRules => '전역 추가 규칙 제어';

  @override
  String get overrideScript => '재정의 스크립트';

  @override
  String get goToConfigureScript => '스크립트 설정으로 이동';

  @override
  String get editGlobalRules => '전역 규칙 편집';

  @override
  String get externalFetch => '외부 가져오기';

  @override
  String get confirmClearAllData => '모든 데이터를 지우시겠습니까?';

  @override
  String get loading => '불러오는 중...';

  @override
  String get loadTest => '로드 테스트';

  @override
  String yearsAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count년 전',
      one: '1년 전',
    );
    return '$_temp0';
  }

  @override
  String monthsAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개월 전',
      one: '1개월 전',
    );
    return '$_temp0';
  }

  @override
  String daysAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일 전',
      one: '1일 전',
    );
    return '$_temp0';
  }

  @override
  String hoursAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count시간 전',
      one: '1시간 전',
    );
    return '$_temp0';
  }

  @override
  String minutesAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count분 전',
      one: '1분 전',
    );
    return '$_temp0';
  }

  @override
  String get justNow => '방금 전';

  @override
  String get noLongerRemind => '다시 알림 안 함';

  @override
  String get skipThisVersion => '이 버전 건너뛰기';

  @override
  String get accessControlSettings => '액세스 제어 설정';

  @override
  String get turnOn => '켜기';

  @override
  String get turnOff => '끄기';

  @override
  String get vpnConfigChangeDetected => 'VPN 설정 변경이 감지되었습니다';

  @override
  String get restart => '재시작';

  @override
  String get speedStatistics => '속도 통계';

  @override
  String get resetPageChangesTip => '현재 페이지에 변경 사항이 있습니다. 초기화하시겠습니까?';

  @override
  String get overwriteTypeCustom => '사용자 지정';

  @override
  String get overwriteTypeCustomDesc => '사용자 지정 모드: 프록시 그룹과 규칙을 자유롭게 구성합니다';

  @override
  String get unknownNetworkError => '알 수 없는 네트워크 오류';

  @override
  String get restoreException => '복구 예외 발생';

  @override
  String get networkException => '네트워크 오류가 발생했습니다. 연결을 확인하고 다시 시도해 주세요';

  @override
  String get invalidBackupFile => '유효하지 않은 백업 파일입니다';

  @override
  String get pruneCache => '캐시 정리';

  @override
  String get backupAndRestore => '백업 및 복원';

  @override
  String get backupAndRestoreDesc => 'WebDAV 또는 파일을 통해 데이터 동기화';

  @override
  String get restore => '복원';

  @override
  String get restoreSuccess => '복원 성공';

  @override
  String get restoreFromWebDAVDesc => 'WebDAV를 통해 데이터 복원';

  @override
  String get restoreFromFileDesc => '파일을 통해 데이터 복원';

  @override
  String get restoreOnlyConfig => '설정 파일만 복원';

  @override
  String get restoreAllData => '모든 데이터 복원';

  @override
  String get addProfile => '프로필 추가';

  @override
  String get delayTest => '지연 시간 테스트';

  @override
  String get proxyGroupEmpty => '프록시 그룹이 비어 있습니다';

  @override
  String get proxyGroupNameEmpty => '프록시 그룹 이름은 비워 둘 수 없습니다';

  @override
  String get proxyGroupNameDuplicate => '프록시 그룹 이름이 중복됩니다';

  @override
  String get confirmExitWindow => '현재 창을 닫으시겠습니까?';

  @override
  String get dataChangedSave => '데이터 변경이 감지되었습니다. 저장하시겠습니까?';

  @override
  String get selectProxyProviders => '프록시 공급자 선택';

  @override
  String get proxyFilter => '프록시 필터';

  @override
  String get optional => '선택 사항';

  @override
  String get maxFailedTimes => '최대 실패 횟수';

  @override
  String get testInterval => '테스트 간격';

  @override
  String get excludeProxyFilter => '제외할 프록시 필터';

  @override
  String get excludeType => '제외 유형';

  @override
  String get expectedStatus => '예상 상태 코드';

  @override
  String get selectProxies => '프록시 선택';

  @override
  String get inputProxyGroupName => '프록시 그룹 이름 입력';

  @override
  String get hideFromList => '목록에서 숨기기';

  @override
  String get testWhenUsed => '사용 시 테스트';

  @override
  String get disableUDP => 'UDP 비활성화';

  @override
  String get confirmDeleteProxyGroup => '현재 프록시 그룹을 삭제하시겠습니까?';

  @override
  String get ruleEmpty => '규칙이 비어 있습니다';

  @override
  String get inputRuleContent => '규칙 내용 입력';

  @override
  String get ruleSet => '규칙 집합';

  @override
  String get selectRuleSet => '규칙 집합을 선택해 주세요';

  @override
  String get splitStrategy => '분할 전략';

  @override
  String get selectSplitStrategy => '분할 전략을 선택해 주세요';

  @override
  String get selectSubRule => '하위 규칙을 선택해 주세요';

  @override
  String get noResolveHostname => '호스트 이름 확인 안 함';

  @override
  String get matchSourceIp => '소스 IP 일치';

  @override
  String get basicInfo => '기본 정보';

  @override
  String get additionalParameters => '추가 매개변수';

  @override
  String get proxyType => '프록시 유형';

  @override
  String get basicStrategy => '기본 전략';

  @override
  String get editProxy => '프록시 편집';

  @override
  String get includeAllProxyProviders => '모든 프록시 공급자 포함';

  @override
  String get includeAllProxyProvidersTip => '활성화하면 가져온 프록시 공급자를 덮어씁니다';

  @override
  String get addProxyProviders => '프록시 공급자 추가';

  @override
  String get includeAllProxies => '모든 프록시 포함';

  @override
  String get includeAllProxiesTip =>
      '프록시 그룹을 포함하지 않는 모든 프록시를 가져오며, 아래에서 추가 프록시 그룹을 지정할 수 있습니다';

  @override
  String get proxiesEmpty => '프록시가 비어 있습니다';

  @override
  String get addProxies => '프록시 추가';

  @override
  String get addProxyGroup => '프록시 그룹 추가';

  @override
  String get editProxyGroup => '프록시 그룹 편집';

  @override
  String get confirmOverwriteTip => '확인 후 기존 데이터를 덮어씁니다';

  @override
  String get configDataDetected => '설정에서 데이터가 감지되었습니다';

  @override
  String get quickFill => '빠른 채우기';

  @override
  String get iconUrl => '아이콘 URL';

  @override
  String get iconRecords => '아이콘 기록';

  @override
  String get noRecords => '기록 없음';

  @override
  String get custom => '사용자 지정';

  @override
  String get ruleActionDomainDesc => '전체 도메인 일치';

  @override
  String get ruleActionDomainSuffixDesc => '도메인 접미사 일치';

  @override
  String get ruleActionDomainKeywordDesc => '도메인 키워드 일치';

  @override
  String get ruleActionDomainRegexDesc => '와일드카드 일치 (* 및 ? 와일드카드만 지원)';

  @override
  String get ruleActionGeositeDesc => 'GeoSite 내 도메인 일치';

  @override
  String get ruleActionIpCidrDesc => 'IP 주소 범위 일치';

  @override
  String get ruleActionIpCidr6Desc => 'IP 주소 범위 일치 (IP-CIDR6은 별칭)';

  @override
  String get ruleActionIpSuffixDesc => 'IP 접미사 범위 일치';

  @override
  String get ruleActionIpAsnDesc => 'IP의 ASN 일치';

  @override
  String get ruleActionGeoipDesc => 'IP의 국가 코드 일치';

  @override
  String get ruleActionSrcGeoipDesc => '소스 IP의 국가 코드 일치';

  @override
  String get ruleActionSrcIpAsnDesc => '소스 IP의 ASN 일치';

  @override
  String get ruleActionSrcIpCidrDesc => '소스 IP 주소 범위 일치';

  @override
  String get ruleActionSrcIpSuffixDesc => '소스 IP 접미사 범위 일치';

  @override
  String get ruleActionDstPortDesc => '요청 대상 포트 범위 일치';

  @override
  String get ruleActionSrcPortDesc => '요청 소스 포트 범위 일치';

  @override
  String get ruleActionInPortDesc => '인바운드 포트 일치';

  @override
  String get ruleActionInTypeDesc => '인바운드 유형 일치';

  @override
  String get ruleActionInUserDesc => '인바운드 사용자 이름 일치 (/로 구분하여 여러 사용자 지정 가능)';

  @override
  String get ruleActionInNameDesc => '인바운드 이름 일치';

  @override
  String get ruleActionProcessPathDesc => '전체 프로세스 경로로 일치';

  @override
  String get ruleActionProcessPathRegexDesc => '프로세스 경로 정규식으로 일치';

  @override
  String get ruleActionProcessNameDesc =>
      '프로세스 이름으로 일치 (Android에서는 패키지 이름과 일치)';

  @override
  String get ruleActionProcessNameRegexDesc =>
      '프로세스 이름 정규식으로 일치 (Android에서는 패키지 이름과 일치)';

  @override
  String get ruleActionUidDesc => 'Linux 사용자 ID 일치';

  @override
  String get ruleActionNetworkDesc => 'TCP 또는 UDP 일치';

  @override
  String get ruleActionDscpDesc => 'DSCP 마크 일치 (TProxy UDP 인바운드 전용)';

  @override
  String get ruleActionRuleSetDesc => '규칙 집합 참조 (rule-providers 설정 필요)';

  @override
  String get ruleActionAndDesc => '논리 규칙 AND';

  @override
  String get ruleActionOrDesc => '논리 규칙 OR';

  @override
  String get ruleActionNotDesc => '논리 규칙 NOT';

  @override
  String get ruleActionSubRuleDesc => '하위 규칙과 일치 (괄호 사용에 유의)';

  @override
  String get ruleActionMatchDesc => '조건 없이 모든 요청 일치';

  @override
  String get subRuleEmpty => '하위 규칙이 비어 있습니다';

  @override
  String get proxyProvidersNotEmpty => '프록시 공급자는 비워 둘 수 없습니다';

  @override
  String get contentNotEmpty => '내용은 비워 둘 수 없습니다';

  @override
  String get subRuleNotEmpty => '하위 규칙은 비워 둘 수 없습니다';

  @override
  String get splitStrategyNotEmpty => '분할 전략은 비워 둘 수 없습니다';

  @override
  String get proxyProvidersEmpty => '프록시 공급자가 비어 있습니다';

  @override
  String get timeout => '시간 초과';

  @override
  String invalidSubRule(Object subRule) {
    return '$subRule은(는) 유효하지 않은 하위 규칙입니다';
  }

  @override
  String invalidPolicy(Object target) {
    return '$target은(는) 유효하지 않은 정책입니다';
  }

  @override
  String invalidProxyProvider(Object providerName) {
    return '$providerName은(는) 유효하지 않은 프록시 공급자입니다';
  }

  @override
  String invalidProxy(Object proxyName) {
    return '$proxyName은(는) 유효하지 않은 프록시입니다';
  }

  @override
  String get proxyGroupDetectedAbnormal => '현재 프록시 그룹에서 이상이 감지되었습니다';

  @override
  String get proxyProviderDetectedAbnormal => '선택한 프록시 공급자에서 이상이 감지되었습니다';

  @override
  String get proxyDetectedAbnormal => '선택한 프록시에서 이상이 감지되었습니다';

  @override
  String get createProfile => '프로필 생성';

  @override
  String get locationPermissionRequired => '위치 권한 필요';

  @override
  String locationPermissionGuide(Object appName) {
    return '1. 시스템 설정 > 개인정보 보호 및 보안을 엽니다\n2. 위치 서비스를 선택합니다\n3. 오른쪽 목록에서 $appName을(를) 찾아 체크합니다\n\n설정을 마친 후 앱으로 돌아와 정상적으로 사용하세요. 협조해 주셔서 감사합니다.';
  }

  @override
  String get prerequisites => '사전 요구 사항';

  @override
  String get ignoreBatteryOptimization => '배터리 최적화 무시';

  @override
  String get batteryOptimizationDesc =>
      '백그라운드 동작을 보장하려면 이 앱의 배터리 최적화를 해제해 주세요. 설정으로 이동하려면 탭하세요.';

  @override
  String get batteryOptimizationStatusTip =>
      '시스템 영향으로 인해 이 상태가 항상 정확하지 않을 수 있습니다.';

  @override
  String get locationPermission => '위치 권한';

  @override
  String get locationPermissionDesc =>
      '시스템 요구 사항에 따라 Wi-Fi 이름을 가져오려면 위치 권한을 허용해야 합니다.';

  @override
  String get excludeSsids => '제외할 SSID';

  @override
  String get excludeSsidsDesc => '제외된 SSID의 Wi-Fi에 연결되면 앱 실행 상태가 자동으로 전환됩니다.';

  @override
  String get ssidsEmpty => 'SSID 목록이 비어 있습니다';

  @override
  String get onDemand => '온디맨드';

  @override
  String get onDemandDesc => '특정 상황에 대한 프로그램 실행 상태 구성';

  @override
  String get locationPermissionDeniedMessage =>
      '위치 권한이 거부되어 현재 Wi-Fi 이름을 가져올 수 없습니다. 시스템 설정에서 위치 권한을 수동으로 허용해 주세요.';

  @override
  String get addSsid => 'SSID 추가';

  @override
  String get editSsid => 'SSID 편집';

  @override
  String get authorized => '승인됨';

  @override
  String get tapToAuthorize => '탭하여 승인';

  @override
  String get suspended => '일시 중단됨...';

  @override
  String get signIn => '로그인';

  @override
  String get email => '이메일';

  @override
  String get logIn => '로그인';

  @override
  String get noAccountSignUp => '계정이 없으신가요? 회원가입';

  @override
  String get signUp => '회원가입';

  @override
  String get emailRequired => '이메일을 입력해 주세요.';

  @override
  String get emailInvalid => '유효한 이메일 주소를 입력해 주세요.';

  @override
  String emailDomainNotAllowed(Object domains) {
    return '허용되지 않는 이메일 도메인입니다. 허용 목록: $domains';
  }

  @override
  String get passwordRequired => '비밀번호를 입력해 주세요.';

  @override
  String get passwordTooShort => '비밀번호는 8자 이상이어야 합니다.';

  @override
  String get passwordsDoNotMatch => '비밀번호가 일치하지 않습니다.';

  @override
  String get verificationCodeRequired => '인증 코드를 입력해 주세요.';

  @override
  String signupConfigError(Object error) {
    return '회원가입 요구 사항을 불러오지 못했습니다: $error';
  }

  @override
  String get verificationCode => '인증 코드';

  @override
  String get sendCode => '코드 전송';

  @override
  String get confirmPassword => '비밀번호 확인';

  @override
  String get invitationCodeRequired => '초대 코드를 입력해 주세요.';

  @override
  String get invitationCode => '초대 코드';

  @override
  String get invitationCodeOptional => '초대 코드(선택 사항)';

  @override
  String get alreadyHaveAccountSignIn => '이미 계정이 있으신가요? 로그인';

  @override
  String get refresh => '새로고침';

  @override
  String get retry => '다시 시도';

  @override
  String get buy => '구매';

  @override
  String get renew => '갱신';

  @override
  String get currentPlan => '현재 요금제';

  @override
  String get resetTraffic => '트래픽 초기화';

  @override
  String get noPlansAvailable => '이용 가능한 요금제가 없습니다.';

  @override
  String get noPaymentMethods => '이용 가능한 결제 수단이 없습니다.';

  @override
  String get completePaymentInBrowser => '브라우저에서 결제를 완료한 후 \"결제 완료\"를 탭하세요.';

  @override
  String get noActiveSubscriptionYet => '아직 활성화된 구독이 없습니다. 잠시 후 다시 시도해 주세요.';

  @override
  String get subscriptionActiveImported => '구독이 활성화되었습니다. 프로필을 가져왔습니다.';

  @override
  String get subscriptionActive => '구독 활성';

  @override
  String get noSubscription => '구독 없음';

  @override
  String get lifetimePlan => '평생 요금제';

  @override
  String expiresDate(Object date) {
    return '만료일: $date';
  }

  @override
  String get noActivePlanChoose => '활성 요금제가 없습니다 — 아래에서 요금제를 선택해 연결하세요.';

  @override
  String get waitingForPayment => '결제 대기 중입니다. 결제 후 아래 버튼을 탭하여 활성화하세요.';

  @override
  String get ivePaid => '결제 완료';

  @override
  String get checkout => '결제하기';

  @override
  String get paymentMethod => '결제 수단';

  @override
  String get couponCodeOptional => '쿠폰 코드(선택 사항)';

  @override
  String get continueToPayment => '결제 계속하기';

  @override
  String get periodMonthly => '월간';

  @override
  String get periodQuarterly => '분기별';

  @override
  String get periodHalfYearly => '반기별';

  @override
  String get periodYearly => '연간';

  @override
  String get periodTwoYears => '2년';

  @override
  String get periodThreeYears => '3년';

  @override
  String get periodOneTime => '일회성';

  @override
  String get diagnostics => '진단';

  @override
  String get diagnosticsDesc => '노드별 TCP, DNS 및 프록시 지연 시간 테스트';

  @override
  String get copyReport => '보고서 복사';

  @override
  String get fastTcpPing => '빠른 TCP 핑 (호스트 → 노드)';

  @override
  String get runFullTests => '전체 테스트 실행';

  @override
  String get runTest => '실행';

  @override
  String get recheckExitIp => '출구 IP 다시 확인';

  @override
  String get stepDnsLookup => 'DNS 조회';

  @override
  String get stepTcpConnectivity => 'TCP 연결성';

  @override
  String get stepTlsHandshake => 'TLS / HTTPS 핸드셰이크';

  @override
  String get stepHttpDelay => 'HTTP 지연 시간 (프록시 경유)';

  @override
  String get verdictTesting => '테스트 중…';

  @override
  String get verdictNotTested => '아직 테스트하지 않음';

  @override
  String get verdictDnsFailed => '이름 조회 실패';

  @override
  String get verdictServerNotResponding => '서버 응답 없음';

  @override
  String get verdictTlsFailed => '보안 핸드셰이크 실패';

  @override
  String get verdictCantPassTraffic => '트래픽 전달 불가';

  @override
  String get verdictHealthy => '정상';

  @override
  String get verdictIncomplete => '미완료';

  @override
  String get adviceDnsExplanation =>
      '이 서버의 주소를 조회할 수 없습니다. 대부분 서버가 아닌 사용자의 인터넷 또는 DNS 문제입니다.';

  @override
  String get adviceDnsFix => '네트워크 연결을 확인한 후 구독을 새로고침하세요.';

  @override
  String get adviceTcpExplanation =>
      '현재 네트워크에서 이 서버가 응답하지 않습니다. 일시적으로 중단되었거나 ISP/방화벽에 의해 차단되었을 수 있습니다.';

  @override
  String get adviceTcpFix =>
      '다른 노드로 전환하세요. 여러 노드가 실패하면 네트워크를 확인하거나 고객 지원에 문의하세요.';

  @override
  String get adviceTlsExplanation =>
      '서버에는 연결할 수 있지만 보안(TLS/Reality) 핸드셰이크에 실패했습니다. 구독의 서버 키가 오래되었을 수 있습니다.';

  @override
  String get adviceTlsFix => '구독을 새로고침하세요. 그래도 실패하면 노드를 변경하거나 고객 지원에 문의하세요.';

  @override
  String get adviceHttpExplanation =>
      '이 노드에 연결은 되지만 이를 통해 인터넷에 접속할 수 없습니다. 보통 해당 노드의 일시적인 서버 측 라우팅 문제입니다.';

  @override
  String get adviceHttpFix => '다른 노드로 전환하세요. 여러 노드에서 계속 발생하면 고객 지원에 문의하세요.';

  @override
  String get adviceHealthyExplanation => '이 노드는 연결 가능하며 트래픽을 정상적으로 전달하고 있습니다.';

  @override
  String get adviceHealthyFix => '연결 준비가 완료되었습니다 — 이 노드를 선택해 연결하세요.';

  @override
  String get adviceIncompleteExplanation => '테스트가 완료되지 않았습니다.';

  @override
  String get adviceIncompleteFix => '다시 실행해 보세요.';

  @override
  String get exitIpChecking => '실제 출구 IP 확인 중…';

  @override
  String get exitIpUnavailable => '출구 IP 사용 불가 — 활성 노드가 인터넷에 연결할 수 없습니다';

  @override
  String exitIpValue(Object value) {
    return '출구 IP: $value';
  }

  @override
  String nHealthy(Object count) {
    return '정상 $count개';
  }

  @override
  String nFailing(Object count) {
    return '실패 $count개';
  }

  @override
  String nTotal(Object count) {
    return '총 $count개';
  }

  @override
  String get tapToTest => '테스트하려면 ▶를 탭하세요';

  @override
  String get noNodesFound => '활성 프로필에서 노드를 찾을 수 없습니다.';

  @override
  String get noActiveProfileImport => '활성 프로필이 없습니다. 먼저 구독을 가져오세요.';

  @override
  String get profileFileNotFound => '프로필 파일을 찾을 수 없습니다.';

  @override
  String failedToReadNodes(Object error) {
    return '노드를 읽지 못했습니다: $error';
  }

  @override
  String get reportCopied => '진단 보고서가 클립보드에 복사되었습니다';

  @override
  String detailReachableMs(Object ms) {
    return '연결 가능 — $ms ms';
  }

  @override
  String detailMsViaProxy(Object ms) {
    return '프록시 경유 $ms ms';
  }

  @override
  String get detailNoResponseProxy => '프록시 경유 응답 없음';

  @override
  String get detailSkippedFastPing => '건너뜀 (빠른 핑)';

  @override
  String get detailNoServerAddress => '서버 주소 없음 (공급자 기반)';

  @override
  String detailDirectIp(Object server) {
    return '직접 IP ($server) — 조회 불필요';
  }

  @override
  String detailNoAddressRecords(Object server) {
    return '$server에 대한 주소 레코드가 없습니다';
  }

  @override
  String get detailNoHostPort => '사용 가능한 호스트:포트가 없습니다';

  @override
  String get detailTlsSkippedNoTcp => '건너뜀 — 서버에 연결되지 않음';

  @override
  String get detailHandshakeOk => '핸드셰이크 성공';

  @override
  String detailHandshakeOkCert(Object cn) {
    return '핸드셰이크 성공 (인증서: $cn)';
  }

  @override
  String get timedOut => '시간 초과';

  @override
  String get dataLabel => '데이터';

  @override
  String usedOfTotal(Object used, Object total) {
    return '$total 중 $used 사용';
  }

  @override
  String amountLeft(Object amount) {
    return '$amount 남음';
  }

  @override
  String get planLabel => '요금제';

  @override
  String get expires => '만료일';

  @override
  String get devices => '기기';

  @override
  String get balance => '잔액';

  @override
  String get noExpiry => '만료 없음';

  @override
  String get lifetime => '평생';

  @override
  String nDaysLeft(Object count) {
    return '$count일 남음';
  }

  @override
  String get daysLeftLabel => '일 남음';

  @override
  String get statusActive => '활성';

  @override
  String get statusExpiringSoon => '곧 만료';

  @override
  String get statusExpired => '만료됨';

  @override
  String get statusInactive => '비활성';

  @override
  String get renewUpgrade => '갱신 / 업그레이드';

  @override
  String get getAPlan => '요금제 가입';

  @override
  String get logOut => '로그아웃';

  @override
  String get renewNow => '지금 갱신';

  @override
  String get managePlan => '요금제 관리';

  @override
  String get resetData => '데이터 초기화';

  @override
  String get currentVersion => '현재 버전';

  @override
  String get latestVersion => '최신 버전';

  @override
  String get updateNow => '지금 업데이트';

  @override
  String get downloadingUpdate => '업데이트 다운로드 중…';

  @override
  String get installerLaunched =>
      'LongyunVPN을 업데이트하는 중입니다 — 앱이 자동으로 닫혔다가 다시 열립니다.';

  @override
  String get updateDownloadFailed => '다운로드에 실패했습니다. 대신 릴리스 페이지를 엽니다.';

  @override
  String get updateVerificationFailed => '업데이트 검증에 실패했습니다. 대신 릴리스 페이지를 엽니다.';

  @override
  String get installPermissionRequired =>
      'LongyunVPN이 앱을 설치할 수 있도록 허용한 다음 업데이트를 다시 탭하세요.';

  @override
  String reconnecting(Object current, Object total) {
    return '다시 연결 중… ($current/$total)';
  }

  @override
  String get reconnectFailed => '자동으로 다시 연결하지 못했습니다. 탭하여 다시 시도하세요.';

  @override
  String get noActiveSubscription => '활성 구독 없음';

  @override
  String get noSubscriptionServersMessage =>
      '활성화된 VPN 요금제가 없습니다.\nVPN 서버에 접속하려면 요금제를 구매하세요.';

  @override
  String get buyPremium => '프리미엄 구매';

  @override
  String get nodeStatus => '노드 상태';

  @override
  String get refreshStatus => '상태 새로고침';

  @override
  String get totalNodes => '전체 노드';

  @override
  String get onlineNodes => '온라인 노드';

  @override
  String get offlineNodes => '오프라인 노드';

  @override
  String get online => '온라인';

  @override
  String get offline => '오프라인';

  @override
  String get noNodesAvailable => '사용 가능한 노드 없음';

  @override
  String get noNodesFoundTitle => '노드를 찾을 수 없음';

  @override
  String get refreshSubscriptionHint => '구독을 새로고침해 주세요.';

  @override
  String get unknownNodes => '알 수 없는 노드';

  @override
  String get lastUpdated => '마지막 업데이트';

  @override
  String get lastChecked => '마지막 확인';

  @override
  String get never => '없음';

  @override
  String get refreshing => '새로고침 중…';

  @override
  String get completed => '완료됨';

  @override
  String checkingProgress(int done, int total) {
    return '확인 중… ($done/$total)';
  }

  @override
  String get killSwitch => '킬 스위치';

  @override
  String get killSwitchDesc => 'VPN 연결이 끊어지면 인터넷 차단 (항상 연결된 VPN)';

  @override
  String get killSwitchGuide =>
      '시스템 설정에서 LongyunVPN의 \"항상 연결된 VPN\" 및 \"VPN 없이 연결 차단\"을 켜세요. 이렇게 하면 VPN이 연결되지 않았을 때 모든 트래픽을 차단하여 유출을 방지합니다.';

  @override
  String get openSettings => '설정 열기';

  @override
  String get quickConnect => '빠른 연결';

  @override
  String quickConnectedTo(Object name) {
    return '$name에 연결됨';
  }

  @override
  String get quickConnectNoNode => '응답하는 노드가 없습니다';

  @override
  String get close => '닫기';

  @override
  String get whitelistYourIp => 'IP 화이트리스트 등록';

  @override
  String get whitelistWhyTitle => '왜 IP를 인증해야 하나요?';

  @override
  String get whitelistInfo =>
      '보안 및 네트워크 최적화를 위해 서버에 접속하기 전에 현재 IP 주소를 화이트리스트에 추가해야 합니다.\n\n인증 후:\n✓ 서버 핑/상태가 올바르게 표시됩니다\n✓ 모든 서버에 접속할 수 있습니다\n✓ 연결 속도와 안정성이 향상됩니다\n\n네트워크 IP가 변경되면 새 IP 주소를 화이트리스트에 등록하기 위해 다시 인증해야 합니다. 이는 오류가 아니며, 네트워크/IP 변경 시 한 번만 인증하면 됩니다.';

  @override
  String get reload => '다시 불러오기';

  @override
  String get openInBrowser => '브라우저에서 열기';

  @override
  String get openInApp => 'LongyunVPN에서 열기';

  @override
  String get resetSubscribeUrl => '액세스 키 재설정';

  @override
  String get resetSubscribeUrlTip =>
      '새 기기 액세스 키와 서버 자격 증명이 생성됩니다. 로그인된 다른 기기는 연결을 유지하기 위해 새로고침이 필요할 수 있습니다. 계속하시겠습니까?';

  @override
  String get resetSubscribeUrlSuccess => '액세스 키가 재설정되어 동기화되었습니다';

  @override
  String get connectAction => '연결';

  @override
  String get disconnectAction => '연결 해제';

  @override
  String get orderHistory => '주문 내역';

  @override
  String get noOrders => '아직 주문 내역이 없습니다';

  @override
  String get orderPending => '미결제';

  @override
  String get orderProcessing => '처리 중';

  @override
  String get orderCancelled => '취소됨';

  @override
  String get orderCompleted => '완료됨';

  @override
  String get orderDiscounted => '할인됨';

  @override
  String get cancelOrder => '주문 취소';

  @override
  String get orderCancelled_success => '주문이 취소되었습니다';

  @override
  String get payNow => '지금 결제';

  @override
  String get orderNotPaidYet => '이 주문은 아직 결제되지 않았습니다. 활성화하려면 결제를 완료해 주세요.';

  @override
  String get orderProcessingHint => '결제가 접수되었습니다. 요금제를 활성화하는 중이며 잠시 후 완료됩니다.';

  @override
  String get orderWasCancelled => '이 주문은 취소되었습니다.';

  @override
  String get visitWebsite => '웹사이트 방문';

  @override
  String get forgotPassword => '비밀번호를 잊으셨나요?';

  @override
  String get resetPassword => '비밀번호 재설정';

  @override
  String get resetPasswordSubtitle => '이메일로 인증 코드를 보내드립니다.';

  @override
  String get newPassword => '새 비밀번호';

  @override
  String get resetPasswordSuccess => '비밀번호가 변경되었습니다. 이제 로그인할 수 있습니다.';

  @override
  String get backToSignIn => '로그인으로 돌아가기';

  @override
  String get rememberMe => '로그인 상태 유지';

  @override
  String get subscriptionApplyFailed =>
      '구독을 다운로드했지만 새 설정을 적용할 수 없습니다. 다시 시도하세요.';

  @override
  String get subscriptionDownloadFailed =>
      '구독을 다운로드할 수 없습니다. 인터넷 연결을 확인한 후 다시 시도해 주세요.';

  @override
  String get appTranslocatedTitle => 'LongyunVPN을 응용 프로그램으로 이동';

  @override
  String get appTranslocatedMessage =>
      'LongyunVPN이 다운로드 폴더나 디스크 이미지에서 직접 실행되어 macOS가 임시 읽기 전용 복사본으로 실행하고 있습니다. 이 상태에서는 TUN 모드를 켤 수 없으며, 재시작 후 시작 시 자동 실행도 작동하지 않습니다.\n\n앱을 종료하고 LongyunVPN을 응용 프로그램(Applications) 폴더로 드래그한 다음 거기서 열어 주세요.';

  @override
  String get quitAndMove => '종료하고 이동';

  @override
  String get notNow => '나중에';

  @override
  String get proxyOnlyWarning => '프록시만 사용 중입니다. WebRTC로 통신사 IP가 노출될 수 있습니다.';

  @override
  String get tunDnsWarning => 'TUN의 엄격한 라우팅이 꺼져 있어 DNS가 통신사로 전송될 수 있습니다.';

  @override
  String get enableStrictTun => 'TUN 및 엄격한 라우팅 켜기';

  @override
  String get proxyRestoreFailed => '시스템 프록시를 복원할 수 없습니다. 프록시 설정을 확인하세요.';

  @override
  String get leakTestMismatch => 'VPN 출구와 다릅니다. 라우팅 및 분할 규칙을 확인하세요.';

  @override
  String get desktopKillSwitchDesc =>
      'TUN이 켜져 있는 동안 엄격한 라우팅을 사용합니다. Windows에서는 TUN 외부의 DNS도 제한합니다. TUN이 중지되면 보호도 종료됩니다.';

  @override
  String get leakTestTitle => '유출 테스트';

  @override
  String get leakTestMenuDesc => '트래픽이 실제로 터널링되는지 확인';

  @override
  String get leakTestIntro =>
      '출구 IP를 직접 IPv4/IPv6, WebRTC UDP STUN 및 DNS 프로브와 비교하여 트래픽이 실제로 VPN을 통과하는지 확인합니다.';

  @override
  String get leakTestRun => '테스트 실행';

  @override
  String get leakTestRunning => '테스트 중…';

  @override
  String get leakTestNotConnected => 'VPN이 연결되어 있지 않습니다. 먼저 연결한 후 테스트를 실행하세요.';

  @override
  String get leakTestVerdictProtected => '완료된 검사에서 불일치가 발견되지 않았습니다';

  @override
  String get leakTestVerdictLeak => '유출 감지됨 — 트래픽이 VPN을 통과하지 않고 있습니다';

  @override
  String get leakTestVerdictWarn => '유출 가능성 있음 — 아래 세부 정보를 확인하세요';

  @override
  String get leakTestVerdictError => '테스트를 완료할 수 없습니다 (네트워크 오류)';

  @override
  String get leakTestRowExitIp => '출구 IP (VPN 경유)';

  @override
  String get leakTestRowRealIp => 'HTTP 프록시를 사용하지 않은 IP';

  @override
  String get leakTestRowIpv6 => 'IPv6 노출';

  @override
  String get leakTestRowDns => 'DNS 경로 (Fake-IP / UDP:53)';

  @override
  String get leakTestRowStun => 'WebRTC / UDP STUN';

  @override
  String get leakTestDnsTunCaptured => '이 조회에서 Fake-IP가 반환됐습니다';

  @override
  String get leakTestDnsMatchExit => 'UDP DNS가 VPN 출구와 일치합니다';

  @override
  String get leakTestDnsBypassWarn =>
      'HTTP 프록시 외부로 UDP:53 노출됨 — DNS 터널링을 위해 TUN을 활성화하세요';

  @override
  String get leakTestStunBlocked => '직접 UDP 차단됨 — WebRTC STUN 유출 없음';

  @override
  String get leakTestStunTunneled => 'STUN UDP 송신이 VPN 출구와 일치함';

  @override
  String get leakTestStunLeak =>
      'WebRTC STUN이 UDP를 통해 실제 IP를 노출함 — TUN 모드를 활성화하세요';

  @override
  String get leakTestSameAsReal => '실제 IP와 동일함';

  @override
  String get leakTestDiffersFromReal => '실제 IP와 다름';

  @override
  String get leakTestTunCapturesAll => '이 검사 결과가 VPN 출구와 일치합니다';

  @override
  String get leakTestIpv6None => 'IPv6 결과 없음';

  @override
  String get leakTestIpv6Exposed => '공인 IPv6 연결 가능 — 터널을 우회할 수 있음';

  @override
  String get leakTestCouldNotDetermine => '확인할 수 없음';

  @override
  String get leakTestUdp53Blocked => 'UDP:53 차단됨';

  @override
  String get leakTestUdpStunClosed => 'UDP 19302 닫힘';

  @override
  String get leakTestFootnote =>
      '출구 IP 마스킹, 직접 IPv4/IPv6, Fake-IP/UDP:53 DNS 경로 및 WebRTC STUN UDP 연결 가능 여부를 확인합니다.';

  @override
  String get splitTunnelTitle => '분할 터널링';

  @override
  String get splitTunnelMenuDesc => 'VPN을 사용할 앱 선택';

  @override
  String get splitTunnelIntro =>
      '특정 앱이 VPN을 우회하거나 특정 앱만 VPN을 통과하도록 라우팅합니다. 프로세스 이름으로 일치시키며 데스크톱에서 적용됩니다.';

  @override
  String get splitTunnelModeOff => '끄기';

  @override
  String get splitTunnelModeExclude => '선택한 앱 제외';

  @override
  String get splitTunnelModeInclude => '선택한 앱만 사용';

  @override
  String get splitTunnelModeOffDesc => '모든 트래픽이 VPN을 통과합니다.';

  @override
  String get splitTunnelModeExcludeDesc =>
      '목록에 있는 앱은 VPN을 우회하고 나머지 앱은 모두 터널링됩니다.';

  @override
  String get splitTunnelModeIncludeDesc =>
      '목록에 있는 앱만 터널링되고 나머지 앱은 모두 직접 연결됩니다.';

  @override
  String get splitTunnelAppsHeader => '앱';

  @override
  String get splitTunnelAddTitle => '프로세스 추가';

  @override
  String get splitTunnelAddHint => '프로세스 이름 (예: chrome.exe)';

  @override
  String get splitTunnelEmptyList => '아직 추가된 앱이 없습니다.';

  @override
  String get splitTunnelFootnote =>
      '시스템에서 보고하는 정확한 프로세스/실행 파일 이름을 입력하세요(예: Windows에서는 \"chrome.exe\", macOS/Linux에서는 \"Telegram\").';

  @override
  String get splitTunnelPickRunningApp => '실행 중인 앱 선택';

  @override
  String get splitTunnelFilterProcessesHint => '실행 중인 프로세스 필터링…';

  @override
  String get splitTunnelNoMatchingApps => '일치하는 실행 중인 앱이 없습니다';

  @override
  String get orderCredited => '크레딧으로 차감됨';

  @override
  String get orderCreditedHint => '이 주문은 다른 업그레이드 주문의 크레딧으로 반영되었습니다.';

  @override
  String get orderStatusUnknownHint => '이 주문 상태를 확인할 수 없습니다. 다시 시도해 주세요.';

  @override
  String get statusTrafficExhausted => '트래픽 소진됨';

  @override
  String get trafficExhaustedBannerHint =>
      '이번 주기 데이터를 모두 사용했습니다. 트래픽을 초기화하거나 업그레이드 후 다시 연결하세요.';

  @override
  String get trafficExhaustedServersMessage =>
      '요금제의 사용 가능한 데이터를 모두 사용했습니다.\n트래픽을 초기화하거나 다음 초기화까지 기다리거나 요금제를 업그레이드해 다시 연결하세요.';

  @override
  String get deviceLimit => '기기 제한';

  @override
  String get unlimited => '무제한';

  @override
  String get resetsToday => '오늘 초기화';

  @override
  String resetsInDays(Object count) {
    return '$count일 후 초기화';
  }

  @override
  String get resetsInOneDay => '1일 후 초기화';

  @override
  String get dailyTraffic => '일일 트래픽';

  @override
  String get hideChart => '차트 숨기기';

  @override
  String get announcements => '공지사항';

  @override
  String get offlineCachedJustNow => '오프라인 · 방금 캐시됨';

  @override
  String offlineCachedMinutesAgo(Object count) {
    return '오프라인 · $count분 전 캐시됨';
  }

  @override
  String offlineCachedHoursAgo(Object count) {
    return '오프라인 · $count시간 전 캐시됨';
  }

  @override
  String offlineCachedDaysAgo(Object count) {
    return '오프라인 · $count일 전 캐시됨';
  }

  @override
  String get offlineCachedSnapshot => '오프라인 · 캐시된 데이터';

  @override
  String get resumePayment => '결제 계속하기';

  @override
  String get paymentReceivedUpdatingAccess => '결제 확인됨 · 액세스 권한 업데이트 중…';

  @override
  String get accessSyncFailedHint => '결제는 확인되었으나 계정 프로필이 아직 동기화되지 않았습니다.';

  @override
  String get retrySync => '동기화 재시도';

  @override
  String get planSwitchConfirm =>
      '다른 요금제로 전환하면 업그레이드 규정에 따라 현재 활성 구독이 대체됩니다. 계속할까요?';

  @override
  String get scanWithPaymentApp => '결제 앱으로 스캔하여 결제를 완료하세요:';

  @override
  String get applyCoupon => '적용';

  @override
  String couponApplied(Object name) {
    return '쿠폰 적용됨: $name';
  }

  @override
  String get planPrice => '요금제 가격';

  @override
  String get couponDiscount => '쿠폰 할인';

  @override
  String get paymentFee => '결제 수수료';

  @override
  String paymentFeeLabel(Object fee) {
    return '수수료: $fee';
  }

  @override
  String get totalLabel => '합계';

  @override
  String get commissionLabel => '커미션';

  @override
  String get preferencesSaved => '환경설정이 저장되었습니다';

  @override
  String get home => '홈';

  @override
  String get buyPlan => '요금제 구매';

  @override
  String get nodes => '노드';

  @override
  String get traffic => '트래픽';

  @override
  String get inviteAndEarn => '초대 및 적립';

  @override
  String get support => '고객 지원';

  @override
  String get notConnected => '연결 안 됨';

  @override
  String get ruleMode => '규칙 모드';

  @override
  String get globalMode => '글로벌 모드';

  @override
  String get tunMode => 'TUN 모드';

  @override
  String get switchNode => '노드 전환';

  @override
  String get downloadSpeed => '다운로드 속도';

  @override
  String get uploadSpeed => '업로드 속도';

  @override
  String get smartConnect => '스마트 연결';

  @override
  String get untested => '미측정';

  @override
  String get noNodeSelected => '선택된 노드 없음';

  @override
  String get viewAllNodes => '모든 노드 보기';

  @override
  String get logOutConfirm => '로그아웃하고 이 기기에 동기화된 구독 프로필을 삭제할까요?';

  @override
  String get subscriptionRefreshed => '구독이 새로고침되었습니다';

  @override
  String get dailyUsageHistory => '일일 사용 기록';

  @override
  String get sessionTraffic => '세션 트래픽';

  @override
  String get giftCardTitle => '기프트 카드';

  @override
  String get collapseSidebar => '사이드바 접기';

  @override
  String get expandSidebar => '사이드바 펼치기';

  @override
  String get privacyPolicy => '개인정보 처리방침';

  @override
  String get termsOfService => '서비스 이용약관';

  @override
  String get legalAndPrivacy => '법적 고지 및 개인정보';

  @override
  String get agreeToPoliciesLabel => '다음에 동의합니다:';

  @override
  String get andWord => '및';

  @override
  String get pleaseAgreeToPolicies => '계속하려면 서비스 이용약관과 개인정보 처리방침에 동의해 주세요.';

  @override
  String get vpnDisclosureTitle => 'VPN 서비스 및 개인정보 안내';

  @override
  String get vpnDisclosureBody =>
      'LongyunVPN은 안전하고 암호화된 기기 수준 터널을 생성하기 위해 Android VpnService를 사용합니다. 검색 기록을 저장하거나 광고를 위해 트래픽을 리디렉션하지 않습니다. 계정 이메일과 구독 정보는 계정 인증 및 서비스 제공 목적으로만 처리됩니다.';

  @override
  String get deleteAccount => '계정 삭제';

  @override
  String get deleteAccountSubtitle => '계정 및 관련 데이터를 영구적으로 삭제합니다';

  @override
  String get deleteAccountConfirmTitle => '계정을 삭제할까요?';

  @override
  String deleteAccountConfirmBody(Object email) {
    return '$email 계정의 영구 삭제 요청을 제출합니다. 계정 프로필, 활성 세션 및 구독 데이터는 72시간 이내에 영구 삭제되며 되돌릴 수 없습니다.';
  }

  @override
  String get deleteAccountSubmitted => '계정 삭제 요청이 제출되었습니다. 로그아웃되었습니다.';

  @override
  String get deleteAccountSubmitFailed =>
      '요청을 자동으로 제출할 수 없습니다. 웹사이트에서 계정 삭제를 완료할 수 있습니다.';

  @override
  String get openWebDeletionPage => '웹 삭제 페이지 열기';

  @override
  String get playStorePlanManagementHint =>
      '구독은 기존 LongyunVPN 계정을 통해 관리됩니다. 변경 후 액세스를 동기화하려면 새로고침을 누르세요.';

  @override
  String get subscriptionStatusTitle => '구독 상태';

  @override
  String get generalSection => '일반';

  @override
  String get connectionSection => '연결';

  @override
  String get diagnosticsAndMoreSection => '진단 및 기타';

  @override
  String get blockQuic => 'QUIC (HTTP/3) 차단';

  @override
  String get blockQuicDesc =>
      '규칙 모드와 글로벌 모드에서 UDP 포트 443을 차단합니다. 앱이 TCP로 전환될 수 있습니다.';

  @override
  String get accountAndSecuritySection => '계정 및 보안';

  @override
  String get activeSessions => '활성 세션';

  @override
  String get changePassword => '비밀번호 변경';

  @override
  String get expiryEmailReminders => '만료 이메일 알림';

  @override
  String get lowTrafficEmailReminders => '트래픽 부족 이메일 알림';

  @override
  String get subscriptionCountdown => '구독 남은 시간';

  @override
  String get countdownDays => '일';

  @override
  String get countdownHours => '시간';

  @override
  String get countdownMinutes => '분';

  @override
  String get countdownSeconds => '초';

  @override
  String get vpnDisclosureBodyDesktop =>
      'LongyunVPN은 개인 정보 보호와 보안을 위해 컴퓨터에 암호화된 프록시 또는 TUN 터널을 생성합니다. 브라우징 활동을 기록하거나 광고 목적으로 트래픽을 리디렉션하지 않습니다.';

  @override
  String get systemProxyDescDesktop =>
      'LongyunVPN을 통해 트래픽을 라우팅하도록 OS 시스템 프록시를 구성합니다';

  @override
  String get systemProxyFailed => '시스템 프록시 활성화에 실패했습니다';

  @override
  String get invalidFormatTip => '형식이 올바르지 않습니다';

  @override
  String get loopbackToolMissing => '루프백 유틸리티를 찾을 수 없습니다';
}
