import 'dart:convert';
import 'dart:async';
import 'package:flutter/foundation.dart';

class ServerStatusService {
  static const Duration _refreshInterval = Duration(seconds: 5);
  
  Timer? _refreshTimer;
  Map<String, dynamic> _serverInfo = {};
  Map<String, dynamic> _memoryInfo = {};
  Map<String, dynamic> _statsInfo = {};
  Map<String, dynamic> _clientsInfo = {};
  Map<String, dynamic> _replicationInfo = {};
  DateTime _lastUpdate = DateTime.now();
  
  Map<String, dynamic> get serverInfo => Map.unmodifiable(_serverInfo);
  Map<String, dynamic> get memoryInfo => Map.unmodifiable(_memoryInfo);
  Map<String, dynamic> get statsInfo => Map.unmodifiable(_statsInfo);
  Map<String, dynamic> get clientsInfo => Map.unmodifiable(_clientsInfo);
  Map<String, dynamic> get replicationInfo => Map.unmodifiable(_replicationInfo);
  DateTime get lastUpdate => _lastUpdate;
  
  final StreamController<Map<String, dynamic>> _statusController = 
      StreamController<Map<String, dynamic>>.broadcast();
  
  Stream<Map<String, dynamic>> get statusStream => _statusController.stream;
  
  Future<void> startMonitoring(Function(List<String>) executeCommand) async {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(_refreshInterval, (_) {
      _refreshAllInfo(executeCommand);
    });
    
    // 立即执行第一次刷新
    await _refreshAllInfo(executeCommand);
  }
  
  void stopMonitoring() {
    _refreshTimer?.cancel();
    _refreshTimer = null;
  }
  
  Future<void> _refreshAllInfo(Function(List<String>) executeCommand) async {
    try {
      // 并行获取所有信息
      final results = await Future.wait([
        _getServerInfo(executeCommand),
        _getMemoryInfo(executeCommand),
        _getStatsInfo(executeCommand),
        _getClientsInfo(executeCommand),
        _getReplicationInfo(executeCommand),
      ]);
      
      _serverInfo = results[0] as Map<String, dynamic>;
      _memoryInfo = results[1] as Map<String, dynamic>;
      _statsInfo = results[2] as Map<String, dynamic>;
      _clientsInfo = results[3] as Map<String, dynamic>;
      _replicationInfo = results[4] as Map<String, dynamic>;
      
      _lastUpdate = DateTime.now();
      
      // 通知监听器
      _statusController.add({
        'server': _serverInfo,
        'memory': _memoryInfo,
        'stats': _statsInfo,
        'clients': _clientsInfo,
        'replication': _replicationInfo,
        'timestamp': _lastUpdate.millisecondsSinceEpoch,
      });
      
    } catch (e) {
      if (kDebugMode) {
        print('刷新服务器状态失败: $e');
      }
    }
  }
  
  Future<Map<String, dynamic>> _getServerInfo(Function(List<String>) executeCommand) async {
    try {
      final result = await executeCommand(['INFO', 'server']);
      return _parseInfoResponse(result);
    } catch (e) {
      return {};
    }
  }
  
  Future<Map<String, dynamic>> _getMemoryInfo(Function(List<String>) executeCommand) async {
    try {
      final result = await executeCommand(['INFO', 'memory']);
      return _parseInfoResponse(result);
    } catch (e) {
      return {};
    }
  }
  
  Future<Map<String, dynamic>> _getStatsInfo(Function(List<String>) executeCommand) async {
    try {
      final result = await executeCommand(['INFO', 'stats']);
      return _parseInfoResponse(result);
    } catch (e) {
      return {};
    }
  }
  
  Future<Map<String, dynamic>> _getClientsInfo(Function(List<String>) executeCommand) async {
    try {
      final result = await executeCommand(['INFO', 'clients']);
      return _parseInfoResponse(result);
    } catch (e) {
      return {};
    }
  }
  
  Future<Map<String, dynamic>> _getReplicationInfo(Function(List<String>) executeCommand) async {
    try {
      final result = await executeCommand(['INFO', 'replication']);
      return _parseInfoResponse(result);
    } catch (e) {
      return {};
    }
  }
  
  Map<String, dynamic> _parseInfoResponse(dynamic response) {
    final info = <String, dynamic>{};
    
    if (response is List && response.isNotEmpty) {
      final text = response.join('\n');
      final lines = text.split('\n');
      
      for (final line in lines) {
        line = line.trim();
        if (line.isEmpty || line.startsWith('#')) continue;
        
        final colonIndex = line.indexOf(':');
        if (colonIndex > 0) {
          final key = line.substring(0, colonIndex).trim();
          final value = line.substring(colonIndex + 1).trim();
          
          // 尝试解析数值
          if (value.contains('.')) {
            info[key] = double.tryParse(value) ?? value;
          } else {
            info[key] = int.tryParse(value) ?? value;
          }
        }
      }
    }
    
    return info;
  }
  
  // 获取格式化的状态信息
  Map<String, dynamic> getFormattedStatus() {
    return {
      'redis_version': _serverInfo['redis_version'] ?? 'Unknown',
      'os': _serverInfo['os'] ?? 'Unknown',
      'process_id': _serverInfo['process_id'] ?? 0,
      'uptime_in_seconds': _serverInfo['uptime_in_seconds'] ?? 0,
      'uptime_in_days': (_serverInfo['uptime_in_seconds'] ?? 0) / 86400,
      'connected_clients': _clientsInfo['connected_clients'] ?? 0,
      'blocked_clients': _clientsInfo['blocked_clients'] ?? 0,
      'used_memory': _memoryInfo['used_memory'] ?? 0,
      'used_memory_human': _formatBytes(_memoryInfo['used_memory'] ?? 0),
      'used_memory_peak': _memoryInfo['used_memory_peak'] ?? 0,
      'used_memory_peak_human': _formatBytes(_memoryInfo['used_memory_peak'] ?? 0),
      'used_memory_rss': _memoryInfo['used_memory_rss'] ?? 0,
      'used_memory_rss_human': _formatBytes(_memoryInfo['used_memory_rss'] ?? 0),
      'mem_fragmentation_ratio': _memoryInfo['mem_fragmentation_ratio'] ?? 0.0,
      'total_connections_received': _statsInfo['total_connections_received'] ?? 0,
      'total_commands_processed': _statsInfo['total_commands_processed'] ?? 0,
      'instantaneous_ops_per_sec': _statsInfo['instantaneous_ops_per_sec'] ?? 0,
      'keyspace_hits': _statsInfo['keyspace_hits'] ?? 0,
      'keyspace_misses': _statsInfo['keyspace_misses'] ?? 0,
      'keyspace_hit_rate': _calculateHitRate(),
      'role': _replicationInfo['role'] ?? 'master',
      'connected_slaves': _replicationInfo['connected_slaves'] ?? 0,
      'last_update': _lastUpdate,
    };
  }
  
  String _formatBytes(int bytes) {
    if (bytes < 1024) return '${bytes}B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)}KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)}MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)}GB';
  }
  
  double _calculateHitRate() {
    final hits = _statsInfo['keyspace_hits'] ?? 0;
    final misses = _statsInfo['keyspace_misses'] ?? 0;
    final total = hits + misses;
    
    if (total == 0) return 0.0;
    return (hits / total) * 100;
  }
  
  void dispose() {
    stopMonitoring();
    _statusController.close();
  }
}