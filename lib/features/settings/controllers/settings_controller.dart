import 'package:get/get.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/themes_service.dart';
import '../../../core/services/language_service.dart';

class SettingsController extends GetxController {
  final StorageService _storageService = Get.find<StorageService>();
  final ThemesService _themesService = Get.find<ThemesService>();
  final LanguageService _languageService = Get.find<LanguageService>();

  // Settings
  final RxString _currentTheme = 'light'.obs;
  final RxString _currentLanguage = 'zh-CN'.obs;
  final RxInt _keyLoadCount = 1000.obs;
  final RxBool _autoRefresh = false.obs;
  final RxInt _autoRefreshInterval = 30.obs;
  final RxBool _confirmDelete = true.obs;
  final RxBool _showKeyCount = true.obs;
  final RxDouble _fontSize = 14.0.obs;

  String get currentTheme => _currentTheme.value;
  String get currentLanguage => _currentLanguage.value;
  int get keyLoadCount => _keyLoadCount.value;
  bool get autoRefresh => _autoRefresh.value;
  int get autoRefreshInterval => _autoRefreshInterval.value;
  bool get confirmDelete => _confirmDelete.value;
  bool get showKeyCount => _showKeyCount.value;
  double get fontSize => _fontSize.value;

  @override
  void onInit() {
    super.onInit();
    loadSettings();
  }

  Future<void> loadSettings() async {
    final settings = await _storageService.loadSettings();
    
    _currentTheme.value = settings['theme'] ?? 'light';
    _currentLanguage.value = settings['language'] ?? 'zh-CN';
    _keyLoadCount.value = settings['keyLoadCount'] ?? 1000;
    _autoRefresh.value = settings['autoRefresh'] ?? false;
    _autoRefreshInterval.value = settings['autoRefreshInterval'] ?? 30;
    _confirmDelete.value = settings['confirmDelete'] ?? true;
    _showKeyCount.value = settings['showKeyCount'] ?? true;
    _fontSize.value = settings['fontSize']?.toDouble() ?? 14.0;

    _themesService.setTheme(_currentTheme.value);
    _languageService.setLanguage(_currentLanguage.value);
  }

  Future<void> saveSettings() async {
    final settings = {
      'theme': _currentTheme.value,
      'language': _currentLanguage.value,
      'keyLoadCount': _keyLoadCount.value,
      'autoRefresh': _autoRefresh.value,
      'autoRefreshInterval': _autoRefreshInterval.value,
      'confirmDelete': _confirmDelete.value,
      'showKeyCount': _showKeyCount.value,
      'fontSize': _fontSize.value,
    };

    await _storageService.saveSettings(settings);
  }

  void setTheme(String theme) {
    _currentTheme.value = theme;
    _themesService.setTheme(theme);
    saveSettings();
  }

  void setLanguage(String language) {
    _currentLanguage.value = language;
    _languageService.setLanguage(language);
    saveSettings();
  }

  void setKeyLoadCount(int count) {
    _keyLoadCount.value = count;
    saveSettings();
  }

  void setAutoRefresh(bool enabled) {
    _autoRefresh.value = enabled;
    saveSettings();
  }

  void setAutoRefreshInterval(int interval) {
    _autoRefreshInterval.value = interval;
    saveSettings();
  }

  void setConfirmDelete(bool enabled) {
    _confirmDelete.value = enabled;
    saveSettings();
  }

  void setShowKeyCount(bool enabled) {
    _showKeyCount.value = enabled;
    saveSettings();
  }

  void setFontSize(double size) {
    _fontSize.value = size;
    saveSettings();
  }

  Future<void> resetSettings() async {
    _currentTheme.value = 'light';
    _currentLanguage.value = 'zh-CN';
    _keyLoadCount.value = 1000;
    _autoRefresh.value = false;
    _autoRefreshInterval.value = 30;
    _confirmDelete.value = true;
    _showKeyCount.value = true;
    _fontSize.value = 14.0;

    await saveSettings();
    
    _themesService.setTheme('light');
    _languageService.setLanguage('zh-CN');
  }
}