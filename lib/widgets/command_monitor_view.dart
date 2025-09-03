import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import '../core/providers/providers.dart';
import '../core/services/command_monitor_service.dart';

class CommandMonitorView extends ConsumerStatefulWidget {
  const CommandMonitorView({super.key});

  @override
  ConsumerState<CommandMonitorView> createState() => _CommandMonitorViewState();
}

class _CommandMonitorViewState extends ConsumerState<CommandMonitorView> {
  late final CommandMonitorService _monitorService;
  List<Map<String, dynamic>> _commands = [];
  Map<String, dynamic> _stats = {};
  bool _isLoading = false;
  String _filterCommand = '';
  int _minDuration = 0;
  String _sortBy = 'time';
  bool _isAutoRefresh = false;
  int _refreshInterval = 5; // seconds

  @override
  void initState() {
    super.initState();
    _monitorService = CommandMonitorService(ref.read(redisServiceProvider));
    _loadCommandData();
  }

  Future<void> _loadCommandData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final commands = await _monitorService.getCommandHistory();
      final stats = await _monitorService.getCommandStats();
      
      setState(() {
        _commands = commands;
        _stats = stats;
      });
    } catch (e) {
      if (mounted) {
        displayInfoBar(context, builder: (context, close) {
          return InfoBar(
            title: const Text('错误'),
            content: Text('获取命令监控数据失败: $e'),
            severity: InfoBarSeverity.error,
          );
        });
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  List<Map<String, dynamic>> get _filteredCommands {
    var commands = List<Map<String, dynamic>>.from(_commands);
    
    // 应用过滤
    if (_filterCommand.isNotEmpty) {
      commands = commands.where((cmd) => 
        cmd['command'].toString().toLowerCase().contains(_filterCommand.toLowerCase()) ||
        cmd['arguments'].toString().toLowerCase().contains(_filterCommand.toLowerCase())
      ).toList();
    }
    
    commands = commands.where((cmd) => cmd['duration'] >= _minDuration).toList();
    
    // 应用排序
    if (_sortBy == 'time') {
      commands.sort((a, b) => b['timestamp'].compareTo(a['timestamp']));
    } else if (_sortBy == 'duration') {
      commands.sort((a, b) => b['duration'].compareTo(a['duration']));
    }
    
    return commands;
  }

  @override
  Widget build(BuildContext context) {
    final filteredCommands = _filteredCommands;
    
    return ScaffoldPage(
      header: PageHeader(
        title: const Text('命令监控'),
        commandBar: CommandBar(
          primaryItems: [
            CommandBarButton(
              icon: const Icon(FluentIcons.refresh),
              label: const Text('刷新'),
              onPressed: _isLoading ? null : _loadCommandData,
            ),
            CommandBarButton(
              icon: const Icon(FluentIcons.save),
              label: const Text('导出'),
              onPressed: () => _showExportDialog(),
            ),
          ],
        ),
      ),
      content: Column(
        children: [
          _buildFilterBar(),
          const SizedBox(height: 8),
          _buildStatistics(),
          const SizedBox(height: 8),
          _buildCommandStats(),
          const SizedBox(height: 8),
          Expanded(
            child: _isLoading
                ? const Center(child: ProgressRing())
                : _buildCommandList(filteredCommands),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.all(8),
      color: Colors.grey[10],
      child: Row(
        children: [
          Expanded(
            child: TextBox(
              placeholder: '过滤命令或参数...',
              onChanged: (value) {
                setState(() {
                  _filterCommand = value;
                });
              },
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 150,
            child: NumberBox(
              value: _minDuration,
              onChanged: (value) {
                setState(() {
                  _minDuration = value ?? 0;
                });
              },
              placeholder: '最小时间(ms)',
            ),
          ),
          const SizedBox(width: 8),
          ComboBox<String>(
            value: _sortBy,
            items: const [
              ComboBoxItem(value: 'time', child: Text('按时间排序')),
              ComboBoxItem(value: 'duration', child: Text('按执行时间排序')),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  _sortBy = value;
                });
              }
            },
          ),
          const SizedBox(width: 8),
          ToggleSwitch(
            checked: _isAutoRefresh,
            onChanged: (value) {
              setState(() {
                _isAutoRefresh = value;
              });
            },
            content: const Text('自动刷新'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatistics() {
    final summary = _monitorService.getCommandSummary(_filteredCommands);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            _buildStatItem('总命令数', summary['totalCommands'].toString()),
            _buildStatItem('平均时间', '${summary['avgDuration']} ms'),
            _buildStatItem('最长时间', '${summary['maxDuration']} ms'),
            _buildStatItem('最短执行', '${summary['minDuration']} ms'),
            _buildStatItem('过滤后命令', _filteredCommands.length.toString()),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Expanded(
      child: Column(
        children: [
          Text(label, style: TextStyle(color: Colors.grey[60])),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildCommandStats() {
    if (_stats.isEmpty) return const SizedBox();
    
    final commandCounts = _monitorService.getCommandSummary(_filteredCommands)['commandCounts'] as Map<String, int>;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('命令统计', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: commandCounts.entries.map((entry) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.blue),
                  ),
                  child: Text('${entry.key}: ${entry.value}'),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCommandList(List<Map<String, dynamic>> commands) {
    if (commands.isEmpty) {
      return const Center(
        child: Text('暂无命令记录'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: commands.length,
      itemBuilder: (context, index) {
        final cmd = commands[index];
        return _buildCommandItem(cmd);
      },
    );
  }

  Widget _buildCommandItem(Map<String, dynamic> cmd) {
    final timestamp = DateTime.fromMillisecondsSinceEpoch(cmd['timestamp']);
    final formattedTime = DateFormat('yyyy-MM-dd HH:mm:ss').format(timestamp);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getCommandColor(cmd['command']),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(cmd['command']),
                ),
                const SizedBox(width: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getDurationColor(cmd['duration']),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text('${cmd['duration']} ms'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              cmd['arguments'],
              style: const TextStyle(fontFamily: 'Courier New'),
            ),
            const SizedBox(height: 8),
            Text(
              formattedTime,
              style: TextStyle(color: Colors.grey[60], fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Color _getCommandColor(String command) {
    final cmd = command.toUpperCase();
    if (cmd.startsWith('GET')) return Colors.green.withOpacity(0.3);
    if (cmd.startsWith('SET')) return Colors.blue.withOpacity(0.3);
    if (cmd.startsWith('DEL')) return Colors.red.withOpacity(0.3);
    if (cmd.startsWith('H')) return Colors.orange.withOpacity(0.3);
    return Colors.grey.withOpacity(0.3);
  }

  Color _getDurationColor(int duration) {
    if (duration < 10) return Colors.green.withOpacity(0.3);
    if (duration < 50) return Colors.orange.withOpacity(0.3);
    return Colors.red.withOpacity(0.3);
  }

  void _showExportDialog() {
    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        title: const Text('导出命令记录'),
        content: SizedBox(
          width: 300,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Button(
                child: const Text('导出为JSON'),
                onPressed: () {
                  final json = _monitorService.exportToJson(_filteredCommands);
                  _downloadFile('commands.json', json);
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: 8),
              Button(
                child: const Text('导出为CSV'),
                onPressed: () {
                  final csv = _monitorService.exportToCsv(_filteredCommands);
                  _downloadFile('commands.csv', csv);
                  Navigator.pop(context);
                },
              ),
            ],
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

  void _downloadFile(String filename, String content) {
    // 在实际应用中实现文件下载逻辑
    final blob = Uri.dataFromString(
      content,
      mimeType: filename.endsWith('.json') ? 'application/json' : 'text/csv',
      encoding: utf8,
    );
    
    // 这里应该触发文件下载
    // 在桌面应用中，可以保存到本地文件
  }
}