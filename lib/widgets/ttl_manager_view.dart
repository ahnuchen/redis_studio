import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../core/providers/providers.dart';
import '../core/services/ttl_service.dart';
import 'dart:convert';

class TTLManagerView extends ConsumerStatefulWidget {
  const TTLManagerView({super.key});

  @override
  ConsumerState<TTLManagerView> createState() => _TTLManagerViewState();
}

class _TTLManagerViewState extends ConsumerState<TTLManagerView> {
  late final TTLService _ttlService;
  Map<String, dynamic> _ttlStats = {};
  List<Map<String, dynamic>> _expiringKeys = [];
  bool _isLoading = false;
  String _filterPattern = '';
  int _threshold = 3600; // 默认1小时

  @override
  void initState() {
    super.initState();
    _ttlService = TTLService(ref.read(redisServiceProvider));
    _loadTTLData();
  }

  Future<void> _loadTTLData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final stats = await _ttlService.getTTLStats(pattern: _filterPattern);
      final expiringKeys = await _ttlService.getExpiringKeys(
        threshold: _threshold,
        pattern: _filterPattern,
      );

      setState(() {
        _ttlStats = stats;
        _expiringKeys = expiringKeys;
      });
    } catch (e) {
      if (mounted) {
        displayInfoBar(context, builder: (context, close) {
          return InfoBar(
            title: const Text('错误'),
            content: Text('获取TTL数据失败: $e'),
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

  @override
  Widget build(BuildContext context) {
    return ScaffoldPage(
      header: PageHeader(
        title: const Text('TTL管理'),
        commandBar: CommandBar(
          primaryItems: [
            CommandBarButton(
              icon: const Icon(FluentIcons.refresh),
              label: const Text('刷新'),
              onPressed: _isLoading ? null : _loadTTLData,
            ),
            CommandBarButton(
              icon: const Icon(FluentIcons.save),
              label: const Text('导出'),
              onPressed: () => _exportTTLInfo(),
            ),
          ],
        ),
      ),
      content: Column(
        children: [
          _buildFilterBar(),
          const SizedBox(height: 16),
          _buildStatistics(),
          const SizedBox(height: 16),
          _buildExpiringKeysList(),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.grey[10],
      child: Row(
        children: [
          Expanded(
            child: TextBox(
              placeholder: '过滤模式 (如: user:*, cache:*)',
              onChanged: (value) {
                setState(() {
                  _filterPattern = value;
                });
              },
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 150,
            child: NumberBox(
              value: _threshold,
              onChanged: (value) {
                setState(() {
                  _threshold = value ?? 3600;
                });
              },
              placeholder: '过期阈值(秒)',
            ),
          ),
          const SizedBox(width: 16),
          Button(
            onPressed: _loadTTLData,
            child: const Text('应用过滤'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatistics() {
    if (_ttlStats.isEmpty) return const SizedBox();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('TTL统计', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatCard('总键数', _ttlStats['total_keys'].toString(), Colors.blue),
                _buildStatCard('有TTL', _ttlStats['keys_with_ttl'].toString(), Colors.green),
                _buildStatCard('无TTL', _ttlStats['keys_without_ttl'].toString(), Colors.grey),
                _buildStatCard('已过期', _ttlStats['expired_keys'].toString(), Colors.red),
              ],
            ),
            const SizedBox(height: 16),
            _buildTTLDistribution(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
          Text(label, style: TextStyle(color: Colors.grey[60])),
        ],
      ),
    );
  }

  Widget _buildTTLDistribution() {
    final distribution = _ttlStats['ttl_distribution'] as Map<String, dynamic>;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('TTL分布', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Row(
          children: [
            _buildDistributionBar('0-1小时', distribution['0-1h'] as int, Colors.red),
            const SizedBox(width: 8),
            _buildDistributionBar('1-6小时', distribution['1-6h'] as int, Colors.orange),
            const SizedBox(width: 8),
            _buildDistributionBar('6-24小时', distribution['6-24h'] as int, Colors.yellow),
            const SizedBox(width: 8),
            _buildDistributionBar('1-7天', distribution['1-7d'] as int, Colors.green),
            const SizedBox(width: 8),
            _buildDistributionBar('7天+', distribution['7d+'] as int, Colors.blue),
          ],
        ),
      ],
    );
  }

  Widget _buildDistributionBar(String label, int count, Color color) {
    return Expanded(
      child: Column(
        children: [
          Container(
            height: 20,
            color: color,
            alignment: Alignment.center,
            child: Text(count.toString(), style: const TextStyle(color: Colors.white, fontSize: 12)),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildExpiringKeysList() {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('即将过期键', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  FilledButton(
                    onPressed: () => _showBatchTTLDialog(),
                    child: const Text('批量设置TTL'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: _isLoading
                    ? const Center(child: ProgressRing())
                    : _buildKeyList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKeyList() {
    if (_expiringKeys.isEmpty) {
      return const Center(child: Text('暂无即将过期的键'));
    }

    return ListView.builder(
      itemCount: _expiringKeys.length,
      itemBuilder: (context, index) {
        final key = _expiringKeys[index];
        return _buildKeyItem(key);
      },
    );
  }

  Widget _buildKeyItem(Map<String, dynamic> key) {
    final expiresAt = key['expires_at'] as DateTime;
    final formattedTime = DateFormat('yyyy-MM-dd HH:mm:ss').format(expiresAt);
    
    return ListTile(
      title: Text(key['key']),
      subtitle: Text('将在 $formattedTime 过期'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _getTTLColor(key['ttl'] as int),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text('${key['ttl']}秒后过期', style: const TextStyle(fontSize: 12)),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(FluentIcons.edit),
            onPressed: () => _showTTLDialog(key['key'], key['ttl']),
          ),
          IconButton(
            icon: const Icon(FluentIcons.delete),
            onPressed: () => _showRemoveTTLDialog(key['key']),
          ),
        ],
      ),
    );
  }

  Color _getTTLColor(int ttl) {
    if (ttl < 3600) return Colors.red.lighter; // 1小时内
    if (ttl < 86400) return Colors.orange.lighter; // 1天内
    return Colors.green.lighter; // 1天以上
  }

  void _showTTLDialog(String key, int currentTTL) {
    final controller = TextEditingController(text: currentTTL.toString());
    
    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        title: Text('设置TTL: $key'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('设置过期时间（秒）：'),
            const SizedBox(height: 16),
            TextBox(
              controller: controller,
              placeholder: 'TTL值',
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: [
                Button(
                  child: const Text('1小时'),
                  onPressed: () => controller.text = '3600',
                ),
                Button(
                  child: const Text('1天'),
                  onPressed: () => controller.text = '86400',
                ),
                Button(
                  child: const Text('1周'),
                  onPressed: () => controller.text = '604800',
                ),
                Button(
                  child: const Text('永久'),
                  onPressed: () => controller.text = '-1',
                ),
              ],
            ),
          ],
        ),
        actions: [
          Button(
            child: const Text('取消'),
            onPressed: () => Navigator.pop(context),
          ),
          FilledButton(
            child: const Text('保存'),
            onPressed: () async {
              final ttl = int.tryParse(controller.text) ?? 0;
              if (ttl == -1) {
                await _ttlService.persist(key);
              } else {
                await _ttlService.setTTL(key, ttl);
              }
              if (mounted) {
                Navigator.pop(context);
                _loadTTLData();
              }
            },
          ),
        ],
      ),
    );
  }

  void _showRemoveTTLDialog(String key) {
    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        title: const Text('确认移除TTL'),
        content: Text('确定要移除 $key 的TTL吗？此操作将使该键永久有效。'),
        actions: [
          Button(
            child: const Text('取消'),
            onPressed: () => Navigator.pop(context),
          ),
          FilledButton(
            child: const Text('移除'),
            onPressed: () async {
              await _ttlService.persist(key);
              if (mounted) {
                Navigator.pop(context);
                _loadTTLData();
              }
            },
          ),
        ],
      ),
    );
  }

  void _showBatchTTLDialog() {
    final controller = TextEditingController();
    final patternController = TextEditingController(text: _filterPattern);
    
    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        title: const Text('批量设置TTL'),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('模式（支持通配符）：'),
              TextBox(
                controller: patternController,
                placeholder: '如: user:*, cache:*',
              ),
              const SizedBox(height: 16),
              const Text('TTL值（秒）：'),
              TextBox(
                controller: controller,
                placeholder: 'TTL值',
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  Button(
                    child: const Text('1小时'),
                    onPressed: () => controller.text = '3600',
                  ),
                  Button(
                    child: const Text('1天'),
                    onPressed: () => controller.text = '86400',
                  ),
                  Button(
                    child: const Text('1周'),
                    onPressed: () => controller.text = '604800',
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          Button(
            child: const Text('取消'),
            onPressed: () => Navigator.pop(context),
          ),
          FilledButton(
            child: const Text('应用'),
            onPressed: () async {
              final ttl = int.tryParse(controller.text) ?? 0;
              final pattern = patternController.text;
              
              if (pattern.isNotEmpty && ttl > 0) {
                await _ttlService.setTTLsByPattern(pattern, ttl);
              }
              
              if (mounted) {
                Navigator.pop(context);
                _loadTTLData();
              }
            },
          ),
        ],
      ),
    );
  }

  void _exportTTLInfo() async {
    try {
      final csv = await _ttlService.exportTTLInfo(pattern: _filterPattern);
      final blob = Uri.dataFromString(
        csv,
        mimeType: 'text/csv',
        encoding: utf8,
      );
      
      // 这里应该触发文件下载
      // 在实际应用中保存到本地文件
    } catch (e) {
      if (mounted) {
        displayInfoBar(context, builder: (context, close) {
          return InfoBar(
            title: const Text('错误'),
            content: Text('导出失败: $e'),
            severity: InfoBarSeverity.error,
          );
        });
      }
    }
  }
}