import '../services/redis_service.dart';
import 'dart:convert';

class CommandMonitorService {
  final RedisService _redisService;
  
  CommandMonitorService(this._redisService);
  
  /// 获取命令统计信息
  Future<Map<String, dynamic>> getCommandStats() async {
    try {
      final result = await _redisService.executeCommand('INFO COMMANDSTATS');
      return _parseCommandStats(result.first);
    } catch (e) {
      throw Exception('获取命令统计失败: $e');
    }
  }
  
  /// 获取实时监控信息
  Future<List<Map<String, dynamic>>> getMonitorInfo() async {
    try {
      // 使用MONITOR命令获取实时信息
      // 注意：MONITOR命令会严重影响性能，这里使用INFO命令替代
      final result = await _redisService.executeCommand('INFO STATS');
      return _parseMonitorInfo(result.first);
    } catch (e) {
      throw Exception('获取监控信息失败: $e');
    }
  }
  
  /// 解析命令统计信息
  Map<String, dynamic> _parseCommandStats(String stats) {
    final statsMap = <String, dynamic>{};
    final lines = stats.split('\r\n');
    
    for (final line in lines) {
      if (line.startsWith('cmdstat_')) {
        final parts = line.split(':');
        if (parts.length >= 2) {
          final command = parts[0].replaceFirst('cmdstat_', '');
          final details = parts[1].split(',');
          
          final commandStats = <String, dynamic>{};
          for (final detail in details) {
            final detailParts = detail.split('=');
            if (detailParts.length >= 2) {
              commandStats[detailParts[0]] = int.tryParse(detailParts[1]) ?? 0;
            }
          }
          
          statsMap[command] = commandStats;
        }
      }
    }
    
    return statsMap;
  }
  
  /// 解析监控信息
  List<Map<String, dynamic>> _parseMonitorInfo(String stats) {
    final monitorList = <Map<String, dynamic>>[];
    final lines = stats.split('\r\n');
    
    for (final line in lines) {
      if (line.contains(':')) {
        final parts = line.split(':');
        if (parts.length >= 2) {
          monitorList.add({
            'metric': parts[0],
            'value': int.tryParse(parts[1]) ?? parts[1],
          });
        }
      }
    }
    
    return monitorList;
  }
  
  /// 获取命令执行历史 (模拟)
  Future<List<Map<String, dynamic>>> getCommandHistory() async {
    // 在实际应用中，可以通过AOF或慢查询日志获取
    // 这里返回模拟数据
    return [
      {
        'timestamp': DateTime.now().millisecondsSinceEpoch - 1000,
        'command': 'GET',
        'arguments': 'user:1001',
        'duration': 5,
      },
      {
        'timestamp': DateTime.now().millisecondsSinceEpoch - 2000,
        'command': 'SET',
        'arguments': 'user:1001 profile',
        'duration': 8,
      },
      {
        'timestamp': DateTime.now().millisecondsSinceEpoch - 3000,
        'command': 'HGETALL',
        'arguments': 'user:1001',
        'duration': 12,
      },
    ];
  }
  
  /// 过滤命令历史
  List<Map<String, dynamic>> filterCommandHistory(
    List<Map<String, dynamic>> commands, {
    String? commandType,
    int? minDuration,
    int? maxDuration,
    DateTime? startTime,
    DateTime? endTime,
  }) {
    return commands.where((cmd) {
      bool matches = true;
      
      if (commandType != null && commandType.isNotEmpty) {
        matches = matches && cmd['command'].toString().toUpperCase() == commandType.toUpperCase();
      }
      
      if (minDuration != null) {
        matches = matches && cmd['duration'] >= minDuration;
      }
      
      if (maxDuration != null) {
        matches = matches && cmd['duration'] <= maxDuration;
      }
      
      if (startTime != null) {
        final cmdTime = DateTime.fromMillisecondsSinceEpoch(cmd['timestamp']);
        matches = matches && cmdTime.isAfter(startTime);
      }
      
      if (endTime != null) {
        final cmdTime = DateTime.fromMillisecondsSinceEpoch(cmd['timestamp']);
        matches = matches && cmdTime.isBefore(endTime);
      }
      
      return matches;
    }).toList();
  }
  
  /// 获取命令统计摘要
  Map<String, dynamic> getCommandSummary(List<Map<String, dynamic>> commands) {
    if (commands.isEmpty) {
      return {
        'totalCommands': 0,
        'avgDuration': 0,
        'maxDuration': 0,
        'minDuration': 0,
        'commandCounts': {},
      };
    }
    
    final durations = commands.map((c) => c['duration'] as int).toList();
    final avgDuration = durations.reduce((a, b) => a + b) ~/ durations.length;
    final maxDuration = durations.reduce((a, b) => a > b ? a : b);
    final minDuration = durations.reduce((a, b) => a < b ? a : b);
    
    final commandCounts = <String, int>{};
    for (final cmd in commands) {
      final command = cmd['command'].toString();
      commandCounts[command] = (commandCounts[command] ?? 0) + 1;
    }
    
    return {
      'totalCommands': commands.length,
      'avgDuration': avgDuration,
      'maxDuration': maxDuration,
      'minDuration': minDuration,
      'commandCounts': commandCounts,
    };
  }
  
  /// 导出命令历史为JSON
  String exportToJson(List<Map<String, dynamic>> commands) {
    return jsonEncode(commands);
  }
  
  /// 导出命令历史为CSV
  String exportToCsv(List<Map<String, dynamic>> commands) {
    final buffer = StringBuffer();
    buffer.writeln('Timestamp,Command,Arguments,Duration(ms)');
    
    for (final cmd in commands) {
      final timestamp = DateTime.fromMillisecondsSinceEpoch(cmd['timestamp']);
      buffer.writeln('${timestamp.toIso8601String()},${cmd['command']},"${cmd['arguments']}",${cmd['duration']}');
    }
    
    return buffer.toString();
  }
}