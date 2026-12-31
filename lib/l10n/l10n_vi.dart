// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get androidVpnTitle => 'Quyền riêng tư khi dùng VPN';

  @override
  String get androidTunnelNotice =>
      'LongyunVPN dùng VpnService của Android để gửi lưu lượng và địa chỉ đích của các ứng dụng đã chọn qua đường hầm mã hóa đến máy chủ VPN bạn chọn. Các ứng dụng bị loại trừ và kết nối trực tiếp vẫn dùng mạng thông thường.\n\nChúng tôi tạm thời dùng địa chỉ IP của bạn để giới hạn số thiết bị và ngăn lạm dụng. Dữ liệu tải lên và tải xuống đều được tính vào hạn mức của bạn.\n\nKhi kiểm tra IP, chúng tôi gửi địa chỉ IP của mạng hoặc VPN đến ipwho.is để hiển thị vị trí kết nối. Bạn có thể ngắt kết nối bất cứ lúc nào.';

  @override
  String get declineVpn => 'Từ chối';

  @override
  String get allowVpn => 'Cho phép VPN';

  @override
  String get appListNotice =>
      'Để bạn chọn ứng dụng dùng VPN, LongyunVPN đọc danh sách ứng dụng có trong trình khởi chạy. Danh sách được xử lý trên thiết bị để định tuyến.';

  @override
  String get showApps => 'Hiện ứng dụng';

  @override
  String get probeNotice =>
      'Bài kiểm tra kết nối tới ipify và dịch vụ DNS, STUN của Google. Tùy tuyến mạng, các dịch vụ này có thể thấy IP thông thường hoặc IP đầu ra VPN của bạn.';

  @override
  String get rule => 'Quy tắc';

  @override
  String get global => 'Toàn cục';

  @override
  String get direct => 'Trực tiếp';

  @override
  String get dashboard => 'Bảng điều khiển';

  @override
  String get proxies => 'Máy chủ';

  @override
  String get premium => 'Cao cấp';

  @override
  String get profile => 'Hồ sơ';

  @override
  String get profiles => 'Hồ sơ';

  @override
  String get tools => 'Công cụ';

  @override
  String get logs => 'Nhật ký';

  @override
  String get logsDesc => 'Bản ghi thu thập nhật ký';

  @override
  String get resources => 'Tài nguyên';

  @override
  String get resourcesDesc => 'Thông tin liên quan đến tài nguyên bên ngoài';

  @override
  String get trafficUsage => 'Lưu lượng sử dụng';

  @override
  String get networkSpeed => 'Tốc độ mạng';

  @override
  String get outboundMode => 'Chế độ đầu ra';

  @override
  String get networkDetection => 'Kiểm tra mạng';

  @override
  String get upload => 'Tải lên';

  @override
  String get download => 'Tải xuống';

  @override
  String get nullProfileDesc => 'Chưa có hồ sơ, vui lòng thêm hồ sơ';

  @override
  String get settings => 'Cài đặt';

  @override
  String get language => 'Ngôn ngữ';

  @override
  String get defaultText => 'Mặc định';

  @override
  String get more => 'Thêm';

  @override
  String get other => 'Khác';

  @override
  String get about => 'Giới thiệu';

  @override
  String get en => 'Tiếng Anh';

  @override
  String get ja => 'Tiếng Nhật';

  @override
  String get ru => 'Tiếng Nga';

  @override
  String get zh_CN => 'Tiếng Trung giản thể';

  @override
  String get zh_TW => 'Tiếng Trung phồn thể';

  @override
  String get ko => 'Tiếng Hàn';

  @override
  String get vi => 'Tiếng Việt';

  @override
  String get bn => 'Tiếng Bengal';

  @override
  String get theme => 'Giao diện';

  @override
  String get themeDesc => 'Thiết lập chế độ tối, điều chỉnh màu sắc';

  @override
  String get overrideConfig => 'Ghi đè';

  @override
  String get allowLan => 'Cho phép LAN';

  @override
  String get allowLanDesc => 'Cho phép truy cập proxy qua mạng LAN';

  @override
  String get tun => 'TUN';

  @override
  String get tunDesc => 'Chỉ có hiệu lực ở chế độ quản trị viên';

  @override
  String get minimizeOnExit => 'Thu nhỏ khi thoát';

  @override
  String get minimizeOnExitDesc =>
      'Thay đổi sự kiện thoát mặc định của hệ thống';

  @override
  String get autoLaunch => 'Tự động khởi chạy';

  @override
  String get autoLaunchDesc => 'Tự động khởi động cùng hệ thống';

  @override
  String get silentLaunch => 'Khởi chạy im lặng';

  @override
  String get silentLaunchDesc => 'Khởi động ở chế độ nền';

  @override
  String get autoRun => 'Tự động chạy';

  @override
  String get autoRunDesc => 'Tự động kết nối khi mở ứng dụng';

  @override
  String get logcat => 'Nhật ký hệ thống';

  @override
  String get logcatDesc => 'Tắt sẽ ẩn mục nhật ký';

  @override
  String get autoCheckUpdate => 'Tự động kiểm tra cập nhật';

  @override
  String get autoCheckUpdateDesc =>
      'Tự động kiểm tra bản cập nhật khi ứng dụng khởi động';

  @override
  String get accessControl => 'Kiểm soát truy cập';

  @override
  String get accessControlDesc => 'Cấu hình ứng dụng sử dụng proxy';

  @override
  String get application => 'Ứng dụng';

  @override
  String get applicationDesc => 'Thay đổi cài đặt liên quan đến ứng dụng';

  @override
  String get edit => 'Chỉnh sửa';

  @override
  String get confirm => 'Xác nhận';

  @override
  String get update => 'Cập nhật';

  @override
  String get add => 'Thêm';

  @override
  String get save => 'Lưu';

  @override
  String get delete => 'Xóa';

  @override
  String get seconds => 'Giây';

  @override
  String get qrcode => 'Mã QR';

  @override
  String get qrcodeDesc => 'Quét mã QR để nhận hồ sơ';

  @override
  String get url => 'URL';

  @override
  String get urlDesc => 'Nhận hồ sơ qua URL';

  @override
  String get file => 'Tệp';

  @override
  String get fileDesc => 'Tải lên trực tiếp tệp hồ sơ';

  @override
  String get name => 'Tên';

  @override
  String get profileNameNullValidationDesc => 'Vui lòng nhập tên hồ sơ';

  @override
  String get profileUrlNullValidationDesc => 'Vui lòng nhập URL hồ sơ';

  @override
  String get profileUrlInvalidValidationDesc =>
      'Vui lòng nhập URL hồ sơ hợp lệ';

  @override
  String get autoUpdate => 'Tự động cập nhật';

  @override
  String get autoUpdateInterval => 'Chu kỳ tự động cập nhật (phút)';

  @override
  String get profileAutoUpdateIntervalNullValidationDesc =>
      'Vui lòng nhập thời gian chu kỳ tự động cập nhật';

  @override
  String get profileAutoUpdateIntervalInvalidValidationDesc =>
      'Vui lòng nhập định dạng thời gian chu kỳ hợp lệ';

  @override
  String get themeMode => 'Chế độ giao diện';

  @override
  String get themeColor => 'Màu chủ đề';

  @override
  String get preview => 'Xem trước';

  @override
  String get auto => 'Tự động';

  @override
  String get light => 'Sáng';

  @override
  String get dark => 'Tối';

  @override
  String get importFromURL => 'Nhập từ URL';

  @override
  String get submit => 'Gửi';

  @override
  String get doYouWantToPass => 'Bạn có muốn cho qua không';

  @override
  String get create => 'Tạo';

  @override
  String get pleaseUploadValidQrcode => 'Vui lòng tải lên mã QR hợp lệ';

  @override
  String get blacklistMode => 'Chế độ danh sách đen';

  @override
  String get whitelistMode => 'Chế độ danh sách trắng';

  @override
  String get selectAll => 'Chọn tất cả';

  @override
  String get cancelSelectAll => 'Bỏ chọn tất cả';

  @override
  String get appAccessControl => 'Kiểm soát truy cập ứng dụng';

  @override
  String get accessControlAllowDesc =>
      'Chỉ cho phép các ứng dụng đã chọn đi qua VPN';

  @override
  String get accessControlNotAllowDesc =>
      'Các ứng dụng đã chọn sẽ được loại trừ khỏi VPN';

  @override
  String get selected => 'Đã chọn';

  @override
  String get proxyPort => 'Cổng proxy';

  @override
  String get port => 'Cổng';

  @override
  String get logLevel => 'Mức nhật ký';

  @override
  String get show => 'Hiển thị';

  @override
  String get hide => 'Ẩn';

  @override
  String get exit => 'Thoát';

  @override
  String get systemProxy => 'Proxy hệ thống';

  @override
  String get project => 'Dự án';

  @override
  String get core => 'Lõi';

  @override
  String get tabAnimation => 'Hiệu ứng chuyển tab';

  @override
  String get desc =>
      'LongyunVPN cung cấp dịch vụ VPN nhanh chóng, an toàn và đáng tin cậy để bảo vệ quyền riêng tư trực tuyến và nâng cao trải nghiệm internet của bạn. Với các máy chủ được tối ưu hóa cùng công nghệ bảo mật hiện đại, chúng tôi giúp người dùng kết nối an toàn và truy cập internet tự do từ mọi nơi.\n\nMục tiêu của chúng tôi là mang đến giải pháp VPN đơn giản, ổn định và đáng tin cậy với những cải tiến liên tục cho trải nghiệm trực tuyến tốt hơn.';

  @override
  String get startVpn => 'Đang khởi động VPN...';

  @override
  String get stopVpn => 'Đang dừng VPN...';

  @override
  String get compatible => 'Chế độ tương thích';

  @override
  String get notSelectedTip => 'Không thể chọn nhóm proxy hiện tại.';

  @override
  String get tip => 'Mẹo';

  @override
  String get account => 'Tài khoản';

  @override
  String get backup => 'Sao lưu';

  @override
  String get backupSuccess => 'Sao lưu thành công';

  @override
  String get noInfo => 'Không có thông tin';

  @override
  String get pleaseBindWebDAV => 'Vui lòng liên kết WebDAV';

  @override
  String get bind => 'Liên kết';

  @override
  String get connectivity => 'Khả năng kết nối:';

  @override
  String get webDAVConfiguration => 'Cấu hình WebDAV';

  @override
  String get address => 'Địa chỉ';

  @override
  String get addressHelp => 'Địa chỉ máy chủ WebDAV';

  @override
  String get addressTip => 'Vui lòng nhập địa chỉ WebDAV hợp lệ';

  @override
  String get password => 'Mật khẩu';

  @override
  String get checkUpdate => 'Kiểm tra cập nhật';

  @override
  String get rateUs => 'Đánh giá ứng dụng';

  @override
  String get googlePlayUnavailable =>
      'Không thể mở Google Play. Vui lòng thử lại.';

  @override
  String get discoverNewVersion => 'Phát hiện phiên bản mới';

  @override
  String get checkUpdateError => 'Ứng dụng hiện tại đã là phiên bản mới nhất';

  @override
  String get checkUpdateFailed => 'Không thể kiểm tra cập nhật';

  @override
  String get pruneCacheDone => 'Đã dọn bộ nhớ đệm';

  @override
  String get logsTestDone => 'Đã thêm nhật ký thử nghiệm';

  @override
  String get goDownload => 'Đi đến tải xuống';

  @override
  String get unknown => 'Không xác định';

  @override
  String get country => 'Quốc gia';

  @override
  String get search => 'Tìm kiếm';

  @override
  String get allowBypass => 'Cho phép ứng dụng bỏ qua VPN';

  @override
  String get allowBypassDesc =>
      'Một số ứng dụng có thể bỏ qua VPN khi bật tùy chọn này';

  @override
  String get externalController => 'Bộ điều khiển ngoài';

  @override
  String get externalControllerDesc =>
      'Khi bật, lõi Clash có thể được điều khiển qua cổng 9090';

  @override
  String get ipv6Desc => 'Khi bật, ứng dụng sẽ có thể nhận lưu lượng IPv6';

  @override
  String get app => 'Ứng dụng';

  @override
  String get general => 'Chung';

  @override
  String get systemProxyDesc => 'Gắn proxy HTTP vào VpnService';

  @override
  String get unifiedDelay => 'Độ trễ hợp nhất';

  @override
  String get unifiedDelayDesc => 'Loại bỏ độ trễ phụ như quá trình bắt tay';

  @override
  String get tcpConcurrent => 'Kết nối TCP đồng thời';

  @override
  String get tcpConcurrentDesc => 'Bật sẽ cho phép xử lý TCP đồng thời';

  @override
  String get geodataLoader => 'Chế độ Geo ít bộ nhớ';

  @override
  String get geodataLoaderDesc =>
      'Bật sẽ sử dụng trình tải Geo tiết kiệm bộ nhớ';

  @override
  String get requests => 'Yêu cầu';

  @override
  String get requestsDesc => 'Xem các bản ghi yêu cầu gần đây';

  @override
  String get findProcessMode => 'Tìm tiến trình';

  @override
  String get init => 'Khởi tạo';

  @override
  String get infiniteTime => 'Hiệu lực dài hạn';

  @override
  String get connections => 'Kết nối';

  @override
  String get connectionsDesc => 'Xem dữ liệu kết nối hiện tại';

  @override
  String get intranetIP => 'IP mạng nội bộ';

  @override
  String get view => 'Xem';

  @override
  String get cut => 'Cắt';

  @override
  String get copy => 'Sao chép';

  @override
  String get paste => 'Dán';

  @override
  String get testUrl => 'URL kiểm tra';

  @override
  String get sync => 'Đồng bộ';

  @override
  String get exclude => 'Ẩn khỏi tác vụ gần đây';

  @override
  String get excludeDesc =>
      'Khi ở chế độ nền, ứng dụng sẽ bị ẩn khỏi danh sách tác vụ gần đây';

  @override
  String get expand => 'Tiêu chuẩn';

  @override
  String get shrink => 'Thu gọn';

  @override
  String get min => 'Tối thiểu';

  @override
  String get tab => 'Thẻ';

  @override
  String get list => 'Danh sách';

  @override
  String get delay => 'Độ trễ';

  @override
  String get style => 'Kiểu dáng';

  @override
  String get size => 'Kích thước';

  @override
  String get sort => 'Sắp xếp';

  @override
  String get columns => 'Số cột';

  @override
  String get proxyGroup => 'Nhóm proxy';

  @override
  String get go => 'Đi tới';

  @override
  String get externalLink => 'Liên kết ngoài';

  @override
  String get otherContributors => 'Người đóng góp khác';

  @override
  String get autoCloseConnections => 'Tự động đóng kết nối';

  @override
  String get autoCloseConnectionsDesc => 'Tự động đóng kết nối sau khi đổi nút';

  @override
  String get onlyStatisticsProxy => 'Chỉ thống kê proxy';

  @override
  String get onlyStatisticsProxyDesc =>
      'Khi bật, chỉ thống kê lưu lượng đi qua proxy';

  @override
  String get pureBlackMode => 'Chế độ đen thuần';

  @override
  String get keepAliveIntervalDesc => 'Chu kỳ duy trì kết nối TCP';

  @override
  String get entries => ' mục';

  @override
  String get local => 'Cục bộ';

  @override
  String get remote => 'Từ xa';

  @override
  String get remoteBackupDesc => 'Sao lưu dữ liệu cục bộ lên WebDAV';

  @override
  String get localBackupDesc => 'Sao lưu dữ liệu cục bộ về máy';

  @override
  String get mode => 'Chế độ';

  @override
  String get time => 'Thời gian';

  @override
  String get source => 'Nguồn';

  @override
  String get action => 'Hành động';

  @override
  String get intelligentSelected => 'Chọn thông minh';

  @override
  String get clipboardImport => 'Nhập từ khay nhớ tạm';

  @override
  String get clipboardExport => 'Xuất ra khay nhớ tạm';

  @override
  String get layout => 'Bố cục';

  @override
  String get tight => 'Chặt';

  @override
  String get standard => 'Tiêu chuẩn';

  @override
  String get loose => 'Thoáng';

  @override
  String get profilesSort => 'Sắp xếp hồ sơ';

  @override
  String get start => 'Bắt đầu';

  @override
  String get stop => 'Dừng';

  @override
  String get dnsDesc => 'Cập nhật các cài đặt liên quan đến DNS';

  @override
  String get key => 'Khóa';

  @override
  String get value => 'Giá trị';

  @override
  String get hostsDesc => 'Thêm Hosts';

  @override
  String get vpnTip => 'Các thay đổi sẽ có hiệu lực sau khi khởi động lại VPN';

  @override
  String get vpnEnableDesc =>
      'Tự động định tuyến toàn bộ lưu lượng hệ thống qua VpnService';

  @override
  String get options => 'Tùy chọn';

  @override
  String get loopback => 'Công cụ mở khóa Loopback';

  @override
  String get loopbackDesc => 'Dùng để mở khóa loopback cho ứng dụng UWP';

  @override
  String get providers => 'Nhà cung cấp';

  @override
  String get proxyProviders => 'Nhà cung cấp proxy';

  @override
  String get ruleProviders => 'Nhà cung cấp quy tắc';

  @override
  String get overrideDns => 'Ghi đè DNS';

  @override
  String get overrideDnsDesc => 'Bật sẽ ghi đè các tùy chọn DNS trong hồ sơ';

  @override
  String get status => 'Trạng thái';

  @override
  String get statusDesc => 'DNS hệ thống sẽ được sử dụng khi tắt';

  @override
  String get preferH3Desc => 'Ưu tiên sử dụng HTTP/3 của DOH';

  @override
  String get respectRules => 'Tuân thủ quy tắc';

  @override
  String get respectRulesDesc =>
      'Kết nối DNS tuân theo quy tắc, cần cấu hình proxy-server-nameserver';

  @override
  String get dnsMode => 'Chế độ DNS';

  @override
  String get fakeipRange => 'Dải Fake-IP';

  @override
  String get fakeipFilter => 'Bộ lọc Fake-IP';

  @override
  String get defaultNameserver => 'Máy chủ tên miền mặc định';

  @override
  String get defaultNameserverDesc => 'Dùng để phân giải máy chủ DNS';

  @override
  String get nameserver => 'Máy chủ tên miền';

  @override
  String get nameserverDesc => 'Dùng để phân giải tên miền';

  @override
  String get useHosts => 'Sử dụng Hosts';

  @override
  String get useSystemHosts => 'Sử dụng Hosts hệ thống';

  @override
  String get nameserverPolicy => 'Chính sách máy chủ tên miền';

  @override
  String get nameserverPolicyDesc =>
      'Chỉ định chính sách máy chủ tên miền tương ứng';

  @override
  String get proxyNameserver => 'Máy chủ tên miền proxy';

  @override
  String get proxyNameserverDesc => 'Tên miền dùng để phân giải các nút proxy';

  @override
  String get fallback => 'Dự phòng';

  @override
  String get fallbackDesc => 'Thường sử dụng DNS nước ngoài';

  @override
  String get fallbackFilter => 'Bộ lọc dự phòng';

  @override
  String get geoipCode => 'Mã GeoIP';

  @override
  String get ipcidr => 'IP-CIDR';

  @override
  String get domain => 'Tên miền';

  @override
  String get reset => 'Đặt lại';

  @override
  String get action_view => 'Hiện/Ẩn';

  @override
  String get action_start => 'Bắt đầu/Dừng';

  @override
  String get action_mode => 'Chuyển chế độ';

  @override
  String get action_proxy => 'Proxy hệ thống';

  @override
  String get action_tun => 'TUN';

  @override
  String get disclaimer => 'Tuyên bố miễn trừ trách nhiệm';

  @override
  String get disclaimerDesc =>
      'LongyunVPN là dịch vụ VPN được thiết kế nhằm cung cấp khả năng truy cập internet an toàn, riêng tư và đáng tin cậy cho người dùng. Dịch vụ này chỉ dành cho các mục đích hợp pháp, bao gồm bảo vệ quyền riêng tư, duyệt web an toàn và cải thiện kết nối trực tuyến.\n\nNgười dùng có trách nhiệm tuân thủ pháp luật và các quy định tại quốc gia hoặc khu vực của mình khi sử dụng LongyunVPN. LongyunVPN không khuyến khích hay hỗ trợ bất kỳ hoạt động bất hợp pháp, hành vi lạm dụng hoặc vi phạm pháp luật hiện hành nào.\n\nLongyunVPN không chịu trách nhiệm đối với mọi hành vi sử dụng sai mục đích của người dùng hoặc bất kỳ hậu quả nào phát sinh từ các hoạt động thực hiện qua kết nối VPN. Khi sử dụng dịch vụ này, người dùng đồng ý tuân thủ điều khoản dịch vụ và sử dụng VPN một cách có trách nhiệm.';

  @override
  String get agree => 'Đồng ý';

  @override
  String get hotkeyManagement => 'Quản lý phím tắt';

  @override
  String get hotkeyManagementDesc => 'Sử dụng bàn phím để điều khiển ứng dụng';

  @override
  String get pressKeyboard => 'Vui lòng nhấn phím trên bàn phím.';

  @override
  String get inputCorrectHotkey => 'Vui lòng nhập tổ hợp phím tắt hợp lệ';

  @override
  String get hotkeyConflict => 'Xung đột phím tắt';

  @override
  String get remove => 'Gỡ bỏ';

  @override
  String get noHotKey => 'Chưa có phím tắt';

  @override
  String get noNetwork => 'Không có mạng';

  @override
  String get ipv6InboundDesc => 'Cho phép lưu lượng đầu vào IPv6';

  @override
  String get exportLogs => 'Xuất nhật ký';

  @override
  String get copyEffectiveConfig => 'Sao chép cấu hình hiệu lực';

  @override
  String get exportEffectiveConfig => 'Xuất cấu hình hiệu lực';

  @override
  String get exportCrashLog => 'Xuất nhật ký sự cố';

  @override
  String get noCrashLog => 'Chưa có nhật ký sự cố nào';

  @override
  String get exportSuccess => 'Xuất thành công';

  @override
  String get iconStyle => 'Kiểu biểu tượng';

  @override
  String get onlyIcon => 'Biểu tượng';

  @override
  String get stackMode => 'Chế độ ngăn xếp';

  @override
  String get network => 'Mạng';

  @override
  String get networkDesc => 'Thay đổi cài đặt liên quan đến mạng';

  @override
  String get bypassDomain => 'Tên miền bỏ qua';

  @override
  String get bypassDomainDesc => 'Chỉ có hiệu lực khi proxy hệ thống được bật';

  @override
  String get resetTip => 'Xác nhận đặt lại';

  @override
  String get icon => 'Biểu tượng';

  @override
  String get noData => 'Không có dữ liệu';

  @override
  String get fontFamily => 'Phông chữ';

  @override
  String get toggle => 'Chuyển đổi';

  @override
  String get system => 'Hệ thống';

  @override
  String get routeMode => 'Chế độ định tuyến';

  @override
  String get routeMode_bypassPrivate => 'Bỏ qua địa chỉ định tuyến riêng tư';

  @override
  String get routeMode_config => 'Sử dụng cấu hình';

  @override
  String get routeAddress => 'Địa chỉ định tuyến';

  @override
  String get routeAddressDesc => 'Cấu hình địa chỉ lắng nghe định tuyến';

  @override
  String get pleaseInputAdminPassword => 'Vui lòng nhập mật khẩu quản trị viên';

  @override
  String get copyEnvVar => 'Đang sao chép biến môi trường';

  @override
  String get memoryInfo => 'Thông tin bộ nhớ';

  @override
  String get cancel => 'Hủy';

  @override
  String get fileIsUpdate =>
      'Tệp đã bị thay đổi. Bạn có muốn lưu các thay đổi không?';

  @override
  String get profileHasUpdate =>
      'Hồ sơ đã được chỉnh sửa. Bạn có muốn tắt tự động cập nhật không?';

  @override
  String get hasCacheChange =>
      'Bạn có muốn lưu tạm các thay đổi vào bộ nhớ đệm không?';

  @override
  String get copySuccess => 'Sao chép thành công';

  @override
  String get copyLink => 'Sao chép liên kết';

  @override
  String get exportFile => 'Xuất tệp';

  @override
  String get cacheCorrupt => 'Bộ nhớ đệm bị hỏng. Bạn có muốn xóa nó không?';

  @override
  String get detectionTip => 'Dựa vào API bên thứ ba, chỉ mang tính tham khảo';

  @override
  String get listen => 'Lắng nghe';

  @override
  String get undo => 'Hoàn tác';

  @override
  String get redo => 'Làm lại';

  @override
  String get none => 'Không có';

  @override
  String get basicConfig => 'Cấu hình cơ bản';

  @override
  String get basicConfigDesc => 'Chỉnh sửa cấu hình cơ bản trên toàn hệ thống';

  @override
  String get advancedConfig => 'Cấu hình nâng cao';

  @override
  String get advancedConfigDesc => 'Cung cấp các tùy chọn cấu hình đa dạng';

  @override
  String selectedCountTitle(Object count) {
    return 'Đã chọn $count mục';
  }

  @override
  String get addRule => 'Thêm quy tắc';

  @override
  String get ruleName => 'Tên quy tắc';

  @override
  String get content => 'Nội dung';

  @override
  String get subRule => 'Quy tắc con';

  @override
  String get ruleTarget => 'Đích quy tắc';

  @override
  String get sourceIp => 'IP nguồn';

  @override
  String get noResolve => 'Không phân giải IP';

  @override
  String get saveChanges => 'Bạn có muốn lưu các thay đổi không?';

  @override
  String get findProcessModeDesc =>
      'Sẽ tiêu tốn một phần hiệu năng sau khi bật';

  @override
  String get tabAnimationDesc => 'Chỉ có hiệu lực ở giao diện di động';

  @override
  String get colorSchemes => 'Bảng phối màu';

  @override
  String get palette => 'Bảng màu';

  @override
  String get tonalSpotScheme => 'Điểm nhấn sắc thái';

  @override
  String get fidelityScheme => 'Trung thực';

  @override
  String get monochromeScheme => 'Đơn sắc';

  @override
  String get neutralScheme => 'Trung tính';

  @override
  String get vibrantScheme => 'Sống động';

  @override
  String get expressiveScheme => 'Biểu cảm';

  @override
  String get contentScheme => 'Theo nội dung';

  @override
  String get rainbowScheme => 'Cầu vồng';

  @override
  String get fruitSaladScheme => 'Đa sắc trái cây';

  @override
  String get developerMode => 'Chế độ nhà phát triển';

  @override
  String get developerModeEnableTip => 'Chế độ nhà phát triển đã được bật.';

  @override
  String get messageTest => 'Kiểm tra thông báo';

  @override
  String get messageTestTip => 'Đây là một thông báo.';

  @override
  String get clearData => 'Xóa dữ liệu';

  @override
  String get textScale => 'Tỷ lệ văn bản';

  @override
  String get internet => 'Internet';

  @override
  String get systemApp => 'Ứng dụng hệ thống';

  @override
  String get noNetworkApp => 'Ứng dụng không có mạng';

  @override
  String get restoreStrategy => 'Chiến lược khôi phục';

  @override
  String get restoreStrategy_override => 'Ghi đè';

  @override
  String get restoreStrategy_compatible => 'Tương thích';

  @override
  String get logsTest => 'Kiểm tra nhật ký';

  @override
  String emptyTip(Object label) {
    return '$label không được để trống';
  }

  @override
  String urlTip(Object label) {
    return '$label phải là một URL';
  }

  @override
  String numberTip(Object label) {
    return '$label phải là một số';
  }

  @override
  String get interval => 'Khoảng thời gian';

  @override
  String existsTip(Object label) {
    return '$label hiện tại đã tồn tại';
  }

  @override
  String deleteTip(Object label) {
    return 'Bạn có chắc chắn muốn xóa $label hiện tại không?';
  }

  @override
  String deleteMultipTip(Object label) {
    return 'Bạn có chắc chắn muốn xóa các $label đã chọn không?';
  }

  @override
  String nullTip(Object label) {
    return 'Chưa có $label nào';
  }

  @override
  String get script => 'Tập lệnh';

  @override
  String get color => 'Màu sắc';

  @override
  String get rename => 'Đổi tên';

  @override
  String get unnamed => 'Chưa đặt tên';

  @override
  String get pleaseEnterScriptName => 'Vui lòng nhập tên tập lệnh';

  @override
  String get mixedPort => 'Cổng hỗn hợp';

  @override
  String get socksPort => 'Cổng Socks';

  @override
  String get redirPort => 'Cổng Redir';

  @override
  String get tproxyPort => 'Cổng Tproxy';

  @override
  String portTip(Object label) {
    return '$label phải nằm trong khoảng từ 1024 đến 65535';
  }

  @override
  String get portConflictTip => 'Vui lòng nhập một cổng khác';

  @override
  String get import => 'Nhập';

  @override
  String get importFile => 'Nhập từ tệp';

  @override
  String get importUrl => 'Nhập từ URL';

  @override
  String get autoSetSystemDns => 'Tự động đặt DNS hệ thống';

  @override
  String details(Object label) {
    return 'Chi tiết $label';
  }

  @override
  String get creationTime => 'Thời gian tạo';

  @override
  String get process => 'Tiến trình';

  @override
  String get host => 'Máy chủ';

  @override
  String get destination => 'Đích đến';

  @override
  String get destinationGeoIP => 'GeoIP đích';

  @override
  String get destinationIPASN => 'IP ASN đích';

  @override
  String get specialProxy => 'Proxy đặc biệt';

  @override
  String get specialRules => 'Quy tắc đặc biệt';

  @override
  String get remoteDestination => 'Đích từ xa';

  @override
  String get networkType => 'Loại mạng';

  @override
  String get proxyChains => 'Chuỗi proxy';

  @override
  String get log => 'Nhật ký';

  @override
  String get connection => 'Kết nối';

  @override
  String get request => 'Yêu cầu';

  @override
  String get connected => 'Đã kết nối';

  @override
  String get disconnected => 'Đã ngắt kết nối';

  @override
  String get connecting => 'Đang kết nối...';

  @override
  String get restartCoreTip => 'Bạn có chắc chắn muốn khởi động lại lõi không?';

  @override
  String get forceRestartCoreTip =>
      'Bạn có chắc chắn muốn buộc khởi động lại lõi không?';

  @override
  String get dnsHijacking => 'Chiếm quyền DNS';

  @override
  String get coreStatus => 'Trạng thái lõi';

  @override
  String get coreStartFailed =>
      'Không thể khởi động lõi VPN. Vui lòng thử lại.';

  @override
  String get appendSystemDns => 'Bổ sung DNS hệ thống';

  @override
  String get appendSystemDnsTip => 'Buộc bổ sung DNS hệ thống vào cấu hình';

  @override
  String get editRule => 'Chỉnh sửa quy tắc';

  @override
  String get overrideMode => 'Chế độ ghi đè';

  @override
  String get standardModeDesc =>
      'Chế độ tiêu chuẩn, ghi đè cấu hình cơ bản và hỗ trợ thêm quy tắc đơn giản';

  @override
  String get scriptModeDesc =>
      'Chế độ tập lệnh, sử dụng tập lệnh mở rộng bên ngoài để ghi đè cấu hình chỉ với một chạm';

  @override
  String get addedRules => 'Quy tắc đã thêm';

  @override
  String get controlGlobalAddedRules => 'Quản lý quy tắc bổ sung toàn cục';

  @override
  String get overrideScript => 'Tập lệnh ghi đè';

  @override
  String get goToConfigureScript => 'Đi đến cấu hình tập lệnh';

  @override
  String get editGlobalRules => 'Chỉnh sửa quy tắc toàn cục';

  @override
  String get externalFetch => 'Lấy từ bên ngoài';

  @override
  String get confirmClearAllData =>
      'Bạn có chắc chắn muốn xóa toàn bộ dữ liệu không?';

  @override
  String get loading => 'Đang tải...';

  @override
  String get loadTest => 'Kiểm tra tải';

  @override
  String yearsAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count năm trước',
      one: '1 năm trước',
    );
    return '$_temp0';
  }

  @override
  String monthsAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tháng trước',
      one: '1 tháng trước',
    );
    return '$_temp0';
  }

  @override
  String daysAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ngày trước',
      one: '1 ngày trước',
    );
    return '$_temp0';
  }

  @override
  String hoursAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giờ trước',
      one: '1 giờ trước',
    );
    return '$_temp0';
  }

  @override
  String minutesAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count phút trước',
      one: '1 phút trước',
    );
    return '$_temp0';
  }

  @override
  String get justNow => 'Vừa xong';

  @override
  String get noLongerRemind => 'Không nhắc lại';

  @override
  String get skipThisVersion => 'Bỏ qua phiên bản này';

  @override
  String get accessControlSettings => 'Cài đặt kiểm soát truy cập';

  @override
  String get turnOn => 'Bật';

  @override
  String get turnOff => 'Tắt';

  @override
  String get vpnConfigChangeDetected => 'Phát hiện thay đổi cấu hình VPN';

  @override
  String get restart => 'Khởi động lại';

  @override
  String get speedStatistics => 'Thống kê tốc độ';

  @override
  String get resetPageChangesTip =>
      'Trang hiện tại có thay đổi. Bạn có chắc chắn muốn đặt lại không?';

  @override
  String get overwriteTypeCustom => 'Tùy chỉnh';

  @override
  String get overwriteTypeCustomDesc =>
      'Chế độ tùy chỉnh, tùy biến hoàn toàn các nhóm proxy và quy tắc';

  @override
  String get unknownNetworkError => 'Lỗi mạng không xác định';

  @override
  String get restoreException => 'Lỗi khôi phục';

  @override
  String get networkException =>
      'Lỗi mạng, vui lòng kiểm tra kết nối và thử lại';

  @override
  String get invalidBackupFile => 'Tệp sao lưu không hợp lệ';

  @override
  String get pruneCache => 'Dọn bộ nhớ đệm';

  @override
  String get backupAndRestore => 'Sao lưu và khôi phục';

  @override
  String get backupAndRestoreDesc => 'Đồng bộ dữ liệu qua WebDAV hoặc tệp';

  @override
  String get restore => 'Khôi phục';

  @override
  String get restoreSuccess => 'Khôi phục thành công';

  @override
  String get restoreFromWebDAVDesc => 'Khôi phục dữ liệu qua WebDAV';

  @override
  String get restoreFromFileDesc => 'Khôi phục dữ liệu từ tệp';

  @override
  String get restoreOnlyConfig => 'Chỉ khôi phục tệp cấu hình';

  @override
  String get restoreAllData => 'Khôi phục toàn bộ dữ liệu';

  @override
  String get addProfile => 'Thêm hồ sơ';

  @override
  String get delayTest => 'Kiểm tra độ trễ';

  @override
  String get proxyGroupEmpty => 'Nhóm proxy đang trống';

  @override
  String get proxyGroupNameEmpty => 'Tên nhóm proxy không được để trống';

  @override
  String get proxyGroupNameDuplicate => 'Tên nhóm proxy bị trùng';

  @override
  String get confirmExitWindow =>
      'Bạn có chắc chắn muốn đóng cửa sổ hiện tại không?';

  @override
  String get dataChangedSave =>
      'Phát hiện dữ liệu đã thay đổi, bạn có muốn lưu không?';

  @override
  String get selectProxyProviders => 'Chọn nhà cung cấp proxy';

  @override
  String get proxyFilter => 'Bộ lọc proxy';

  @override
  String get optional => 'Tùy chọn';

  @override
  String get maxFailedTimes => 'Số lần thất bại tối đa';

  @override
  String get testInterval => 'Chu kỳ kiểm tra';

  @override
  String get excludeProxyFilter => 'Bộ lọc loại trừ proxy';

  @override
  String get excludeType => 'Loại trừ theo loại';

  @override
  String get expectedStatus => 'Trạng thái mong đợi';

  @override
  String get selectProxies => 'Chọn proxy';

  @override
  String get inputProxyGroupName => 'Nhập tên nhóm proxy';

  @override
  String get hideFromList => 'Ẩn khỏi danh sách';

  @override
  String get testWhenUsed => 'Kiểm tra khi sử dụng';

  @override
  String get disableUDP => 'Tắt UDP';

  @override
  String get confirmDeleteProxyGroup =>
      'Bạn có chắc chắn muốn xóa nhóm proxy hiện tại không?';

  @override
  String get ruleEmpty => 'Quy tắc đang trống';

  @override
  String get inputRuleContent => 'Nhập nội dung quy tắc';

  @override
  String get ruleSet => 'Bộ quy tắc';

  @override
  String get selectRuleSet => 'Vui lòng chọn bộ quy tắc';

  @override
  String get splitStrategy => 'Chiến lược phân luồng';

  @override
  String get selectSplitStrategy => 'Vui lòng chọn chiến lược phân luồng';

  @override
  String get selectSubRule => 'Vui lòng chọn quy tắc con';

  @override
  String get noResolveHostname => 'Không phân giải tên máy chủ';

  @override
  String get matchSourceIp => 'Khớp IP nguồn';

  @override
  String get basicInfo => 'Thông tin cơ bản';

  @override
  String get additionalParameters => 'Tham số bổ sung';

  @override
  String get proxyType => 'Loại proxy';

  @override
  String get basicStrategy => 'Chiến lược cơ bản';

  @override
  String get editProxy => 'Chỉnh sửa proxy';

  @override
  String get includeAllProxyProviders => 'Bao gồm tất cả nhà cung cấp proxy';

  @override
  String get includeAllProxyProvidersTip =>
      'Khi bật, sẽ ghi đè các nhà cung cấp proxy đã nhập';

  @override
  String get addProxyProviders => 'Thêm nhà cung cấp proxy';

  @override
  String get includeAllProxies => 'Bao gồm tất cả proxy';

  @override
  String get includeAllProxiesTip =>
      'Nhập tất cả proxy không chứa nhóm proxy; có thể thêm nhóm proxy bổ sung bên dưới';

  @override
  String get proxiesEmpty => 'Danh sách proxy trống';

  @override
  String get addProxies => 'Thêm proxy';

  @override
  String get addProxyGroup => 'Thêm nhóm proxy';

  @override
  String get editProxyGroup => 'Chỉnh sửa nhóm proxy';

  @override
  String get confirmOverwriteTip =>
      'Dữ liệu hiện có sẽ bị ghi đè sau khi xác nhận';

  @override
  String get configDataDetected => 'Phát hiện dữ liệu trong cấu hình';

  @override
  String get quickFill => 'Điền nhanh';

  @override
  String get iconUrl => 'URL biểu tượng';

  @override
  String get iconRecords => 'Lịch sử biểu tượng';

  @override
  String get noRecords => 'Không có bản ghi';

  @override
  String get custom => 'Tùy chỉnh';

  @override
  String get ruleActionDomainDesc => 'Khớp toàn bộ tên miền';

  @override
  String get ruleActionDomainSuffixDesc => 'Khớp hậu tố tên miền';

  @override
  String get ruleActionDomainKeywordDesc => 'Khớp từ khóa tên miền';

  @override
  String get ruleActionDomainRegexDesc =>
      'Khớp ký tự đại diện, chỉ hỗ trợ ký tự * và ?';

  @override
  String get ruleActionGeositeDesc => 'Khớp tên miền trong GeoSite';

  @override
  String get ruleActionIpCidrDesc => 'Khớp dải địa chỉ IP';

  @override
  String get ruleActionIpCidr6Desc =>
      'Khớp dải địa chỉ IP, IP-CIDR6 chỉ là tên gọi khác';

  @override
  String get ruleActionIpSuffixDesc => 'Khớp dải hậu tố IP';

  @override
  String get ruleActionIpAsnDesc => 'Khớp ASN của IP';

  @override
  String get ruleActionGeoipDesc => 'Khớp mã quốc gia của IP';

  @override
  String get ruleActionSrcGeoipDesc => 'Khớp mã quốc gia của IP nguồn';

  @override
  String get ruleActionSrcIpAsnDesc => 'Khớp ASN của IP nguồn';

  @override
  String get ruleActionSrcIpCidrDesc => 'Khớp dải địa chỉ IP nguồn';

  @override
  String get ruleActionSrcIpSuffixDesc => 'Khớp dải hậu tố IP nguồn';

  @override
  String get ruleActionDstPortDesc => 'Khớp dải cổng đích của yêu cầu';

  @override
  String get ruleActionSrcPortDesc => 'Khớp dải cổng nguồn của yêu cầu';

  @override
  String get ruleActionInPortDesc => 'Khớp cổng đầu vào';

  @override
  String get ruleActionInTypeDesc => 'Khớp loại đầu vào';

  @override
  String get ruleActionInUserDesc =>
      'Khớp tên người dùng đầu vào, hỗ trợ nhiều tên cách nhau bởi dấu /';

  @override
  String get ruleActionInNameDesc => 'Khớp tên đầu vào';

  @override
  String get ruleActionProcessPathDesc =>
      'Khớp theo đường dẫn đầy đủ của tiến trình';

  @override
  String get ruleActionProcessPathRegexDesc =>
      'Khớp bằng biểu thức chính quy đường dẫn tiến trình';

  @override
  String get ruleActionProcessNameDesc =>
      'Khớp theo tên tiến trình, khớp tên gói trên Android';

  @override
  String get ruleActionProcessNameRegexDesc =>
      'Khớp bằng biểu thức chính quy tên tiến trình, khớp tên gói trên Android';

  @override
  String get ruleActionUidDesc => 'Khớp USER ID trên Linux';

  @override
  String get ruleActionNetworkDesc => 'Khớp TCP hoặc UDP';

  @override
  String get ruleActionDscpDesc =>
      'Khớp nhãn DSCP (chỉ áp dụng cho đầu vào tproxy UDP)';

  @override
  String get ruleActionRuleSetDesc =>
      'Tham chiếu bộ quy tắc, yêu cầu cấu hình rule-providers';

  @override
  String get ruleActionAndDesc => 'Quy tắc logic AND';

  @override
  String get ruleActionOrDesc => 'Quy tắc logic OR';

  @override
  String get ruleActionNotDesc => 'Quy tắc logic NOT';

  @override
  String get ruleActionSubRuleDesc =>
      'Khớp với quy tắc con, lưu ý cách dùng dấu ngoặc đơn';

  @override
  String get ruleActionMatchDesc => 'Khớp mọi yêu cầu, không cần điều kiện';

  @override
  String get subRuleEmpty => 'Quy tắc con đang trống';

  @override
  String get proxyProvidersNotEmpty => 'Nhà cung cấp proxy không được để trống';

  @override
  String get contentNotEmpty => 'Nội dung không được để trống';

  @override
  String get subRuleNotEmpty => 'Quy tắc con không được để trống';

  @override
  String get splitStrategyNotEmpty =>
      'Chiến lược phân luồng không được để trống';

  @override
  String get proxyProvidersEmpty => 'Nhà cung cấp proxy đang trống';

  @override
  String get timeout => 'Hết thời gian chờ';

  @override
  String invalidSubRule(Object subRule) {
    return '$subRule là SUB_RULE không hợp lệ';
  }

  @override
  String invalidPolicy(Object target) {
    return '$target là chính sách không hợp lệ';
  }

  @override
  String invalidProxyProvider(Object providerName) {
    return '$providerName là nhà cung cấp proxy không hợp lệ';
  }

  @override
  String invalidProxy(Object proxyName) {
    return '$proxyName là proxy không hợp lệ';
  }

  @override
  String get proxyGroupDetectedAbnormal =>
      'Phát hiện nhóm proxy hiện tại có bất thường';

  @override
  String get proxyProviderDetectedAbnormal =>
      'Phát hiện các nhà cung cấp proxy đã chọn có bất thường';

  @override
  String get proxyDetectedAbnormal =>
      'Phát hiện các proxy đã chọn có bất thường';

  @override
  String get createProfile => 'Tạo hồ sơ';

  @override
  String get locationPermissionRequired => 'Yêu cầu quyền truy cập vị trí';

  @override
  String locationPermissionGuide(Object appName) {
    return '1. Mở Cài đặt hệ thống > Quyền riêng tư & Bảo mật\n2. Chọn Dịch vụ định vị\n3. Tìm và đánh dấu chọn $appName trong danh sách bên phải\n\nSau khi hoàn tất thiết lập, hãy quay lại ứng dụng và sử dụng bình thường. Cảm ơn sự hợp tác của bạn.';
  }

  @override
  String get prerequisites => 'Điều kiện tiên quyết';

  @override
  String get ignoreBatteryOptimization => 'Bỏ qua tối ưu hóa pin';

  @override
  String get batteryOptimizationDesc =>
      'Để đảm bảo hoạt động ổn định trong nền, vui lòng tắt tối ưu hóa pin cho ứng dụng này. Chạm để mở cài đặt.';

  @override
  String get batteryOptimizationStatusTip =>
      'Do ảnh hưởng của hệ thống, trạng thái này có thể không phải lúc nào cũng chính xác.';

  @override
  String get locationPermission => 'Quyền vị trí';

  @override
  String get locationPermissionDesc =>
      'Theo yêu cầu của hệ thống, việc lấy tên Wi-Fi cần bạn cấp quyền truy cập vị trí.';

  @override
  String get excludeSsids => 'Loại trừ SSID';

  @override
  String get excludeSsidsDesc =>
      'Khi kết nối với mạng Wi-Fi có SSID bị loại trừ, trạng thái chạy của ứng dụng sẽ tự động thay đổi.';

  @override
  String get ssidsEmpty => 'Danh sách SSID trống';

  @override
  String get onDemand => 'Theo yêu cầu';

  @override
  String get onDemandDesc =>
      'Cấu hình trạng thái hoạt động của ứng dụng cho các tình huống cụ thể';

  @override
  String get locationPermissionDeniedMessage =>
      'Quyền vị trí đã bị từ chối nên không thể lấy tên Wi-Fi hiện tại. Vui lòng cấp quyền vị trí thủ công trong cài đặt hệ thống.';

  @override
  String get addSsid => 'Thêm SSID';

  @override
  String get editSsid => 'Chỉnh sửa SSID';

  @override
  String get authorized => 'Đã cấp quyền';

  @override
  String get tapToAuthorize => 'Chạm để cấp quyền';

  @override
  String get suspended => 'Đang tạm dừng...';

  @override
  String get signIn => 'Đăng nhập';

  @override
  String get email => 'Email';

  @override
  String get logIn => 'Đăng nhập';

  @override
  String get noAccountSignUp => 'Chưa có tài khoản? Đăng ký';

  @override
  String get signUp => 'Đăng ký';

  @override
  String get emailRequired => 'Vui lòng nhập email.';

  @override
  String get emailInvalid => 'Vui lòng nhập địa chỉ email hợp lệ.';

  @override
  String emailDomainNotAllowed(Object domains) {
    return 'Tên miền email không được phép. Cho phép: $domains';
  }

  @override
  String get passwordRequired => 'Vui lòng nhập mật khẩu.';

  @override
  String get passwordTooShort => 'Mật khẩu phải có ít nhất 8 ký tự.';

  @override
  String get passwordsDoNotMatch => 'Mật khẩu xác nhận không khớp.';

  @override
  String get verificationCodeRequired => 'Vui lòng nhập mã xác minh.';

  @override
  String signupConfigError(Object error) {
    return 'Không thể tải yêu cầu đăng ký: $error';
  }

  @override
  String get verificationCode => 'Mã xác minh';

  @override
  String get sendCode => 'Gửi mã';

  @override
  String get confirmPassword => 'Xác nhận mật khẩu';

  @override
  String get invitationCodeRequired => 'Vui lòng nhập mã mời.';

  @override
  String get invitationCode => 'Mã mời';

  @override
  String get invitationCodeOptional => 'Mã mời (không bắt buộc)';

  @override
  String get alreadyHaveAccountSignIn => 'Đã có tài khoản? Đăng nhập';

  @override
  String get refresh => 'Làm mới';

  @override
  String get retry => 'Thử lại';

  @override
  String get buy => 'Mua';

  @override
  String get renew => 'Gia hạn';

  @override
  String get currentPlan => 'Gói hiện tại';

  @override
  String get resetTraffic => 'Đặt lại lưu lượng';

  @override
  String get noPlansAvailable => 'Không có gói nào khả dụng.';

  @override
  String get noPaymentMethods =>
      'Không có phương thức thanh toán nào khả dụng.';

  @override
  String get completePaymentInBrowser =>
      'Hoàn tất thanh toán trong trình duyệt của bạn, sau đó chạm vào \"Tôi đã thanh toán\".';

  @override
  String get noActiveSubscriptionYet =>
      'Chưa có gói đăng ký nào đang hoạt động. Vui lòng thử lại sau ít phút.';

  @override
  String get subscriptionActiveImported =>
      'Gói đăng ký đang hoạt động. Đã nhập hồ sơ.';

  @override
  String get subscriptionActive => 'Gói đăng ký đang hoạt động';

  @override
  String get noSubscription => 'Chưa có gói đăng ký';

  @override
  String get lifetimePlan => 'Gói vĩnh viễn';

  @override
  String expiresDate(Object date) {
    return 'Hết hạn $date';
  }

  @override
  String get noActivePlanChoose =>
      'Chưa có gói nào đang hoạt động — hãy chọn một gói bên dưới để kết nối.';

  @override
  String get waitingForPayment =>
      'Đang chờ thanh toán. Sau khi thanh toán, hãy chạm bên dưới để kích hoạt.';

  @override
  String get ivePaid => 'Tôi đã thanh toán';

  @override
  String get checkout => 'Thanh toán';

  @override
  String get paymentMethod => 'Phương thức thanh toán';

  @override
  String get couponCodeOptional => 'Mã giảm giá (không bắt buộc)';

  @override
  String get continueToPayment => 'Tiếp tục thanh toán';

  @override
  String get periodMonthly => 'Hàng tháng';

  @override
  String get periodQuarterly => 'Hàng quý';

  @override
  String get periodHalfYearly => '6 tháng';

  @override
  String get periodYearly => 'Hàng năm';

  @override
  String get periodTwoYears => '2 năm';

  @override
  String get periodThreeYears => '3 năm';

  @override
  String get periodOneTime => 'Một lần';

  @override
  String get diagnostics => 'Chẩn đoán';

  @override
  String get diagnosticsDesc =>
      'Kiểm tra độ trễ TCP, DNS và proxy cho từng nút';

  @override
  String get copyReport => 'Sao chép báo cáo';

  @override
  String get fastTcpPing => 'Ping TCP nhanh (máy chủ nguồn → nút)';

  @override
  String get runFullTests => 'Chạy kiểm tra đầy đủ';

  @override
  String get runTest => 'Chạy';

  @override
  String get recheckExitIp => 'Kiểm tra lại IP đầu ra';

  @override
  String get stepDnsLookup => 'Tra cứu DNS';

  @override
  String get stepTcpConnectivity => 'Kết nối TCP';

  @override
  String get stepTlsHandshake => 'Bắt tay TLS / HTTPS';

  @override
  String get stepHttpDelay => 'Độ trễ HTTP (qua proxy)';

  @override
  String get verdictTesting => 'Đang kiểm tra…';

  @override
  String get verdictNotTested => 'Chưa kiểm tra';

  @override
  String get verdictDnsFailed => 'Tra cứu tên miền thất bại';

  @override
  String get verdictServerNotResponding => 'Máy chủ không phản hồi';

  @override
  String get verdictTlsFailed => 'Bắt tay bảo mật thất bại';

  @override
  String get verdictCantPassTraffic => 'Không thể truyền lưu lượng';

  @override
  String get verdictHealthy => 'Hoạt động tốt';

  @override
  String get verdictIncomplete => 'Chưa hoàn tất';

  @override
  String get adviceDnsExplanation =>
      'Không thể tra cứu địa chỉ của máy chủ này. Lỗi này hầu như luôn xuất phát từ kết nối internet hoặc DNS của bạn, không phải từ máy chủ.';

  @override
  String get adviceDnsFix =>
      'Hãy kiểm tra kết nối mạng của bạn, sau đó làm mới gói đăng ký.';

  @override
  String get adviceTcpExplanation =>
      'Máy chủ này không phản hồi từ mạng của bạn. Có thể máy chủ đang tạm ngừng hoạt động hoặc bị nhà mạng/tường lửa chặn.';

  @override
  String get adviceTcpFix =>
      'Hãy chuyển sang nút khác. Nếu nhiều nút cùng lỗi, hãy kiểm tra mạng hoặc liên hệ bộ phận hỗ trợ.';

  @override
  String get adviceTlsExplanation =>
      'Có thể kết nối tới máy chủ, nhưng quá trình bắt tay bảo mật (TLS/Reality) đã thất bại. Khóa máy chủ trong gói đăng ký của bạn có thể đã cũ.';

  @override
  String get adviceTlsFix =>
      'Hãy làm mới gói đăng ký. Nếu vẫn lỗi, hãy đổi nút khác hoặc liên hệ bộ phận hỗ trợ.';

  @override
  String get adviceHttpExplanation =>
      'Nút này kết nối được nhưng không thể truy cập internet qua nó — thường do sự cố định tuyến tạm thời phía máy chủ trên nút đó.';

  @override
  String get adviceHttpFix =>
      'Hãy chuyển sang nút khác. Nếu lỗi xảy ra trên nhiều nút, hãy liên hệ bộ phận hỗ trợ.';

  @override
  String get adviceHealthyExplanation =>
      'Nút này có thể kết nối và đang truyền lưu lượng bình thường.';

  @override
  String get adviceHealthyFix =>
      'Mọi thứ đã sẵn sàng — hãy chọn nút này để kết nối.';

  @override
  String get adviceIncompleteExplanation => 'Quá trình kiểm tra chưa hoàn tất.';

  @override
  String get adviceIncompleteFix => 'Hãy thử chạy lại.';

  @override
  String get exitIpChecking => 'Đang kiểm tra IP đầu ra thực tế…';

  @override
  String get exitIpUnavailable =>
      'Không lấy được IP đầu ra — nút đang dùng không thể truy cập internet';

  @override
  String exitIpValue(Object value) {
    return 'IP đầu ra: $value';
  }

  @override
  String nHealthy(Object count) {
    return '$count hoạt động tốt';
  }

  @override
  String nFailing(Object count) {
    return '$count gặp lỗi';
  }

  @override
  String nTotal(Object count) {
    return 'Tổng $count';
  }

  @override
  String get tapToTest => 'Chạm ▶ để kiểm tra';

  @override
  String get noNodesFound =>
      'Không tìm thấy nút nào trong hồ sơ đang hoạt động.';

  @override
  String get noActiveProfileImport =>
      'Chưa có hồ sơ đang hoạt động. Vui lòng nhập gói đăng ký trước.';

  @override
  String get profileFileNotFound => 'Không tìm thấy tệp hồ sơ.';

  @override
  String failedToReadNodes(Object error) {
    return 'Không thể đọc danh sách nút: $error';
  }

  @override
  String get reportCopied => 'Đã sao chép báo cáo chẩn đoán vào khay nhớ tạm';

  @override
  String detailReachableMs(Object ms) {
    return 'Kết nối được — $ms ms';
  }

  @override
  String detailMsViaProxy(Object ms) {
    return '$ms ms qua proxy';
  }

  @override
  String get detailNoResponseProxy => 'Không có phản hồi qua proxy';

  @override
  String get detailSkippedFastPing => 'Đã bỏ qua (ping nhanh)';

  @override
  String get detailNoServerAddress =>
      'Không có địa chỉ máy chủ (dựa trên nhà cung cấp)';

  @override
  String detailDirectIp(Object server) {
    return 'IP trực tiếp ($server) — không cần tra cứu';
  }

  @override
  String detailNoAddressRecords(Object server) {
    return 'Không có bản ghi địa chỉ cho $server';
  }

  @override
  String get detailNoHostPort => 'Không có host:port khả dụng';

  @override
  String get detailTlsSkippedNoTcp => 'Đã bỏ qua — máy chủ không kết nối được';

  @override
  String get detailHandshakeOk => 'Bắt tay thành công';

  @override
  String detailHandshakeOkCert(Object cn) {
    return 'Bắt tay thành công (chứng chỉ: $cn)';
  }

  @override
  String get timedOut => 'Hết thời gian chờ';

  @override
  String get dataLabel => 'Dữ liệu';

  @override
  String usedOfTotal(Object used, Object total) {
    return 'Đã dùng $used / $total';
  }

  @override
  String amountLeft(Object amount) {
    return 'Còn $amount';
  }

  @override
  String get planLabel => 'Gói';

  @override
  String get expires => 'Hết hạn';

  @override
  String get devices => 'Thiết bị';

  @override
  String get balance => 'Số dư';

  @override
  String get noExpiry => 'Không hết hạn';

  @override
  String get lifetime => 'Vĩnh viễn';

  @override
  String nDaysLeft(Object count) {
    return 'Còn $count ngày';
  }

  @override
  String get daysLeftLabel => 'ngày còn lại';

  @override
  String get statusActive => 'Đang hoạt động';

  @override
  String get statusExpiringSoon => 'Sắp hết hạn';

  @override
  String get statusExpired => 'Đã hết hạn';

  @override
  String get statusInactive => 'Chưa kích hoạt';

  @override
  String get renewUpgrade => 'Gia hạn / Nâng cấp';

  @override
  String get getAPlan => 'Chọn mua gói';

  @override
  String get logOut => 'Đăng xuất';

  @override
  String get renewNow => 'Gia hạn ngay';

  @override
  String get managePlan => 'Quản lý gói';

  @override
  String get resetData => 'Đặt lại lưu lượng';

  @override
  String get currentVersion => 'Phiên bản hiện tại';

  @override
  String get latestVersion => 'Phiên bản mới nhất';

  @override
  String get updateNow => 'Cập nhật ngay';

  @override
  String get downloadingUpdate => 'Đang tải bản cập nhật…';

  @override
  String get installerLaunched =>
      'Đang cập nhật LongyunVPN — ứng dụng sẽ tự động đóng và mở lại.';

  @override
  String get updateDownloadFailed =>
      'Tải xuống thất bại. Đang mở trang phát hành thay thế.';

  @override
  String get updateVerificationFailed =>
      'Xác minh bản cập nhật thất bại. Đang mở trang phát hành thay thế.';

  @override
  String get installPermissionRequired =>
      'Hãy cấp quyền cài đặt ứng dụng cho LongyunVPN, sau đó chạm lại vào Cập nhật.';

  @override
  String reconnecting(Object current, Object total) {
    return 'Đang kết nối lại… ($current/$total)';
  }

  @override
  String get reconnectFailed =>
      'Không thể tự động kết nối lại. Chạm để thử lại.';

  @override
  String get noActiveSubscription => 'Chưa có gói đăng ký đang hoạt động';

  @override
  String get noSubscriptionServersMessage =>
      'Bạn chưa có gói VPN đang hoạt động.\nHãy mua một gói để truy cập các máy chủ VPN.';

  @override
  String get buyPremium => 'Mua gói Cao cấp';

  @override
  String get nodeStatus => 'Trạng thái nút';

  @override
  String get refreshStatus => 'Làm mới trạng thái';

  @override
  String get totalNodes => 'Tổng số nút';

  @override
  String get onlineNodes => 'Nút trực tuyến';

  @override
  String get offlineNodes => 'Nút ngoại tuyến';

  @override
  String get online => 'Trực tuyến';

  @override
  String get offline => 'Ngoại tuyến';

  @override
  String get noNodesAvailable => 'Không có nút nào khả dụng';

  @override
  String get noNodesFoundTitle => 'Không tìm thấy nút nào';

  @override
  String get refreshSubscriptionHint => 'Vui lòng làm mới gói đăng ký của bạn.';

  @override
  String get unknownNodes => 'Nút không xác định';

  @override
  String get lastUpdated => 'Cập nhật lần cuối';

  @override
  String get lastChecked => 'Kiểm tra lần cuối';

  @override
  String get never => 'Chưa từng';

  @override
  String get refreshing => 'Đang làm mới…';

  @override
  String get completed => 'Hoàn tất';

  @override
  String checkingProgress(int done, int total) {
    return 'Đang kiểm tra… ($done/$total)';
  }

  @override
  String get killSwitch => 'Ngắt kết nối khẩn cấp';

  @override
  String get killSwitchDesc => 'Chặn internet nếu VPN bị ngắt (VPN luôn bật)';

  @override
  String get killSwitchGuide =>
      'Trong cài đặt hệ thống, hãy bật \"VPN luôn bật\" và \"Chặn kết nối không có VPN\" cho LongyunVPN. Thao tác này sẽ chặn mọi lưu lượng bất cứ khi nào VPN chưa kết nối, giúp ngăn rò rỉ.';

  @override
  String get openSettings => 'Mở cài đặt';

  @override
  String get quickConnect => 'Kết nối nhanh';

  @override
  String quickConnectedTo(Object name) {
    return 'Đã kết nối tới $name';
  }

  @override
  String get quickConnectNoNode => 'Không có nút nào phản hồi';

  @override
  String get close => 'Đóng';

  @override
  String get whitelistYourIp => 'Thêm IP vào danh sách trắng';

  @override
  String get whitelistWhyTitle => 'Tại sao tôi cần xác minh IP của mình?';

  @override
  String get whitelistInfo =>
      'Để tăng cường bảo mật và tối ưu hóa mạng, địa chỉ IP hiện tại của bạn phải được thêm vào danh sách trắng của chúng tôi trước khi truy cập máy chủ.\n\nSau khi xác minh:\n✓ Độ trễ/trạng thái máy chủ sẽ hiển thị chính xác\n✓ Tất cả máy chủ sẽ có thể truy cập được\n✓ Tốc độ và độ ổn định kết nối sẽ được cải thiện\n\nNếu IP mạng của bạn thay đổi, bạn cần xác minh lại để thêm địa chỉ IP mới vào danh sách trắng. Đây không phải là lỗi — bạn chỉ cần xác minh một lần cho mỗi lần thay đổi mạng/IP.';

  @override
  String get reload => 'Tải lại';

  @override
  String get openInBrowser => 'Mở trong trình duyệt';

  @override
  String get openInApp => 'Mở trong LongyunVPN';

  @override
  String get resetSubscribeUrl => 'Đặt lại khóa truy cập';

  @override
  String get resetSubscribeUrlTip =>
      'Thao tác này sẽ tạo khóa truy cập thiết bị mới và làm mới thông tin máy chủ. Các thiết bị đã đăng nhập khác có thể cần làm mới để tiếp tục kết nối. Tiếp tục?';

  @override
  String get resetSubscribeUrlSuccess => 'Đã đặt lại và đồng bộ khóa truy cập';

  @override
  String get connectAction => 'Kết nối';

  @override
  String get disconnectAction => 'Ngắt kết nối';

  @override
  String get orderHistory => 'Lịch sử đơn hàng';

  @override
  String get noOrders => 'Chưa có đơn hàng nào';

  @override
  String get orderPending => 'Chưa thanh toán';

  @override
  String get orderProcessing => 'Đang xử lý';

  @override
  String get orderCancelled => 'Đã hủy';

  @override
  String get orderCompleted => 'Hoàn tất';

  @override
  String get orderDiscounted => 'Đã giảm giá';

  @override
  String get cancelOrder => 'Hủy đơn hàng';

  @override
  String get orderCancelled_success => 'Đã hủy đơn hàng';

  @override
  String get payNow => 'Thanh toán ngay';

  @override
  String get orderNotPaidYet =>
      'Đơn hàng này chưa được thanh toán. Hãy hoàn tất thanh toán để kích hoạt.';

  @override
  String get orderProcessingHint =>
      'Đã nhận thanh toán. Đang kích hoạt gói của bạn — quá trình này thường chỉ mất một lát.';

  @override
  String get orderWasCancelled => 'Đơn hàng này đã bị hủy.';

  @override
  String get visitWebsite => 'Truy cập trang web của chúng tôi';

  @override
  String get forgotPassword => 'Quên mật khẩu?';

  @override
  String get resetPassword => 'Đặt lại mật khẩu';

  @override
  String get resetPasswordSubtitle =>
      'Chúng tôi sẽ gửi mã xác minh qua email cho bạn.';

  @override
  String get newPassword => 'Mật khẩu mới';

  @override
  String get resetPasswordSuccess =>
      'Đã đổi mật khẩu. Bây giờ bạn có thể đăng nhập.';

  @override
  String get backToSignIn => 'Quay lại đăng nhập';

  @override
  String get rememberMe => 'Ghi nhớ đăng nhập';

  @override
  String get subscriptionApplyFailed =>
      'Đã tải gói đăng ký nhưng không thể áp dụng cấu hình mới. Vui lòng thử lại.';

  @override
  String get subscriptionDownloadFailed =>
      'Không thể tải gói đăng ký của bạn. Vui lòng kiểm tra kết nối internet và thử lại.';

  @override
  String get appTranslocatedTitle => 'Di chuyển LongyunVPN vào Ứng dụng';

  @override
  String get appTranslocatedMessage =>
      'LongyunVPN được mở trực tiếp từ thư mục tải xuống hoặc tệp ảnh đĩa, nên macOS đang chạy ứng dụng từ bản sao tạm thời chỉ đọc. Ở chế độ đó, không thể bật chế độ TUN và tùy chọn Tự động khởi chạy cùng hệ thống sẽ ngừng hoạt động sau khi khởi động lại.\n\nHãy thoát, kéo LongyunVPN vào thư mục Applications (Ứng dụng) và mở lại từ đó.';

  @override
  String get quitAndMove => 'Thoát và di chuyển';

  @override
  String get notNow => 'Để sau';

  @override
  String get proxyOnlyWarning =>
      'Chỉ dùng proxy. WebRTC có thể để lộ IP của nhà mạng.';

  @override
  String get tunDnsWarning =>
      'TUN chưa bật định tuyến nghiêm ngặt. DNS có thể đến nhà mạng.';

  @override
  String get enableStrictTun => 'Bật TUN và định tuyến nghiêm ngặt';

  @override
  String get proxyRestoreFailed =>
      'Không thể khôi phục proxy hệ thống. Hãy kiểm tra cài đặt proxy.';

  @override
  String get leakTestMismatch =>
      'Khác với IP đầu ra VPN. Hãy kiểm tra định tuyến và quy tắc phân luồng.';

  @override
  String get desktopKillSwitchDesc =>
      'Dùng định tuyến nghiêm ngặt khi TUN hoạt động. Trên Windows, chế độ này cũng hạn chế DNS bên ngoài TUN. Bảo vệ kết thúc khi TUN dừng.';

  @override
  String get leakTestTitle => 'Kiểm tra rò rỉ';

  @override
  String get leakTestMenuDesc =>
      'Kiểm tra xem lưu lượng của bạn có thực sự đi qua đường hầm không';

  @override
  String get leakTestIntro =>
      'Kiểm tra xem lưu lượng của bạn có thực sự đi qua VPN hay không bằng cách so sánh IP đầu ra với IPv4/IPv6 trực tiếp, WebRTC UDP STUN và các phép đo DNS.';

  @override
  String get leakTestRun => 'Chạy kiểm tra';

  @override
  String get leakTestRunning => 'Đang kiểm tra…';

  @override
  String get leakTestNotConnected =>
      'VPN chưa được kết nối. Hãy kết nối trước rồi chạy kiểm tra.';

  @override
  String get leakTestVerdictProtected =>
      'Không thấy sai lệch trong các kiểm tra đã hoàn tất';

  @override
  String get leakTestVerdictLeak =>
      'Phát hiện rò rỉ — lưu lượng của bạn không đi qua VPN';

  @override
  String get leakTestVerdictWarn =>
      'Có khả năng rò rỉ — hãy xem chi tiết bên dưới';

  @override
  String get leakTestVerdictError => 'Không thể hoàn tất kiểm tra (lỗi mạng)';

  @override
  String get leakTestRowExitIp => 'IP đầu ra (qua VPN)';

  @override
  String get leakTestRowRealIp => 'IP khi không dùng proxy HTTP';

  @override
  String get leakTestRowIpv6 => 'Lộ IPv6';

  @override
  String get leakTestRowDns => 'Đường dẫn DNS (Fake-IP / UDP:53)';

  @override
  String get leakTestRowStun => 'WebRTC / UDP STUN';

  @override
  String get leakTestDnsTunCaptured => 'Truy vấn này trả về địa chỉ Fake-IP';

  @override
  String get leakTestDnsMatchExit => 'DNS qua UDP khớp với IP đầu ra VPN';

  @override
  String get leakTestDnsBypassWarn =>
      'UDP:53 bị lộ ra ngoài proxy HTTP — hãy bật TUN để dẫn DNS qua đường hầm';

  @override
  String get leakTestStunBlocked =>
      'UDP trực tiếp bị chặn — không có rò rỉ WebRTC STUN';

  @override
  String get leakTestStunTunneled =>
      'Lưu lượng đi ra STUN UDP khớp với đầu ra VPN';

  @override
  String get leakTestStunLeak =>
      'WebRTC STUN làm lộ IP thực của bạn qua UDP — hãy bật chế độ TUN';

  @override
  String get leakTestSameAsReal => 'Trùng với IP thực của bạn';

  @override
  String get leakTestDiffersFromReal => 'Khác với IP thực của bạn';

  @override
  String get leakTestTunCapturesAll => 'Kết quả này khớp với IP đầu ra VPN';

  @override
  String get leakTestIpv6None => 'Không có kết quả IPv6';

  @override
  String get leakTestIpv6Exposed =>
      'IPv6 công khai có thể truy cập — có thể đi vòng qua đường hầm';

  @override
  String get leakTestCouldNotDetermine => 'Không thể xác định';

  @override
  String get leakTestUdp53Blocked => 'UDP:53 bị chặn';

  @override
  String get leakTestUdpStunClosed => 'UDP 19302 đã đóng';

  @override
  String get leakTestFootnote =>
      'Kiểm tra khả năng ẩn IP đầu ra, IPv4/IPv6 trực tiếp, đường dẫn DNS Fake-IP/UDP:53 và khả năng kết nối WebRTC STUN UDP.';

  @override
  String get splitTunnelTitle => 'Tách luồng VPN';

  @override
  String get splitTunnelMenuDesc => 'Chọn ứng dụng nào sử dụng VPN';

  @override
  String get splitTunnelIntro =>
      'Định tuyến các ứng dụng cụ thể đi ngoài VPN, hoặc chỉ đưa các ứng dụng cụ thể đi qua VPN. Khớp theo tên tiến trình và áp dụng trên máy tính.';

  @override
  String get splitTunnelModeOff => 'Tắt';

  @override
  String get splitTunnelModeExclude => 'Loại trừ các ứng dụng đã chọn';

  @override
  String get splitTunnelModeInclude => 'Chỉ các ứng dụng đã chọn';

  @override
  String get splitTunnelModeOffDesc => 'Toàn bộ lưu lượng đều đi qua VPN.';

  @override
  String get splitTunnelModeExcludeDesc =>
      'Các ứng dụng trong danh sách sẽ bỏ qua VPN; mọi lưu lượng khác đều đi qua đường hầm.';

  @override
  String get splitTunnelModeIncludeDesc =>
      'Chỉ các ứng dụng trong danh sách đi qua đường hầm; mọi lưu lượng khác đều đi trực tiếp.';

  @override
  String get splitTunnelAppsHeader => 'Ứng dụng';

  @override
  String get splitTunnelAddTitle => 'Thêm tiến trình';

  @override
  String get splitTunnelAddHint => 'Tên tiến trình, ví dụ: chrome.exe';

  @override
  String get splitTunnelEmptyList => 'Chưa có ứng dụng nào được thêm.';

  @override
  String get splitTunnelFootnote =>
      'Nhập chính xác tên tiến trình/tệp thực thi mà hệ thống báo cáo (ví dụ: “chrome.exe” trên Windows, “Telegram” trên macOS/Linux).';

  @override
  String get splitTunnelPickRunningApp => 'Chọn ứng dụng đang chạy';

  @override
  String get splitTunnelFilterProcessesHint => 'Lọc tiến trình đang chạy…';

  @override
  String get splitTunnelNoMatchingApps =>
      'Không có ứng dụng đang chạy nào phù hợp';

  @override
  String get orderCredited => 'Đã khấu trừ nâng cấp';

  @override
  String get orderCreditedHint =>
      'Đơn hàng này đã được khấu trừ vào một gói nâng cấp khác.';

  @override
  String get orderStatusUnknownHint =>
      'Không thể xác minh trạng thái đơn hàng này. Vui lòng thử lại.';

  @override
  String get statusTrafficExhausted => 'Đã hết lưu lượng';

  @override
  String get trafficExhaustedBannerHint =>
      'Bạn đã dùng hết dữ liệu trong chu kỳ này. Đặt lại lưu lượng hoặc nâng cấp để kết nối lại.';

  @override
  String get trafficExhaustedServersMessage =>
      'Bạn đã dùng hết dữ liệu khả dụng của gói.\nHãy đặt lại lưu lượng, chờ kỳ đặt lại tiếp theo hoặc nâng cấp gói để kết nối lại.';

  @override
  String get deviceLimit => 'Giới hạn thiết bị';

  @override
  String get unlimited => 'Không giới hạn';

  @override
  String get resetsToday => 'Đặt lại hôm nay';

  @override
  String resetsInDays(Object count) {
    return 'Đặt lại sau $count ngày';
  }

  @override
  String get resetsInOneDay => 'Đặt lại sau 1 ngày';

  @override
  String get dailyTraffic => 'Lưu lượng hằng ngày';

  @override
  String get hideChart => 'Ẩn biểu đồ';

  @override
  String get announcements => 'Thông báo';

  @override
  String get offlineCachedJustNow => 'Ngoại tuyến · Vừa lưu đệm';

  @override
  String offlineCachedMinutesAgo(Object count) {
    return 'Ngoại tuyến · Lưu đệm $count phút trước';
  }

  @override
  String offlineCachedHoursAgo(Object count) {
    return 'Ngoại tuyến · Lưu đệm $count giờ trước';
  }

  @override
  String offlineCachedDaysAgo(Object count) {
    return 'Ngoại tuyến · Lưu đệm $count ngày trước';
  }

  @override
  String get offlineCachedSnapshot => 'Ngoại tuyến · Dữ liệu lưu đệm';

  @override
  String get resumePayment => 'Tiếp tục thanh toán';

  @override
  String get paymentReceivedUpdatingAccess =>
      'Đã nhận thanh toán · Đang cập nhật quyền truy cập…';

  @override
  String get accessSyncFailedHint =>
      'Đã xác nhận thanh toán nhưng hồ sơ tài khoản vẫn chưa cập nhật xong.';

  @override
  String get retrySync => 'Thử đồng bộ lại';

  @override
  String get planSwitchConfirm =>
      'Chuyển sang gói khác sẽ thay thế gói đăng ký hiện tại theo quy tắc nâng cấp. Tiếp tục?';

  @override
  String get scanWithPaymentApp => 'Quét bằng ứng dụng thanh toán để hoàn tất:';

  @override
  String get applyCoupon => 'Áp dụng';

  @override
  String couponApplied(Object name) {
    return 'Đã áp dụng mã giảm giá: $name';
  }

  @override
  String get planPrice => 'Giá gói';

  @override
  String get couponDiscount => 'Giảm giá mã';

  @override
  String get paymentFee => 'Phí thanh toán';

  @override
  String paymentFeeLabel(Object fee) {
    return 'Phí: $fee';
  }

  @override
  String get totalLabel => 'Tổng cộng';

  @override
  String get commissionLabel => 'Hoa hồng';

  @override
  String get preferencesSaved => 'Đã lưu tùy chọn';

  @override
  String get home => 'Trang chủ';

  @override
  String get buyPlan => 'Mua gói';

  @override
  String get nodes => 'Máy chủ';

  @override
  String get traffic => 'Lưu lượng';

  @override
  String get inviteAndEarn => 'Mời & Kiếm thưởng';

  @override
  String get support => 'Hỗ trợ';

  @override
  String get notConnected => 'Chưa kết nối';

  @override
  String get ruleMode => 'Theo quy tắc';

  @override
  String get globalMode => 'Toàn cục';

  @override
  String get tunMode => 'Chế độ TUN';

  @override
  String get switchNode => 'Đổi máy chủ';

  @override
  String get downloadSpeed => 'Tốc độ tải xuống';

  @override
  String get uploadSpeed => 'Tốc độ tải lên';

  @override
  String get smartConnect => 'Kết nối thông minh';

  @override
  String get untested => 'Chưa đo';

  @override
  String get noNodeSelected => 'Chưa chọn máy chủ';

  @override
  String get viewAllNodes => 'Xem tất cả máy chủ';

  @override
  String get logOutConfirm =>
      'Đăng xuất và xóa hồ sơ đăng ký đã đồng bộ trên thiết bị này?';

  @override
  String get subscriptionRefreshed => 'Đã làm mới gói đăng ký';

  @override
  String get dailyUsageHistory => 'Lịch sử lưu lượng ngày';

  @override
  String get sessionTraffic => 'Lưu lượng phiên';

  @override
  String get giftCardTitle => 'Thẻ quà tặng';

  @override
  String get collapseSidebar => 'Thu gọn thanh bên';

  @override
  String get expandSidebar => 'Mở rộng thanh bên';

  @override
  String get privacyPolicy => 'Chính sách bảo mật';

  @override
  String get termsOfService => 'Điều khoản dịch vụ';

  @override
  String get legalAndPrivacy => 'Pháp lý & Bảo mật';

  @override
  String get agreeToPoliciesLabel => 'Tôi đồng ý với';

  @override
  String get andWord => 'và';

  @override
  String get pleaseAgreeToPolicies =>
      'Vui lòng đồng ý với Điều khoản dịch vụ và Chính sách bảo mật để tiếp tục.';

  @override
  String get vpnDisclosureTitle => 'Thông báo dịch vụ VPN & Bảo mật';

  @override
  String get vpnDisclosureBody =>
      'LongyunVPN sử dụng VpnService của hệ thống Android để thiết lập đường hầm mã hóa ở cấp thiết bị nhằm kết nối an toàn và riêng tư. Chúng tôi không ghi lại nhật ký duyệt web hoặc chuyển hướng lưu lượng cho mục đích quảng cáo. Email và dữ liệu gói cước chỉ dùng để xác thực và cung cấp dịch vụ.';

  @override
  String get deleteAccount => 'Xóa tài khoản';

  @override
  String get deleteAccountSubtitle =>
      'Xóa vĩnh viễn tài khoản và dữ liệu liên quan của bạn';

  @override
  String get deleteAccountConfirmTitle => 'Xóa tài khoản?';

  @override
  String deleteAccountConfirmBody(Object email) {
    return 'Thao tác này sẽ gửi yêu cầu xóa vĩnh viễn tài khoản $email. Hồ sơ tài khoản, phiên đăng nhập và dữ liệu gói cước sẽ bị xóa vĩnh viễn trong vòng 72 giờ và không thể hoàn tác.';
  }

  @override
  String get deleteAccountSubmitted =>
      'Đã gửi yêu cầu xóa tài khoản. Bạn đã được đăng xuất.';

  @override
  String get deleteAccountSubmitFailed =>
      'Không thể gửi yêu cầu tự động. Bạn có thể hoàn tất việc xóa tài khoản trên trang web của chúng tôi.';

  @override
  String get openWebDeletionPage => 'Mở trang xóa trên web';

  @override
  String get playStorePlanManagementHint =>
      'Gói đăng ký được quản lý thông qua tài khoản LongyunVPN hiện tại của bạn. Nhấn Làm mới sau khi thay đổi để đồng bộ quyền truy cập.';

  @override
  String get subscriptionStatusTitle => 'Trạng thái gói đăng ký';

  @override
  String get generalSection => 'Chung';

  @override
  String get connectionSection => 'Kết nối';

  @override
  String get diagnosticsAndMoreSection => 'Chẩn đoán & Khác';

  @override
  String get blockQuic => 'Chặn QUIC (HTTP/3)';

  @override
  String get blockQuicDesc =>
      'Chặn cổng UDP 443 ở chế độ Theo quy tắc và Toàn cục. Ứng dụng có thể chuyển sang TCP.';

  @override
  String get accountAndSecuritySection => 'Tài khoản & Bảo mật';

  @override
  String get activeSessions => 'Phiên hoạt động';

  @override
  String get changePassword => 'Đổi mật khẩu';

  @override
  String get expiryEmailReminders => 'Email nhắc hết hạn';

  @override
  String get lowTrafficEmailReminders => 'Email nhắc sắp hết lưu lượng';

  @override
  String get subscriptionCountdown => 'Thời gian còn lại';

  @override
  String get countdownDays => 'NGÀY';

  @override
  String get countdownHours => 'GIỜ';

  @override
  String get countdownMinutes => 'PHÚT';

  @override
  String get countdownSeconds => 'GIÂY';

  @override
  String get vpnDisclosureBodyDesktop =>
      'LongyunVPN tạo đường hầm proxy hoặc TUN được mã hóa trên máy tính của bạn để kết nối internet riêng tư và an toàn. Chúng tôi không ghi lại lịch sử duyệt web hoặc chuyển hướng lưu lượng cho quảng cáo.';

  @override
  String get systemProxyDescDesktop =>
      'Cấu hình proxy hệ thống OS để định tuyến lưu lượng qua LongyunVPN';

  @override
  String get systemProxyFailed => 'Không thể bật proxy hệ thống';

  @override
  String get invalidFormatTip => 'Định dạng không hợp lệ';

  @override
  String get loopbackToolMissing => 'Không tìm thấy công cụ loopback';
}
