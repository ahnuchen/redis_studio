import '../services/redis_service.dart';
import 'dart:convert';

class SlowLogService {
  final RedisService _redisService;

  SlowLogService(this._redisService);

  /// 获取慢查询日志
  Future<List<Map<String, dynamic>>> getSlowLogs() async {
    try {
      final result = await _redisService.executeCommand('SLOWLOG GET');
      return _parseSlowLogs(result);
    } catch (e) {
      throw Exception('获取慢查询日志失败: $e');
    }
  }

  /// 获取慢查询日志数量
  Future<int> getSlowLogCount() async {
    try {
      final result = await _redisService.executeCommand('SLOWLOG LEN');
      return int.tryParse(result.first) ?? 0;
    } catch (e) {
      throw Exception('获取慢查询日志数量失败: $e');
    }
  }

  /// 重置慢查询日志
  Future<void> resetSlowLog() async {
    try {
      await _redisService.executeCommand('SLOWLOG RESET');
    } catch (e) {
      throw Exception('重置慢查询日志失败: $e');
    }
  }

  /// 获取慢查询配置
  Future<Map<String, dynamic>> getSlowLogConfig() async {
    try {
      final result = await _redisService.executeCommand('CONFIG GET slowlog-*');
      final config = <String, dynamic>{};
      
      for (int i = 0; i < result.length; i += 2) {
        if (i + 1 < result.length) {
          config[result[i]] = result[i + 1];
        }
      }
      
      return config;
    } catch (e) {
      throw Exception('获取慢查询配置失败: $e');
    }
  }

  /// 设置慢查询配置
  Future<void> setSlowLogConfig({
    int? maxLength,
    int? logSlowerThan,
  }) async {
    try {
      if (maxLength != null) {
        await _redisService.executeCommand('CONFIG SET slowlog-max-len $maxLength');
      }
      if (logSlowerThan != null) {
        await _redisService.executeCommand('CONFIG SET slowlog-log-slower-than $logSlowerThan');
      }
    } catch (e) {
      throw Exception('设置慢查询配置失败: $e');
    }
  }

  /// 解析慢查询日志
  List<Map<String, dynamic>> _parseSlowLogs(List<String> rawLogs) {
    final logs = <Map<String, dynamic>>[];
    
    for (final log in rawLogs) {
      // 处理每行日志
      final parts = log.split(' ');
      if (parts.length >= 4) {
        logs.add({
          'id': parts[0],
          'timestamp': int.tryParse(parts[1]) ?? 0,
          'duration': int.tryParse(parts[2]) ?? 0,
          'command': parts.sublist(3).join(' '),
          'raw': log,
        });
      }
    }
    
    return logs;
  }

  /// 按时间排序慢查询日志
  List<Map<String, dynamic>> sortSlowLogsByTime(List<Map<String, dynamic>> logs) {
    final sortedLogs = List<Map<String, dynamic>>.from(logs);
    sortedLogs.sort((a, b) => b['timestamp'].compareTo(a['timestamp']));
    return sortedLogs;
  }

  /// 按执行时间排序慢查询日志
  List<Map<String, dynamic>> sortSlowLogsByDuration(List<Map<String, dynamic>> logs) {
    final sortedLogs = List<Map<String, dynamic>>.from(logs);
    sortedLogs.sort((a, b) => b['duration'].compareTo(a['duration']));
    return sortedLogs;
  }

  /// 过滤慢查询日志
  List<Map<String, dynamic>> filterSlowLogs(
    List<Map<String, dynamic>> logs, {
    String? command,
    int? minDuration,
    int? maxDuration,
    DateTime? startTime,
    DateTime? endTime,
  }) {
    return logs.where((log) {
      bool matches = true;
      
      if (command != null && command.isNotEmpty) {
        matches = matches && log['command'].toString().toLowerCase().contains(command.toLowerCase());
      }
      
      if (minDuration != null) {
        matches = matches && log['duration'] >= minDuration;
      }
      
      if (maxDuration != null) {
        matches = matches && log['duration'] <= maxDuration;
      }
      
      if (startTime != null) {
        final logTime = DateTime.fromMillisecondsSinceEpoch(log['timestamp'] * 1000);
        matches = matches && logTime.isAfter(startTime);
      }
      
      if (endTime != null) {
        final logTime = DateTime.fromMillisecondsSinceEpoch(log['timestamp'] * 1000);
        matches = matches && logTime.isBefore(endTime);
      }
      
      return matches;
    }).toList();
  }

  /// 导出慢查询日志为JSON
  String exportToJson(List<Map<String, dynamic>> logs) {
    return json.encode(logs);
  }

  /// 导出慢查询日志为CSV
  String exportToCsv(List<Map<String, dynamic>> logs) {
    final buffer = StringBuffer();
    buffer.writeln('ID,Timestamp,Duration(ms),Command');
    
    for (final log in logs) {
      buffer.writeln('${log['id']},${log['timestamp']},${log['duration']},"${log['command']}"');
    }
    
    return buffer.toString();
  }

  /// 获取统计信息
  Map<String, dynamic> getStatistics(List<Map<String, dynamic>> logs) {
    if (logs.isEmpty) {
      return {
        'totalCount': 0,
        'avgDuration': 0,
        'maxDuration': 0,
        'minDuration': 0,
        'commandStats': {},
      };
    }
    
    final durations = logs.map((l) => l['duration'] as int).toList();
    final avgDuration = durations.reduce((a, b) => a + b) ~/ durations.length;
    final maxDuration = durations.reduce((a, b) => a > b ? a : b);
    final minDuration = durations.reduce((a, b) => a < b ? a : b);
    
    final commandStats = <String, int>{};
    for (final log in logs) {
      final command = log['command'].toString().split(' ').first;
      commandStats[command] = (commandStats[command] ?? 0) + 1;
    }
    
    return {
      'totalCount': logs.length,
      'avgDuration': avgDuration,
      'maxDuration': maxDuration,
      'minDuration': minDuration,
      'commandStats': commandStats,
    };
  }
}