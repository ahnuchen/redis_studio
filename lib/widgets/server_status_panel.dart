import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter/material.dart' as material;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../core/services/server_status_service.dart';
import '../core/providers/providers.dart';

class ServerStatusPanel extends ConsumerStatefulWidget {
  const ServerStatusPanel({super.key});

  @override
  ConsumerState<ServerStatusPanel> createState() => _ServerStatusPanelState();
}

class _ServerStatusPanelState extends ConsumerState<ServerStatusPanel> {
  final ServerStatusService _statusService = ServerStatusService();
  Map<String, dynamic> _statusData = {};
  bool _isLoading = true;
  bool _autoRefresh = true;
  
  @override
  void initState() {
    super.initState();
    _startMonitoring();
  }
  
  @override
  void dispose() {
    _statusService.dispose();
    super.dispose();
  }
  
  void _startMonitoring() {
    final connectionState = ref.read(redisConnectionProvider);
    if (connectionState.isConnected && connectionState.currentConnection != null) {
      _statusService.startMonitoring((command) async {
        try {
          return await ref.read(redisServiceProvider).executeCommand('${command[0]} ${command.sublist(1).join(' ')}');
        } catch (e) {
          return [];
        }
      });
      
      // 监听状态更新
      _statusService.statusStream.listen((data) {
        if (mounted) {
          setState(() {
            _statusData = _statusService.getFormattedStatus();
            _isLoading = false;
          });
        }
      });
    }
  }
  
  Future<void> _refreshStatus() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      await _statusService.refreshAllInfo((command) async {
        return await ref.read(redisServiceProvider).executeCommand('${command[0]} ${command.sublist(1).join(' ')}');
      });
      
      setState(() {
        _statusData = _statusService.getFormattedStatus();
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
  
  void _toggleAutoRefresh() {
    setState(() {
      _autoRefresh = !_autoRefresh;
    });
    
    if (_autoRefresh) {
      _startMonitoring();
    } else {
      _statusService.stopMonitoring();
    }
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
        title: const Text('服务器状态监控'),
        commandBar: CommandBar(
          primaryItems: [
            CommandBarButton(
              icon: const Icon(FluentIcons.refresh),
              label: const Text('刷新'),
              onPressed: _refreshStatus,
            ),
            CommandBarButton(
              icon: Icon(_autoRefresh ? FluentIcons.pause : FluentIcons.play),
              label: Text(_autoRefresh ? '暂停' : '开始'),
              onPressed: _toggleAutoRefresh,
            ),
          ],
        ),
      ),
      content: _isLoading
          ? const Center(child: ProgressRing())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 基本信息卡片
                  _buildBasicInfoCard(),
                  
                  const SizedBox(height: 16),
                  
                  // 内存使用卡片
                  _buildMemoryCard(),
                  
                  const SizedBox(height: 16),
                  
                  // 连接统计卡片
                  _buildConnectionsCard(),
                  
                  const SizedBox(height: 16),
                  
                  // 命令统计卡片
                  _buildCommandsCard(),
                  
                  const SizedBox(height: 16),
                  
                  // 复制信息卡片
                  _buildReplicationCard(),
                  
                  const SizedBox(height: 16),
                  
                  // 最后更新时间
                  _buildLastUpdateInfo(),
                ],
              ),
            ),
    );
  }
  
  Widget _buildBasicInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '基本信息',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: material.Colors.blue,
              ),
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Redis版本', _statusData['redis_version']),
            _buildInfoRow('操作系统', _statusData['os']),
            _buildInfoRow('进程ID', _statusData['process_id']?.toString()),
            _buildInfoRow('运行时间', _formatUptime(_statusData['uptime_in_seconds'])),
            _buildInfoRow('角色', _statusData['role']),
          ],
        ),
      ),
    );
  }
  
  Widget _buildMemoryCard() {
    final usedMemory = _statusData['used_memory'] ?? 0;
    final peakMemory = _statusData['used_memory_peak'] ?? 0;
    final rssMemory = _statusData['used_memory_rss'] ?? 0;
    final fragmentationRatio = _statusData['mem_fragmentation_ratio'] ?? 0.0;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '内存使用',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: material.Colors.green,
              ),
            ),
            const SizedBox(height: 12),
            _buildInfoRow('已用内存', _statusData['used_memory_human']),
            _buildInfoRow('峰值内存', _statusData['used_memory_peak_human']),
            _buildInfoRow('RSS内存', _statusData['used_memory_rss_human']),
            _buildInfoRow('内存碎片率', '${fragmentationRatio.toStringAsFixed(2)}'),
            
            const SizedBox(height: 12),
            
            // 内存使用进度条
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '内存使用率',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                material.LinearProgressIndicator(
                  value: peakMemory > 0 ? usedMemory / peakMemory : 0,
                  backgroundColor: Colors.grey[300],
                  valueColor: AlwaysStoppedAnimation<Color>(
                    fragmentationRatio > 1.5 ? Colors.red : material.Colors.green,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${((usedMemory / peakMemory) * 100).toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildConnectionsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '连接统计',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: material.Colors.orange,
              ),
            ),
            const SizedBox(height: 12),
            _buildInfoRow('当前连接数', _statusData['connected_clients']?.toString()),
            _buildInfoRow('阻塞连接数', _statusData['blocked_clients']?.toString()),
            _buildInfoRow('总连接数', _statusData['total_connections_received']?.toString()),
          ],
        ),
      ),
    );
  }
  
  Widget _buildCommandsCard() {
    final hitRate = _statusData['keyspace_hit_rate'] ?? 0.0;
    final opsPerSec = _statusData['instantaneous_ops_per_sec'] ?? 0;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '命令统计',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: material.Colors.purple,
              ),
            ),
            const SizedBox(height: 12),
            _buildInfoRow('总命令数', _statusData['total_commands_processed']?.toString()),
            _buildInfoRow('当前QPS', opsPerSec.toString()),
            _buildInfoRow('缓存命中数', _statusData['keyspace_hits']?.toString()),
            _buildInfoRow('缓存未命中数', _statusData['keyspace_misses']?.toString()),
            _buildInfoRow('缓存命中率', '${hitRate.toStringAsFixed(2)}%'),
            
            const SizedBox(height: 12),
            
            // 命中率进度条
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '缓存命中率',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                material.LinearProgressIndicator(
                  value: hitRate / 100,
                  backgroundColor: Colors.grey[300],
                  valueColor: AlwaysStoppedAnimation<Color>(
                    hitRate > 80 ? Colors.green : hitRate > 50 ? Colors.orange : Colors.red,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${hitRate.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildReplicationCard() {
    final role = _statusData['role'];
    final connectedSlaves = _statusData['connected_slaves'];
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '复制信息',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: material.Colors.teal,
              ),
            ),
            const SizedBox(height: 12),
            _buildInfoRow('角色', role),
            if (role == 'master' && connectedSlaves != null)
              _buildInfoRow('连接的从节点', connectedSlaves.toString()),
          ],
        ),
      ),
    );
  }
  
  Widget _buildLastUpdateInfo() {
    final lastUpdate = _statusData['last_update'];
    if (lastUpdate == null) return const SizedBox();
    
    return Center(
      child: Text(
        '最后更新: ${DateFormat('yyyy-MM-dd HH:mm:ss').format(lastUpdate)}',
        style: TextStyle(
          fontSize: 12,
          color: Colors.grey[600],
        ),
      ),
    );
  }
  
  Widget _buildInfoRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value ?? 'N/A',
              style: const TextStyle(
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  String _formatUptime(int? seconds) {
    if (seconds == null) return 'N/A';
    
    final days = seconds ~/ 86400;
    final hours = (seconds % 86400) ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    
    if (days > 0) {
      return '${days}天 ${hours}小时 ${minutes}分钟';
    } else if (hours > 0) {
      return '${hours}小时 ${minutes}分钟';
    } else {
      return '${minutes}分钟';
    }
  }
}