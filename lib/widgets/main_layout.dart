import 'package:fluent_ui/fluent_ui.dart';
import 'package:get/get.dart';

import '../models/redis_connection.dart';

import '../controllers/redis_controller.dart';
import '../controllers/theme_controller.dart';
import '../controllers/language_controller.dart';
import 'connection_dialog.dart';
import 'settings_page.dart';

class MainLayout extends StatelessWidget {
  const MainLayout({super.key});

  @override
  Widget build(BuildContext context) {
    return const MainPage();
  }
}

class MainPage extends StatelessWidget {
  const MainPage({super.key});

  @override
  Widget build(BuildContext context) {
    return NavigationView(
      appBar: NavigationAppBar(
        title: const Text('Redis Studio'),
        actions: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Obx(
              () => IconButton(
                icon: Icon(
                  Get.find<ThemeController>().currentTheme.value ==
                          ThemeMode.light
                      ? FluentIcons.contrast
                      : FluentIcons.brightness,
                ),
                onPressed: () => Get.find<ThemeController>().toggleTheme(),
              ),
            ),
            IconButton(
              icon: const Icon(FluentIcons.globe),
              onPressed: () {
                final languageController = Get.find<LanguageController>();
                languageController.toggleLanguage();
              },
            ),
          ],
        ),
      ),
      pane: NavigationPane(
        selected: 0,
        onChanged: (index) {},
        items: [
          PaneItem(
            icon: const Icon(FluentIcons.database),
            title: const Text('new_connection'),
            body: const ConnectionsPage(),
          ),
          PaneItem(
            icon: const Icon(FluentIcons.command_prompt),
            title: const Text('redis_console'),
            body: const CliPage(),
          ),
          PaneItem(
            icon: const Icon(FluentIcons.chart),
            title: const Text('redis_status'),
            body: const MonitorPage(),
          ),
        ],
        footerItems: [
          PaneItem(
            icon: const Icon(FluentIcons.settings),
            title: const Text('settings'),
            body: const SettingsPage(),
          ),
        ],
      ),
    );
  }
}

// Connection management page with expanders
class ConnectionsPage extends StatelessWidget {
  const ConnectionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ScaffoldPage(
      header: PageHeader(
        title: const Text('new_connection'),
        commandBar: CommandBar(
          primaryItems: [
            CommandBarButton(
              onPressed: () => _showConnectionDialog(context),
              icon: const Icon(FluentIcons.add),
              label: const Text('new_connection'),
            ),
          ],
        ),
      ),
      content: _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final RedisController redisController = Get.find<RedisController>();

    return Obx(() {
      if (redisController.connections.isEmpty) {
        return const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(FluentIcons.database, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text('暂无连接', style: TextStyle(fontSize: 18, color: Colors.grey)),
              SizedBox(height: 8),
              Text(
                '点击"新建连接"添加Redis连接',
                style: TextStyle(fontSize: 14, color: Colors.grey),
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
            child: Expander(
              header: Row(
                children: [
                  Icon(
                    FluentIcons.circle_fill,
                    color: isConnected ? Colors.green : Colors.red,
                    size: 12,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      connection.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  Text(
                    '${connection.host}:${connection.port}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(FluentIcons.more),
                    onPressed: () {
                      // TODO: 实现菜单功能
                    },
                  ),
                ],
              ),
              content: isCurrentConnection && isConnected
                  ? _buildKeyTreeView(context, connection)
                  : const SizedBox.shrink(),
            ),
          );
        },
      );
    });
  }

  Widget _buildKeyTreeView(BuildContext context, connection) {
    final RedisController redisController = Get.find<RedisController>();

    return Obx(() {
      if (redisController.isLoading.value) {
        return const Center(child: ProgressRing());
      }

      if (redisController.keys.isEmpty) {
        return const Center(
          child: Padding(padding: EdgeInsets.all(16.0), child: Text('没有找到键')),
        );
      }

      return Column(
        children: [
          // 数据库选择
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                const Text('数据库: '),
                ComboBox<int>(
                  value: redisController.currentDb.value,
                  items: List.generate(
                    16,
                    (index) => ComboBoxItem<int>(
                      value: index,
                      child: Text('DB$index'),
                    ),
                  ),
                  onChanged: (value) {
                    if (value != null) {
                      redisController.switchDatabase(value);
                    }
                  },
                ),
                const SizedBox(width: 8),
                Button(
                  onPressed: () => _showConnectionDialog(context),
                  child: const Text('add_new_key'),
                ),
              ],
            ),
          ),
          // 搜索栏
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: TextFormBox(
              placeholder: 'key_to_search',
              suffix: IconButton(
                icon: const Icon(FluentIcons.search),
                onPressed: () {
                  // TODO: 实现搜索功能
                },
              ),
            ),
          ),
          const SizedBox(height: 8),
          // 键列表
          Expanded(
            child: ListView.builder(
              itemCount: redisController.keys.length,
              itemBuilder: (context, index) {
                final key = redisController.keys[index];
                return ListTile(
                  leading: Icon(_getKeyTypeIcon(key.type)),
                  title: Text(key.key),
                  subtitle: Text('${key.type} • ${key.ttlText}'),
                  trailing: IconButton(
                    icon: const Icon(FluentIcons.more),
                    onPressed: () {
                      // TODO: 实现菜单功能
                    },
                  ),
                );
              },
            ),
          ),
        ],
      );
    });
  }

  IconData _getKeyTypeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'string':
        return FluentIcons.document;
      case 'hash':
        return FluentIcons.table;
      case 'list':
        return FluentIcons.list;
      case 'set':
        return FluentIcons.list;
      case 'zset':
        return FluentIcons.sort;
      case 'stream':
        return FluentIcons.flow;
      default:
        return FluentIcons.document;
    }
  }

  void _handleConnectionAction(
    BuildContext context,
    RedisConnection connection,
    String action,
  ) {
    final RedisController redisController = Get.find<RedisController>();

    switch (action) {
      case 'connect':
        if (redisController.currentConnection.value == connection &&
            redisController.isConnected.value) {
          redisController.disconnect();
        } else {
          redisController.connect(connection);
        }
        break;
      case 'edit':
        // TODO: 实现编辑连接功能
        break;
      case 'delete':
        // TODO: 实现删除连接功能
        break;
    }
  }

  void _handleKeyAction(BuildContext context, key, String action) {
    final RedisController redisController = Get.find<RedisController>();

    switch (action) {
      case 'open':
        // TODO: 实现打开键详情功能
        break;
      case 'delete':
        redisController.deleteKey(key.key);
        break;
    }
  }

  void _showConnectionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const ConnectionDialog(),
    );
  }
}

// Command line page
class CliPage extends StatelessWidget {
  const CliPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ScaffoldPage(
      header: PageHeader(title: const Text('redis_console')),
      content: _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final RedisController redisController = Get.find<RedisController>();

    return Obx(() {
      if (redisController.currentConnection.value == null) {
        return const Center(child: Text('Please connect first'));
      }

      if (!redisController.isConnected.value) {
        return const Center(child: Text('Redis disconnected'));
      }

      return const Center(child: Text('命令行页面 - 开发中...'));
    });
  }
}

// Monitoring page
class MonitorPage extends StatelessWidget {
  const MonitorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ScaffoldPage(
      header: PageHeader(title: const Text('redis_status')),
      content: _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final RedisController redisController = Get.find<RedisController>();

    return Obx(() {
      if (redisController.currentConnection.value == null) {
        return const Center(child: Text('Please connect first'));
      }

      if (!redisController.isConnected.value) {
        return const Center(child: Text('Redis disconnected'));
      }

      return const Center(child: Text('监控页面 - 开发中...'));
    });
  }
}
