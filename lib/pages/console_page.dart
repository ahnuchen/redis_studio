import 'package:fluent_ui/fluent_ui.dart';
import 'package:get/get.dart';
import '../controllers/redis_controller.dart';

class ConsolePage extends StatelessWidget {
  const ConsolePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 页面头部
        Container(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              const Icon(FluentIcons.command_prompt, size: 24),
              const SizedBox(width: 8),
              Text(
                'console'.tr,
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
        Expanded(child: _buildContent(context)),
      ],
    );
  }

  Widget _buildContent(BuildContext context) {
    final RedisController redisController = Get.find<RedisController>();

    return Obx(() {
      if (redisController.currentConnection.value == null) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(FluentIcons.warning, size: 64, color: Colors.orange),
              const SizedBox(height: 16),
              Text('please_connect_first'.tr, style: TextStyle(fontSize: 18)),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => Get.toNamed('/connections'),
                child: Text('go_to_connections'.tr),
              ),
            ],
          ),
        );
      }

      if (!redisController.isConnected.value) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(FluentIcons.stop, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('redis_disconnected'.tr, style: TextStyle(fontSize: 18)),
            ],
          ),
        );
      }

      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(FluentIcons.command_prompt, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Console page - Under development...',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    });
  }
}
