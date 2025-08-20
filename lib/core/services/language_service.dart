import 'dart:convert';
import 'dart:ui';
import 'package:get/get.dart';

class LanguageService extends GetxService {
  final RxString _currentLanguage = 'en'.obs;
  final RxMap<String, Map<String, String>> _translations = <String, Map<String, String>>{}.obs;
  final RxMap<String, LanguageInfo> _languages = <String, LanguageInfo>{}.obs;

  String get currentLanguage => _currentLanguage.value;
  Map<String, LanguageInfo> get languages => _languages;

  @override
  void onInit() {
    super.onInit();
    _initializeLanguages();
    _loadTranslations();
    _loadLanguagePreference();
  }

  void _initializeLanguages() {
    // Supported languages with their info
    _languages.addAll({
      'en': LanguageInfo(
        code: 'en',
        name: 'English',
        nativeName: 'English',
        flag: '🇺🇸',
        direction: TextDirection.ltr,
      ),
      'zh': LanguageInfo(
        code: 'zh',
        name: 'Chinese',
        nativeName: '中文',
        flag: '🇨🇳',
        direction: TextDirection.ltr,
      ),
      'ja': LanguageInfo(
        code: 'ja',
        name: 'Japanese',
        nativeName: '日本語',
        flag: '🇯🇵',
        direction: TextDirection.ltr,
      ),
      'ko': LanguageInfo(
        code: 'ko',
        name: 'Korean',
        nativeName: '한국어',
        flag: '🇰🇷',
        direction: TextDirection.ltr,
      ),
      'es': LanguageInfo(
        code: 'es',
        name: 'Spanish',
        nativeName: 'Español',
        flag: '🇪🇸',
        direction: TextDirection.ltr,
      ),
      'fr': LanguageInfo(
        code: 'fr',
        name: 'French',
        nativeName: 'Français',
        flag: '🇫🇷',
        direction: TextDirection.ltr,
      ),
      'de': LanguageInfo(
        code: 'de',
        name: 'German',
        nativeName: 'Deutsch',
        flag: '🇩🇪',
        direction: TextDirection.ltr,
      ),
      'ru': LanguageInfo(
        code: 'ru',
        name: 'Russian',
        nativeName: 'Русский',
        flag: '🇷🇺',
        direction: TextDirection.ltr,
      ),
      'pt': LanguageInfo(
        code: 'pt',
        name: 'Portuguese',
        nativeName: 'Português',
        flag: '🇵🇹',
        direction: TextDirection.ltr,
      ),
      'ar': LanguageInfo(
        code: 'ar',
        name: 'Arabic',
        nativeName: 'العربية',
        flag: '🇸🇦',
        direction: TextDirection.rtl,
      ),
    });
  }

  void _loadTranslations() {
    // Load default translations
    _translations.addAll({
      'en': {
        // Connection
        'connection': 'Connection',
        'new_connection': 'New Connection',
        'edit_connection': 'Edit Connection',
        'delete_connection': 'Delete Connection',
        'test_connection': 'Test Connection',
        'save_connection': 'Save Connection',
        'connection_name': 'Connection Name',
        'host': 'Host',
        'port': 'Port',
        'password': 'Password',
        'username': 'Username',
        'database': 'Database',
        'ssl_enabled': 'SSL Enabled',
        'ssh_tunnel': 'SSH Tunnel',
        'cluster_mode': 'Cluster Mode',
        'sentinel_mode': 'Sentinel Mode',
        'connect': 'Connect',
        'disconnect': 'Disconnect',
        'connection_failed': 'Connection Failed',
        'connection_successful': 'Connection Successful',

        // Keys
        'keys': 'Keys',
        'key': 'Key',
        'value': 'Value',
        'type': 'Type',
        'ttl': 'TTL',
        'size': 'Size',
        'memory': 'Memory',
        'search_keys': 'Search Keys',
        'filter_by_type': 'Filter by Type',
        'refresh_keys': 'Refresh Keys',
        'delete_key': 'Delete Key',
        'rename_key': 'Rename Key',
        'duplicate_key': 'Duplicate Key',
        'set_ttl': 'Set TTL',
        'remove_ttl': 'Remove TTL',
        'export_keys': 'Export Keys',
        'import_keys': 'Import Keys',
        'key_created': 'Key Created',
        'key_updated': 'Key Updated',
        'key_deleted': 'Key Deleted',

        // Data Types
        'string': 'String',
        'list': 'List',
        'set': 'Set',
        'hash': 'Hash',
        'zset': 'Sorted Set',
        'stream': 'Stream',
        'json': 'JSON',
        'binary': 'Binary',

        // CLI
        'cli': 'CLI',
        'command': 'Command',
        'execute': 'Execute',
        'clear_history': 'Clear History',
        'save_output': 'Save Output',
        'auto_complete': 'Auto Complete',
        'command_history': 'Command History',
        'monitor_mode': 'Monitor Mode',
        'transaction_mode': 'Transaction Mode',

        // Memory
        'memory': 'Memory',
        'memory_usage': 'Memory Usage',
        'memory_analysis': 'Memory Analysis',
        'total_keys': 'Total Keys',
        'total_memory': 'Total Memory',
        'memory_by_type': 'Memory by Type',
        'top_memory_keys': 'Top Memory Keys',
        'export_memory_report': 'Export Memory Report',

        // Slow Log
        'slow_log': 'Slow Log',
        'slow_query_log': 'Slow Query Log',
        'query_time': 'Query Time',
        'query_command': 'Command',
        'client_info': 'Client Info',
        'clear_log': 'Clear Log',
        'export_log': 'Export Log',

        // Pub/Sub
        'pubsub': 'Pub/Sub',
        'channels': 'Channels',
        'subscribe': 'Subscribe',
        'unsubscribe': 'Unsubscribe',
        'publish': 'Publish',
        'message': 'Message',
        'pattern': 'Pattern',
        'channel_name': 'Channel Name',

        // Import/Export
        'import_export': 'Import/Export',
        'export_data': 'Export Data',
        'import_data': 'Import Data',
        'export_format': 'Export Format',
        'import_format': 'Import Format',
        'json_format': 'JSON',
        'csv_format': 'CSV',
        'xml_format': 'XML',
        'yaml_format': 'YAML',
        'redis_format': 'Redis Protocol',
        'overwrite_existing': 'Overwrite Existing',
        'skip_errors': 'Skip Errors',

        // Settings
        'settings': 'Settings',
        'theme': 'Theme',
        'language': 'Language',
        'appearance': 'Appearance',
        'general': 'General',
        'advanced': 'Advanced',
        'save_settings': 'Save Settings',
        'reset_settings': 'Reset Settings',

        // Common
        'ok': 'OK',
        'cancel': 'Cancel',
        'save': 'Save',
        'delete': 'Delete',
        'edit': 'Edit',
        'create': 'Create',
        'close': 'Close',
        'open': 'Open',
        'loading': 'Loading',
        'error': 'Error',
        'success': 'Success',
        'warning': 'Warning',
        'info': 'Info',
        'confirm': 'Confirm',
        'are_you_sure': 'Are you sure?',
        'operation_completed': 'Operation completed successfully',
        'operation_failed': 'Operation failed',
      },
      'zh': {
        // Connection
        'connection': '连接',
        'new_connection': '新建连接',
        'edit_connection': '编辑连接',
        'delete_connection': '删除连接',
        'test_connection': '测试连接',
        'save_connection': '保存连接',
        'connection_name': '连接名称',
        'host': '主机',
        'port': '端口',
        'password': '密码',
        'username': '用户名',
        'database': '数据库',
        'ssl_enabled': '启用SSL',
        'ssh_tunnel': 'SSH隧道',
        'cluster_mode': '集群模式',
        'sentinel_mode': '哨兵模式',
        'connect': '连接',
        'disconnect': '断开连接',
        'connection_failed': '连接失败',
        'connection_successful': '连接成功',

        // Keys
        'keys': '键',
        'key': '键',
        'value': '值',
        'type': '类型',
        'ttl': '过期时间',
        'size': '大小',
        'memory': '内存',
        'search_keys': '搜索键',
        'filter_by_type': '按类型筛选',
        'refresh_keys': '刷新键',
        'delete_key': '删除键',
        'rename_key': '重命名键',
        'duplicate_key': '复制键',
        'set_ttl': '设置过期时间',
        'remove_ttl': '移除过期时间',
        'export_keys': '导出键',
        'import_keys': '导入键',
        'key_created': '键已创建',
        'key_updated': '键已更新',
        'key_deleted': '键已删除',

        // Data Types
        'string': '字符串',
        'list': '列表',
        'set': '集合',
        'hash': '哈希',
        'zset': '有序集合',
        'stream': '流',
        'json': 'JSON',
        'binary': '二进制',

        // CLI
        'cli': '命令行',
        'command': '命令',
        'execute': '执行',
        'clear_history': '清空历史',
        'save_output': '保存输出',
        'auto_complete': '自动补全',
        'command_history': '命令历史',
        'monitor_mode': '监控模式',
        'transaction_mode': '事务模式',

        // Memory
        'memory': '内存',
        'memory_usage': '内存使用',
        'memory_analysis': '内存分析',
        'total_keys': '总键数',
        'total_memory': '总内存',
        'memory_by_type': '按类型内存',
        'top_memory_keys': '内存占用最多的键',
        'export_memory_report': '导出内存报告',

        // Slow Log
        'slow_log': '慢日志',
        'slow_query_log': '慢查询日志',
        'query_time': '查询时间',
        'query_command': '命令',
        'client_info': '客户端信息',
        'clear_log': '清空日志',
        'export_log': '导出日志',

        // Pub/Sub
        'pubsub': '发布订阅',
        'channels': '频道',
        'subscribe': '订阅',
        'unsubscribe': '取消订阅',
        'publish': '发布',
        'message': '消息',
        'pattern': '模式',
        'channel_name': '频道名称',

        // Import/Export
        'import_export': '导入导出',
        'export_data': '导出数据',
        'import_data': '导入数据',
        'export_format': '导出格式',
        'import_format': '导入格式',
        'json_format': 'JSON',
        'csv_format': 'CSV',
        'xml_format': 'XML',
        'yaml_format': 'YAML',
        'redis_format': 'Redis协议',
        'overwrite_existing': '覆盖现有',
        'skip_errors': '跳过错误',

        // Settings
        'settings': '设置',
        'theme': '主题',
        'language': '语言',
        'appearance': '外观',
        'general': '常规',
        'advanced': '高级',
        'save_settings': '保存设置',
        'reset_settings': '重置设置',

        // Common
        'ok': '确定',
        'cancel': '取消',
        'save': '保存',
        'delete': '删除',
        'edit': '编辑',
        'create': '创建',
        'close': '关闭',
        'open': '打开',
        'loading': '加载中',
        'error': '错误',
        'success': '成功',
        'warning': '警告',
        'info': '信息',
        'confirm': '确认',
        'are_you_sure': '确定吗？',
        'operation_completed': '操作成功完成',
        'operation_failed': '操作失败',
      },
    });
  }

  // Set current language
  Future<void> setLanguage(String languageCode) async {
    if (_languages.containsKey(languageCode)) {
      _currentLanguage.value = languageCode;
      await _saveLanguagePreference(languageCode);
    }
  }

  // Get current language info
  LanguageInfo getCurrentLanguage() {
    return _languages[_currentLanguage.value] ?? _languages['en']!;
  }

  // Get available languages
  List<LanguageInfo> getAvailableLanguages() {
    return _languages.values.toList();
  }

  // Get translation
  String translate(String key, {Map<String, String>? params}) {
    final translation = _translations[_currentLanguage.value]?[key] ?? 
                       _translations['en']?[key] ?? key;
    
    if (params != null) {
      return _replaceParams(translation, params);
    }
    
    return translation;
  }

  // Get translation with fallback
  String translateWithFallback(String key, String fallback, {Map<String, String>? params}) {
    final translation = _translations[_currentLanguage.value]?[key] ?? 
                       _translations['en']?[key] ?? fallback;
    
    if (params != null) {
      return _replaceParams(translation, params);
    }
    
    return translation;
  }

  // Check translation exists
  bool hasTranslation(String key) {
    return _translations[_currentLanguage.value]?.containsKey(key) ?? false;
  }

  // Add custom translation
  void addTranslation(String languageCode, String key, String value) {
    if (!_translations.containsKey(languageCode)) {
      _translations[languageCode] = {};
    }
    _translations[languageCode]![key] = value;
  }

  // Load translations from JSON
  void loadTranslationsFromJson(String languageCode, String jsonString) {
    try {
      final data = jsonDecode(jsonString) as Map<String, dynamic>;
      if (!_translations.containsKey(languageCode)) {
        _translations[languageCode] = {};
      }
      
      data.forEach((key, value) {
        _translations[languageCode]![key] = value.toString();
      });
    } catch (e) {
      print('Error loading translations: $e');
    }
  }

  // Export translations
  String exportTranslations() {
    return jsonEncode(_translations);
  }

  // Get text direction
  TextDirection getTextDirection() {
    return getCurrentLanguage().direction;
  }

  // Format date according to locale
  String formatDate(DateTime date, {String? format}) {
    switch (_currentLanguage.value) {
      case 'zh':
        return '${date.year}年${date.month}月${date.day}日';
      case 'ja':
        return '${date.year}年${date.month}月${date.day}日';
      case 'ko':
        return '${date.year}년 ${date.month}월 ${date.day}일';
      default:
        return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    }
  }

  // Format number according to locale
  String formatNumber(int number) {
    switch (_currentLanguage.value) {
      case 'zh':
      case 'ja':
      case 'ko':
        return number.toString();
      default:
        return number.toString().replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (Match match) => ',',
        );
    }
  }

  // Private methods
  String _replaceParams(String text, Map<String, String> params) {
    String result = text;
    params.forEach((key, value) {
      result = result.replaceAll('{{$key}}', value);
    });
    return result;
  }

  Future<void> _loadLanguagePreference() async {
    // This would typically load from shared preferences
    // For now, we'll use system locale
    final systemLocale = window.locale.languageCode;
    if (_languages.containsKey(systemLocale)) {
      _currentLanguage.value = systemLocale;
    }
  }

  Future<void> _saveLanguagePreference(String languageCode) async {
    // Save to shared preferences
  }

  // Get system languages
  List<Locale> getSystemLocales() {
    return window.locales;
  }

  // Detect best language
  String detectBestLanguage() {
    final systemLocales = getSystemLocales();
    for (final locale in systemLocales) {
      if (_languages.containsKey(locale.languageCode)) {
        return locale.languageCode;
      }
    }
    return 'en';
  }
}

class LanguageInfo {
  final String code;
  final String name;
  final String nativeName;
  final String flag;
  final TextDirection direction;

  LanguageInfo({
    required this.code,
    required this.name,
    required this.nativeName,
    required this.flag,
    this.direction = TextDirection.ltr,
  });

  Map<String, dynamic> toJson() => {
    'code': code,
    'name': name,
    'native_name': nativeName,
    'flag': flag,
    'direction': direction.toString(),
  };

  factory LanguageInfo.fromJson(Map<String, dynamic> json) {
    return LanguageInfo(
      code: json['code'],
      name: json['name'],
      nativeName: json['native_name'],
      flag: json['flag'],
      direction: TextDirection.values.firstWhere(
        (e) => e.toString() == json['direction'],
        orElse: () => TextDirection.ltr,
      ),
    );
  }
}

// Translation extension for easier usage
extension TranslateExtension on String {
  String tr({Map<String, String>? params}) {
    return Get.find<LanguageService>().translate(this, params: params);
  }
}

// Translation utility for widgets
class Translations {
  static String of(String key, {Map<String, String>? params}) {
    return Get.find<LanguageService>().translate(key, params: params);
  }
}