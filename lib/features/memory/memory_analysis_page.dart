import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import '../../core/services/memory_analysis_service.dart';
import '../../core/services/redis_service.dart';
import '../../core/providers/providers.dart';

class MemoryAnalysisPage extends ConsumerStatefulWidget {
  const MemoryAnalysisPage({super.key});

  @override
  ConsumerState<MemoryAnalysisPage> createState() => _MemoryAnalysisPageState();
}

class _MemoryAnalysisPageState extends ConsumerState<MemoryAnalysisPage> {
  final MemoryAnalysisService _memoryService = MemoryAnalysisService();
  Map<String, dynamic>? _memoryStats;
  List<Map<String, dynamic>>? _largeKeys;
  List<Map<String, dynamic>>? _issues;
  List<Map<String, dynamic>>? _suggestions;
  Map<String, int>? _typeDistribution;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadMemoryAnalysis();
  }

  Future<void> _loadMemoryAnalysis() async {
    setState(() => _isLoading = true);
    
    try {
      final redisService = ref.read(redisServiceProvider);
      final serverInfo = await redisService.getServerInfo();
      final keys = await redisService.getKeys();
      
      _memoryStats = _memoryService.getMemoryStats(serverInfo);
      _issues = _memoryService.detectIssues(_memoryStats!);
      
      // 分析大键
      _largeKeys = await _memoryService.analyzeLargeKeys(
        keys.map((k) => k.key).toList(),
        (key) => redisService.getKeyMemoryUsage(key),
        (key) => redisService.getKeyType(key),
      );
      
      // 生成优化建议
      _suggestions = _memoryService.generateOptimizationSuggestions(
        _memoryStats!,
        _largeKeys!,
      );
      
      // 获取键类型分布
      _typeDistribution = await _memoryService.getKeyTypeDistribution(
        keys.map((k) => k.key).toList(),
        (key) => redisService.getKeyType(key),
      );
      
    } catch (e) {
      // 错误处理
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldPage(
      header: PageHeader(
        title: const Text('内存分析'),
        commandBar: CommandBar(
          primaryItems: [
            CommandBarButton(
              icon: const Icon(FluentIcons.refresh),
              label: const Text('刷新'),
              onPressed: _isLoading ? null : _loadMemoryAnalysis,
            ),
          ],
        ),
      ),
      content: _isLoading
          ? const Center(child: ProgressRing())
          : _buildContent(),
    );
  }

  Widget _buildContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMemoryOverview(),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildMemoryChart()),
              const SizedBox(width: 24),
              Expanded(child: _buildTypeDistribution()),
            ],
          ),
          const SizedBox(height: 24),
          _buildMemoryIssues(),
          const SizedBox(height: 24),
          _buildOptimizationSuggestions(),
          const SizedBox(height: 24),
          _buildLargeKeys(),
        ],
      ),
    );
  }

  Widget _buildMemoryOverview() {
    if (_memoryStats == null) return const SizedBox();
    
    return Card(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('内存概览', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  '已用内存',
                  _memoryStats!['used_memory_human'],
                  FluentIcons.hard_drive,
                  Colors.blue,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(
                  '峰值内存',
                  _memoryStats!['used_memory_peak_human'],
                  FluentIcons.warning,
                  Colors.orange,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(
                  '碎片率',
                  '${_memoryStats!['mem_fragmentation_ratio'].toStringAsFixed(2)}x',
                  FluentIcons.chart,
                  Colors.red,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildMemoryIssues() {
    if (_issues == null || _issues!.isEmpty) return const SizedBox();
    
    return Card(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('检测到的问题', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          ..._issues!.map((issue) => _buildIssueCard(issue)),
        ],
      ),
    );
  }

  Widget _buildIssueCard(Map<String, dynamic> issue) {
    final color = issue['severity'] == 'warning' ? Colors.orange : Colors.blue;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            issue['severity'] == 'warning' ? FluentIcons.warning : FluentIcons.info,
            color: color,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(issue['message'], style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(issue['recommendation'], style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptimizationSuggestions() {
    if (_suggestions == null || _suggestions!.isEmpty) return const SizedBox();
    
    return Card(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('优化建议', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          ..._suggestions!.map((suggestion) => _buildSuggestionCard(suggestion)),
        ],
      ),
    );
  }

  Widget _buildSuggestionCard(Map<String, dynamic> suggestion) {
    final color = suggestion['priority'] == 'high' ? Colors.red : Colors.orange;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(FluentIcons.lightbulb, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(suggestion['recommendation']),
          ),
        ],
      ),
    );
  }

  Widget _buildLargeKeys() {
    if (_largeKeys == null || _largeKeys!.isEmpty) return const SizedBox();
    
    final chartData = _largeKeys!.take(10).map((key) => {
      'key': key['key'],
      'memory': key['memory_usage'],
      'type': key['type'],
    }).toList();
    
    return Card(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('大键检测', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    const Text('内存使用排行 (前10名)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 300,
                      child: SfCartesianChart(
                        primaryXAxis: CategoryAxis(
                          labelRotation: 45,
                          labelIntersectAction: AxisLabelIntersectAction.rotate45,
                        ),
                        primaryYAxis: NumericAxis(title: AxisTitle(text: '内存使用 (字节)')),
                        series: <ChartSeries>[
                          BarSeries<Map<String, dynamic>, String>(
                            dataSource: chartData,
                            xValueMapper: (data, _) => data['key'].toString().split(':').last,
                            yValueMapper: (data, _) => data['memory'],
                            dataLabelSettings: DataLabelSettings(isVisible: true),
                            color: Colors.red,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                flex: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('大键详情', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    Table(
                      children: [
                        const TableRow(
                          children: [
                            TableCell(child: Text('键名', style: TextStyle(fontWeight: FontWeight.bold))),
                            TableCell(child: Text('类型', style: TextStyle(fontWeight: FontWeight.bold))),
                            TableCell(child: Text('内存', style: TextStyle(fontWeight: FontWeight.bold))),
                          ],
                        ),
                        ..._largeKeys!.take(10).map((key) => TableRow(
                          children: [
                            TableCell(child: Text(key['key'], maxLines: 2, overflow: TextOverflow.ellipsis)),
                            TableCell(child: Text(key['type'])),
                            TableCell(child: Text(key['memory_usage_human'])),
                          ],
                        )),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTypeDistribution() {
    if (_typeDistribution == null || _typeDistribution!.isEmpty) return const SizedBox();
    
    final totalKeys = _typeDistribution!.values.reduce((a, b) => a + b);
    final chartData = _typeDistribution!.entries.map((entry) => {
      'type': entry.key,
      'count': entry.value,
      'percentage': (entry.value / totalKeys * 100),
    }).toList();
    
    return Card(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('键类型分布', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          SizedBox(
            height: 300,
            child: SfCircularChart(
              title: ChartTitle(text: '键类型分布统计'),
              legend: Legend(isVisible: true, position: LegendPosition.right),
              series: <CircularSeries>[
                PieSeries<Map<String, dynamic>, String>(
                  dataSource: chartData,
                  xValueMapper: (data, _) => data['type'].toString(),
                  yValueMapper: (data, _) => data['count'],
                  dataLabelMapper: (data, _) => '${data['type']}\n${data['percentage'].toStringAsFixed(1)}%',
                  dataLabelSettings: DataLabelSettings(isVisible: true),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Table(
            children: [
              const TableRow(
                children: [
                  TableCell(child: Text('类型', style: TextStyle(fontWeight: FontWeight.bold))),
                  TableCell(child: Text('数量', style: TextStyle(fontWeight: FontWeight.bold))),
                  TableCell(child: Text('占比', style: TextStyle(fontWeight: FontWeight.bold))),
                ],
              ),
              ..._typeDistribution!.entries.map((entry) => TableRow(
                children: [
                  TableCell(child: Text(entry.key)),
                  TableCell(child: Text(entry.value.toString())),
                  TableCell(child: Text('${(entry.value / totalKeys * 100).toStringAsFixed(1)}%')),
                ],
              )),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMemoryChart() {
    if (_memoryStats == null) return const SizedBox();
    
    final data = [
      {
        'name': '已用内存',
        'value': _memoryStats!['used_memory'],
        'color': Colors.blue,
      },
      {
        'name': '峰值内存',
        'value': _memoryStats!['used_memory_peak'],
        'color': Colors.orange,
      },
    ];
    
    return Card(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('内存使用对比', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: SfCartesianChart(
              primaryXAxis: CategoryAxis(),
              primaryYAxis: NumericAxis(title: AxisTitle(text: '内存使用 (字节)')),
              series: <ChartSeries>[
                ColumnSeries<Map<String, dynamic>, String>(
                  dataSource: data,
                  xValueMapper: (data, _) => data['name'].toString(),
                  yValueMapper: (data, _) => data['value'],
                  pointColorMapper: (data, _) => data['color'],
                  dataLabelSettings: DataLabelSettings(isVisible: true),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}