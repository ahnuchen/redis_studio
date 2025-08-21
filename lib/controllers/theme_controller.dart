import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter/material.dart' as material;

class ThemeController extends GetxController {
  // 主题模式 - 直接暴露响应式变量
  var currentTheme = ThemeMode.system.obs;

  // 缩放比例 - 直接暴露响应式变量
  var scaleFactor = 1.0.obs;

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
      currentTheme.value = ThemeMode.values.firstWhere(
        (mode) => mode.toString() == savedThemeMode,
        orElse: () => ThemeMode.system,
      );
    }

    // 从本地存储加载缩放设置
    final savedScaleFactor = GetStorage().read('scaleFactor');
    if (savedScaleFactor != null) {
      scaleFactor.value = savedScaleFactor.toDouble();
    }
  }

  // 切换主题模式
  void toggleTheme() {
    switch (currentTheme.value) {
      case ThemeMode.light:
        currentTheme.value = ThemeMode.dark;
        break;
      case ThemeMode.dark:
        currentTheme.value = ThemeMode.system;
        break;
      case ThemeMode.system:
        currentTheme.value = ThemeMode.light;
        break;
    }
    _saveSettings();
  }

  // 设置主题模式
  void setThemeMode(ThemeMode mode) {
    currentTheme.value = mode;
    _saveSettings();
  }

  // 设置缩放比例
  void setScaleFactor(double factor) {
    scaleFactor.value = factor.clamp(0.5, 2.0);
    _saveSettings();
  }

  // 重置缩放
  void resetScale() {
    scaleFactor.value = 1.0;
    _saveSettings();
  }

  // 保存设置
  void _saveSettings() {
    GetStorage().write('themeMode', currentTheme.value.toString());
    GetStorage().write('scaleFactor', scaleFactor.value);
  }

  // 获取当前主题数据
  FluentThemeData getCurrentTheme() {
    switch (currentTheme.value) {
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

  // 获取兼容Material Design的主题数据
  material.ThemeData getMaterialTheme() {
    final fluentTheme = getCurrentTheme();
    return material.ThemeData(
      brightness: fluentTheme.brightness,
      primarySwatch: material.Colors.blue,
      primaryColor: fluentTheme.accentColor,
      scaffoldBackgroundColor: fluentTheme.scaffoldBackgroundColor,
      cardColor: fluentTheme.cardColor,
      colorScheme: material.ColorScheme.fromSeed(
        seedColor: fluentTheme.accentColor,
        brightness: fluentTheme.brightness,
      ),
    );
  }

  // 获取主题模式名称
  String getThemeModeName() {
    switch (currentTheme.value) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }
}
