import 'package:fluent_ui/fluent_ui.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const RedisStudioApp());
}

class RedisStudioApp extends StatelessWidget {
  const RedisStudioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return FluentApp(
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
  }
}

class MainWindow extends StatefulWidget {
  const MainWindow({super.key});

  @override
  State<MainWindow> createState() => _MainWindowState();
}

class _MainWindowState extends State<MainWindow> {
  int _selectedIndex = 0;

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
                // TODO: Open settings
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
            title: const Text('连接'),
            body: const ConnectionsPage(),
          ),
          PaneItem(
            icon: const Icon(FluentIcons.list),
            title: const Text('键值'),
            body: const KeysPage(),
          ),
          PaneItem(
            icon: const Icon(FluentIcons.command_prompt),
            title: const Text('命令行'),
            body: const CliPage(),
          ),
          PaneItem(
            icon: const Icon(FluentIcons.chart),
            title: const Text('监控'),
            body: const MonitorPage(),
          ),
        ],
        footerItems: [
          PaneItem(
            icon: const Icon(FluentIcons.settings),
            title: const Text('设置'),
            body: const Center(child: Text('设置页面 - 开发中...')),
          ),
        ],
      ),
    );
  }
}

// Connection management page
class ConnectionsPage extends StatelessWidget {
  const ConnectionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ScaffoldPage(
      header: PageHeader(
        title: const Text('Redis 连接管理'),
        commandBar: CommandBar(
          primaryItems: [
            CommandBarButton(
              onPressed: () {
                // TODO: Add new connection
              },
              icon: const Icon(FluentIcons.add),
              label: const Text('新建连接'),
            ),
          ],
        ),
      ),
      content: const Center(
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
      ),
    );
  }
}

// Key management page
class KeysPage extends StatelessWidget {
  const KeysPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ScaffoldPage(
      header: PageHeader(
        title: const Text('Redis 键值管理'),
        commandBar: CommandBar(
          primaryItems: [
            CommandBarButton(
              onPressed: () {
                // TODO: Refresh keys
              },
              icon: const Icon(FluentIcons.refresh),
              label: const Text('刷新'),
            ),
          ],
        ),
      ),
      content: const Center(child: Text('键值管理页面 - 开发中...')),
    );
  }
}

// Command line page
class CliPage extends StatelessWidget {
  const CliPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ScaffoldPage(
      header: PageHeader(title: const Text('Redis 命令行')),
      content: const Center(child: Text('命令行页面 - 开发中...')),
    );
  }
}

// Monitoring page
class MonitorPage extends StatelessWidget {
  const MonitorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ScaffoldPage(
      header: PageHeader(title: const Text('Redis 监控')),
      content: const Center(child: Text('监控页面 - 开发中...')),
    );
  }
}
