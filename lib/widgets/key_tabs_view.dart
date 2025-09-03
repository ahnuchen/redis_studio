import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers/providers.dart';
import '../models/redis_key.dart';
import 'key_value_editor.dart';
import 'key_list_editor.dart';
import 'console_view.dart';
import 'monitoring_view.dart';
import 'slow_log_view.dart';
import 'memory_analysis_view.dart';
import 'ttl_manager_view.dart';
import 'import_export_view.dart';
import 'batch_operation_view.dart';
import 'cli_console_view.dart';
import 'command_monitor_view.dart';
import 'server_status_panel.dart';
import 'key_size_visualization_panel.dart';
import 'command_log_panel.dart';

class KeyTabsView extends ConsumerStatefulWidget {
  const KeyTabsView({super.key});

  @override
  ConsumerState<KeyTabsView> createState() => _KeyTabsViewState();
}

class _KeyTabsViewState extends ConsumerState<KeyTabsView> {
  @override
  Widget build(BuildContext context) {
    final connectionState = ref.watch(redisConnectionProvider);
    
    // 构建所有标签页
    final List<Tab> tabs = [];
    
    // 添加功能标签页
    tabs.addAll(_buildFeatureTabs());
    
    // 添加打开的 key 标签页
    tabs.addAll(_buildKeyTabs(connectionState.openTabs));
    
    // 如果没有标签页，显示欢迎页面
    if (tabs.isEmpty) {
      return _buildWelcomePanel();
    }
    
    // 计算当前选中的标签页索引
    int currentIndex = _getCurrentTabIndex(connectionState);
    
    return TabView(
      currentIndex: currentIndex,
      onChanged: (index) {
        _onTabChanged(index, tabs);
      },
      tabs: tabs,
    );
  }
  
  List<Tab> _buildFeatureTabs() {
    return [
      Tab(
        text: const Text('键值列表'),
        icon: const Icon(FluentIcons.folder_list),
        body: const KeyListEditor(),
      ),
      Tab(
        text: const Text('控制台'),
        icon: const Icon(FluentIcons.code),
        body: const ConsoleView(),
      ),
      Tab(
        text: const Text('性能监控'),
        icon: const Icon(FluentIcons.chart),
        body: const MonitoringView(),
      ),
      Tab(
        text: const Text('慢查询日志'),
        icon: const Icon(FluentIcons.timer),
        body: const SlowLogView(),
      ),
      Tab(
        text: const Text('命令监控'),
        icon: const Icon(FluentIcons.trackers),
        body: const CommandMonitorView(),
      ),
      Tab(
        text: const Text('服务器状态'),
        icon: const Icon(FluentIcons.server),
        body: const ServerStatusPanel(),
      ),
      Tab(
        text: const Text('键大小分析'),
        icon: const Icon(FluentIcons.pie_chart),
        body: const KeySizeVisualizationPanel(),
      ),
      Tab(
        text: const Text('命令日志'),
        icon: const Icon(FluentIcons.text_document),
        body: const CommandLogPanel(),
      ),
      Tab(
        text: const Text('内存分析'),
        icon: const Icon(FluentIcons.info),
        body: const MemoryAnalysisView(),
      ),
      Tab(
        text: const Text('TTL管理'),
        icon: const Icon(FluentIcons.timer),
        body: const TTLManagerView(),
      ),
      Tab(
        text: const Text('导入导出'),
        icon: const Icon(FluentIcons.import),
        body: const ImportExportView(),
      ),
      Tab(
        text: const Text('批量操作'),
        icon: const Icon(FluentIcons.edit),
        body: const BatchOperationView(),
      ),
      Tab(
        text: const Text('CLI控制台'),
        icon: const Icon(FluentIcons.command_prompt),
        body: const CLIConsoleView(),
      ),
    ];
  }
  
  List<Tab> _buildKeyTabs(List<RedisKey> openTabs) {
    return openTabs.map((key) {
      return Tab(
        text: Text(key.key),
        icon: const Icon(FluentIcons.database),
        body: KeyValueEditor(redisKey: key),
        closeIcon: const Icon(FluentIcons.chrome_close),
        onClosed: () {
          ref.read(redisConnectionProvider.notifier).closeTab(key.key);
        },
      );
    }).toList();
  }
  
  int _getCurrentTabIndex(RedisConnectionState connectionState) {
    final featureTabsCount = 11; // 功能标签页数量
    
    // 如果是功能标签页
    switch (connectionState.selectedTab) {
      case 'console':
        return 0;
      case 'monitor':
        return 1;
      case 'slowlog':
        return 2;
      case 'commandmonitor':
        return 3;
      case 'serverstatus':
        return 4;
      case 'keysizeviz':
        return 5;
      case 'commandlog':
        return 6;
      case 'memory':
        return 7;
      case 'ttl':
        return 8;
      case 'importexport':
        return 9;
      case 'batchops':
        return 10;
      case 'cli':
        return 11;
      default:
        // 如果是 key 标签页
        if (connectionState.selectedKey != null) {
          final keyIndex = connectionState.openTabs
              .indexWhere((k) => k.key == connectionState.selectedKey!.key);
          if (keyIndex != -1) {
            return featureTabsCount + keyIndex;
          }
        }
        return 0; // 默认返回控制台
    }
  }
  
  void _onTabChanged(int index, List<Tab> tabs) {
    final featureTabsCount = 11;
    
    if (index < featureTabsCount) {
      // 功能标签页
      final tabNames = ['console', 'monitor', 'slowlog', 'commandmonitor', 'serverstatus', 'keysizeviz', 'commandlog', 'memory', 'ttl', 'importexport', 'batchops', 'cli'];
      ref.read(redisConnectionProvider.notifier).selectTab(tabNames[index]);
    } else {
      // key 标签页
      final keyIndex = index - featureTabsCount;
      final openTabs = ref.read(redisConnectionProvider).openTabs;
      if (keyIndex < openTabs.length) {
        ref.read(redisConnectionProvider.notifier).selectKey(openTabs[keyIndex]);
      }
    }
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
}
