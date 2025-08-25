import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/split_view.dart';
import '../widgets/key_tree_view.dart';
import '../widgets/console_view.dart';
import '../widgets/monitoring_view.dart';
import '../widgets/slow_log_view.dart';
import '../widgets/memory_analysis_view.dart';
import '../widgets/ttl_manager_view.dart';
import '../widgets/import_export_view.dart';
import '../widgets/batch_operation_view.dart';
import '../widgets/cli_console_view.dart';
import '../widgets/key_value_editor.dart';
import '../widgets/database_selector.dart';
import '../widgets/key_filter_view.dart';
import '../widgets/tab_bar.dart';
import '../pages/connections_page.dart';
import '../pages/settings_page.dart';
import '../widgets/feature_guide.dart';
import '../widgets/connection_editor.dart';
import '../models/redis_connection.dart';
import '../models/connection_config.dart';
import '../core/providers/providers.dart';
import '../core/localization/app_localizations.dart';

class MainLayout extends ConsumerWidget {
  const MainLayout({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const MainPage();
  }
}

class MainPage extends ConsumerStatefulWidget {
  const MainPage({super.key});

  @override
  ConsumerState<MainPage> createState() => _MainPageState();
}

class _MainPageState extends ConsumerState<MainPage> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final themeState = ref.watch(themeProvider);
    final connectionState = ref.watch(redisConnectionProvider);

    return FluentTheme(
      data: themeState.isDarkMode
          ? FluentThemeData.dark()
          : FluentThemeData.light(),
      child: NavigationView(
        pane: NavigationPane(
          selected: _currentIndex,
          onChanged: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          items: [
            PaneItem(
              icon: const Icon(FluentIcons.database),
              title: Text(AppLocalizations.of(context)!.redisManager),
              body: _buildRedisManager(),
            ),
            PaneItem(
              icon: const Icon(FluentIcons.help),
              title: const Text('功能指南'),
              body: const FeatureGuide(),
            ),
            PaneItem(
              icon: const Icon(FluentIcons.settings),
              title: Text(AppLocalizations.of(context)!.settings),
              body: const SettingsPage(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRedisManager() {
    final connectionState = ref.watch(redisConnectionProvider);

    print(
      '连接状态: isConnected=${connectionState.isConnected}, connections=${connectionState.connections.length}, keys=${connectionState.keys.length}',
    );

    // 如果没有连接，显示欢迎页面
    if (connectionState.connections.isEmpty) {
      print('显示欢迎页面');
      return _buildConnectionPrompt();
    }

    // 如果有连接但未连接，显示连接列表
    if (!connectionState.isConnected) {
      print('显示连接列表');
      return _buildConnectionsList();
    }

    // 如果已连接，显示主界面
    print('显示主界面');
    return Column(
      children: [
        _buildFeatureTabs(),
        Expanded(
          child: SplitView(
            left: _buildLeftPanel(),
            right: _buildRightPanel(),
            initialRatio: 0.25,
            minLeftWidth: 200,
            minRightWidth: 300,
          ),
        ),
      ],
    );
  }

  Widget _buildConnectionPrompt() {
    return ScaffoldPage(
      header: PageHeader(title: const Text('Redis Studio')),
      content: SingleChildScrollView(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 40),
              const Icon(FluentIcons.database, size: 96, color: Colors.grey),
              const SizedBox(height: 24),
              Text(
                '欢迎使用Redis Studio',
                style: FluentTheme.of(context).typography.titleLarge,
              ),
              const SizedBox(height: 16),
              Text(
                '请先连接到Redis服务器以开始使用',
                style: FluentTheme.of(context).typography.bodyLarge,
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: () {
                  // 切换到连接管理页面
                  setState(() {
                    _currentIndex = 0; // 确保在第一个标签页
                  });
                  // 显示连接对话框
                  _showConnectionDialog();
                },
                child: const Text('添加Redis连接'),
              ),
              const SizedBox(height: 24),
              _buildFeaturePreview(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeaturePreview() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.grey[10],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[30]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('主要功能', style: FluentTheme.of(context).typography.title),
          const SizedBox(height: 16),
          _buildFeatureItem(
            FluentIcons.folder_list,
            '键值浏览',
            '树形和列表视图浏览Redis键值',
          ),
          _buildFeatureItem(FluentIcons.code, '控制台', '执行Redis命令和脚本'),
          _buildFeatureItem(FluentIcons.chart, '性能监控', '实时监控Redis服务器状态'),
          _buildFeatureItem(FluentIcons.info, '内存分析', '分析Redis内存使用情况'),
          _buildFeatureItem(FluentIcons.timer, 'TTL管理', '管理键的过期时间'),
          _buildFeatureItem(FluentIcons.import, '导入导出', '批量导入导出数据'),
          _buildFeatureItem(FluentIcons.edit, '批量操作', '批量处理Redis键值'),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[80]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                Text(
                  description,
                  style: TextStyle(fontSize: 12, color: Colors.grey[80]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureTabs() {
    final connectionState = ref.watch(redisConnectionProvider);

    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: Colors.grey[20],
        border: Border(bottom: BorderSide(color: Colors.grey[30]!)),
      ),
      child: Row(
        children: [
          const SizedBox(width: 16),
          Text(
            '功能面板',
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: Colors.grey[130],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(child: TabBar()),
          const SizedBox(width: 16),
          // 添加帮助按钮
          IconButton(
            icon: const Icon(FluentIcons.help),
            onPressed: _showHelpDialog,
          ),
        ],
      ),
    );
  }

  Widget _buildLeftPanel() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.grey[10],
            border: Border(bottom: BorderSide(color: Colors.grey[30]!)),
          ),
          child: Row(
            children: [
              const Icon(FluentIcons.folder_list, size: 16),
              const SizedBox(width: 8),
              Text('键值浏览', style: const TextStyle(fontWeight: FontWeight.w500)),
              const Spacer(),
              IconButton(
                icon: const Icon(FluentIcons.help, size: 14),
                onPressed: _showKeyViewHelp,
              ),
            ],
          ),
        ),
        const DatabaseSelector(),
        const KeyFilterView(),
        Expanded(child: const KeyTreeView()),
      ],
    );
  }

  Widget _buildRightPanel() {
    final connectionState = ref.watch(redisConnectionProvider);

    switch (connectionState.selectedTab) {
      case 'console':
        return _buildTabContent('控制台', FluentIcons.code, const ConsoleView());
      case 'monitor':
        return _buildTabContent(
          '性能监控',
          FluentIcons.chart,
          const MonitoringView(),
        );
      case 'slowlog':
        return _buildTabContent(
          '慢查询日志',
          FluentIcons.timer,
          const SlowLogView(),
        );
      case 'memory':
        return _buildTabContent(
          '内存分析',
          FluentIcons.info,
          const MemoryAnalysisView(),
        );
      case 'ttl':
        return _buildTabContent(
          'TTL管理',
          FluentIcons.timer,
          const TTLManagerView(),
        );
      case 'importexport':
        return _buildTabContent(
          '导入导出',
          FluentIcons.import,
          const ImportExportView(),
        );
      case 'batchops':
        return _buildTabContent(
          '批量操作',
          FluentIcons.edit,
          const BatchOperationView(),
        );
      case 'cli':
        return _buildTabContent(
          'CLI控制台',
          FluentIcons.command_prompt,
          const CLIConsoleView(),
        );
      default:
        final selectedKey = connectionState.selectedKey;
        if (selectedKey != null) {
          return _buildTabContent(
            '键值编辑',
            FluentIcons.edit,
            KeyValueEditor(redisKey: selectedKey),
          );
        }
        return _buildWelcomePanel();
    }
  }

  Widget _buildTabContent(String title, IconData icon, Widget content) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.grey[10],
            border: Border(bottom: BorderSide(color: Colors.grey[30]!)),
          ),
          child: Row(
            children: [
              Icon(icon, size: 16),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
            ],
          ),
        ),
        Expanded(child: content),
      ],
    );
  }

  Widget _buildWelcomePanel() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(FluentIcons.select_all, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text('选择一个键来查看和编辑', style: FluentTheme.of(context).typography.title),
          const SizedBox(height: 8),
          Text(
            '在左侧面板中选择一个Redis键，或使用控制台执行命令',
            style: TextStyle(color: Colors.grey[80]),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        title: const Text('Redis Studio 帮助'),
        content: SizedBox(
          width: 500,
          height: 400,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHelpSection('控制台', '执行Redis命令和脚本'),
                _buildHelpSection('性能监控', '实时监控Redis服务器状态和性能指标'),
                _buildHelpSection('慢查询日志', '查看和分析Redis慢查询日志'),
                _buildHelpSection('内存分析', '分析Redis内存使用情况和优化建议'),
                _buildHelpSection('TTL管理', '管理键的过期时间和批量设置TTL'),
                _buildHelpSection('导入导出', '批量导入导出Redis数据'),
                _buildHelpSection('批量操作', '批量处理Redis键值，支持删除、重命名等操作'),
                _buildHelpSection('CLI控制台', '高级命令行界面，支持复杂命令'),
              ],
            ),
          ),
        ),
        actions: [
          Button(
            child: const Text('确定'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildHelpSection(String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(
            description,
            style: TextStyle(fontSize: 14, color: Colors.grey[80]),
          ),
        ],
      ),
    );
  }

  void _showKeyViewHelp() {
    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        title: const Text('键值浏览帮助'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('• 使用搜索框过滤键值'),
            Text('• 切换树形/列表视图模式'),
            Text('• 点击键名查看和编辑值'),
            Text('• 右键菜单提供更多操作'),
            Text('• 支持批量选择和操作'),
          ],
        ),
        actions: [
          Button(
            child: const Text('确定'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  void _showConnectionDialog() {
    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        title: const Text('新建连接'),
        content: SizedBox(
          width: 600,
          height: 500,
          child: ConnectionEditor(
            config: null,
            onSave: (newConfig) {
              ref
                  .read(redisConnectionProvider.notifier)
                  .addConnectionFromConfig(newConfig);
              Navigator.of(context).pop();
            },
          ),
        ),
        actions: [
          Button(
            child: const Text('取消'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectionsList() {
    final connectionState = ref.watch(redisConnectionProvider);

    return ScaffoldPage(
      header: PageHeader(
        title: const Text('Redis连接管理'),
        commandBar: CommandBar(
          primaryItems: [
            CommandBarButton(
              icon: const Icon(FluentIcons.add),
              label: const Text('添加连接'),
              onPressed: _showConnectionDialog,
            ),
          ],
        ),
      ),
      content: Column(
        children: [
          // 连接状态指示器
          if (connectionState.isConnected &&
              connectionState.currentConnection != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.green.lightest,
                border: Border.all(color: Colors.green.light),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                children: [
                  Icon(FluentIcons.accept, color: Colors.green),
                  const SizedBox(width: 8),
                  Text(
                    '已连接到: ${connectionState.currentConnection!.name}',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  const Spacer(),
                  Button(
                    onPressed: () =>
                        ref.read(redisConnectionProvider.notifier).disconnect(),
                    child: const Text('断开连接'),
                  ),
                ],
              ),
            ),

          // 连接列表
          Expanded(
            child: ListView.builder(
              itemCount: connectionState.connections.length,
              itemBuilder: (context, index) {
                final connection = connectionState.connections[index];
                final isCurrentConnection =
                    connectionState.isConnected &&
                    connectionState.currentConnection?.id == connection.id;

                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Row(
                      children: [
                        Text(connection.name),
                        if (isCurrentConnection) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green.lightest,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '已连接',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.green.darkest,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    subtitle: Text('${connection.host}:${connection.port}'),
                    leading: Icon(
                      isCurrentConnection
                          ? FluentIcons.plug_connected
                          : FluentIcons.plug_disconnected,
                      color: isCurrentConnection ? Colors.green : Colors.grey,
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!isCurrentConnection)
                          Button(
                            onPressed: () {
                              print('点击连接按钮: ${connection.name}');
                              _connectToRedis(connection);
                            },
                            child: const Text('连接'),
                          ),
                        IconButton(
                          icon: const Icon(FluentIcons.edit),
                          onPressed: () =>
                              _showEditConnectionDialog(connection),
                        ),
                        IconButton(
                          icon: const Icon(FluentIcons.delete),
                          onPressed: () => _showDeleteConfirmation(connection),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _connectToRedis(RedisConnection connection) async {
    print(
      '尝试连接到Redis: ${connection.name} (${connection.host}:${connection.port})',
    );
    try {
      await ref.read(redisConnectionProvider.notifier).connect(connection);
      print('连接成功！');

      // 显示连接成功提示
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => ContentDialog(
            title: const Text('连接成功'),
            content: Text('已成功连接到 ${connection.name}'),
            actions: [
              Button(
                child: const Text('确定'),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      print('连接失败: $e');
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => ContentDialog(
            title: const Text('连接失败'),
            content: Text('无法连接到Redis: $e'),
            actions: [
              Button(
                child: const Text('确定'),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      }
    }
  }

  void _showEditConnectionDialog(RedisConnection connection) {
    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        title: const Text('编辑连接'),
        content: SizedBox(
          width: 600,
          height: 500,
          child: ConnectionEditor(
            config: ConnectionConfig(
              id: connection.id,
              name: connection.name,
              host: connection.host,
              port: connection.port,
              password: connection.password,
              database: connection.db,
            ),
            onSave: (newConfig) {
              ref
                  .read(redisConnectionProvider.notifier)
                  .updateConnection(connection.id, newConfig);
              Navigator.of(context).pop();
            },
          ),
        ),
        actions: [
          Button(
            child: const Text('取消'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(RedisConnection connection) {
    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        title: const Text('删除连接'),
        content: Text('确定要删除连接 "${connection.name}" 吗？'),
        actions: [
          Button(
            child: const Text('取消'),
            onPressed: () => Navigator.pop(context),
          ),
          Button(
            child: const Text('删除'),
            onPressed: () {
              ref
                  .read(redisConnectionProvider.notifier)
                  .removeConnection(connection);
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}
