import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:fluent_ui/fluent_ui.dart';

class ThemeController extends GetxController {
  // 主题模式
  final Rx<ThemeMode> _currentTheme = ThemeMode.system.obs;
  ThemeMode get currentTheme => _currentTheme.value;

  // 缩放比例
  final RxDouble _scaleFactor = 1.0.obs;
  double get scaleFactor => _scaleFactor.value;

  // 主题数据
  FluentThemeData get lightTheme => FluentThemeData(
    brightness: Brightness.light,
    accentColor: Colors.blue,
    scaffoldBackgroundColor: Colors.white,
    cardColor: Colors.white,
    navigationPaneTheme: NavigationPaneThemeData(backgroundColor: Colors.white),
  );

  FluentThemeData get darkTheme => FluentThemeData(
    brightness: Brightness.dark,
    accentColor: Colors.blue,
    scaffoldBackgroundColor: const Color(0xFF202020),
    cardColor: const Color(0xFF2B2B2B),
    navigationPaneTheme: NavigationPaneThemeData(
      backgroundColor: const Color(0xFF2B2B2B),
    ),
  );

  @override
  void onInit() {
    super.onInit();
    _loadSettings();
  }

  // 加载设置
  void _loadSettings() {
    // 从本地存储加载主题设置
    final savedThemeMode = GetStorage().read('themeMode');
    if (savedThemeMode != null) {
      _currentTheme.value = ThemeMode.values.firstWhere(
        (mode) => mode.toString() == savedThemeMode,
        orElse: () => ThemeMode.system,
      );
    }

    // 从本地存储加载缩放设置
    final savedScaleFactor = GetStorage().read('scaleFactor');
    if (savedScaleFactor != null) {
      _scaleFactor.value = savedScaleFactor.toDouble();
    }
  }

  // 切换主题模式
  void toggleTheme() {
    switch (_currentTheme.value) {
      case ThemeMode.light:
        _currentTheme.value = ThemeMode.dark;
        break;
      case ThemeMode.dark:
        _currentTheme.value = ThemeMode.system;
        break;
      case ThemeMode.system:
        _currentTheme.value = ThemeMode.light;
        break;
    }
    _saveSettings();
  }

  // 设置主题模式
  void setThemeMode(ThemeMode mode) {
    _currentTheme.value = mode;
    _saveSettings();
  }

  // 设置缩放比例
  void setScaleFactor(double factor) {
    _scaleFactor.value = factor.clamp(0.5, 2.0);
    _saveSettings();
  }

  // 重置缩放
  void resetScale() {
    _scaleFactor.value = 1.0;
    _saveSettings();
  }

  // 保存设置
  void _saveSettings() {
    GetStorage().write('themeMode', _currentTheme.value.toString());
    GetStorage().write('scaleFactor', _scaleFactor.value);
  }

  // 获取当前主题数据
  FluentThemeData getCurrentTheme() {
    switch (_currentTheme.value) {
      case ThemeMode.light:
        return lightTheme;
      case ThemeMode.dark:
        return darkTheme;
      case ThemeMode.system:
        // 根据系统主题返回对应主题
        final brightness =
            WidgetsBinding.instance.platformDispatcher.platformBrightness;
        return brightness == Brightness.light ? lightTheme : darkTheme;
    }
  }

  // 获取主题模式名称
  String getThemeModeName() {
    switch (_currentTheme.value) {
      case ThemeMode.light:
        return 'light'.tr;
      case ThemeMode.dark:
        return 'dark'.tr;
      case ThemeMode.system:
        return 'system'.tr;
    }
  }
}
