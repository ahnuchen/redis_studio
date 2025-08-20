import 'package:flutter/material.dart';
import 'package:fluent_ui/fluent_ui.dart';
import 'package:get/get.dart';
import 'package:window_manager/window_manager.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'app/app.dart';
import 'features/connections/widgets/connection_dialog.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 初始化窗口管理器
  await windowManager.ensureInitialized();
  
  // 设置窗口属性
  WindowOptions windowOptions = const WindowOptions(
    size: Size(1200, 800),
    center: true,
    backgroundColor: Colors.transparent,
    skipTaskbar: false,
    titleBarStyle: TitleBarStyle.hidden,
  );
  
  windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
  });

  // 初始化应用配置
  AppConfig.init();
  
  runApp(const RedisStudioApp());
}

class RedisStudioApp extends StatelessWidget {
  const RedisStudioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(1200, 800),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return GetMaterialApp(
          title: 'Redis Studio',
          debugShowCheckedModeBanner: false,
          theme: FluentThemeData(
            brightness: Brightness.light,
            accentColor: Colors.blue,
          ),
          darkTheme: FluentThemeData(
            brightness: Brightness.dark,
            accentColor: Colors.blue,
          ),
          home: const MainWindow(),
        );
      },
    );
  }
}

class MainWindow extends StatefulWidget {
  const MainWindow({super.key});

  @override
  State<MainWindow> createState() => _MainWindowState();
}

class _MainWindowState extends State<MainWindow> {
  double sidebarWidth = 280.0;
  bool isDragging = false;

  @override
  Widget build(BuildContext context) {
    return NavigationView(
      appBar: NavigationAppBar(
        title: const Text('Redis Studio'),
        actions: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            IconButton(
              icon: const Icon(FluentIcons.settings),
              onPressed: () {
                // TODO: 打开设置
              },
            ),
            IconButton(
              icon: const Icon(FluentIcons.help),
              onPressed: () {
                // TODO: 打开帮助
              },
            ),
          ],
        ),
      ),
      pane: NavigationPane(
        selected: 0,
        onChanged: (index) {
          // TODO: 处理导航切换
        },
        items: [
          PaneItem(
            icon: const Icon(FluentIcons.database),
            title: const Text('连接'),
          ),
          PaneItem(
            icon: const Icon(FluentIcons.key),
            title: const Text('键值'),
          ),
          PaneItem(
            icon: const Icon(FluentIcons.command_prompt),
            title: const Text('命令行'),
          ),
          PaneItem(
            icon: const Icon(FluentIcons.analytics),
            title: const Text('监控'),
          ),
        ],
        footerItems: [
          PaneItem(
            icon: const Icon(FluentIcons.settings),
            title: const Text('设置'),
          ),
        ],
      ),
      content: NavigationBody(
        index: 0,
        children: [
          // 连接管理页面
          const ConnectionsPage(),
          // 键值管理页面
          const KeysPage(),
          // 命令行页面
          const CliPage(),
          // 监控页面
          const MonitorPage(),
        ],
      ),
    );
  }
}

// 连接管理页面
class ConnectionsPage extends StatelessWidget {
  const ConnectionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ConnectionController>();
    
    return ScaffoldPage(
      header: PageHeader(
        title: const Text('Redis 连接管理'),
        commandBar: CommandBar(
          primaryActions: [
            Button(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => const ConnectionDialog(),
                );
              },
              child: const Text('新建连接'),
            ),
          ],
        ),
      ),
      content: Obx(() {
        if (controller.connections.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  FluentIcons.database,
                  size: 64,
                  color: Colors.grey,
                ),
                SizedBox(height: 16),
                Text(
                  '暂无连接',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  '点击"新建连接"添加Redis连接',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.connections.length,
          itemBuilder: (context, index) {
            final connection = controller.connections[index];
            final isConnected = controller.isConnected(connection);
            
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Icon(
                  isConnected ? FluentIcons.database : FluentIcons.database_outline,
                  color: isConnected ? Colors.green : Colors.grey,
                ),
                title: Text(connection.name),
                subtitle: Text('${connection.host}:${connection.port}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isConnected)
                      const Icon(
                        FluentIcons.check_mark,
                        color: Colors.green,
                        size: 16,
                      ),
                    const SizedBox(width: 8),
                    PopupMenuButton<String>(
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'connect',
                          child: Row(
                            children: [
                              Icon(
                                isConnected ? FluentIcons.disconnect : FluentIcons.connect,
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              Text(isConnected ? '断开连接' : '连接'),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              const Icon(FluentIcons.edit, size: 16),
                              const SizedBox(width: 8),
                              const Text('编辑'),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              const Icon(FluentIcons.delete, size: 16),
                              const SizedBox(width: 8),
                              const Text('删除'),
                            ],
                          ),
                        ),
                      ],
                      onSelected: (value) async {
                        switch (value) {
                          case 'connect':
                            if (isConnected) {
                              await controller.disconnect();
                            } else {
                              await controller.connectTo(connection);
                            }
                            break;
                          case 'edit':
                            showDialog(
                              context: context,
                              builder: (context) => ConnectionDialog(connection: connection),
                            );
                            break;
                          case 'delete':
                            await controller.deleteConnection(connection.id);
                            break;
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }),
    );
  }
}

// 键值管理页面
class KeysPage extends StatelessWidget {
  const KeysPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ScaffoldPage(
      header: PageHeader(
        title: const Text('Redis 键值管理'),
        commandBar: CommandBar(
          primaryActions: [
            Button(
              onPressed: () {
                // TODO: 刷新键值
              },
              child: const Text('刷新'),
            ),
          ],
        ),
      ),
      content: const Center(
        child: Text('键值管理页面 - 开发中...'),
      ),
    );
  }
}

// 命令行页面
class CliPage extends StatelessWidget {
  const CliPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ScaffoldPage(
      header: PageHeader(
        title: const Text('Redis 命令行'),
      ),
      content: const Center(
        child: Text('命令行页面 - 开发中...'),
      ),
    );
  }
}

// 监控页面
class MonitorPage extends StatelessWidget {
  const MonitorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ScaffoldPage(
      header: PageHeader(
        title: const Text('Redis 监控'),
      ),
      content: const Center(
        child: Text('监控页面 - 开发中...'),
      ),
    );
  }
}
