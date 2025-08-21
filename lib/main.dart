import 'package:fluent_ui/fluent_ui.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'controllers/redis_controller.dart';
import 'controllers/theme_controller.dart';
import 'controllers/language_controller.dart';
import 'widgets/connection_dialog.dart';
import 'widgets/settings_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 初始化GetStorage
  await GetStorage.init();

  // 初始化GetX控制器
  Get.put(RedisController());
  Get.put(ThemeController());
  Get.put(LanguageController());

  runApp(const RedisStudioApp());
}

class RedisStudioApp extends StatelessWidget {
  const RedisStudioApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    final languageController = Get.find<LanguageController>();

    return Obx(
      () => FluentApp(
        title: 'appTitle'.tr,
        debugShowCheckedModeBanner: false,
        locale: languageController.currentLocale,
        supportedLocales: const [
          Locale('en'),
          Locale('zh', 'CN'),
          Locale('zh', 'TW'),
          Locale('ja'),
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
        theme: themeController.getCurrentTheme(),
        darkTheme: themeController.darkTheme,
        themeMode: themeController.themeMode,
        home: const MainWindow(),
      ),
    );
  }
}

class MainWindow extends StatefulWidget {
  const MainWindow({super.key});

  @override
  State<MainWindow> createState() => _MainWindowState();
}

class _MainWindowState extends State<MainWindow> {
  int _selectedIndex = 0;
  final RedisController _redisController = Get.find<RedisController>();

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => NavigationView(
        appBar: NavigationAppBar(
          title: Text(
            _redisController.currentConnection?.name ?? 'appTitle'.tr,
          ),
          actions: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // 连接状态指示器
              if (_redisController.currentConnection != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    children: [
                      Icon(
                        _redisController.isConnected
                            ? FluentIcons.circle_fill
                            : FluentIcons.circle_fill,
                        size: 12,
                        color: _redisController.isConnected
                            ? Colors.green
                            : Colors.red,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _redisController.isConnected
                            ? 'connected'.tr
                            : 'disconnected'.tr,
                        style: TextStyle(
                          fontSize: 12,
                          color: _redisController.isConnected
                              ? Colors.green
                              : Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),
              IconButton(
                icon: const Icon(FluentIcons.settings),
                onPressed: () {
                  setState(() {
                    _selectedIndex = 4; // 设置页面索引
                  });
                },
              ),
              IconButton(
                icon: const Icon(FluentIcons.help),
                onPressed: () {
                  // TODO: Open help
                },
              ),
            ],
          ),
        ),
        pane: NavigationPane(
          selected: _selectedIndex,
          onChanged: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          items: [
            PaneItem(
              icon: const Icon(FluentIcons.database),
              title: Text('newConnection'.tr),
              body: const ConnectionsPage(),
            ),
            PaneItem(
              icon: const Icon(FluentIcons.list),
              title: Text('keys'.tr),
              body: const KeysPage(),
            ),
            PaneItem(
              icon: const Icon(FluentIcons.command_prompt),
              title: Text('commandLine'.tr),
              body: const CliPage(),
            ),
            PaneItem(
              icon: const Icon(FluentIcons.chart),
              title: Text('monitor'.tr),
              body: const MonitorPage(),
            ),
          ],
          footerItems: [
            PaneItem(
              icon: const Icon(FluentIcons.settings),
              title: Text('settings'.tr),
              body: const SettingsPage(),
            ),
          ],
        ),
      ),
    );
  }
}

// Connection management page
class ConnectionsPage extends StatelessWidget {
  const ConnectionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final RedisController redisController = Get.find<RedisController>();

    return ScaffoldPage(
      header: PageHeader(
        title: Text('newConnection'.tr),
        commandBar: CommandBar(
          primaryItems: [
            CommandBarButton(
              onPressed: () => _showConnectionDialog(context),
              icon: const Icon(FluentIcons.add),
              label: Text('newConnection'.tr),
            ),
            if (redisController.currentConnection != null)
              CommandBarButton(
                onPressed: () => redisController.disconnect(),
                icon: const Icon(FluentIcons.plug_disconnected),
                label: Text('disconnect'.tr),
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
      if (redisController.currentConnection == null) {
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

      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          redisController.isConnected
                              ? FluentIcons.circle_fill
                              : FluentIcons.circle_fill,
                          color: redisController.isConnected
                              ? Colors.green
                              : Colors.red,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          redisController.currentConnection!.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${'host'.tr}: ${redisController.currentConnection!.host}:${redisController.currentConnection!.port}',
                    ),
                    if (redisController.currentConnection!.password != null)
                      Text(
                        '${'database'.tr}: ${redisController.currentConnection!.db}',
                      ),
                    if (redisController.currentConnection!.lastConnected !=
                        null)
                      Text(
                        '最后连接: ${redisController.currentConnection!.lastConnected!.toString()}',
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  void _showConnectionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const ConnectionDialog(),
    );
  }
}

// Key management page
class KeysPage extends StatelessWidget {
  const KeysPage({super.key});

  @override
  Widget build(BuildContext context) {
    final RedisController redisController = Get.find<RedisController>();

    return ScaffoldPage(
      header: PageHeader(
        title: Text('keys'.tr),
        commandBar: CommandBar(
          primaryItems: [
            CommandBarButton(
              onPressed: redisController.isConnected
                  ? () => redisController.loadKeys()
                  : null,
              icon: const Icon(FluentIcons.refresh),
              label: Text('refresh'.tr),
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
      if (redisController.currentConnection == null) {
        return Center(child: Text('pleaseConnectFirst'.tr));
      }

      if (!redisController.isConnected) {
        return Center(child: Text('redisDisconnected'.tr));
      }

      if (redisController.isLoading) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const ProgressRing(),
              const SizedBox(height: 16),
              Text('loading'.tr),
            ],
          ),
        );
      }

      if (redisController.keys.isEmpty) {
        return Center(child: Text('noKeys'.tr));
      }

      return ListView.builder(
        itemCount: redisController.keys.length,
        itemBuilder: (context, index) {
          final key = redisController.keys[index];
          return ListTile(
            title: Text(key),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(FluentIcons.delete),
                  onPressed: () => _showDeleteDialog(context, key),
                ),
              ],
            ),
          );
        },
      );
    });
  }

  void _showDeleteDialog(BuildContext context, String key) {
    final RedisController redisController = Get.find<RedisController>();

    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        title: Text('confirmDelete'.tr),
        content: Text('confirmDeleteKey'.trParams({'key': key})),
        actions: [
          Button(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('cancel'.tr),
          ),
          FilledButton(
            onPressed: () {
              redisController.deleteKey(key);
              Navigator.of(context).pop();
            },
            child: Text('deleteKey'.tr),
          ),
        ],
      ),
    );
  }
}

// Command line page
class CliPage extends StatelessWidget {
  const CliPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ScaffoldPage(
      header: PageHeader(title: Text('commandLine'.tr)),
      content: _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final RedisController redisController = Get.find<RedisController>();

    return Obx(() {
      if (redisController.currentConnection == null) {
        return Center(child: Text('pleaseConnectFirst'.tr));
      }

      if (!redisController.isConnected) {
        return Center(child: Text('redisDisconnected'.tr));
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
      header: PageHeader(title: Text('monitor'.tr)),
      content: _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final RedisController redisController = Get.find<RedisController>();

    return Obx(() {
      if (redisController.currentConnection == null) {
        return Center(child: Text('pleaseConnectFirst'.tr));
      }

      if (!redisController.isConnected) {
        return Center(child: Text('redisDisconnected'.tr));
      }

      return Center(child: Text('监控页面 - 开发中...'));
    });
  }
}
