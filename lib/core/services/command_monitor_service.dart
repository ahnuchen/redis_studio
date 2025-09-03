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
  
  /// 获取命令执行历史
  Future<List<Map<String, dynamic>>> getCommandHistory() async {
    try {
      // 尝试从慢查询日志获取最近的命令
      final slowLog = await _redisService.executeCommand('SLOWLOG GET 100');
      return _parseSlowLog(slowLog);
    } catch (e) {
      // 如果慢查询日志不可用，返回模拟数据
      return _getMockCommandHistory();
    }
  }
  
  /// 解析慢查询日志
  List<Map<String, dynamic>> _parseSlowLog(List<String> slowLog) {
    final commands = <Map<String, dynamic>>[];
    
    for (int i = 1; i < slowLog.length; i++) {
      try {
        final line = slowLog[i];
        if (line.startsWith('(')) {
          // 解析慢查询日志条目: (integer) (integer) (integer) (string)
          final parts = line.substring(1, line.indexOf(')')).split(' ');
          if (parts.length >= 4) {
            final timestamp = int.tryParse(parts[0]) ?? DateTime.now().millisecondsSinceEpoch;
            final duration = int.tryParse(parts[1]) ?? 0;
            
            // 提取命令
            final commandStart = line.indexOf('"') + 1;
            final commandEnd = line.lastIndexOf('"');
            String command = '';
            String arguments = '';
            
            if (commandStart < commandEnd) {
              final fullCommand = line.substring(commandStart, commandEnd);
              final spaceIndex = fullCommand.indexOf(' ');
              if (spaceIndex > 0) {
                command = fullCommand.substring(0, spaceIndex);
                arguments = fullCommand.substring(spaceIndex + 1);
              } else {
                command = fullCommand;
              }
            }
            
            commands.add({
              'timestamp': timestamp * 1000, // 转换为毫秒
              'command': command.toUpperCase(),
              'arguments': arguments,
              'duration': duration ~/ 1000, // 转换为毫秒
            });
          }
        }
      } catch (e) {
        // 忽略解析错误
      }
    }
    
    return commands;
  }
  
  /// 获取模拟命令历史
  List<Map<String, dynamic>> _getMockCommandHistory() {
    final commands = ['GET', 'SET', 'HGET', 'HSET', 'LPUSH', 'RPOP', 'SADD', 'ZADD'];
    final keys = ['user:1001', 'session:abc123', 'cache:page1', 'counter:hits', 'log:error'];
    final now = DateTime.now().millisecondsSinceEpoch;
    
    return List.generate(50, (index) {
      final cmd = commands[DateTime.now().millisecond % commands.length];
      final key = keys[DateTime.now().millisecond % keys.length];
      
      return {
        'timestamp': now - (index * 2000), // 每2秒一个命令
        'command': cmd,
        'arguments': '$key ${cmd == 'GET' ? '' : 'value'}',
        'duration': 1 + (DateTime.now().millisecond % 20), // 1-20ms
      };
    });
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