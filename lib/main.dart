import 'package:flutter/material.dart' hide Checkbox, ListTile, FilledButton;
import 'package:fluent_ui/fluent_ui.dart';
import 'package:get/get.dart';
import 'package:window_manager/window_manager.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'app/app.dart';
import 'features/connections/widgets/connection_dialog.dart';
import 'features/settings/views/settings_page.dart';
import 'features/help/views/help_page.dart';
import 'core/services/storage_service.dart';
import 'core/services/language_service.dart';
import 'core/services/themes_service.dart';
import 'core/services/redis_service.dart';
import 'features/settings/controllers/settings_controller.dart';
import 'features/connections/controllers/connection_controller.dart';

Future<void> initServices() async {
  await Get.putAsync(() => StorageService().init());
  await Get.putAsync(() => LanguageService().init());
  Get.put(SettingsController());
  Get.put(ThemesService());
  Get.put(RedisService());
  Get.put(ConnectionController());
}

// 在RedisService中添加刷新方法
extension RefreshExtension on RedisService {
  Future<void> refreshKeys() async {
    await getKeys();
  }
}

// 在ConnectionController中添加刷新方法
extension RefreshKeysExtension on ConnectionController {
  Future<void> refreshCurrentKeys() async {
    final redisService = Get.find<RedisService>();
    if (redisService.isConnected) {
      await redisService.refreshKeys();
    }
  }
}

// 刷新键值的处理函数
void _handleRefreshKeys() async {
  final redisService = Get.find<RedisService>();
  if (redisService.isConnected) {
    try {
      await redisService.getKeys();
    } catch (e) {
      Get.snackbar('错误', '刷新键值失败: $e');
    }
  }
}

// 在KeysPage中使用的刷新方法
class KeysPage extends StatelessWidget {
  const KeysPage({super.key});

  @override
  Widget build(BuildContext context) {
    final redisService = Get.find<RedisService>();
    
    return ScaffoldPage(
      header: PageHeader(
        title: const Text('Redis 键值管理'),
        commandBar: CommandBar(
          children: [
            CommandBarButton(
              onPressed: () {
                _handleRefreshKeys();
              },
              icon: const Icon(FluentIcons.refresh),
              label: const Text('刷新'),
            ),
          ],
        ),
      ),
      content: Obx(() {
        if (!redisService.isConnected) {
          return const Center(
            child: Text('请先连接到Redis服务器'),
          );
        }
        
        return ListView.builder(
          itemCount: redisService.keys.length,
          itemBuilder: (context, index) {
            final key = redisService.keys[index];
            return ListTile(
              title: Text(key.key),
              subtitle: Text('类型: ${key.type} | 大小: ${key.size}'),
              trailing: Text('TTL: ${key.ttl}'),
            );
          },
        );
      }),
    );
  }
}

// 确保StorageService有init方法
extension StorageServiceExtension on StorageService {
  Future<StorageService> init() async {
    // StorageService should implement its own init logic
    return this;
  }
}

// 确保LanguageService有init方法
extension LanguageServiceExtension on LanguageService {
  Future<LanguageService> init() async {
    // LanguageService should implement its own init logic
    return this;
  }
}