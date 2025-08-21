import 'package:fluent_ui/fluent_ui.dart';
import 'package:get/get.dart';
import '../controllers/theme_controller.dart';
import '../controllers/language_controller.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    // final themeController = Get.find<ThemeController>();
    // final languageController = Get.find<LanguageController>();

    return ScaffoldPage(
      header: PageHeader(title: Text('settings'.tr)),
      content: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 外观设置
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'theme'.tr,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Obx(
                      () => Row(
                        children: [
                          RadioButton(
                            checked:
                                Get.find<ThemeController>()
                                    .currentTheme
                                    .value ==
                                ThemeMode.light,
                            onChanged: (value) => Get.find<ThemeController>()
                                .setThemeMode(ThemeMode.light),
                            content: Text('light'.tr),
                          ),
                          const SizedBox(width: 16),
                          RadioButton(
                            checked:
                                Get.find<ThemeController>()
                                    .currentTheme
                                    .value ==
                                ThemeMode.dark,
                            onChanged: (value) => Get.find<ThemeController>()
                                .setThemeMode(ThemeMode.dark),
                            content: Text('dark'.tr),
                          ),
                          const SizedBox(width: 16),
                          RadioButton(
                            checked:
                                Get.find<ThemeController>()
                                    .currentTheme
                                    .value ==
                                ThemeMode.system,
                            onChanged: (value) => Get.find<ThemeController>()
                                .setThemeMode(ThemeMode.system),
                            content: Text('system'.tr),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // 缩放设置
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'scale'.tr,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Obx(
                      () => Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Slider(
                                  value: Get.find<ThemeController>()
                                      .scaleFactor
                                      .value,
                                  min: 0.5,
                                  max: 2.0,
                                  divisions: 15,
                                  onChanged: (value) =>
                                      Get.find<ThemeController>()
                                          .setScaleFactor(value),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Text(
                                '${(Get.find<ThemeController>().scaleFactor.value * 100).round()}%',
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Button(
                            onPressed: () =>
                                Get.find<ThemeController>().resetScale(),
                            child: Text('Reset'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // 语言设置
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'language'.tr,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Obx(
                      () => ComboBox<String>(
                        placeholder: Text('select_lang'.tr),
                        value: Get.find<LanguageController>()
                            .getCurrentLanguageCode(),
                        items: Get.find<LanguageController>().supportedLanguages
                            .map((lang) {
                              return ComboBoxItem<String>(
                                value: lang['code']!,
                                child: Text(lang['nativeName']!),
                              );
                            })
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            Get.find<LanguageController>().changeLanguage(
                              value,
                            );
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // 关于
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'about'.tr,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(children: [Text('${'version'.tr}: '), Text('1.0.0')]),
                    const SizedBox(height: 8),
                    Text('Redis Studio - A Faster Redis Desktop Manager'),
                    const SizedBox(height: 8),
                    Text('Built with Flutter and Fluent UI'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
