// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get new_connection => 'Kết nối mới';

  @override
  String get refresh_connection => 'Làm mới';

  @override
  String get edit_connection => 'Sửa kết nối';

  @override
  String get duplicate_connection => 'Sao chép kết nối';

  @override
  String get del_connection => 'Xóa kết nối';

  @override
  String get close_connection => 'Đóng kết nối';

  @override
  String get add_new_line => 'Thêm dòng mới';

  @override
  String get dump_to_clipboard => 'Sao chép thành lệnh';

  @override
  String get redis_version => 'Phiên bản Redis';

  @override
  String get process_id => 'ID tiến trình';

  @override
  String get used_memory => 'Bộ nhớ đã sử dụng';

  @override
  String get used_memory_peak => 'Bộ nhớ sử dụng cao nhất';

  @override
  String get used_memory_lua => 'Bộ nhớ Lua đã sử dụng';

  @override
  String get connected_clients => 'Máy khách đang kết nối';

  @override
  String get total_connections_received => 'Tổng số kết nối';

  @override
  String get total_commands_processed => 'Tổng số lệnh đã xử lý';

  @override
  String get key_statistics => 'Thống kê khóa';

  @override
  String get all_redis_info => 'Tất cả thông tin Redis';

  @override
  String get server => 'Máy chủ';

  @override
  String get memory => 'Bộ nhớ';

  @override
  String get stats => 'Thống kê';

  @override
  String get settings => 'Cài đặt';

  @override
  String get ui_settings => 'Giao diện';

  @override
  String get feature_settings => 'Chức năng';

  @override
  String get common_settings => 'Chung';

  @override
  String get confirm_to_delete_row_data => 'Xác nhận xóa dữ liệu hàng này?';

  @override
  String get delete_success => 'Xóa thành công';

  @override
  String get delete_failed => 'Xóa thất bại';

  @override
  String get modify_success => 'Sửa đổi thành công';

  @override
  String get modify_failed => 'Sửa đổi thất bại';

  @override
  String get add_success => 'Thêm thành công';

  @override
  String get add_failed => 'Thêm thất bại';

  @override
  String get value_exists => 'Giá trị đã tồn tại';

  @override
  String get value_not_exists => 'Giá trị không tồn tại';

  @override
  String get refresh_success => 'Làm mới thành công';

  @override
  String get click_enter_to_rename => 'Nhấp hoặc nhấn Enter để đổi tên';

  @override
  String get click_enter_to_ttl => 'Nhấp hoặc nhấn Enter để sửa đổi TTL';

  @override
  String confirm_to_delete_key(Object key) {
    return 'Xác nhận xóa $key ?';
  }

  @override
  String confirm_to_rename_key(Object newKey, Object oldKey) {
    return 'Xác nhận đổi tên $oldKey -> $newKey ?';
  }

  @override
  String get edit_line => 'Sửa dòng';

  @override
  String get auto_refresh => 'Tự động làm mới';

  @override
  String auto_refresh_tip(Object interval) {
    return 'Tự động làm mới, làm mới mỗi $interval giây';
  }

  @override
  String get key_not_exists => 'Khóa không tồn tại';

  @override
  String get collapse_all => 'Thu gọn tất cả';

  @override
  String get expand_all => 'Mở rộng tất cả';

  @override
  String get json_format_failed => 'Phân tích Json thất bại';

  @override
  String get msgpack_format_failed => 'Phân tích Msgpack thất bại';

  @override
  String get php_unserialize_format_failed => 'Giải tuần tự PHP thất bại';

  @override
  String get clean_up => 'Dọn dẹp';

  @override
  String get redis_console => 'Bảng điều khiển Redis';

  @override
  String get confirm_to_delete_connection => 'Xác nhận xóa kết nối?';

  @override
  String get connection_exists => 'Cấu hình kết nối đã tồn tại';

  @override
  String get close_to_edit_connection =>
      'Bạn phải đóng kết nối trước khi chỉnh sửa';

  @override
  String get close_to_connection => 'Xác nhận đóng kết nối?';

  @override
  String get ttl_delete => 'Đặt TTL <= 0 sẽ xóa khóa trực tiếp';

  @override
  String get max_page_reached => 'Đã đạt đến trang tối đa';

  @override
  String get add_new_key => 'Khóa mới';

  @override
  String get enter_new_key => 'Nhập tên khóa mới của bạn trước';

  @override
  String get key_type => 'Loại khóa';

  @override
  String get save => 'Lưu';

  @override
  String get enter_to_search => 'Nhấn Enter để tìm kiếm';

  @override
  String get export_success => 'Xuất thành công';

  @override
  String get select_import_file => 'Chọn tệp';

  @override
  String get import_success => 'Nhập thành công';

  @override
  String get put_file_here => 'Kéo tệp vào đây hoặc nhấp để chọn';

  @override
  String get config_connections => 'Kết nối';

  @override
  String get import => 'Nhập';

  @override
  String get export => 'Xuất';

  @override
  String get open => 'Mở';

  @override
  String get close => 'Đóng';

  @override
  String get open_new_tab => 'Mở trong tab mới';

  @override
  String get exact_search => 'Tìm kiếm chính xác';

  @override
  String get enter_to_exec =>
      'Nhấn Enter để thực thi lệnh, Lên và Xuống để chuyển đổi lịch sử';

  @override
  String get pre_version => 'Phiên bản';

  @override
  String get manual_update => 'Tải xuống thủ công';

  @override
  String get retry_too_many_times =>
      'Quá nhiều lần thử kết nối lại. Vui lòng kiểm tra trạng thái máy chủ';

  @override
  String get key_to_search => 'Tìm kiếm từ khóa';

  @override
  String get search_connection => 'Tìm kiếm kết nối';

  @override
  String get begin_update => 'Cập nhật';

  @override
  String get ignore_this_version => 'Bỏ qua phiên bản này';

  @override
  String get check_update => 'Kiểm tra cập nhật';

  @override
  String get update_checking => 'Đang kiểm tra cập nhật, vui lòng đợi...';

  @override
  String get update_available => 'Đã tìm thấy phiên bản mới';

  @override
  String get update_not_available => 'Phiên bản của bạn đã được cập nhật';

  @override
  String get update_error => 'Cập nhật thất bại';

  @override
  String get update_downloading => 'Đang tải xuống...';

  @override
  String get update_download_progress => 'Tiến trình tải xuống';

  @override
  String get update_downloaded =>
      '\'Tải xuống bản cập nhật hoàn tất, vui lòng khởi động lại ứng dụng của bạn.';

  @override
  String get tips =>
      'If you are using Windows, after closing the app, waiting the desktop icon to refresh to a normal state(about 10 seconds), and then you can reopen it';

  @override
  String get mac_not_support_auto_update =>
      '\'Mac không hỗ trợ cập nhật tự động, vui lòng <a href=\"https://github.com/qishibo/AnotherRedisDesktopManager/releases\">tải xuống</a> và cài đặt lại thủ công,';

  @override
  String get br_hr_br_love =>
      '❤️if it\'s useful to you, you can sponsor through AppStore, and AppStore will automatically update it for you.';

  @override
  String get font_family => 'Phông chữ';

  @override
  String get font_faq_title => 'Hướng dẫn cài đặt phông chữ';

  @override
  String get font_faq => '\'1. Có thể đặt nhiều phông chữ<br>';

  @override
  String get private_key_faq =>
      '\'Hỗ trợ khóa riêng tư định dạng RSA, bắt đầu bằng <pre>-----BEGIN RSA PRIVATE KEY-----</pre>';

  @override
  String get dark_mode => 'Chế độ tối';

  @override
  String get load_more_keys => 'tải thêm';

  @override
  String get key_name => 'Tên khóa';

  @override
  String get project_home => 'Trang dự án';

  @override
  String get cluster_faq =>
      'Chọn bất kỳ nút nào trong cụm để điền và các nút khác sẽ được xác định tự động.';

  @override
  String get redis_status => 'Thông tin Redis';

  @override
  String confirm_flush_db(Object db) {
    return 'Xác nhận xóa tất cả các khóa trong db$db ?';
  }

  @override
  String get flushdb => 'Xóa DB';

  @override
  String flushdb_prompt(Object txt) {
    return 'Nhập \"$txt\"';
  }

  @override
  String get info_disabled =>
      'Lỗi thực thi lệnh thông tin (có thể đã bị vô hiệu hóa), không thể hiển thị thông tin redis';

  @override
  String get page_zoom => 'Thu phóng trang';

  @override
  String get scan_disabled =>
      'Lỗi thực thi lệnh quét (có thể đã bị vô hiệu hóa), không thể hiển thị danh sách khóa';

  @override
  String get key_type_not_support =>
      'Hiển thị trực quan không được hỗ trợ cho loại này. Vui lòng sử dụng bảng điều khiển';

  @override
  String get delete_folder => 'Quét và xóa toàn bộ thư mục';

  @override
  String get multiple_select => 'Chọn nhiều';

  @override
  String get copy => 'Sao chép';

  @override
  String get copy_success => 'Sao chép thành công';

  @override
  String get keys_to_be_deleted => 'Các khóa sẽ bị xóa';

  @override
  String get delete_all => 'Xóa tất cả';

  @override
  String get clear_cache => 'Xóa bộ nhớ đệm';

  @override
  String get mark_color => 'Đánh dấu màu';

  @override
  String get key_no_permission =>
      'Quyền đọc tệp đã hết hạn, vui lòng chọn lại tệp khóa theo cách thủ công';

  @override
  String get toggle_check_all => 'Chọn tất cả | Bỏ chọn tất cả';

  @override
  String get select_lang => 'Chọn ngôn ngữ';

  @override
  String get clear_cache_tip =>
      'Khi có sự cố với máy khách, thao tác này sẽ xóa tất cả các kết nối và cấu hình để khôi phục máy khách';

  @override
  String get detail => 'Chi tiết';

  @override
  String get separator_tip =>
      'Dấu phân cách của chế độ xem dạng cây, đặt thành rỗng để tắt dạng cây và hiển thị các khóa dưới dạng danh sách';

  @override
  String get confirm_modify_unvisible_content =>
      'Nội dung chứa các ký tự không hiển thị, bạn có thể chỉnh sửa an toàn trong \"Chế độ xem Hex\". Nếu tiếp tục chỉnh sửa trong \"Chế độ xem văn bản\" có thể gây ra lỗi mã hóa, bạn có chắc chắn muốn tiếp tục không?';

  @override
  String get keys_per_loading => 'Số lượng tải';

  @override
  String get keys_per_loading_tip =>
      'Số lượng khóa được tải mỗi lần. Đặt quá lớn có thể ảnh hưởng đến hiệu suất';

  @override
  String get host => 'Máy chủ';

  @override
  String get port => 'Cổng';

  @override
  String get username => 'Tên người dùng';

  @override
  String get password => 'Mật khẩu';

  @override
  String get connection_name => 'Tên kết nối';

  @override
  String get separator => 'Dấu phân cách';

  @override
  String get timeout => 'Thời gian chờ';

  @override
  String get private_key => 'Khóa riêng';

  @override
  String get public_key => 'Khóa công khai';

  @override
  String get authority => 'Cơ quan';

  @override
  String get redis_node_password => 'Mật khẩu nút Redis';

  @override
  String get master_group_name => 'Tên nhóm chính';

  @override
  String get command_log => 'Nhật ký';

  @override
  String get sentinel_faq =>
      'Bạn có thể chọn một trong nhiều sentinel. Vui lòng điền cấu hình sentinel cho địa chỉ, cổng và mật khẩu. Mật khẩu nút Redis là mật khẩu của nút Master được giám sát bởi sentinel.';

  @override
  String get hotkey => 'Phím nóng';

  @override
  String get persist => 'Xóa thời gian hết hạn';

  @override
  String get custom_formatter => 'Trình định dạng tùy chỉnh';

  @override
  String get edit => 'Chỉnh sửa';

  @override
  String get new_item => 'New';

  @override
  String get custom => 'Tùy chỉnh';

  @override
  String get hide_window => 'Ẩn cửa sổ';

  @override
  String get minimize_window => 'Thu nhỏ cửa sổ';

  @override
  String get maximize_window => 'Phóng to cửa sổ';

  @override
  String get load_all_keys => 'tải tất cả';

  @override
  String get show_load_all_keys => 'Bật nút để tải tất cả các phím';

  @override
  String get load_all_keys_tip =>
      'Tải tất cả các phím cùng một lúc. Nếu số lượng phím quá lớn, máy khách có thể bị kẹt. Vui lòng sử dụng nó một cách chính xác';

  @override
  String tree_node_overflow(Object num) {
    return 'Quá nhiều khóa hoặc thư mục, chỉ giữ lại $num để hiển thị. Nếu khóa của bạn không có ở đây, nên tìm kiếm mờ, hoặc đặt dấu phân cách để trải các khóa vào các thư mục';
  }

  @override
  String get connection_readonly =>
      'Chế độ chỉ đọc. Cấm thêm, chỉnh sửa và xóa';

  @override
  String get memory_analysis => 'Phân tích bộ nhớ';

  @override
  String get begin => 'Bắt đầu';

  @override
  String get pause => 'Tạm dừng';

  @override
  String get restart => 'Khởi động lại';

  @override
  String max_display(Object num) {
    return 'Số lượng hiển thị tối đa: $num';
  }

  @override
  String max_scan(Object num) {
    return 'Số lần quét tối đa: $num';
  }

  @override
  String get close_left => 'Đóng các tab bên trái';

  @override
  String get close_right => 'Đóng các tab bên phải';

  @override
  String get close_other => 'Đóng các tab khác';

  @override
  String get slow_log => 'Truy vấn chậm';

  @override
  String get load_current_folder => 'Chỉ tải thư mục hiện tại';

  @override
  String get custom_name => 'Tên tùy chỉnh';

  @override
  String get theme_select => 'Màu chủ đề';

  @override
  String get theme_system => 'Hệ thống';

  @override
  String get theme_light => 'Sáng';

  @override
  String get theme_dark => 'Tối';

  @override
  String get never_expires => 'Never Expires';

  @override
  String get expired => 'Expired';

  @override
  String get days => 'days';

  @override
  String get hours => 'hours';

  @override
  String get minutes => 'minutes';

  @override
  String get seconds => 'seconds';

  @override
  String get string_value => 'String Value';

  @override
  String get hash_fields => 'Hash Fields';

  @override
  String get list_items => 'List Items';

  @override
  String get set_members => 'Set Members';

  @override
  String get sorted_set_members => 'Sorted Set Members';

  @override
  String get member => 'Member';

  @override
  String get score => 'Score';

  @override
  String get add_field => 'Add Field';

  @override
  String get add_item => 'Add Item';

  @override
  String get add_member => 'Add Member';

  @override
  String get loading => 'Loading...';

  @override
  String get no_keys_found => 'No keys found';

  @override
  String get not_connected => 'Not connected';

  @override
  String get connect_to_redis => 'Connect to Redis';

  @override
  String get no_memory_analysis => 'No memory analysis available';

  @override
  String get start_analysis => 'Start Analysis';

  @override
  String get keyspace => 'Keyspace';

  @override
  String get uptime => 'Uptime';

  @override
  String get role => 'Role';

  @override
  String get mode => 'Mode';

  @override
  String get mem_fragmentation_ratio => 'Fragmentation Ratio';

  @override
  String get keyspace_hits => 'Keyspace Hits';

  @override
  String get keyspace_misses => 'Keyspace Misses';

  @override
  String get blocked_clients => 'Blocked Clients';

  @override
  String get database => 'Database';

  @override
  String get string => 'String';

  @override
  String get hash => 'Hash';

  @override
  String get list => 'List';

  @override
  String get set => 'Set';

  @override
  String get zset => 'Sorted Set';

  @override
  String get allTypes => 'All Types';

  @override
  String get selectKeyToViewValue => 'Select a key to view its value';

  @override
  String get noSlowQueries => 'No slow queries found';

  @override
  String get redisManager => 'Redis Manager';

  @override
  String get execute => 'Execute';

  @override
  String get clear => 'Clear';

  @override
  String get command => 'Command';

  @override
  String get result => 'Result';

  @override
  String get error => 'Error';

  @override
  String get apply => 'Apply';

  @override
  String get showExpired => 'Show Expired';

  @override
  String get useSshTunnel => 'Use SSH Tunnel';

  @override
  String get sshHost => 'SSH Host';

  @override
  String get sshPort => 'SSH Port';

  @override
  String get sshUsername => 'SSH Username';

  @override
  String get sshPassword => 'SSH Password';

  @override
  String get sshPrivateKey => 'SSH Private Key';

  @override
  String get sshPassphrase => 'SSH Passphrase';

  @override
  String get useSsl => 'Use SSL';

  @override
  String get sslCaCert => 'SSL CA Certificate';

  @override
  String get sslClientCert => 'SSL Client Certificate';

  @override
  String get sslClientKey => 'SSL Client Key';

  @override
  String get sslServerName => 'SSL Server Name';

  @override
  String get sslVerifyServer => 'Verify Server Certificate';

  @override
  String get ttl => 'TTL';

  @override
  String get treeViewSettings => 'Tree View Settings';

  @override
  String get keySeparator => 'Key Separator';

  @override
  String get sentinelNodes => 'Sentinel Nodes';

  @override
  String get addSentinelNode => 'Add Sentinel Node';

  @override
  String get enterName => 'Enter Name';

  @override
  String get optional => 'Optional';
}
