import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/settings_controller.dart';

class SettingsPage extends StatelessWidget {
  final SettingsController controller = Get.find<SettingsController>();

  SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('设置'),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildAppearanceSection(),
          const SizedBox(height: 24),
          _buildBehaviorSection(),
          const SizedBox(height: 24),
          _buildAdvancedSection(),
          const SizedBox(height: 24),
          _buildResetSection(),
        ],
      ),
    );
  }

  Widget _buildAppearanceSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '外观',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Obx(() => ListTile(
              title: const Text('主题'),
              subtitle: Text(_getThemeName(controller.currentTheme)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showThemeDialog(),
            )),
            Obx(() => ListTile(
              title: const Text('语言'),
              subtitle: Text(_getLanguageName(controller.currentLanguage)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showLanguageDialog(),
            )),
            Obx(() => ListTile(
              title: const Text('字体大小'),
              subtitle: Text('${controller.fontSize.toStringAsFixed(1)} px'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showFontSizeDialog(),
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildBehaviorSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '行为',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Obx(() => ListTile(
              title: const Text('键值加载数量'),
              subtitle: Text('${controller.keyLoadCount}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showKeyLoadCountDialog(),
            )),
            Obx(() => SwitchListTile(
              title: const Text('自动刷新'),
              subtitle: const Text('定期自动刷新键值'),
              value: controller.autoRefresh,
              onChanged: controller.setAutoRefresh,
            )),
            Obx(() => SwitchListTile(
              title: const Text('删除确认'),
              subtitle: const Text('删除键值时显示确认对话框'),
              value: controller.confirmDelete,
              onChanged: controller.setConfirmDelete,
            )),
            Obx(() => SwitchListTile(
              title: const Text('显示键值数量'),
              subtitle: const Text('在树形视图中显示键值数量'),
              value: controller.showKeyCount,
              onChanged: controller.setShowKeyCount,
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildAdvancedSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '高级',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Obx(() => ListTile(
              title: const Text('自动刷新间隔'),
              subtitle: Text('${controller.autoRefreshInterval} 秒'),
              trailing: const Icon(Icons.chevron_right),
              onTap: controller.autoRefresh.value 
                  ? () => _showAutoRefreshIntervalDialog() 
                  : null,
              enabled: controller.autoRefresh.value,
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildResetSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '重置',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('重置所有设置'),
              subtitle: const Text('恢复所有设置为默认值'),
              leading: const Icon(Icons.restore),
              onTap: () => _showResetDialog(),
            ),
          ],
        ),
      ),
    );
  }

  String _getThemeName(String theme) {
    switch (theme) {
      case 'light':
        return '浅色';
      case 'dark':
        return '深色';
      case 'system':
        return '跟随系统';
      default:
        return theme;
    }
  }

  String _getLanguageName(String language) {
    switch (language) {
      case 'zh-CN':
        return '简体中文';
      case 'zh-TW':
        return '繁体中文';
      case 'en':
        return 'English';
      case 'de':
        return 'Deutsch';
      case 'fr':
        return 'Français';
      case 'es':
        return 'Español';
      case 'it':
        return 'Italiano';
      case 'pt':
        return 'Português';
      case 'ru':
        return 'Русский';
      case 'tr':
        return 'Türkçe';
      case 'uk':
        return 'Українська';
      case 'ko':
        return '한국어';
      case 'vi':
        return 'Tiếng Việt';
      default:
        return language;
    }
  }

  void _showThemeDialog() {
    final themes = ['light', 'dark', 'system'];
    final themeNames = ['浅色', '深色', '跟随系统'];

    Get.dialog(
      AlertDialog(
        title: const Text('选择主题'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(themes.length, (index) {
            return Obx(() => RadioListTile<String>(
              title: Text(themeNames[index]),
              value: themes[index],
              groupValue: controller.currentTheme,
              onChanged: (value) {
                if (value != null) {
                  controller.setTheme(value);
                  Get.back();
                }
              },
            ));
          }),
        ),
      ),
    );
  }

  void _showLanguageDialog() {
    final languages = [
      'zh-CN', 'zh-TW', 'en', 'de', 'fr', 'es', 'it', 'pt', 'ru', 'tr', 'uk', 'ko', 'vi'
    ];

    Get.dialog(
      AlertDialog(
        title: const Text('选择语言'),
        content: SizedBox(
          height: 400,
          width: 300,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: languages.length,
            itemBuilder: (context, index) {
              return Obx(() => RadioListTile<String>(
                title: Text(_getLanguageName(languages[index])),
                value: languages[index],
                groupValue: controller.currentLanguage,
                onChanged: (value) {
                  if (value != null) {
                    controller.setLanguage(value);
                    Get.back();
                  }
                },
              ));
            },
          ),
        ),
      ),
    );
  }

  void _showFontSizeDialog() {
    final sizes = [12.0, 14.0, 16.0, 18.0, 20.0, 22.0, 24.0];

    Get.dialog(
      AlertDialog(
        title: const Text('选择字体大小'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(sizes.length, (index) {
            return Obx(() => RadioListTile<double>(
              title: Text('${sizes[index].toStringAsFixed(1)} px'),
              value: sizes[index],
              groupValue: controller.fontSize,
              onChanged: (value) {
                if (value != null) {
                  controller.setFontSize(value);
                  Get.back();
                }
              },
            ));
          }),
        ),
      ),
    );
  }

  void _showKeyLoadCountDialog() {
    final counts = [100, 500, 1000, 2000, 5000, 10000];

    Get.dialog(
      AlertDialog(
        title: const Text('选择键值加载数量'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(counts.length, (index) {
            return Obx(() => RadioListTile<int>(
              title: Text('${counts[index]}'),
              value: counts[index],
              groupValue: controller.keyLoadCount,
              onChanged: (value) {
                if (value != null) {
                  controller.setKeyLoadCount(value);
                  Get.back();
                }
              },
            ));
          }),
        ),
      ),
    );
  }

  void _showAutoRefreshIntervalDialog() {
    final intervals = [10, 30, 60, 120, 300, 600];

    Get.dialog(
      AlertDialog(
        title: const Text('选择自动刷新间隔'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(intervals.length, (index) {
            return Obx(() => RadioListTile<int>(
              title: Text('${intervals[index]} 秒'),
              value: intervals[index],
              groupValue: controller.autoRefreshInterval,
              onChanged: (value) {
                if (value != null) {
                  controller.setAutoRefreshInterval(value);
                  Get.back();
                }
              },
            ));
          }),
        ),
      ),
    );
  }

  void _showResetDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('重置设置'),
        content: const Text('确定要重置所有设置为默认值吗？此操作不可撤销。'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              controller.resetSettings();
              Get.back();
              Get.snackbar('成功', '所有设置已重置为默认值');
            },
            child: const Text('重置'),
          ),
        ],
      ),
    );
  }
}