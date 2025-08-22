// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get new_connection => 'New Connection';

  @override
  String get refresh_connection => 'Refresh';

  @override
  String get edit_connection => 'Edit Connection';

  @override
  String get duplicate_connection => 'Duplicate Connection';

  @override
  String get del_connection => 'Delete Connection';

  @override
  String get close_connection => 'Close Connection';

  @override
  String get add_new_line => 'Add New Line';

  @override
  String get dump_to_clipboard => 'Copy as command';

  @override
  String get redis_version => 'Redis Version';

  @override
  String get process_id => 'Process ID';

  @override
  String get used_memory => 'Used Memory';

  @override
  String get used_memory_peak => 'Used Memory Peak';

  @override
  String get used_memory_lua => 'Used Memory Lua';

  @override
  String get connected_clients => 'Connected Clients';

  @override
  String get total_connections_received => 'Total Connections';

  @override
  String get total_commands_processed => 'Total Commands';

  @override
  String get key_statistics => 'Key Statistics';

  @override
  String get all_redis_info => 'All Redis Info';

  @override
  String get server => 'Server';

  @override
  String get memory => 'Memory';

  @override
  String get stats => 'Stats';

  @override
  String get settings => 'Settings';

  @override
  String get ui_settings => 'Appearance';

  @override
  String get feature_settings => 'Function';

  @override
  String get common_settings => 'General';

  @override
  String get confirm_to_delete_row_data => 'Confirm To Delete The Row Data?';

  @override
  String get delete_success => 'Deletion Successful';

  @override
  String get delete_failed => 'Deletion Failed';

  @override
  String get modify_success => 'Successfully Modified';

  @override
  String get modify_failed => 'Modification Failed';

  @override
  String get add_success => 'Added Successfully';

  @override
  String get add_failed => 'Addition Failed';

  @override
  String get value_exists => 'Value Already Exists';

  @override
  String get value_not_exists => 'The Value Does not Exist';

  @override
  String get refresh_success => 'Refresh Success';

  @override
  String get click_enter_to_rename => 'Click Or Press Enter To Rename';

  @override
  String get click_enter_to_ttl => 'Click Or Press Enter To Modify TTL';

  @override
  String confirm_to_delete_key(Object key) {
    return 'Confirm To Delete $key?';
  }

  @override
  String confirm_to_rename_key(Object newKey, Object oldKey) {
    return 'Confirm To Rename $oldKey -> $newKey?';
  }

  @override
  String get edit_line => 'Edit Line';

  @override
  String get auto_refresh => 'Auto Refresh';

  @override
  String auto_refresh_tip(Object interval) {
    return 'Auto Refresh Switch, Refresh Every $interval Seconds';
  }

  @override
  String get key_not_exists => 'Key Not Exists';

  @override
  String get collapse_all => 'Collapse All';

  @override
  String get expand_all => 'Expand All';

  @override
  String get json_format_failed => 'Json Parse Failed';

  @override
  String get msgpack_format_failed => 'Msgpack Parse Failed';

  @override
  String get php_unserialize_format_failed => 'PHP Unserialize Failed';

  @override
  String get clean_up => 'Clean Up';

  @override
  String get redis_console => 'Redis Console';

  @override
  String get confirm_to_delete_connection => 'Confirm To Delete Connection?';

  @override
  String get connection_exists => 'Connection Config Already Exists';

  @override
  String get close_to_edit_connection =>
      'You Must Close The Connection Before Editing';

  @override
  String get close_to_connection => 'Confirm To Close Connection?';

  @override
  String get ttl_delete => 'Set TTL<=0 Will Delete The Key Directly';

  @override
  String get max_page_reached => 'Max Page Reached';

  @override
  String get add_new_key => 'New Key';

  @override
  String get enter_new_key => 'Enter Your New Key Name First';

  @override
  String get key_type => 'Key Type';

  @override
  String get save => 'Save';

  @override
  String get enter_to_search => 'Enter To Search';

  @override
  String get export_success => 'Export Success';

  @override
  String get select_import_file => 'Select The File';

  @override
  String get import_success => 'Import Success';

  @override
  String get put_file_here => 'Drag File Here Or Click To Select';

  @override
  String get config_connections => 'Connections';

  @override
  String get import => 'Import';

  @override
  String get export => 'Export';

  @override
  String get open => 'Open';

  @override
  String get close => 'Close';

  @override
  String get open_new_tab => 'Open In New Tab';

  @override
  String get exact_search => 'Exact Search';

  @override
  String get enter_to_exec =>
      'Press Enter To Exec Commands, Up and Down To Switch History';

  @override
  String get pre_version => 'Version';

  @override
  String get manual_update => 'Manual Download';

  @override
  String get retry_too_many_times =>
      'Too Many Attempts To Reconnect. Please Check The Server Status';

  @override
  String get key_to_search => 'Keyword Search';

  @override
  String get search_connection => 'Search Connection';

  @override
  String get begin_update => 'Update';

  @override
  String get ignore_this_version => 'Ignore this version';

  @override
  String get check_update => 'Check Update';

  @override
  String get update_checking => 'Checking For Updates, Wait A Moment...';

  @override
  String get update_available => 'New Version Found';

  @override
  String get update_not_available => 'Your version is up to date';

  @override
  String get update_error => 'Update Failed';

  @override
  String get update_downloading => 'Downloading...';

  @override
  String get update_download_progress => 'Download Progress';

  @override
  String get update_downloaded =>
      'Update Download Completed, Restart Your App Please.';

  @override
  String get tips =>
      'If you are using Windows, after closing the app, waiting the desktop icon to refresh to a normal state(about 10 seconds), and then you can reopen it';

  @override
  String get mac_not_support_auto_update =>
      'Mac Does Not Support Automatic Update, Please Manually Download And Reinstall';

  @override
  String get br_hr_br_love =>
      '❤️if it\'s useful to you, you can sponsor through AppStore, and AppStore will automatically update it for you.';

  @override
  String get font_family => 'Font Family';

  @override
  String get font_faq_title => 'Font Setting Instructions';

  @override
  String get font_faq => '1. Multiple fonts can be set<br>';

  @override
  String get private_key_faq =>
      'RSA format private key is supported, which starts with <pre>-----BEGIN RSA PRIVATE KEY-----</pre>';

  @override
  String get dark_mode => 'Dark Mode';

  @override
  String get load_more_keys => 'load more';

  @override
  String get key_name => 'Key Name';

  @override
  String get project_home => 'Project Home';

  @override
  String get cluster_faq =>
      'Select any node in the cluster to fill in, and other nodes will be identified automatically.';

  @override
  String get redis_status => 'Redis Info';

  @override
  String confirm_flush_db(Object db) {
    return 'Confirm to delete all the keys in db$db?';
  }

  @override
  String get flushdb => 'Flush DB';

  @override
  String flushdb_prompt(Object txt) {
    return 'Input $txt';
  }

  @override
  String get info_disabled =>
      'Info command execution exception(may have been disabled), redis info cannot be displayed';

  @override
  String get page_zoom => 'Page Zoom';

  @override
  String get scan_disabled =>
      'Scan command execution exception(may have been disabled), key list cannot be displayed';

  @override
  String get key_type_not_support =>
      'Visual display is not supported for this type. Please use console';

  @override
  String get delete_folder => 'Scan And Delete Whole Folder';

  @override
  String get multiple_select => 'Multiple Select';

  @override
  String get copy => 'Copy';

  @override
  String get copy_success => 'Copy success';

  @override
  String get keys_to_be_deleted => 'Keys To Be Deleted';

  @override
  String get delete_all => 'Delete All';

  @override
  String get clear_cache => 'Clear Cache';

  @override
  String get mark_color => 'Mark Color';

  @override
  String get key_no_permission =>
      'File read permission has expired, please reselect the key file manually';

  @override
  String get toggle_check_all => 'Select all | Unselect all';

  @override
  String get select_lang => 'Select Language';

  @override
  String get clear_cache_tip =>
      'When there is a problem with the client, this operation will delete all the connections and configurations to recover the client';

  @override
  String get detail => 'Detail';

  @override
  String get separator_tip =>
      'The separator of the tree view, set to empty to disable tree and display keys as list';

  @override
  String get confirm_modify_unvisible_content =>
      'The content contains invisible characters, you can edit safely in the Hex View. If continuing to edit in the Text View may cause coding errors, sure to continue?';

  @override
  String get keys_per_loading => 'Load Number';

  @override
  String get keys_per_loading_tip =>
      'The number of keys loaded each time. Setting too large may affect performance';

  @override
  String get host => 'Host';

  @override
  String get port => 'Port';

  @override
  String get username => 'Username';

  @override
  String get password => 'Password';

  @override
  String get connection_name => 'Connection Name';

  @override
  String get separator => 'Separator';

  @override
  String get timeout => 'Timeout';

  @override
  String get private_key => 'Private Key';

  @override
  String get public_key => 'Public Key';

  @override
  String get authority => 'Authority';

  @override
  String get redis_node_password => 'Redis Node Password';

  @override
  String get master_group_name => 'Master Group Name';

  @override
  String get command_log => 'Log';

  @override
  String get sentinel_faq =>
      'You can choose one of multiple sentinels. Please fill in the sentinel configuration for the address, port and password. The Redis node password is the password of the Master node monitored by the sentinel.';

  @override
  String get hotkey => 'Hot Key';

  @override
  String get persist => 'Remove Expire Time';

  @override
  String get custom_formatter => 'Custom Formatter';

  @override
  String get edit => 'Edit';

  @override
  String get new_item => 'New';

  @override
  String get custom => 'Customize';

  @override
  String get hide_window => 'Hide Window';

  @override
  String get minimize_window => 'Minimize window';

  @override
  String get maximize_window => 'Maximize window';

  @override
  String get load_all_keys => 'load all';

  @override
  String get show_load_all_keys => 'Enable button to load all keys';

  @override
  String get load_all_keys_tip =>
      'Load all keys at one time. If the number of keys is too large, the client may get stuck. Please use it correctly';

  @override
  String tree_node_overflow(Object num) {
    return 'Too many keys or folders , keep only $num for display. If your key is not here, fuzzy search is recommended, or set the separator to spread the keys into folders';
  }

  @override
  String get connection_readonly =>
      'Readonly mode. Adding, editing and deleting are prohibited';

  @override
  String get memory_analysis => 'Memory Analysis';

  @override
  String get begin => 'Begin';

  @override
  String get pause => 'Pause';

  @override
  String get restart => 'Restart';

  @override
  String max_display(Object num) {
    return 'Maximum number of displays: $num';
  }

  @override
  String max_scan(Object num) {
    return 'Maximum number of scans: $num';
  }

  @override
  String get close_left => 'Close Left Tabs';

  @override
  String get close_right => 'Close Tabs To The Right';

  @override
  String get close_other => 'Close Other Tabs';

  @override
  String get slow_log => 'Slow Query';

  @override
  String get load_current_folder => 'Only Load Current Folder';

  @override
  String get custom_name => 'Custom Name';

  @override
  String get theme_select => 'Color Theme';

  @override
  String get theme_system => 'System';

  @override
  String get theme_light => 'Light';

  @override
  String get theme_dark => 'Dark';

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
