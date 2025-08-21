import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:fluent_ui/fluent_ui.dart';

class LanguageController extends GetxController {
  // 当前语言 - 直接暴露响应式变量
  var currentLocale = const Locale('zh', 'CN').obs;

  // 支持的语言列表（与ARB文件名匹配）
  final List<Map<String, String>> supportedLanguages = [
    {'code': 'zh-CN', 'name': '简体中文', 'nativeName': '简体中文'},
    {'code': 'en', 'name': 'English', 'nativeName': 'English'},
    {'code': 'zh-TW', 'name': '繁體中文', 'nativeName': '繁體中文'},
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
      if (savedLanguage.contains('-')) {
        final parts = savedLanguage.split('-');
        currentLocale.value = Locale(parts[0], parts[1]);
      } else {
        currentLocale.value = Locale(savedLanguage);
      }
    } else {
      // 默认使用系统语言
      final systemLocale = Get.deviceLocale;
      if (systemLocale != null) {
        currentLocale.value = systemLocale;
      }
    }
  }

  // 切换语言
  void changeLanguage(String languageCode) {
    Locale newLocale;

    if (languageCode.contains('-')) {
      final parts = languageCode.split('-');
      newLocale = Locale(parts[0], parts[1]);
    } else {
      newLocale = Locale(languageCode);
    }

    currentLocale.value = newLocale;
    Get.updateLocale(newLocale);

    // 保存语言设置
    GetStorage().write('language', languageCode);
  }

  // 获取当前语言名称
  String getCurrentLanguageName() {
    final currentCode = getCurrentLanguageCode();

    for (final lang in supportedLanguages) {
      if (lang['code'] == currentCode) {
        return lang['nativeName'] ?? lang['name'] ?? 'Unknown';
      }
    }

    return 'Unknown';
  }

  // 获取语言代码
  String getCurrentLanguageCode() {
    final countryCode = currentLocale.value.countryCode;
    if (countryCode != null) {
      return '${currentLocale.value.languageCode}-$countryCode';
    }
    return currentLocale.value.languageCode;
  }

  // 检查是否为中文
  bool get isChinese {
    return currentLocale.value.languageCode == 'zh';
  }

  // 检查是否为英文
  bool get isEnglish {
    return currentLocale.value.languageCode == 'en';
  }

  // 切换语言（用于按钮点击）
  void toggleLanguage() {
    if (isChinese) {
      changeLanguage('en');
    } else {
      changeLanguage('zh-CN');
    }
  }
}
