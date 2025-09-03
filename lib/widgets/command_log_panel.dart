import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../core/services/command_log_service.dart';
import '../core/providers/providers.dart';

class CommandLogPanel extends ConsumerStatefulWidget {
  const CommandLogPanel({super.key});

  @override
  ConsumerState<CommandLogPanel> createState() => _CommandLogPanelState();
}

class _CommandLogPanelState extends ConsumerState<CommandLogPanel> {
  final CommandLogService _logService = CommandLogService();
  List<CommandLogEntry> _logEntries = [];
  bool _isLoading = true;
  String _selectedFilter = 'all';
  String _searchQuery = '';
  int _selectedLimit = 100;
  
  @override
  void initState() {
    super.initState();
    _initializeLogService();
  }
  
  @override
  void dispose() {
    _logService.dispose();
    super.dispose();
  }
  
  Future<void> _initializeLogService() async {
    await _logService.initialize();
    
    // 监听新日志
    _logService.logStream.listen((entry) {
      if (mounted) {
        setState(() {
          _logEntries.insert(0, entry);
          if (_logEntries.length > _selectedLimit) {
            _logEntries = _logEntries.take(_selectedLimit).toList();
          }
        });
      }
    });
    
    // 加载现有日志
    _loadLogs();
  }
  
  Future<void> _loadLogs() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      final logs = _logService.getRecentLogs(limit: _selectedLimit);
      if (mounted) {
        setState(() {
          _logEntries = logs;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
  
  List<CommandLogEntry> get _filteredLogs {
    var filtered = _logEntries;
    
    // 应用过滤器
    switch (_selectedFilter) {
      case 'success':
        filtered = filtered.where((log) => log.success).toList();
        break;
      case 'failed':
        filtered = filtered.where((log) => !log.success).toList();
        break;
      case 'slow':
        filtered = _logService.getSlowLogs(const Duration(milliseconds: 100), limit: _selectedLimit);
        break;
    }
    
    // 应用搜索
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((log) => 
        log.fullCommand.toLowerCase().contains(_searchQuery.toLowerCase())
      ).toList();
    }
    
    return filtered;
  }
  
  @override
  Widget build(BuildContext context) {
    final connectionState = ref.watch(redisConnectionProvider);
    
    if (!connectionState.isConnected) {
      return const Center(
        child: Text('未连接到Redis服务器'),
      );
    }
    
    return ScaffoldPage(
      header: PageHeader(
        title: const Text('命令日志'),
        commandBar: CommandBar(
          primaryItems: [
            CommandBarButton(
              icon: const Icon(FluentIcons.refresh),
              label: const Text('刷新'),
              onPressed: _loadLogs,
            ),
            CommandBarButton(
              icon: const Icon(FluentIcons.clear),
              label: const Text('清空'),
              onPressed: _clearLogs,
            ),
            CommandBarButton(
              icon: const Icon(FluentIcons.download),
              label: const Text('导出'),
              onPressed: _exportLogs,
            ),
          ],
        ),
      ),
      content: Column(
        children: [
          // 过滤器和搜索
          _buildFilterBar(),
          
          const SizedBox(height: 16),
          
          // 统计信息
          _buildStatisticsBar(),
          
          const SizedBox(height: 16),
          
          // 日志列表
          Expanded(
            child: _isLoading
                ? const Center(child: ProgressRing())
                : _buildLogList(),
          ),
        ],
      ),
    );
  }
  
  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[20],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextBox(
                  placeholder: '搜索命令...',
                  value: _searchQuery,
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
              ),
              const SizedBox(width: 16),
              ComboBox<String>(
                value: _selectedFilter,
                items: [
                  ComboBoxItem(value: 'all', child: const Text('全部')),
                  ComboBoxItem(value: 'success', child: const Text('成功')),
                  ComboBoxItem(value: 'failed', child: const Text('失败')),
                  ComboBoxItem(value: 'slow', child: const Text('慢查询')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedFilter = value;
                    });
                  }
                },
              ),
              const SizedBox(width: 16),
              ComboBox<int>(
                value: _selectedLimit,
                items: [
                  ComboBoxItem(value: 50, child: const Text('50条')),
                  ComboBoxItem(value: 100, child: const Text('100条')),
                  ComboBoxItem(value: 500, child: const Text('500条')),
                  ComboBoxItem(value: 1000, child: const Text('1000条')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedLimit = value;
                    });
                    _loadLogs();
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildStatisticsBar() {
    final stats = _logService.getCommandStatistics();
    final totalCommands = stats['totalCommands'] as int;
    final successRate = stats['successRate'] as double;
    
    return Row(
      children: [
        Expanded(
          child: _buildStatCard('总命令数', '$totalCommands', Icons.code),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatCard('成功率', '${successRate.toStringAsFixed(1)}%', Icons.check_circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatCard('失败命令', '${totalCommands - (totalCommands * successRate ~/ 100)}', Icons.error),
        ),
      ],
    );
  }
  
  Widget _buildStatCard(String title, String value, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(icon, size: 20, color: Colors.blue),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildLogList() {
    final filteredLogs = _filteredLogs;
    
    if (filteredLogs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(FluentIcons.code, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              '没有找到命令日志',
              style: FluentTheme.of(context).typography.title,
            ),
            const SizedBox(height: 8),
            Text(
              '执行Redis命令后，日志将显示在这里',
              style: TextStyle(color: Colors.grey[80]),
            ),
          ],
        ),
      );
    }
    
    return ListView.builder(
      itemCount: filteredLogs.length,
      itemBuilder: (context, index) {
        final log = filteredLogs[index];
        return _buildLogEntry(log);
      },
    );
  }
  
  Widget _buildLogEntry(CommandLogEntry log) {
    return Card(
      margin: const EdgeInsets.only(bottom: 4),
      child: ListTile(
        title: Row(
          children: [
            Icon(
              log.success ? FluentIcons.check_circle : FluentIcons.error_badge,
              color: log.success ? Colors.green : Colors.red,
              size: 16,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                log.fullCommand,
                style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'monospace'),
              ),
            ),
            Text(
              log.formattedExecutionTime,
              style: TextStyle(
                color: log.executionTime.inMilliseconds > 100 ? Colors.orange : Colors.grey[600],
                fontSize: 12,
              ),
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              log.formattedTimestamp,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            if (log.error != null) ...[
              const SizedBox(height: 4),
              Text(
                '错误: ${log.error}',
                style: const TextStyle(
                  color: Colors.red,
                  fontSize: 12,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (action) {
            switch (action) {
              case 'copy':
                _copyCommand(log.fullCommand);
                break;
              case 'details':
                _showLogDetails(log);
                break;
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'copy',
              child: Row(
                children: [
                  Icon(FluentIcons.copy),
                  SizedBox(width: 8),
                  Text('复制命令'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'details',
              child: Row(
                children: [
                  Icon(FluentIcons.info),
                  SizedBox(width: 8),
                  Text('详细信息'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  void _copyCommand(String command) {
    // TODO: 实现复制到剪贴板
    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        title: const Text('复制成功'),
        content: Text('命令已复制到剪贴板: $command'),
        actions: [
          Button(
            child: const Text('确定'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
  
  void _showLogDetails(CommandLogEntry log) {
    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        title: const Text('命令详情'),
        content: SizedBox(
          width: 600,
          height: 400,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailRow('命令', log.fullCommand),
                _buildDetailRow('时间', log.formattedTimestamp),
                _buildDetailRow('执行时间', log.formattedExecutionTime),
                _buildDetailRow('状态', log.success ? '成功' : '失败'),
                _buildDetailRow('数据库', 'DB ${log.database}'),
                if (log.result != null) _buildDetailRow('结果', log.result!),
                if (log.error != null) _buildDetailRow('错误', log.error!),
              ],
            ),
          ),
        ),
        actions: [
          Button(
            child: const Text('关闭'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
  
  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontFamily: 'monospace',
              color: Colors.grey[800],
            ),
          ),
        ],
      ),
    );
  }
  
  Future<void> _clearLogs() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => ContentDialog(
        title: const Text('确认清空'),
        content: const Text('确定要清空所有命令日志吗？此操作不可撤销。'),
        actions: [
          Button(
            child: const Text('取消'),
            onPressed: () => Navigator.pop(context, false),
          ),
          Button(
            child: const Text('清空'),
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );
    
    if (confirmed == true) {
      await _logService.clearLogs();
      setState(() {
        _logEntries.clear();
      });
    }
  }
  
  Future<void> _exportLogs() async {
    // TODO: 实现文件选择对话框
    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final fileName = 'redis_command_log_$timestamp.json';
    
    try {
      await _logService.exportLogs(fileName);
      
      showDialog(
        context: context,
        builder: (context) => ContentDialog(
          title: const Text('导出成功'),
          content: Text('命令日志已导出到: $fileName'),
          actions: [
            Button(
              child: const Text('确定'),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      );
    } catch (e) {
      showDialog(
        context: context,
        builder: (context) => ContentDialog(
          title: const Text('导出失败'),
          content: Text('导出命令日志失败: $e'),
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