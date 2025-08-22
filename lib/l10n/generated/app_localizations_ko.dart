// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get new_connection => '새 연결';

  @override
  String get refresh_connection => '새로고침';

  @override
  String get edit_connection => '연결 편집';

  @override
  String get duplicate_connection => '연결 복제';

  @override
  String get del_connection => '연결 삭제';

  @override
  String get close_connection => '연결 해제';

  @override
  String get add_new_line => '새 행 추가';

  @override
  String get dump_to_clipboard => '명령어 복사';

  @override
  String get redis_version => '레디스 버전';

  @override
  String get process_id => '프로세스 ID';

  @override
  String get used_memory => '사용중인 메모리';

  @override
  String get used_memory_peak => '최대 메모리 사용율';

  @override
  String get used_memory_lua => 'Lua 메모리 사용율';

  @override
  String get connected_clients => '클라이언트 연결';

  @override
  String get total_connections_received => '총 연결수';

  @override
  String get total_commands_processed => '총 명령어수';

  @override
  String get key_statistics => '키 통계';

  @override
  String get all_redis_info => '모든 레디스 정보';

  @override
  String get server => '서버';

  @override
  String get memory => '메모리';

  @override
  String get stats => '상태';

  @override
  String get settings => '설정';

  @override
  String get ui_settings => '모양';

  @override
  String get feature_settings => 'Function';

  @override
  String get common_settings => '일반';

  @override
  String get confirm_to_delete_row_data => '데이터 행을 삭제하시겠습니까?';

  @override
  String get delete_success => '삭제하였습니다.';

  @override
  String get delete_failed => '삭제 실패';

  @override
  String get modify_success => '수정하였습니다.';

  @override
  String get modify_failed => '수정 실패';

  @override
  String get add_success => '추가하였습니다.';

  @override
  String get add_failed => '추가 실패';

  @override
  String get value_exists => '값이 존재합니다';

  @override
  String get value_not_exists => '값이 존재하지 않습니다';

  @override
  String get refresh_success => '새로고침 성공';

  @override
  String get click_enter_to_rename => '클릭 또는 엔터로 이름 변경';

  @override
  String get click_enter_to_ttl => '클릭 또는 엔터로 TTL 변경';

  @override
  String confirm_to_delete_key(Object key) {
    return '$key 키를 삭제하시겠습니까?';
  }

  @override
  String confirm_to_rename_key(Object newKey, Object oldKey) {
    return '$oldKey -> $newKey 이름으로 변경하시겠습니까?';
  }

  @override
  String get edit_line => '행 편집';

  @override
  String get auto_refresh => '자동 새로고침';

  @override
  String auto_refresh_tip(Object interval) {
    return '매 $interval초마다 새로고침';
  }

  @override
  String get key_not_exists => '존재하지 않는 키';

  @override
  String get collapse_all => '모두 접기';

  @override
  String get expand_all => '모두 펴기';

  @override
  String get json_format_failed => 'Json 변환 실패';

  @override
  String get msgpack_format_failed => 'Msgpack 변환 실패';

  @override
  String get php_unserialize_format_failed => 'PHP Unserialize 실패';

  @override
  String get clean_up => '비우기';

  @override
  String get redis_console => '레디스 콘솔';

  @override
  String get confirm_to_delete_connection => '연결을 삭제하시겠습니까?';

  @override
  String get connection_exists => '연결 설정이 이미 존재합니다';

  @override
  String get close_to_edit_connection => '편집하기 전에 연결을 종료합니다.';

  @override
  String get close_to_connection => '연결을 종료하시겠습니까?';

  @override
  String get ttl_delete => 'TTL<=0 으로 설정하면 키가 바로 삭제됩니다.';

  @override
  String get max_page_reached => '마지막 페이지';

  @override
  String get add_new_key => '새 키';

  @override
  String get enter_new_key => '새 키의 이름을 먼저 입력해주세요';

  @override
  String get key_type => '키 유형';

  @override
  String get save => '저장';

  @override
  String get enter_to_search => '엔터로 검색';

  @override
  String get export_success => '내보내기를 완료하였습니다.';

  @override
  String get select_import_file => '파일을 선택해주세요';

  @override
  String get import_success => '불러오기를 완료하였습니다.';

  @override
  String get put_file_here => '파일을 이 곳으로 드래그하거나 클릭하여 선택해주세요';

  @override
  String get config_connections => '연결';

  @override
  String get import => '불러오기';

  @override
  String get export => '내보내기';

  @override
  String get open => '열기';

  @override
  String get close => '닫기';

  @override
  String get open_new_tab => '새 탭에서 열기';

  @override
  String get exact_search => '완전일치 검색';

  @override
  String get enter_to_exec => '엔터를 통해 명령을 실행하고, 방향키 위아래로 실행기록을 전환할 수 있습니다.';

  @override
  String get pre_version => '버전';

  @override
  String get manual_update => '직접 다운로드';

  @override
  String get retry_too_many_times => '너무 많이 재연결을 시도하였습니다. 서버 상태를 확인해주세요.';

  @override
  String get key_to_search => '키워드 검색';

  @override
  String get search_connection => '검색 연결';

  @override
  String get begin_update => '업데이트';

  @override
  String get ignore_this_version => '이 버전 무시';

  @override
  String get check_update => '업데이트 확인';

  @override
  String get update_checking => '업데이트를 확인중입니다, 잠시만 기다려주세요...';

  @override
  String get update_available => '새 버전을 찾았습니다.';

  @override
  String get update_not_available => '최신버전입니다.';

  @override
  String get update_error => '업데이트 실패';

  @override
  String get update_downloading => '다운로드 중...';

  @override
  String get update_download_progress => '다운로드 진행률';

  @override
  String get update_downloaded => '\'업데이트가 완료되었습니다. 앱을 재시작해주세요.';

  @override
  String get tips =>
      'If you are using Windows, after closing the app, waiting the desktop icon to refresh to a normal state(about 10 seconds), and then you can reopen it';

  @override
  String get mac_not_support_auto_update =>
      '\'Mac은 자동 업데이트를 지원하지 않습니다. <a href=\"https://github.com/qishibo/AnotherRedisDesktopManager/releases\">직접 다운로드</a>하여 재설치해주세요.';

  @override
  String get br_hr_br_love =>
      '❤️if it\'s useful to you, you can sponsor through AppStore, and AppStore will automatically update it for you.';

  @override
  String get font_family => '폰트 패밀리';

  @override
  String get font_faq_title => '폰트 설정 지침';

  @override
  String get font_faq => '\'1. 여러 폰트를 선택할 수 있습니다.<br>';

  @override
  String get private_key_faq =>
      '\'다음으로 시작하는 RSA 유형의 개인키를 지원합니다, <pre>-----BEGIN RSA PRIVATE KEY-----</pre>';

  @override
  String get dark_mode => '다크 모드';

  @override
  String get load_more_keys => '더 불러오기';

  @override
  String get key_name => '키 명';

  @override
  String get project_home => '프로젝트 홈';

  @override
  String get cluster_faq => '클러스터의 노드 중 아무거나 하나에 대하여 입력하면 다른 노드들은 자동으로 인식합니다.';

  @override
  String get redis_status => '레디스 정보';

  @override
  String confirm_flush_db(Object db) {
    return '$db 데이터베이스의 모든 키를 삭제하시겠습니까?';
  }

  @override
  String get flushdb => '데이터베이스 비우기';

  @override
  String flushdb_prompt(Object txt) {
    return '진행하려면 \"$txt\"를 입력해주세요.';
  }

  @override
  String get info_disabled =>
      'Info 명령 실행 예외(비활성화되었을 수 있음), Redis 정보를 표시할 수 없습니다.';

  @override
  String get page_zoom => '화면 확대';

  @override
  String get scan_disabled => '스캔 명령 실행 예외(비활성화되었을 수 있음), 키 목록을 표시할 수 없습니다.';

  @override
  String get key_type_not_support => '이 유형에는 시각화 표현이 지원되지 않습니다. 콘솔을 이용해주세요.';

  @override
  String get delete_folder => '모든 폴더를 스캔하고 삭제';

  @override
  String get multiple_select => '다중 선택';

  @override
  String get copy => '복사';

  @override
  String get copy_success => '복사 되었습니다.';

  @override
  String get keys_to_be_deleted => '삭제할 키';

  @override
  String get delete_all => '모두 삭제';

  @override
  String get clear_cache => '캐시 비우기';

  @override
  String get mark_color => '라벨 색상';

  @override
  String get key_no_permission => '파일 읽기 권한이 만료되었습니다, 파일을 직접 재선택해주세요.';

  @override
  String get toggle_check_all => '모두 선택 | 모두 해제';

  @override
  String get select_lang => '언어 선택';

  @override
  String get clear_cache_tip =>
      '클라이언트에 문제가 있을 때, 이 작업을 통해 모든 연결과 환경설정을 삭제하여 클라이언트를 복구할 수 있습니다.';

  @override
  String get detail => '상세정보';

  @override
  String get separator_tip => '트리뷰를 위한 구분자로, 비워두면 트리가 비활성화되고 목록으로 키를 표시합니다.';

  @override
  String get confirm_modify_unvisible_content =>
      '보이지않는 문자가 내용에 포함되어 있습니다. \"Hex View\"를 통해 안전하게 편집할 수 있습니다. \"Text View\"로 편집하면 오류가 발생할 수 있습니다. 정말로 계속 진행하시겠습니까?';

  @override
  String get keys_per_loading => '한 번에 로드할 개수';

  @override
  String get keys_per_loading_tip =>
      '설정한 수 만큼 키를 불러옵니다. 너무 크게 설정하면 성능에 영향을 미칠 수 있습니다.';

  @override
  String get host => '호스트';

  @override
  String get port => '포트';

  @override
  String get username => '사용자명';

  @override
  String get password => '비밀번호';

  @override
  String get connection_name => '이름';

  @override
  String get separator => '구분자';

  @override
  String get timeout => '연결시도 시간제한';

  @override
  String get private_key => '개인키';

  @override
  String get public_key => '공개키';

  @override
  String get authority => '인증기관';

  @override
  String get redis_node_password => '레디스 노드 비밀번호';

  @override
  String get master_group_name => '마스터 그룹명';

  @override
  String get command_log => '로그';

  @override
  String get sentinel_faq =>
      '여러 센티널 중 하나를 선택할 수 있습니다. 센티널의 주소, 포트 및 비밀번호를 입력하십시오. 레디스 노드 비밀번호는 센티널이 모니터링하는 마스터 노드의 비밀번호입니다.';

  @override
  String get hotkey => '단축키';

  @override
  String get persist => '만료시간 삭제';

  @override
  String get custom_formatter => '사용자정의 형식';

  @override
  String get edit => '편집';

  @override
  String get new_item => 'New';

  @override
  String get custom => '사용자정의';

  @override
  String get hide_window => '창 숨기기';

  @override
  String get minimize_window => '최소화';

  @override
  String get maximize_window => '최대화';

  @override
  String get load_all_keys => '모두 불러오기';

  @override
  String get show_load_all_keys => '모두 불러오기 버튼 활성화';

  @override
  String get load_all_keys_tip =>
      '모든 키를 한 번에 불러옵니다. 만약 키가 너무 많다면 클라이언트가 멈출 수 있습니다. 사용에 주의 하십시오.';

  @override
  String tree_node_overflow(Object num) {
    return '키나 폴더가 너무 많으면 $num개만 표시합니다. 찾으려는 키가 보이지 않으면 퍼지 검색을 권장합니다. 또는 구분자를 설정하여 키들을 폴더로 분류할 수 있습니다.';
  }

  @override
  String get connection_readonly => '읽기전용 모드입니다. 추가, 편집, 삭제가 제한됩니다.';

  @override
  String get memory_analysis => '메모리 분석';

  @override
  String get begin => '시작';

  @override
  String get pause => '일시정지';

  @override
  String get restart => '재시작';

  @override
  String max_display(Object num) {
    return '최대 표시제한:  $num';
  }

  @override
  String max_scan(Object num) {
    return '최대 스캔제한:  $num';
  }

  @override
  String get close_left => '좌측 탭 닫기';

  @override
  String get close_right => '우측 탭 닫기';

  @override
  String get close_other => '다른 탭 닫기';

  @override
  String get slow_log => '저성능 쿼리';

  @override
  String get load_current_folder => '현재 폴더만 로드';

  @override
  String get custom_name => '맞춤 이름';

  @override
  String get theme_select => '색상 테마';

  @override
  String get theme_system => '시스템';

  @override
  String get theme_light => '밝은 색';

  @override
  String get theme_dark => '어두운 색';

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
