import 'package:fluent_ui/fluent_ui.dart';
import 'package:get/get.dart';
import '../controllers/theme_controller.dart';
import '../controllers/language_controller.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    final languageController = Get.find<LanguageController>();

    return Column(
      children: [
        // 页面头部
        Container(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              const Icon(FluentIcons.settings, size: 24),
              const SizedBox(width: 8),
              Text(
                'settings'.tr,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const Divider(),
        // 页面内容
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              // 外观设置
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'appearance'.tr,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'theme'.tr,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 8),
                      Obx(
                        () => Wrap(
                          spacing: 8,
                          children: [
                            RadioButton(
                              checked:
                                  themeController.currentTheme.value ==
                                  ThemeMode.light,
                              onChanged: (value) {
                                if (value == true) {
                                  themeController.setThemeMode(ThemeMode.light);
                                }
                              },
                              content: Text('light'.tr),
                            ),
                            RadioButton(
                              checked:
                                  themeController.currentTheme.value ==
                                  ThemeMode.dark,
                              onChanged: (value) {
                                if (value == true) {
                                  themeController.setThemeMode(ThemeMode.dark);
                                }
                              },
                              content: Text('dark'.tr),
                            ),
                            RadioButton(
                              checked:
                                  themeController.currentTheme.value ==
                                  ThemeMode.system,
                              onChanged: (value) {
                                if (value == true) {
                                  themeController.setThemeMode(
                                    ThemeMode.system,
                                  );
                                }
                              },
                              content: Text('system'.tr),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'scale'.tr,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 8),
                      Obx(
                        () => Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Slider(
                                    value: themeController.scaleFactor.value,
                                    min: 0.5,
                                    max: 2.0,
                                    divisions: 15,
                                    onChanged: (value) =>
                                        themeController.setScaleFactor(value),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Text(
                                  '${(themeController.scaleFactor.value * 100).round()}%',
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Button(
                                onPressed: () => themeController.resetScale(),
                                child: Text('reset'.tr),
                              ),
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
                          placeholder: Text('select_language'.tr),
                          value: languageController.getCurrentLanguageCode(),
                          items: languageController.supportedLanguages.map((
                            lang,
                          ) {
                            return ComboBoxItem<String>(
                              value: lang['code']!,
                              child: Text(lang['nativeName']!),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              languageController.changeLanguage(value);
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
                      Row(
                        children: [
                          Text(
                            '${'version'.tr}: ',
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                          const Text('1.0.0'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Redis Studio - A Faster Redis Desktop Manager',
                      ),
                      const SizedBox(height: 8),
                      const Text('Built with Flutter and Fluent UI'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
