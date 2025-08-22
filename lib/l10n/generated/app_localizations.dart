import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_uk.dart';
import 'app_localizations_vi.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('ko'),
    Locale('pt'),
    Locale('ru'),
    Locale('tr'),
    Locale('uk'),
    Locale('vi'),
    Locale('zh'),
    Locale('zh', 'CN'),
    Locale('zh', 'TW'),
  ];

  /// No description provided for @new_connection.
  ///
  /// In en, this message translates to:
  /// **'New Connection'**
  String get new_connection;

  /// No description provided for @refresh_connection.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh_connection;

  /// No description provided for @edit_connection.
  ///
  /// In en, this message translates to:
  /// **'Edit Connection'**
  String get edit_connection;

  /// No description provided for @duplicate_connection.
  ///
  /// In en, this message translates to:
  /// **'Duplicate Connection'**
  String get duplicate_connection;

  /// No description provided for @del_connection.
  ///
  /// In en, this message translates to:
  /// **'Delete Connection'**
  String get del_connection;

  /// No description provided for @close_connection.
  ///
  /// In en, this message translates to:
  /// **'Close Connection'**
  String get close_connection;

  /// No description provided for @add_new_line.
  ///
  /// In en, this message translates to:
  /// **'Add New Line'**
  String get add_new_line;

  /// No description provided for @dump_to_clipboard.
  ///
  /// In en, this message translates to:
  /// **'Copy as command'**
  String get dump_to_clipboard;

  /// No description provided for @redis_version.
  ///
  /// In en, this message translates to:
  /// **'Redis Version'**
  String get redis_version;

  /// No description provided for @process_id.
  ///
  /// In en, this message translates to:
  /// **'Process ID'**
  String get process_id;

  /// No description provided for @used_memory.
  ///
  /// In en, this message translates to:
  /// **'Used Memory'**
  String get used_memory;

  /// No description provided for @used_memory_peak.
  ///
  /// In en, this message translates to:
  /// **'Used Memory Peak'**
  String get used_memory_peak;

  /// No description provided for @used_memory_lua.
  ///
  /// In en, this message translates to:
  /// **'Used Memory Lua'**
  String get used_memory_lua;

  /// No description provided for @connected_clients.
  ///
  /// In en, this message translates to:
  /// **'Connected Clients'**
  String get connected_clients;

  /// No description provided for @total_connections_received.
  ///
  /// In en, this message translates to:
  /// **'Total Connections'**
  String get total_connections_received;

  /// No description provided for @total_commands_processed.
  ///
  /// In en, this message translates to:
  /// **'Total Commands'**
  String get total_commands_processed;

  /// No description provided for @key_statistics.
  ///
  /// In en, this message translates to:
  /// **'Key Statistics'**
  String get key_statistics;

  /// No description provided for @all_redis_info.
  ///
  /// In en, this message translates to:
  /// **'All Redis Info'**
  String get all_redis_info;

  /// No description provided for @server.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get server;

  /// No description provided for @memory.
  ///
  /// In en, this message translates to:
  /// **'Memory'**
  String get memory;

  /// No description provided for @stats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get stats;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @ui_settings.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get ui_settings;

  /// No description provided for @feature_settings.
  ///
  /// In en, this message translates to:
  /// **'Function'**
  String get feature_settings;

  /// No description provided for @common_settings.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get common_settings;

  /// No description provided for @confirm_to_delete_row_data.
  ///
  /// In en, this message translates to:
  /// **'Confirm To Delete The Row Data?'**
  String get confirm_to_delete_row_data;

  /// No description provided for @delete_success.
  ///
  /// In en, this message translates to:
  /// **'Deletion Successful'**
  String get delete_success;

  /// No description provided for @delete_failed.
  ///
  /// In en, this message translates to:
  /// **'Deletion Failed'**
  String get delete_failed;

  /// No description provided for @modify_success.
  ///
  /// In en, this message translates to:
  /// **'Successfully Modified'**
  String get modify_success;

  /// No description provided for @modify_failed.
  ///
  /// In en, this message translates to:
  /// **'Modification Failed'**
  String get modify_failed;

  /// No description provided for @add_success.
  ///
  /// In en, this message translates to:
  /// **'Added Successfully'**
  String get add_success;

  /// No description provided for @add_failed.
  ///
  /// In en, this message translates to:
  /// **'Addition Failed'**
  String get add_failed;

  /// No description provided for @value_exists.
  ///
  /// In en, this message translates to:
  /// **'Value Already Exists'**
  String get value_exists;

  /// No description provided for @value_not_exists.
  ///
  /// In en, this message translates to:
  /// **'The Value Does not Exist'**
  String get value_not_exists;

  /// No description provided for @refresh_success.
  ///
  /// In en, this message translates to:
  /// **'Refresh Success'**
  String get refresh_success;

  /// No description provided for @click_enter_to_rename.
  ///
  /// In en, this message translates to:
  /// **'Click Or Press Enter To Rename'**
  String get click_enter_to_rename;

  /// No description provided for @click_enter_to_ttl.
  ///
  /// In en, this message translates to:
  /// **'Click Or Press Enter To Modify TTL'**
  String get click_enter_to_ttl;

  /// No description provided for @confirm_to_delete_key.
  ///
  /// In en, this message translates to:
  /// **'Confirm To Delete {key}?'**
  String confirm_to_delete_key(Object key);

  /// No description provided for @confirm_to_rename_key.
  ///
  /// In en, this message translates to:
  /// **'Confirm To Rename {oldKey} -> {newKey}?'**
  String confirm_to_rename_key(Object newKey, Object oldKey);

  /// No description provided for @edit_line.
  ///
  /// In en, this message translates to:
  /// **'Edit Line'**
  String get edit_line;

  /// No description provided for @auto_refresh.
  ///
  /// In en, this message translates to:
  /// **'Auto Refresh'**
  String get auto_refresh;

  /// No description provided for @auto_refresh_tip.
  ///
  /// In en, this message translates to:
  /// **'Auto Refresh Switch, Refresh Every {interval} Seconds'**
  String auto_refresh_tip(Object interval);

  /// No description provided for @key_not_exists.
  ///
  /// In en, this message translates to:
  /// **'Key Not Exists'**
  String get key_not_exists;

  /// No description provided for @collapse_all.
  ///
  /// In en, this message translates to:
  /// **'Collapse All'**
  String get collapse_all;

  /// No description provided for @expand_all.
  ///
  /// In en, this message translates to:
  /// **'Expand All'**
  String get expand_all;

  /// No description provided for @json_format_failed.
  ///
  /// In en, this message translates to:
  /// **'Json Parse Failed'**
  String get json_format_failed;

  /// No description provided for @msgpack_format_failed.
  ///
  /// In en, this message translates to:
  /// **'Msgpack Parse Failed'**
  String get msgpack_format_failed;

  /// No description provided for @php_unserialize_format_failed.
  ///
  /// In en, this message translates to:
  /// **'PHP Unserialize Failed'**
  String get php_unserialize_format_failed;

  /// No description provided for @clean_up.
  ///
  /// In en, this message translates to:
  /// **'Clean Up'**
  String get clean_up;

  /// No description provided for @redis_console.
  ///
  /// In en, this message translates to:
  /// **'Redis Console'**
  String get redis_console;

  /// No description provided for @confirm_to_delete_connection.
  ///
  /// In en, this message translates to:
  /// **'Confirm To Delete Connection?'**
  String get confirm_to_delete_connection;

  /// No description provided for @connection_exists.
  ///
  /// In en, this message translates to:
  /// **'Connection Config Already Exists'**
  String get connection_exists;

  /// No description provided for @close_to_edit_connection.
  ///
  /// In en, this message translates to:
  /// **'You Must Close The Connection Before Editing'**
  String get close_to_edit_connection;

  /// No description provided for @close_to_connection.
  ///
  /// In en, this message translates to:
  /// **'Confirm To Close Connection?'**
  String get close_to_connection;

  /// No description provided for @ttl_delete.
  ///
  /// In en, this message translates to:
  /// **'Set TTL<=0 Will Delete The Key Directly'**
  String get ttl_delete;

  /// No description provided for @max_page_reached.
  ///
  /// In en, this message translates to:
  /// **'Max Page Reached'**
  String get max_page_reached;

  /// No description provided for @add_new_key.
  ///
  /// In en, this message translates to:
  /// **'New Key'**
  String get add_new_key;

  /// No description provided for @enter_new_key.
  ///
  /// In en, this message translates to:
  /// **'Enter Your New Key Name First'**
  String get enter_new_key;

  /// No description provided for @key_type.
  ///
  /// In en, this message translates to:
  /// **'Key Type'**
  String get key_type;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @enter_to_search.
  ///
  /// In en, this message translates to:
  /// **'Enter To Search'**
  String get enter_to_search;

  /// No description provided for @export_success.
  ///
  /// In en, this message translates to:
  /// **'Export Success'**
  String get export_success;

  /// No description provided for @select_import_file.
  ///
  /// In en, this message translates to:
  /// **'Select The File'**
  String get select_import_file;

  /// No description provided for @import_success.
  ///
  /// In en, this message translates to:
  /// **'Import Success'**
  String get import_success;

  /// No description provided for @put_file_here.
  ///
  /// In en, this message translates to:
  /// **'Drag File Here Or Click To Select'**
  String get put_file_here;

  /// No description provided for @config_connections.
  ///
  /// In en, this message translates to:
  /// **'Connections'**
  String get config_connections;

  /// No description provided for @import.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get import;

  /// No description provided for @export.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get export;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @open_new_tab.
  ///
  /// In en, this message translates to:
  /// **'Open In New Tab'**
  String get open_new_tab;

  /// No description provided for @exact_search.
  ///
  /// In en, this message translates to:
  /// **'Exact Search'**
  String get exact_search;

  /// No description provided for @enter_to_exec.
  ///
  /// In en, this message translates to:
  /// **'Press Enter To Exec Commands, Up and Down To Switch History'**
  String get enter_to_exec;

  /// No description provided for @pre_version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get pre_version;

  /// No description provided for @manual_update.
  ///
  /// In en, this message translates to:
  /// **'Manual Download'**
  String get manual_update;

  /// No description provided for @retry_too_many_times.
  ///
  /// In en, this message translates to:
  /// **'Too Many Attempts To Reconnect. Please Check The Server Status'**
  String get retry_too_many_times;

  /// No description provided for @key_to_search.
  ///
  /// In en, this message translates to:
  /// **'Keyword Search'**
  String get key_to_search;

  /// No description provided for @search_connection.
  ///
  /// In en, this message translates to:
  /// **'Search Connection'**
  String get search_connection;

  /// No description provided for @begin_update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get begin_update;

  /// No description provided for @ignore_this_version.
  ///
  /// In en, this message translates to:
  /// **'Ignore this version'**
  String get ignore_this_version;

  /// No description provided for @check_update.
  ///
  /// In en, this message translates to:
  /// **'Check Update'**
  String get check_update;

  /// No description provided for @update_checking.
  ///
  /// In en, this message translates to:
  /// **'Checking For Updates, Wait A Moment...'**
  String get update_checking;

  /// No description provided for @update_available.
  ///
  /// In en, this message translates to:
  /// **'New Version Found'**
  String get update_available;

  /// No description provided for @update_not_available.
  ///
  /// In en, this message translates to:
  /// **'Your version is up to date'**
  String get update_not_available;

  /// No description provided for @update_error.
  ///
  /// In en, this message translates to:
  /// **'Update Failed'**
  String get update_error;

  /// No description provided for @update_downloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading...'**
  String get update_downloading;

  /// No description provided for @update_download_progress.
  ///
  /// In en, this message translates to:
  /// **'Download Progress'**
  String get update_download_progress;

  /// No description provided for @update_downloaded.
  ///
  /// In en, this message translates to:
  /// **'Update Download Completed, Restart Your App Please.'**
  String get update_downloaded;

  /// No description provided for @tips.
  ///
  /// In en, this message translates to:
  /// **'If you are using Windows, after closing the app, waiting the desktop icon to refresh to a normal state(about 10 seconds), and then you can reopen it'**
  String get tips;

  /// No description provided for @mac_not_support_auto_update.
  ///
  /// In en, this message translates to:
  /// **'Mac Does Not Support Automatic Update, Please Manually Download And Reinstall'**
  String get mac_not_support_auto_update;

  /// No description provided for @br_hr_br_love.
  ///
  /// In en, this message translates to:
  /// **'❤️if it\'s useful to you, you can sponsor through AppStore, and AppStore will automatically update it for you.'**
  String get br_hr_br_love;

  /// No description provided for @font_family.
  ///
  /// In en, this message translates to:
  /// **'Font Family'**
  String get font_family;

  /// No description provided for @font_faq_title.
  ///
  /// In en, this message translates to:
  /// **'Font Setting Instructions'**
  String get font_faq_title;

  /// No description provided for @font_faq.
  ///
  /// In en, this message translates to:
  /// **'1. Multiple fonts can be set<br>'**
  String get font_faq;

  /// No description provided for @private_key_faq.
  ///
  /// In en, this message translates to:
  /// **'RSA format private key is supported, which starts with <pre>-----BEGIN RSA PRIVATE KEY-----</pre>'**
  String get private_key_faq;

  /// No description provided for @dark_mode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get dark_mode;

  /// No description provided for @load_more_keys.
  ///
  /// In en, this message translates to:
  /// **'load more'**
  String get load_more_keys;

  /// No description provided for @key_name.
  ///
  /// In en, this message translates to:
  /// **'Key Name'**
  String get key_name;

  /// No description provided for @project_home.
  ///
  /// In en, this message translates to:
  /// **'Project Home'**
  String get project_home;

  /// No description provided for @cluster_faq.
  ///
  /// In en, this message translates to:
  /// **'Select any node in the cluster to fill in, and other nodes will be identified automatically.'**
  String get cluster_faq;

  /// No description provided for @redis_status.
  ///
  /// In en, this message translates to:
  /// **'Redis Info'**
  String get redis_status;

  /// No description provided for @confirm_flush_db.
  ///
  /// In en, this message translates to:
  /// **'Confirm to delete all the keys in db{db}?'**
  String confirm_flush_db(Object db);

  /// No description provided for @flushdb.
  ///
  /// In en, this message translates to:
  /// **'Flush DB'**
  String get flushdb;

  /// No description provided for @flushdb_prompt.
  ///
  /// In en, this message translates to:
  /// **'Input {txt}'**
  String flushdb_prompt(Object txt);

  /// No description provided for @info_disabled.
  ///
  /// In en, this message translates to:
  /// **'Info command execution exception(may have been disabled), redis info cannot be displayed'**
  String get info_disabled;

  /// No description provided for @page_zoom.
  ///
  /// In en, this message translates to:
  /// **'Page Zoom'**
  String get page_zoom;

  /// No description provided for @scan_disabled.
  ///
  /// In en, this message translates to:
  /// **'Scan command execution exception(may have been disabled), key list cannot be displayed'**
  String get scan_disabled;

  /// No description provided for @key_type_not_support.
  ///
  /// In en, this message translates to:
  /// **'Visual display is not supported for this type. Please use console'**
  String get key_type_not_support;

  /// No description provided for @delete_folder.
  ///
  /// In en, this message translates to:
  /// **'Scan And Delete Whole Folder'**
  String get delete_folder;

  /// No description provided for @multiple_select.
  ///
  /// In en, this message translates to:
  /// **'Multiple Select'**
  String get multiple_select;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @copy_success.
  ///
  /// In en, this message translates to:
  /// **'Copy success'**
  String get copy_success;

  /// No description provided for @keys_to_be_deleted.
  ///
  /// In en, this message translates to:
  /// **'Keys To Be Deleted'**
  String get keys_to_be_deleted;

  /// No description provided for @delete_all.
  ///
  /// In en, this message translates to:
  /// **'Delete All'**
  String get delete_all;

  /// No description provided for @clear_cache.
  ///
  /// In en, this message translates to:
  /// **'Clear Cache'**
  String get clear_cache;

  /// No description provided for @mark_color.
  ///
  /// In en, this message translates to:
  /// **'Mark Color'**
  String get mark_color;

  /// No description provided for @key_no_permission.
  ///
  /// In en, this message translates to:
  /// **'File read permission has expired, please reselect the key file manually'**
  String get key_no_permission;

  /// No description provided for @toggle_check_all.
  ///
  /// In en, this message translates to:
  /// **'Select all | Unselect all'**
  String get toggle_check_all;

  /// No description provided for @select_lang.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get select_lang;

  /// No description provided for @clear_cache_tip.
  ///
  /// In en, this message translates to:
  /// **'When there is a problem with the client, this operation will delete all the connections and configurations to recover the client'**
  String get clear_cache_tip;

  /// No description provided for @detail.
  ///
  /// In en, this message translates to:
  /// **'Detail'**
  String get detail;

  /// No description provided for @separator_tip.
  ///
  /// In en, this message translates to:
  /// **'The separator of the tree view, set to empty to disable tree and display keys as list'**
  String get separator_tip;

  /// No description provided for @confirm_modify_unvisible_content.
  ///
  /// In en, this message translates to:
  /// **'The content contains invisible characters, you can edit safely in the Hex View. If continuing to edit in the Text View may cause coding errors, sure to continue?'**
  String get confirm_modify_unvisible_content;

  /// No description provided for @keys_per_loading.
  ///
  /// In en, this message translates to:
  /// **'Load Number'**
  String get keys_per_loading;

  /// No description provided for @keys_per_loading_tip.
  ///
  /// In en, this message translates to:
  /// **'The number of keys loaded each time. Setting too large may affect performance'**
  String get keys_per_loading_tip;

  /// No description provided for @host.
  ///
  /// In en, this message translates to:
  /// **'Host'**
  String get host;

  /// No description provided for @port.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get port;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @connection_name.
  ///
  /// In en, this message translates to:
  /// **'Connection Name'**
  String get connection_name;

  /// No description provided for @separator.
  ///
  /// In en, this message translates to:
  /// **'Separator'**
  String get separator;

  /// No description provided for @timeout.
  ///
  /// In en, this message translates to:
  /// **'Timeout'**
  String get timeout;

  /// No description provided for @private_key.
  ///
  /// In en, this message translates to:
  /// **'Private Key'**
  String get private_key;

  /// No description provided for @public_key.
  ///
  /// In en, this message translates to:
  /// **'Public Key'**
  String get public_key;

  /// No description provided for @authority.
  ///
  /// In en, this message translates to:
  /// **'Authority'**
  String get authority;

  /// No description provided for @redis_node_password.
  ///
  /// In en, this message translates to:
  /// **'Redis Node Password'**
  String get redis_node_password;

  /// No description provided for @master_group_name.
  ///
  /// In en, this message translates to:
  /// **'Master Group Name'**
  String get master_group_name;

  /// No description provided for @command_log.
  ///
  /// In en, this message translates to:
  /// **'Log'**
  String get command_log;

  /// No description provided for @sentinel_faq.
  ///
  /// In en, this message translates to:
  /// **'You can choose one of multiple sentinels. Please fill in the sentinel configuration for the address, port and password. The Redis node password is the password of the Master node monitored by the sentinel.'**
  String get sentinel_faq;

  /// No description provided for @hotkey.
  ///
  /// In en, this message translates to:
  /// **'Hot Key'**
  String get hotkey;

  /// No description provided for @persist.
  ///
  /// In en, this message translates to:
  /// **'Remove Expire Time'**
  String get persist;

  /// No description provided for @custom_formatter.
  ///
  /// In en, this message translates to:
  /// **'Custom Formatter'**
  String get custom_formatter;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @new_item.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get new_item;

  /// No description provided for @custom.
  ///
  /// In en, this message translates to:
  /// **'Customize'**
  String get custom;

  /// No description provided for @hide_window.
  ///
  /// In en, this message translates to:
  /// **'Hide Window'**
  String get hide_window;

  /// No description provided for @minimize_window.
  ///
  /// In en, this message translates to:
  /// **'Minimize window'**
  String get minimize_window;

  /// No description provided for @maximize_window.
  ///
  /// In en, this message translates to:
  /// **'Maximize window'**
  String get maximize_window;

  /// No description provided for @load_all_keys.
  ///
  /// In en, this message translates to:
  /// **'load all'**
  String get load_all_keys;

  /// No description provided for @show_load_all_keys.
  ///
  /// In en, this message translates to:
  /// **'Enable button to load all keys'**
  String get show_load_all_keys;

  /// No description provided for @load_all_keys_tip.
  ///
  /// In en, this message translates to:
  /// **'Load all keys at one time. If the number of keys is too large, the client may get stuck. Please use it correctly'**
  String get load_all_keys_tip;

  /// No description provided for @tree_node_overflow.
  ///
  /// In en, this message translates to:
  /// **'Too many keys or folders , keep only {num} for display. If your key is not here, fuzzy search is recommended, or set the separator to spread the keys into folders'**
  String tree_node_overflow(Object num);

  /// No description provided for @connection_readonly.
  ///
  /// In en, this message translates to:
  /// **'Readonly mode. Adding, editing and deleting are prohibited'**
  String get connection_readonly;

  /// No description provided for @memory_analysis.
  ///
  /// In en, this message translates to:
  /// **'Memory Analysis'**
  String get memory_analysis;

  /// No description provided for @begin.
  ///
  /// In en, this message translates to:
  /// **'Begin'**
  String get begin;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @restart.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get restart;

  /// No description provided for @max_display.
  ///
  /// In en, this message translates to:
  /// **'Maximum number of displays: {num}'**
  String max_display(Object num);

  /// No description provided for @max_scan.
  ///
  /// In en, this message translates to:
  /// **'Maximum number of scans: {num}'**
  String max_scan(Object num);

  /// No description provided for @close_left.
  ///
  /// In en, this message translates to:
  /// **'Close Left Tabs'**
  String get close_left;

  /// No description provided for @close_right.
  ///
  /// In en, this message translates to:
  /// **'Close Tabs To The Right'**
  String get close_right;

  /// No description provided for @close_other.
  ///
  /// In en, this message translates to:
  /// **'Close Other Tabs'**
  String get close_other;

  /// No description provided for @slow_log.
  ///
  /// In en, this message translates to:
  /// **'Slow Query'**
  String get slow_log;

  /// No description provided for @load_current_folder.
  ///
  /// In en, this message translates to:
  /// **'Only Load Current Folder'**
  String get load_current_folder;

  /// No description provided for @custom_name.
  ///
  /// In en, this message translates to:
  /// **'Custom Name'**
  String get custom_name;

  /// No description provided for @theme_select.
  ///
  /// In en, this message translates to:
  /// **'Color Theme'**
  String get theme_select;

  /// No description provided for @theme_system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get theme_system;

  /// No description provided for @theme_light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get theme_light;

  /// No description provided for @theme_dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get theme_dark;

  /// No description provided for @never_expires.
  ///
  /// In en, this message translates to:
  /// **'Never Expires'**
  String get never_expires;

  /// No description provided for @expired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get expired;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get days;

  /// No description provided for @hours.
  ///
  /// In en, this message translates to:
  /// **'hours'**
  String get hours;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get minutes;

  /// No description provided for @seconds.
  ///
  /// In en, this message translates to:
  /// **'seconds'**
  String get seconds;

  /// No description provided for @string_value.
  ///
  /// In en, this message translates to:
  /// **'String Value'**
  String get string_value;

  /// No description provided for @hash_fields.
  ///
  /// In en, this message translates to:
  /// **'Hash Fields'**
  String get hash_fields;

  /// No description provided for @list_items.
  ///
  /// In en, this message translates to:
  /// **'List Items'**
  String get list_items;

  /// No description provided for @set_members.
  ///
  /// In en, this message translates to:
  /// **'Set Members'**
  String get set_members;

  /// No description provided for @sorted_set_members.
  ///
  /// In en, this message translates to:
  /// **'Sorted Set Members'**
  String get sorted_set_members;

  /// No description provided for @member.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get member;

  /// No description provided for @score.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get score;

  /// No description provided for @add_field.
  ///
  /// In en, this message translates to:
  /// **'Add Field'**
  String get add_field;

  /// No description provided for @add_item.
  ///
  /// In en, this message translates to:
  /// **'Add Item'**
  String get add_item;

  /// No description provided for @add_member.
  ///
  /// In en, this message translates to:
  /// **'Add Member'**
  String get add_member;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @no_keys_found.
  ///
  /// In en, this message translates to:
  /// **'No keys found'**
  String get no_keys_found;

  /// No description provided for @not_connected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get not_connected;

  /// No description provided for @connect_to_redis.
  ///
  /// In en, this message translates to:
  /// **'Connect to Redis'**
  String get connect_to_redis;

  /// No description provided for @no_memory_analysis.
  ///
  /// In en, this message translates to:
  /// **'No memory analysis available'**
  String get no_memory_analysis;

  /// No description provided for @start_analysis.
  ///
  /// In en, this message translates to:
  /// **'Start Analysis'**
  String get start_analysis;

  /// No description provided for @keyspace.
  ///
  /// In en, this message translates to:
  /// **'Keyspace'**
  String get keyspace;

  /// No description provided for @uptime.
  ///
  /// In en, this message translates to:
  /// **'Uptime'**
  String get uptime;

  /// No description provided for @role.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get role;

  /// No description provided for @mode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get mode;

  /// No description provided for @mem_fragmentation_ratio.
  ///
  /// In en, this message translates to:
  /// **'Fragmentation Ratio'**
  String get mem_fragmentation_ratio;

  /// No description provided for @keyspace_hits.
  ///
  /// In en, this message translates to:
  /// **'Keyspace Hits'**
  String get keyspace_hits;

  /// No description provided for @keyspace_misses.
  ///
  /// In en, this message translates to:
  /// **'Keyspace Misses'**
  String get keyspace_misses;

  /// No description provided for @blocked_clients.
  ///
  /// In en, this message translates to:
  /// **'Blocked Clients'**
  String get blocked_clients;

  /// No description provided for @database.
  ///
  /// In en, this message translates to:
  /// **'Database'**
  String get database;

  /// No description provided for @string.
  ///
  /// In en, this message translates to:
  /// **'String'**
  String get string;

  /// No description provided for @hash.
  ///
  /// In en, this message translates to:
  /// **'Hash'**
  String get hash;

  /// No description provided for @list.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get list;

  /// No description provided for @set.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get set;

  /// No description provided for @zset.
  ///
  /// In en, this message translates to:
  /// **'Sorted Set'**
  String get zset;

  /// No description provided for @allTypes.
  ///
  /// In en, this message translates to:
  /// **'All Types'**
  String get allTypes;

  /// No description provided for @selectKeyToViewValue.
  ///
  /// In en, this message translates to:
  /// **'Select a key to view its value'**
  String get selectKeyToViewValue;

  /// No description provided for @noSlowQueries.
  ///
  /// In en, this message translates to:
  /// **'No slow queries found'**
  String get noSlowQueries;

  /// No description provided for @redisManager.
  ///
  /// In en, this message translates to:
  /// **'Redis Manager'**
  String get redisManager;

  /// No description provided for @execute.
  ///
  /// In en, this message translates to:
  /// **'Execute'**
  String get execute;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @command.
  ///
  /// In en, this message translates to:
  /// **'Command'**
  String get command;

  /// No description provided for @result.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get result;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @showExpired.
  ///
  /// In en, this message translates to:
  /// **'Show Expired'**
  String get showExpired;

  /// No description provided for @useSshTunnel.
  ///
  /// In en, this message translates to:
  /// **'Use SSH Tunnel'**
  String get useSshTunnel;

  /// No description provided for @sshHost.
  ///
  /// In en, this message translates to:
  /// **'SSH Host'**
  String get sshHost;

  /// No description provided for @sshPort.
  ///
  /// In en, this message translates to:
  /// **'SSH Port'**
  String get sshPort;

  /// No description provided for @sshUsername.
  ///
  /// In en, this message translates to:
  /// **'SSH Username'**
  String get sshUsername;

  /// No description provided for @sshPassword.
  ///
  /// In en, this message translates to:
  /// **'SSH Password'**
  String get sshPassword;

  /// No description provided for @sshPrivateKey.
  ///
  /// In en, this message translates to:
  /// **'SSH Private Key'**
  String get sshPrivateKey;

  /// No description provided for @sshPassphrase.
  ///
  /// In en, this message translates to:
  /// **'SSH Passphrase'**
  String get sshPassphrase;

  /// No description provided for @useSsl.
  ///
  /// In en, this message translates to:
  /// **'Use SSL'**
  String get useSsl;

  /// No description provided for @sslCaCert.
  ///
  /// In en, this message translates to:
  /// **'SSL CA Certificate'**
  String get sslCaCert;

  /// No description provided for @sslClientCert.
  ///
  /// In en, this message translates to:
  /// **'SSL Client Certificate'**
  String get sslClientCert;

  /// No description provided for @sslClientKey.
  ///
  /// In en, this message translates to:
  /// **'SSL Client Key'**
  String get sslClientKey;

  /// No description provided for @sslServerName.
  ///
  /// In en, this message translates to:
  /// **'SSL Server Name'**
  String get sslServerName;

  /// No description provided for @sslVerifyServer.
  ///
  /// In en, this message translates to:
  /// **'Verify Server Certificate'**
  String get sslVerifyServer;

  /// No description provided for @ttl.
  ///
  /// In en, this message translates to:
  /// **'TTL'**
  String get ttl;

  /// No description provided for @treeViewSettings.
  ///
  /// In en, this message translates to:
  /// **'Tree View Settings'**
  String get treeViewSettings;

  /// No description provided for @keySeparator.
  ///
  /// In en, this message translates to:
  /// **'Key Separator'**
  String get keySeparator;

  /// No description provided for @sentinelNodes.
  ///
  /// In en, this message translates to:
  /// **'Sentinel Nodes'**
  String get sentinelNodes;

  /// No description provided for @addSentinelNode.
  ///
  /// In en, this message translates to:
  /// **'Add Sentinel Node'**
  String get addSentinelNode;

  /// No description provided for @enterName.
  ///
  /// In en, this message translates to:
  /// **'Enter Name'**
  String get enterName;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;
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
    'de',
    'en',
    'es',
    'fr',
    'it',
    'ko',
    'pt',
    'ru',
    'tr',
    'uk',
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
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'ko':
      return AppLocalizationsKo();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'tr':
      return AppLocalizationsTr();
    case 'uk':
      return AppLocalizationsUk();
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
