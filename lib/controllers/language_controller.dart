import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:flutter/material.dart';

class LanguageController extends GetxController {
  // 当前语言
  final Rx<Locale> _currentLocale = const Locale('zh', 'CN').obs;
  Locale get currentLocale => _currentLocale.value;

  // 支持的语言列表
  final List<Map<String, String>> supportedLanguages = [
    {'code': 'zh-CN', 'name': '简体中文', 'nativeName': '简体中文'},
    {'code': 'en', 'name': 'English', 'nativeName': 'English'},
    {'code': 'zh-TW', 'name': '繁體中文', 'nativeName': '繁體中文'},
    {'code': 'ja', 'name': '日本語', 'nativeName': '日本語'},
    {'code': 'ko', 'name': '한국어', 'nativeName': '한국어'},
    {'code': 'fr', 'name': 'Français', 'nativeName': 'Français'},
    {'code': 'de', 'name': 'Deutsch', 'nativeName': 'Deutsch'},
    {'code': 'es', 'name': 'Español', 'nativeName': 'Español'},
    {'code': 'it', 'name': 'Italiano', 'nativeName': 'Italiano'},
    {'code': 'pt', 'name': 'Português', 'nativeName': 'Português'},
    {'code': 'ru', 'name': 'Русский', 'nativeName': 'Русский'},
    {'code': 'tr', 'name': 'Türkçe', 'nativeName': 'Türkçe'},
    {'code': 'uk', 'name': 'Українська', 'nativeName': 'Українська'},
    {'code': 'vi', 'name': 'Tiếng Việt', 'nativeName': 'Tiếng Việt'},
  ];

  @override
  void onInit() {
    super.onInit();
    _loadLanguage();
  }

  // 加载保存的语言设置
  void _loadLanguage() {
    final savedLanguage = GetStorage().read('language');
    if (savedLanguage != null) {
      final parts = savedLanguage.split('_');
      if (parts.length == 2) {
        _currentLocale.value = Locale(parts[0], parts[1]);
      } else {
        _currentLocale.value = Locale(parts[0]);
      }
    } else {
      // 默认使用系统语言
      final systemLocale = Get.deviceLocale;
      if (systemLocale != null) {
        _currentLocale.value = systemLocale;
      }
    }
  }

  // 切换语言
  void changeLanguage(String languageCode) {
    Locale newLocale;
    
    if (languageCode.contains('_')) {
      final parts = languageCode.split('_');
      newLocale = Locale(parts[0], parts[1]);
    } else {
      newLocale = Locale(languageCode);
    }
    
    _currentLocale.value = newLocale;
    Get.updateLocale(newLocale);
    
    // 保存语言设置
    GetStorage().write('language', languageCode);
  }

  // 获取当前语言名称
  String getCurrentLanguageName() {
    final currentCode = '${_currentLocale.value.languageCode}_${_currentLocale.value.countryCode ?? ''}'.trim();
    
    for (final lang in supportedLanguages) {
      if (lang['code'] == currentCode || lang['code'] == _currentLocale.value.languageCode) {
        return lang['nativeName'] ?? lang['name'] ?? 'Unknown';
      }
    }
    
    return 'Unknown';
  }

  // 获取语言代码
  String getCurrentLanguageCode() {
    final countryCode = _currentLocale.value.countryCode;
    if (countryCode != null) {
      return '${_currentLocale.value.languageCode}_$countryCode';
    }
    return _currentLocale.value.languageCode;
  }

  // 检查是否为中文
  bool get isChinese {
    return _currentLocale.value.languageCode == 'zh';
  }

  // 检查是否为英文
  bool get isEnglish {
    return _currentLocale.value.languageCode == 'en';
  }
}
