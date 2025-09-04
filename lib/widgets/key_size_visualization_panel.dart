import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter/material.dart' as material;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import '../core/services/key_size_visualization_service.dart';
import '../core/providers/providers.dart';

class KeySizeVisualizationPanel extends ConsumerStatefulWidget {
  const KeySizeVisualizationPanel({super.key});

  @override
  ConsumerState<KeySizeVisualizationPanel> createState() => _KeySizeVisualizationPanelState();
}

class _KeySizeVisualizationPanelState extends ConsumerState<KeySizeVisualizationPanel> {
  final KeySizeVisualizationService _visualizationService = KeySizeVisualizationService();
  bool _isLoading = false;
  bool _hasData = false;
  String _selectedView = 'overview';
  String _selectedChartType = 'pie';
  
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
        title: const Text('键大小可视化'),
        commandBar: CommandBar(
          primaryItems: [
            CommandBarButton(
              icon: const Icon(FluentIcons.refresh),
              label: const Text('分析'),
              onPressed: _analyzeKeySizes,
            ),
            CommandBarButton(
              icon: const Icon(FluentIcons.save),
              label: const Text('导出'),
              onPressed: _exportData,
            ),
          ],
        ),
      ),
      content: _isLoading
          ? const Center(child: ProgressRing())
          : !_hasData
              ? _buildEmptyState()
              : _buildVisualizationContent(),
    );
  }
  
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(FluentIcons.chart, size: 64, color: Color(0xFF808080)),
          const SizedBox(height: 16),
          Text(
            '点击"分析"开始键大小可视化',
            style: FluentTheme.of(context).typography.title,
          ),
          const SizedBox(height: 8),
          Text(
            '分析将显示键的内存使用分布和统计信息',
            style: TextStyle(color: material.Colors.grey[80]),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _analyzeKeySizes,
            child: const Text('开始分析'),
          ),
        ],
      ),
    );
  }
  
  Widget _buildVisualizationContent() {
    return Column(
      children: [
        // 视图选择器
        _buildViewSelector(),
        
        const SizedBox(height: 16),
        
        // 统计信息
        _buildStatisticsCards(),
        
        const SizedBox(height: 16),
        
        // 图表区域
        Expanded(
          child: _buildChartArea(),
        ),
        
        // 详细数据
        _buildDetailedData(),
      ],
    );
  }
  
  Widget _buildViewSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: material.Colors.grey[20],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Text('视图: ', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(width: 16),
          ComboBox<String>(
            value: _selectedView,
            items: [
              ComboBoxItem(
                value: 'overview',
                child: const Text('总览'),
              ),
              ComboBoxItem(
                value: 'byType',
                child: const Text('按类型'),
              ),
              ComboBoxItem(
                value: 'bySize',
                child: const Text('按大小'),
              ),
              ComboBoxItem(
                value: 'largest',
                child: const Text('最大键'),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  _selectedView = value;
                });
              }
            },
          ),
          const SizedBox(width: 32),
          if (_selectedView == 'byType' || _selectedView == 'overview') ...[
            const Text('图表类型: ', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(width: 16),
            ComboBox<String>(
              value: _selectedChartType,
              items: [
                ComboBoxItem(
                  value: 'pie',
                  child: const Text('饼图'),
                ),
                ComboBoxItem(
                  value: 'bar',
                  child: const Text('柱状图'),
                ),
                ComboBoxItem(
                  value: 'doughnut',
                  child: const Text('环形图'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedChartType = value;
                  });
                }
              },
            ),
          ],
        ],
      ),
    );
  }
  
  Widget _buildStatisticsCards() {
    final stats = _visualizationService.getStatistics();
    
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          SizedBox(
            width: 200,
            child: _buildStatCard('总键数', '${stats['totalKeys']}', FluentIcons.database),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 200,
            child: _buildStatCard('总内存', stats['formattedTotalMemory'], material.Icons.memory),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 200,
            child: _buildStatCard('平均大小', stats['formattedAverageSize'], material.Icons.bar_chart),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 200,
            child: _buildStatCard('最大键', stats['formattedMaxSize'], material.Icons.arrow_upward),
          ),
        ],
      ),
    );
  }
  
  Widget _buildStatCard(String title, String value, IconData icon) {
    return material.Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: material.Colors.blue),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildChartArea() {
    switch (_selectedView) {
      case 'overview':
        return _buildOverviewChart();
      case 'byType':
        return _buildByTypeChart();
      case 'bySize':
        return _buildBySizeChart();
      case 'largest':
        return _buildLargestKeysList();
      default:
        return const Center(child: Text('未知视图'));
    }
  }
  
  Widget _buildOverviewChart() {
    final memoryByType = _visualizationService.getMemoryUsageByType();
    
    if (_selectedChartType == 'pie') {
      return SfCircularChart(
        title: ChartTitle(text: '内存使用分布 (按类型)'),
        legend: Legend(isVisible: true, position: LegendPosition.right),
        tooltipBehavior: TooltipBehavior(enable: true),
        series: <CircularSeries>[
          PieSeries<Map<String, dynamic>, String>(
            dataSource: memoryByType,
            xValueMapper: (data, _) => data['type'] as String,
            yValueMapper: (data, _) => data['memory'] as int,
            dataLabelSettings: const DataLabelSettings(isVisible: true),
            enableTooltip: true,
            pointColorMapper: (data, _) => _getTypeColor(data['type'] as String),
          ),
        ],
      );
    } else if (_selectedChartType == 'doughnut') {
      return SfCircularChart(
        title: ChartTitle(text: '内存使用分布 (按类型)'),
        legend: Legend(isVisible: true, position: LegendPosition.right),
        tooltipBehavior: TooltipBehavior(enable: true),
        series: <CircularSeries>[
          DoughnutSeries<Map<String, dynamic>, String>(
            dataSource: memoryByType,
            xValueMapper: (data, _) => data['type'] as String,
            yValueMapper: (data, _) => data['memory'] as int,
            dataLabelSettings: const DataLabelSettings(isVisible: true),
            enableTooltip: true,
            pointColorMapper: (data, _) => _getTypeColor(data['type'] as String),
          ),
        ],
      );
    } else {
      return SfCartesianChart(
        title: ChartTitle(text: '内存使用分布 (按类型)'),
        primaryXAxis: CategoryAxis(),
        primaryYAxis: NumericAxis(labelFormat: '{value}MB'),
        tooltipBehavior: TooltipBehavior(enable: true),
        series: <CartesianSeries>[
          ColumnSeries<Map<String, dynamic>, String>(
            dataSource: memoryByType,
            xValueMapper: (data, _) => data['type'] as String,
            yValueMapper: (data, _) => (data['memory'] as int) ~/ (1024 * 1024),
            dataLabelSettings: const DataLabelSettings(isVisible: true),
            enableTooltip: true,
            pointColorMapper: (data, _) => _getTypeColor(data['type'] as String),
          ),
        ],
      );
    }
  }
  
  Widget _buildByTypeChart() {
    final memoryByType = _visualizationService.getMemoryUsageByType();
    
    if (_selectedChartType == 'pie') {
      return SfCircularChart(
        title: ChartTitle(text: '内存使用分布 (按类型)'),
        legend: Legend(isVisible: true, position: LegendPosition.right),
        tooltipBehavior: TooltipBehavior(enable: true),
        series: <CircularSeries>[
          PieSeries<Map<String, dynamic>, String>(
            dataSource: memoryByType,
            xValueMapper: (data, _) => data['type'] as String,
            yValueMapper: (data, _) => data['memory'] as int,
            dataLabelSettings: const DataLabelSettings(isVisible: true),
            enableTooltip: true,
            pointColorMapper: (data, _) => _getTypeColor(data['type'] as String),
          ),
        ],
      );
    } else if (_selectedChartType == 'doughnut') {
      return SfCircularChart(
        title: ChartTitle(text: '内存使用分布 (按类型)'),
        legend: Legend(isVisible: true, position: LegendPosition.right),
        tooltipBehavior: TooltipBehavior(enable: true),
        series: <CircularSeries>[
          DoughnutSeries<Map<String, dynamic>, String>(
            dataSource: memoryByType,
            xValueMapper: (data, _) => data['type'] as String,
            yValueMapper: (data, _) => data['memory'] as int,
            dataLabelSettings: const DataLabelSettings(isVisible: true),
            enableTooltip: true,
            pointColorMapper: (data, _) => _getTypeColor(data['type'] as String),
          ),
        ],
      );
    } else {
      return SfCartesianChart(
        title: ChartTitle(text: '内存使用分布 (按类型)'),
        primaryXAxis: CategoryAxis(),
        primaryYAxis: NumericAxis(labelFormat: '{value}MB'),
        tooltipBehavior: TooltipBehavior(enable: true),
        series: <CartesianSeries>[
          ColumnSeries<Map<String, dynamic>, String>(
            dataSource: memoryByType,
            xValueMapper: (data, _) => data['type'] as String,
            yValueMapper: (data, _) => (data['memory'] as int) ~/ (1024 * 1024),
            dataLabelSettings: const DataLabelSettings(isVisible: true),
            enableTooltip: true,
            pointColorMapper: (data, _) => _getTypeColor(data['type'] as String),
          ),
        ],
      );
    }
  }
  
  Widget _buildBySizeChart() {
    final sizeDistribution = _visualizationService.getSizeDistribution();
    final buckets = _visualizationService.getSizeBuckets(10);
    
    return SfCartesianChart(
      title: ChartTitle(text: '键大小分布'),
      primaryXAxis: CategoryAxis(labelRotation: -45),
      primaryYAxis: NumericAxis(labelFormat: '{value}'),
      tooltipBehavior: TooltipBehavior(enable: true),
      series: <CartesianSeries>[
        ColumnSeries<Map<String, dynamic>, String>(
          dataSource: buckets,
          xValueMapper: (data, _) => data['name'] as String,
          yValueMapper: (data, _) => data['count'] as int,
          dataLabelSettings: const DataLabelSettings(isVisible: true),
          enableTooltip: true,
        ),
      ],
    );
  }
  
  Widget _buildLargestKeysList() {
    final largestKeys = _visualizationService.getLargestKeys(20);
    
    return Column(
      children: [
        Text(
          '最大的 20 个键',
          style: FluentTheme.of(context).typography.title,
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.builder(
            itemCount: largestKeys.length,
            itemBuilder: (context, index) {
              final key = largestKeys[index];
              return material.Card(
                margin: const EdgeInsets.only(bottom: 4),
                child: material.ListTile(
                  title: Text(
                    key['key'] as String,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('${key['type']} • ${_formatBytes(key['size'] as int)}'),
                  trailing: Text(
                    '${(key['size'] as int) ~/ (1024 * 1024)}MB',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: material.Colors.orange[400],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
  
  Widget _buildDetailedData() {
    final stats = _visualizationService.getStatistics();
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: material.Colors.grey[20],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '详细统计',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text('中位数大小: ${stats['formattedMedianSize']}'),
              ),
              Expanded(
                child: Text('最小键: ${stats['formattedMinSize']}'),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  Color _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'string':
        return material.Colors.blue;
      case 'hash':
        return material.Colors.green;
      case 'list':
        return material.Colors.orange[400]!;
      case 'set':
        return material.Colors.purple;
      case 'zset':
        return material.Colors.red;
      case 'stream':
        return material.Colors.teal;
      case 'json':
      case 'rejson':
        return material.Colors.cyanAccent;
      default:
        return material.Colors.grey;
    }
  }
  
  String _formatBytes(int bytes) {
    if (bytes < 1024) return '${bytes}B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)}KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)}MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)}GB';
  }
  
  Future<void> _analyzeKeySizes() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      final connectionState = ref.read(redisConnectionProvider);
      final keys = connectionState.keys;
      
      if (keys.isEmpty) {
        if (mounted) {
          showDialog(
            context: context,
            builder: (context) => ContentDialog(
              title: const Text('没有数据'),
              content: const Text('当前数据库中没有键可供分析'),
              actions: [
                Button(
                  child: const Text('确定'),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          );
        }
        return;
      }
      
      final success = await _visualizationService.analyzeKeySizes(
        keys,
        (key) async {
          try {
            final result = await ref.read(redisServiceProvider).executeCommand('MEMORY USAGE $key');
            return result.isNotEmpty ? int.tryParse(result.first) : 0;
          } catch (e) {
            return 0;
          }
        },
      );
      
      if (mounted) {
        setState(() {
          _isLoading = false;
          _hasData = success;
        });
        
        if (!success) {
          showDialog(
            context: context,
            builder: (context) => ContentDialog(
              title: const Text('分析失败'),
              content: const Text('无法完成键大小分析，请检查Redis连接'),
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
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        
        showDialog(
          context: context,
          builder: (context) => ContentDialog(
            title: const Text('分析失败'),
            content: Text('分析过程中发生错误: $e'),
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
  
  void _exportData() {
    // TODO: 实现数据导出功能
    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        title: const Text('导出功能'),
        content: const Text('数据导出功能正在开发中'),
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