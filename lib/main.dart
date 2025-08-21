import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter/material.dart' as material show PopupMenuButton, PopupMenuItem;
import 'package:get/get.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'controllers/redis_controller.dart';
import 'controllers/theme_controller.dart';
import 'controllers/language_controller.dart';
import 'widgets/connection_dialog.dart';
import 'widgets/settings_page.dart';
import 'widgets/main_layout.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 初始化控制器
  Get.put(ThemeController());
  Get.put(LanguageController());
  Get.put(RedisController());

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeController themeController = Get.find<ThemeController>();
    final LanguageController languageController = Get.find<LanguageController>();

    return ScreenUtilInit(
      designSize: const Size(1920, 1080),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return GetBuilder<ThemeController>(
          builder: (themeController) => FluentApp(
            title: 'Redis Studio',
            debugShowCheckedModeBanner: false,
            theme: FluentThemeData(
              brightness: themeController.currentTheme == ThemeMode.light
                  ? Brightness.light
                  : Brightness.dark,
              accentColor: Colors.blue,
              visualDensity: VisualDensity.standard,
              focusTheme: FocusThemeData(glowFactor: 0.0),
            ),
            darkTheme: FluentThemeData(
              brightness: Brightness.dark,
              accentColor: Colors.blue,
              visualDensity: VisualDensity.standard,
              focusTheme: FocusThemeData(glowFactor: 0.0),
            ),
            locale: languageController.currentLocale,
            supportedLocales: const [
              Locale('zh', 'CN'),
              Locale('en'),
              Locale('zh', 'TW'),
              Locale('ko'),
              Locale('fr'),
              Locale('de'),
              Locale('es'),
              Locale('it'),
              Locale('pt'),
              Locale('ru'),
              Locale('tr'),
              Locale('uk'),
              Locale('vi'),
            ],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const MainLayout(),
          ),
        );
      },
    );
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
            GetBuilder<ThemeController>(
              builder: (themeController) => IconButton(
                icon: Icon(
                  themeController.currentTheme == ThemeMode.light
                      ? FluentIcons.contrast
                      : FluentIcons.brightness,
                ),
                onPressed: () => themeController.toggleTheme(),
              ),
            ),
            GetBuilder<LanguageController>(
              builder: (languageController) => IconButton(
                icon: const Icon(FluentIcons.globe),
                onPressed: () => languageController.toggleLanguage(),
              ),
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
            title: Text('new_connection'),
            body: const ConnectionsPage(),
          ),
          PaneItem(
            icon: const Icon(FluentIcons.command_prompt),
            title: Text('redis_console'),
            body: const CliPage(),
          ),
          PaneItem(
            icon: const Icon(FluentIcons.chart),
            title: Text('redis_status'),
            body: const MonitorPage(),
          ),
        ],
        footerItems: [
          PaneItem(
            icon: const Icon(FluentIcons.settings),
            title: Text('settings'),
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
              redisController.currentConnection == connection;
          final isConnected =
              isCurrentConnection && redisController.isConnected;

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
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(width: 8),
                  material.PopupMenuButton<String>(
                    icon: const Icon(FluentIcons.more),
                    onSelected: (value) =>
                        _handleConnectionAction(context, connection, value),
                    itemBuilder: (context) => [
                      material.PopupMenuItem(
                        value: 'connect',
                        child: Text(
                          isConnected ? 'close' : 'open',
                        ),
                      ),
                      material.PopupMenuItem(
                        value: 'edit',
                        child: Text('edit_connection'),
                      ),
                      material.PopupMenuItem(
                        value: 'delete',
                        child: Text('del_connection'),
                      ),
                    ],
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
      if (redisController.isLoading) {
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
                Text('数据库: '),
                ComboBox<int>(
                  value: redisController.currentDb,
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
                  trailing: material.PopupMenuButton<String>(
                    icon: const Icon(FluentIcons.more),
                    onSelected: (value) =>
                        _handleKeyAction(context, key, value),
                    itemBuilder: (context) => [
                      material.PopupMenuItem(value: 'open', child: const Text('open')),
                      material.PopupMenuItem(
                        value: 'delete',
                        child: const Text('del_connection'),
                      ),
                    ],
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
    connection,
    String action,
  ) {
    final RedisController redisController = Get.find<RedisController>();

    switch (action) {
      case 'connect':
        if (redisController.currentConnection == connection &&
            redisController.isConnected) {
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
      if (redisController.currentConnection == null) {
        return const Center(child: Text('Please connect first'));
      }

      if (!redisController.isConnected) {
        return const Center(child: Text('Redis disconnected'));
      }

      return Center(child: Text('命令行页面 - 开发中...'));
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
      if (redisController.currentConnection == null) {
        return const Center(child: Text('Please connect first'));
      }

      if (!redisController.isConnected) {
        return const Center(child: Text('Redis disconnected'));
      }

      return Center(child: Text('监控页面 - 开发中...'));
    });
  }
}
