import 'dart:async';
import '../../models/redis_connection.dart';

class MemoryAnalysisService {
  /// 获取内存使用统计
  Map<String, dynamic> getMemoryStats(Map<String, dynamic> serverInfo) {
    final memoryInfo = serverInfo['Memory'] as Map<String, String>? ?? {};
    
    return {
      'used_memory': _parseMemoryValue(memoryInfo['used_memory'] ?? '0'),
      'used_memory_human': memoryInfo['used_memory_human'] ?? '0B',
      'used_memory_peak': _parseMemoryValue(memoryInfo['used_memory_peak'] ?? '0'),
      'used_memory_peak_human': memoryInfo['used_memory_peak_human'] ?? '0B',
      'used_memory_rss': _parseMemoryValue(memoryInfo['used_memory_rss'] ?? '0'),
      'used_memory_rss_human': memoryInfo['used_memory_rss_human'] ?? '0B',
      'used_memory_lua': _parseMemoryValue(memoryInfo['used_memory_lua'] ?? '0'),
      'mem_fragmentation_ratio': double.tryParse(memoryInfo['mem_fragmentation_ratio'] ?? '1.0') ?? 1.0,
      'mem_allocator': memoryInfo['mem_allocator'] ?? 'unknown',
    };
  }

  /// 解析内存值
  int _parseMemoryValue(String value) {
    return int.tryParse(value) ?? 0;
  }

  /// 分析大键
  Future<List<Map<String, dynamic>>> analyzeLargeKeys(
    List<String> keys,
    Future<int> Function(String) getMemoryUsage,
    Future<String> Function(String) getKeyType,
  ) async {
    final largeKeys = <Map<String, dynamic>>[];
    
    for (final key in keys) {
      try {
        final memoryUsage = await getMemoryUsage(key);
        final type = await getKeyType(key);
        
        largeKeys.add({
          'key': key,
          'type': type,
          'memory_usage': memoryUsage,
          'memory_usage_human': _formatBytes(memoryUsage),
        });
      } catch (e) {
        // 忽略错误，继续处理其他键
      }
    }
    
    // 按内存使用降序排序
    largeKeys.sort((a, b) => b['memory_usage'].compareTo(a['memory_usage']));
    return largeKeys;
  }

  /// 检测潜在问题
  List<Map<String, dynamic>> detectIssues(Map<String, dynamic> memoryStats) {
    final issues = <Map<String, dynamic>>[];
    
    // 检查内存碎片率
    final fragmentationRatio = memoryStats['mem_fragmentation_ratio'] as double;
    if (fragmentationRatio > 1.5) {
      issues.add({
        'type': 'high_fragmentation',
        'severity': 'warning',
        'message': '内存碎片率过高',
        'value': fragmentationRatio,
        'recommendation': '考虑重启Redis或使用内存整理工具',
      });
    }
    
    // 检查内存使用峰值
    final usedMemory = memoryStats['used_memory'] as int;
    final peakMemory = memoryStats['used_memory_peak'] as int;
    if (peakMemory > usedMemory * 1.2) {
      issues.add({
        'type': 'memory_spike',
        'severity': 'info',
        'message': '检测到内存使用峰值',
        'value': peakMemory,
        'recommendation': '监控内存使用模式，考虑优化数据结构',
      });
    }
    
    return issues;
  }

  /// 生成内存优化建议
  List<Map<String, dynamic>> generateOptimizationSuggestions(
    Map<String, dynamic> memoryStats,
    List<Map<String, dynamic>> largeKeys,
  ) {
    final suggestions = <Map<String, dynamic>>[];
    
    // 大键优化建议
    for (final key in largeKeys.take(5)) {
      suggestions.add({
        'type': 'large_key',
        'key': key['key'],
        'memory_usage': key['memory_usage'],
        'recommendation': '考虑拆分大键或使用更高效的数据结构',
        'priority': 'high',
      });
    }
    
    // 内存碎片优化建议
    final fragmentationRatio = memoryStats['mem_fragmentation_ratio'] as double;
    if (fragmentationRatio > 1.2) {
      suggestions.add({
        'type': 'fragmentation',
        'recommendation': '使用MEMORY PURGE命令释放内存碎片',
        'priority': 'medium',
      });
    }
    
    return suggestions;
  }

  /// 格式化字节大小
  String _formatBytes(int bytes) {
    if (bytes == 0) return '0 B';
    
    const units = ['B', 'KB', 'MB', 'GB', 'TB'];
    int unitIndex = 0;
    double size = bytes.toDouble();
    
    while (size >= 1024 && unitIndex < units.length - 1) {
      size /= 1024;
      unitIndex++;
    }
    
    return '${size.toStringAsFixed(2)} ${units[unitIndex]}';
  }

  /// 获取数据库统计信息
  Map<String, dynamic> getDatabaseStats(Map<String, dynamic> keyspaceInfo) {
    final stats = <String, dynamic>{};
    int totalKeys = 0;
    
    for (final entry in keyspaceInfo.entries) {
      if (entry.key.startsWith('db')) {
        final dbIndex = entry.key.substring(2);
        final dbInfo = entry.value as String;
        final parts = dbInfo.split(',');
        
        if (parts.length >= 2) {
          final keys = int.tryParse(parts[0].split('=')[1]) ?? 0;
          final expires = int.tryParse(parts[1].split('=')[1]) ?? 0;
          
          stats[dbIndex] = {
            'keys': keys,
            'expires': expires,
            'expires_ratio': expires / keys,
          };
          
          totalKeys += keys;
        }
      }
    }
    
    stats['total_keys'] = totalKeys;
    return stats;
  }

  /// 获取键类型分布
  Future<Map<String, int>> getKeyTypeDistribution(
    List<String> keys,
    Future<String> Function(String) getKeyType,
  ) async {
    final typeCount = <String, int>{};
    
    for (final key in keys) {
      try {
        final type = await getKeyType(key);
        typeCount[type] = (typeCount[type] ?? 0) + 1;
      } catch (e) {
        typeCount['unknown'] = (typeCount['unknown'] ?? 0) + 1;
      }
    }
    
    return typeCount;
  }
}