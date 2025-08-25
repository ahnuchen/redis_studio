import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../core/providers/providers.dart';
import '../core/services/slow_log_service.dart';
import 'dart:convert';

class SlowLogView extends ConsumerStatefulWidget {
  const SlowLogView({super.key});

  @override
  ConsumerState<SlowLogView> createState() => _SlowLogViewState();
}

class _SlowLogViewState extends ConsumerState<SlowLogView> {
  late final SlowLogService _slowLogService;
  List<Map<String, dynamic>> _slowLogs = [];
  bool _isLoading = false;
  String _sortBy = 'time';
  String _filterCommand = '';
  int _minDuration = 0;

  @override
  void initState() {
    super.initState();
    _slowLogService = SlowLogService(ref.read(redisServiceProvider));
    _loadSlowLogs();
  }

  Future<void> _loadSlowLogs() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final logs = await _slowLogService.getSlowLogs();
      setState(() {
        _slowLogs = logs;
      });
    } catch (e) {
      // 显示错误信息
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  List<Map<String, dynamic>> get _filteredLogs {
    var logs = List<Map<String, dynamic>>.from(_slowLogs);
    
    // 应用过滤
    if (_filterCommand.isNotEmpty) {
      logs = logs.where((log) => 
        log['command'].toString().toLowerCase().contains(_filterCommand.toLowerCase())
      ).toList();
    }
    
    logs = logs.where((log) => log['duration'] >= _minDuration).toList();
    
    // 应用排序
    if (_sortBy == 'time') {
      logs.sort((a, b) => b['timestamp'].compareTo(a['timestamp']));
    } else if (_sortBy == 'duration') {
      logs.sort((a, b) => b['duration'].compareTo(a['duration']));
    }
    
    return logs;
  }

  @override
  Widget build(BuildContext context) {
    final filteredLogs = _filteredLogs;
    
    return ScaffoldPage(
      header: PageHeader(
        title: const Text('慢查询日志'),
        commandBar: CommandBar(
          primaryItems: [
            CommandBarButton(
              icon: const Icon(FluentIcons.refresh),
              label: const Text('刷新'),
              onPressed: _isLoading ? null : _loadSlowLogs,
            ),
            CommandBarButton(
              icon: const Icon(FluentIcons.delete),
              label: const Text('清空'),
              onPressed: _showClearDialog,
            ),
            CommandBarButton(
              icon: const Icon(FluentIcons.save),
              label: const Text('导出'),
              onPressed: _showExportDialog,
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
          Expanded(
            child: _isLoading
                ? const Center(child: ProgressRing())
                : _buildLogList(filteredLogs),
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
              placeholder: '过滤命令...',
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
        ],
      ),
    );
  }

  Widget _buildStatistics() {
    if (_slowLogs.isEmpty) return const SizedBox();
    
    final durations = _slowLogs.map((l) => l['duration'] as int).toList();
    final avgDuration = durations.reduce((a, b) => a + b) ~/ durations.length;
    final maxDuration = durations.reduce((a, b) => a > b ? a : b);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            _buildStatItem('总记录数', _slowLogs.length.toString()),
            _buildStatItem('平均时间', '$avgDuration ms'),
            _buildStatItem('最长时间', '$maxDuration ms'),
            _buildStatItem('过滤后记录', _filteredLogs.length.toString()),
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

  Widget _buildLogList(List<Map<String, dynamic>> logs) {
    if (logs.isEmpty) {
      return const Center(
        child: Text('暂无慢查询日志'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: logs.length,
      itemBuilder: (context, index) {
        final log = logs[index];
        return _buildLogItem(log);
      },
    );
  }

  Widget _buildLogItem(Map<String, dynamic> log) {
    final timestamp = DateTime.fromMillisecondsSinceEpoch(log['timestamp'] * 1000);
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
                Expanded(
                  child: Text(
                    log['command'],
                    style: const TextStyle(fontFamily: 'Courier New'),
                  ),
                ),
                const SizedBox(width: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getDurationColor(log['duration']),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('${log['duration']} ms', style: const TextStyle(fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              formattedTime,
              style: TextStyle(color: Colors.grey[60], fontSize: 12),
            ),
            const SizedBox(height: 4),
            Text(
              'ID: ${log['id']}',
              style: TextStyle(color: Colors.grey[60], fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Color _getDurationColor(int duration) {
    if (duration < 1000) return Colors.green.lighter;
    if (duration < 10000) return Colors.orange.lighter;
    return Colors.red.lighter;
  }

  void _showClearDialog() {
    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        title: const Text('确认清空'),
        content: const Text('确定要清空慢查询日志吗？此操作不可恢复。'),
        actions: [
          Button(
            child: const Text('取消'),
            onPressed: () => Navigator.pop(context),
          ),
          FilledButton(
            child: const Text('清空'),
            onPressed: () async {
              try {
                await _slowLogService.resetSlowLog();
                if (context.mounted) {
                  Navigator.pop(context);
                  _loadSlowLogs();
                }
              } catch (e) {
                if (context.mounted) {
                  Navigator.pop(context);
                  // 显示错误
                }
              }
            },
          ),
        ],
      ),
    );
  }

  void _showExportDialog() {
    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        title: const Text('导出日志'),
        content: SizedBox(
          width: 300,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Button(
                child: const Text('导出为JSON'),
                onPressed: () {
                  final json = _slowLogService.exportToJson(_filteredLogs);
                  _downloadFile('slowlog.json', json);
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: 8),
              Button(
                child: const Text('导出为CSV'),
                onPressed: () {
                  final csv = _slowLogService.exportToCsv(_filteredLogs);
                  _downloadFile('slowlog.csv', csv);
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
    // 这里简化处理
    final blob = Uri.dataFromString(
      content,
      mimeType: filename.endsWith('.json') ? 'application/json' : 'text/csv',
      encoding: utf8,
    );
    
    // 在实际应用中，这里应该触发文件下载
    // 由于是在桌面应用中，可以保存到本地文件
  }
}