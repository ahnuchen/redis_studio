import 'package:fluent_ui/fluent_ui.dart';
import 'package:get/get.dart';
import '../controllers/redis_controller.dart';
import '../models/redis_connection.dart';
import '../widgets/connection_dialog.dart';

class ConnectionsPage extends StatelessWidget {
  const ConnectionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 页面头部
        Container(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              const Icon(FluentIcons.database, size: 24),
              const SizedBox(width: 8),
              Text(
                'connections'.tr,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              FilledButton(
                onPressed: () => _showConnectionDialog(context),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(FluentIcons.add, size: 16),
                    const SizedBox(width: 4),
                    Text('new_connection'.tr),
                  ],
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
      if (redisController.connections.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(FluentIcons.database, size: 64, color: Colors.grey),
              const SizedBox(height: 16),
              Text(
                'no_connections'.tr,
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
              const SizedBox(height: 8),
              Text(
                'click_to_add_connection'.tr,
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => _showConnectionDialog(context),
                child: Text('new_connection'.tr),
              ),
            ],
          ),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: redisController.connections.length,
        itemBuilder: (context, index) {
          final connection = redisController.connections[index];
          final isCurrentConnection =
              redisController.currentConnection.value == connection;
          final isConnected =
              isCurrentConnection && redisController.isConnected.value;

          return Card(
            margin: const EdgeInsets.only(bottom: 8.0),
            child: ListTile(
              leading: Icon(
                FluentIcons.circle_fill,
                color: isConnected ? Colors.green : Colors.red,
                size: 12,
              ),
              title: Text(
                connection.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text('${connection.host}:${connection.port}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isConnected)
                    IconButton(
                      icon: const Icon(FluentIcons.view),
                      onPressed: () => _navigateToKeys(),
                    ),
                  IconButton(
                    icon: Icon(
                      isConnected ? FluentIcons.stop : FluentIcons.play,
                    ),
                    onPressed: () {
                      if (isConnected) {
                        redisController.disconnect();
                      } else {
                        redisController.connect(connection);
                      }
                    },
                  ),
                  IconButton(
                    icon: const Icon(FluentIcons.more),
                    onPressed: () => _showConnectionMenu(context, connection),
                  ),
                ],
              ),
              onPressed: () {
                if (!isConnected) {
                  redisController.connect(connection);
                } else {
                  _navigateToKeys();
                }
              },
            ),
          );
        },
      );
    });
  }

  void _showConnectionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const ConnectionDialog(),
    );
  }

  void _showConnectionMenu(BuildContext context, RedisConnection connection) {
    // TODO: 实现连接菜单
  }

  void _navigateToKeys() {
    // 暂时使用Get.toNamed，但需要确保有正确的上下文
    if (Get.context != null) {
      Get.toNamed('/keys');
    }
  }
}
