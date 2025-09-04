import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';

class CommandLogEntry {
  final String id;
  final String command;
  final List<String> args;
  final DateTime timestamp;
  final Duration executionTime;
  final bool success;
  final String? result;
  final String? error;
  final String connectionId;
  final int database;
  
  const CommandLogEntry({
    required this.id,
    required this.command,
    required this.args,
    required this.timestamp,
    required this.executionTime,
    required this.success,
    this.result,
    this.error,
    required this.connectionId,
    required this.database,
  });
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'command': command,
      'args': args,
      'timestamp': timestamp.toIso8601String(),
      'executionTime': executionTime.inMilliseconds,
      'success': success,
      'result': result,
      'error': error,
      'connectionId': connectionId,
      'database': database,
    };
  }
  
  factory CommandLogEntry.fromJson(Map<String, dynamic> json) {
    return CommandLogEntry(
      id: json['id'] as String,
      command: json['command'] as String,
      args: List<String>.from(json['args'] as List),
      timestamp: DateTime.parse(json['timestamp'] as String),
      executionTime: Duration(milliseconds: json['executionTime'] as int),
      success: json['success'] as bool,
      result: json['result'] as String?,
      error: json['error'] as String?,
      connectionId: json['connectionId'] as String,
      database: json['database'] as int,
    );
  }
  
  String get fullCommand => args.isEmpty ? command : '$command ${args.join(' ')}';
  String get formattedTimestamp => DateFormat('yyyy-MM-dd HH:mm:ss.SSS').format(timestamp);
  String get formattedExecutionTime => '${executionTime.inMilliseconds}ms';
}

class CommandLogService {
  static const String _logFileName = 'command_log.json';
  static const int _maxLogEntries = 10000;
  static const Duration _cleanupInterval = Duration(hours: 24);
  
  final List<CommandLogEntry> _logEntries = [];
  final Map<String, CommandLogEntry> _resultCache = {};
  final StreamController<CommandLogEntry> _logController = 
      StreamController<CommandLogEntry>.broadcast();
  
  List<CommandLogEntry> get logEntries => List.unmodifiable(_logEntries);
  Stream<CommandLogEntry> get logStream => _logController.stream;
  
  Timer? _cleanupTimer;
  bool _isInitialized = false;
  
  CommandLogService() {
    _startCleanupTimer();
  }
  
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      await _loadLogEntries();
      _isInitialized = true;
      
      if (kDebugMode) {
        print('命令日志服务初始化完成，加载了 ${_logEntries.length} 条日志');
      }
    } catch (e) {
      if (kDebugMode) {
        print('命令日志服务初始化失败: $e');
      }
    }
  }
  
  void logCommand({
    required String command,
    required List<String> args,
    required Duration executionTime,
    required bool success,
    String? result,
    String? error,
    required String connectionId,
    required int database,
  }) {
    final entry = CommandLogEntry(
      id: _generateId(),
      command: command,
      args: args,
      timestamp: DateTime.now(),
      executionTime: executionTime,
      success: success,
      result: result,
      error: error,
      connectionId: connectionId,
      database: database,
    );
    
    _logEntries.add(entry);
    
    // 缓存结果
    if (success && result != null) {
      _resultCache[entry.fullCommand] = entry;
    }
    
    // 限制日志条目数量
    if (_logEntries.length > _maxLogEntries) {
      _logEntries.removeRange(0, _logEntries.length - _maxLogEntries);
    }
    
    // 通知监听器
    _logController.add(entry);
    
    // 异步保存到文件
    _saveLogEntries();
    
    if (kDebugMode) {
      print('记录命令: ${entry.fullCommand} (${entry.formattedExecutionTime})');
    }
  }
  
  List<CommandLogEntry> getRecentLogs({int limit = 100}) {
    return _logEntries.take(limit).toList();
  }
  
  List<CommandLogEntry> getLogsByCommand(String command, {int limit = 100}) {
    return _logEntries
        .where((entry) => entry.command.toLowerCase() == command.toLowerCase())
        .take(limit)
        .toList();
  }
  
  List<CommandLogEntry> getLogsByTimeRange(DateTime start, DateTime end) {
    return _logEntries
        .where((entry) => entry.timestamp.isAfter(start) && entry.timestamp.isBefore(end))
        .toList();
  }
  
  List<CommandLogEntry> getFailedLogs({int limit = 100}) {
    return _logEntries
        .where((entry) => !entry.success)
        .take(limit)
        .toList();
  }
  
  List<CommandLogEntry> getSlowLogs(Duration threshold, {int limit = 100}) {
    return _logEntries
        .where((entry) => entry.executionTime > threshold)
        .take(limit)
        .toList();
  }
  
  CommandLogEntry? getCachedResult(String command, List<String> args) {
    final fullCommand = args.isEmpty ? command : '$command ${args.join(' ')}';
    return _resultCache[fullCommand];
  }
  
  Map<String, dynamic> getCommandStatistics() {
    final commandCounts = <String, int>{};
    final commandTimes = <String, List<int>>{};
    final successCounts = <String, int>{};
    final failureCounts = <String, int>{};
    
    for (final entry in _logEntries) {
      final cmd = entry.command;
      
      // 命令计数
      commandCounts[cmd] = (commandCounts[cmd] ?? 0) + 1;
      
      // 执行时间统计
      commandTimes.putIfAbsent(cmd, () => []);
      commandTimes[cmd]!.add(entry.executionTime.inMilliseconds);
      
      // 成功/失败统计
      if (entry.success) {
        successCounts[cmd] = (successCounts[cmd] ?? 0) + 1;
      } else {
        failureCounts[cmd] = (failureCounts[cmd] ?? 0) + 1;
      }
    }
    
    // 计算平均执行时间
    final avgTimes = <String, double>{};
    commandTimes.forEach((cmd, times) {
      avgTimes[cmd] = times.reduce((a, b) => a + b) / times.length;
    });
    
    return {
      'totalCommands': _logEntries.length,
      'uniqueCommands': commandCounts.length,
      'commandCounts': commandCounts,
      'averageExecutionTimes': avgTimes,
      'successCounts': successCounts,
      'failureCounts': failureCounts,
      'successRate': _logEntries.isNotEmpty 
          ? (_logEntries.where((e) => e.success).length / _logEntries.length * 100) 
          : 0.0,
    };
  }
  
  List<Map<String, dynamic>> getTopCommands({int limit = 10}) {
    final stats = getCommandStatistics();
    final commandCounts = stats['commandCounts'] as Map<String, int>;
    
    return commandCounts.entries
        .map((entry) => {
              'command': entry.key,
              'count': entry.value,
              'avgTime': stats['averageExecutionTimes'][entry.key] as double? ?? 0.0,
            })
        .toList()
        ..sort((a, b) => (b['count'] as int).compareTo(a['count'] as int))
        ..take(limit);
  }
  
  List<Map<String, dynamic>> getSlowestCommands({int limit = 10}) {
    final stats = getCommandStatistics();
    final avgTimes = stats['averageExecutionTimes'] as Map<String, double>;
    
    return avgTimes.entries
        .map((entry) => {
              'command': entry.key,
              'avgTime': entry.value,
              'count': stats['commandCounts'][entry.key] as int? ?? 0,
            })
        .toList()
        ..sort((a, b) => (b['avgTime'] as double).compareTo(a['avgTime'] as double))
        ..take(limit);
  }
  
  Future<void> clearLogs() async {
    _logEntries.clear();
    _resultCache.clear();
    await _saveLogEntries();
    
    if (kDebugMode) {
      print('命令日志已清空');
    }
  }
  
  Future<void> exportLogs(String filePath) async {
    final file = File(filePath);
    final jsonData = _logEntries.map((entry) => entry.toJson()).toList();
    await file.writeAsString(jsonEncode(jsonData));
    
    if (kDebugMode) {
      print('导出 ${_logEntries.length} 条命令日志到 $filePath');
    }
  }
  
  Future<void> importLogs(String filePath) async {
    try {
      final file = File(filePath);
      final content = await file.readAsString();
      final List<dynamic> jsonData = jsonDecode(content);
      
      final importedEntries = jsonData
          .map((json) => CommandLogEntry.fromJson(json as Map<String, dynamic>))
          .toList();
      
      _logEntries.addAll(importedEntries);
      
      // 按时间戳排序
      _logEntries.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      
      // 限制日志条目数量
      if (_logEntries.length > _maxLogEntries) {
        _logEntries.removeRange(0, _logEntries.length - _maxLogEntries);
      }
      
      await _saveLogEntries();
      
      if (kDebugMode) {
        print('导入 ${importedEntries.length} 条命令日志');
      }
    } catch (e) {
      if (kDebugMode) {
        print('导入命令日志失败: $e');
      }
      rethrow;
    }
  }
  
  void _startCleanupTimer() {
    _cleanupTimer = Timer.periodic(_cleanupInterval, (_) {
      _cleanupOldEntries();
    });
  }
  
  void _cleanupOldEntries() {
    final oneWeekAgo = DateTime.now().subtract(const Duration(days: 7));
    final originalLength = _logEntries.length;
    _logEntries.removeWhere((entry) => entry.timestamp.isBefore(oneWeekAgo));
    final removedCount = originalLength - _logEntries.length;
    
    if (removedCount > 0) {
      _saveLogEntries();
      
      if (kDebugMode) {
        print('清理了 $removedCount 条过期命令日志');
      }
    }
  }
  
  Future<void> _loadLogEntries() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$_logFileName');
      
      if (await file.exists()) {
        final content = await file.readAsString();
        final List<dynamic> jsonData = jsonDecode(content);
        
        _logEntries.clear();
        _logEntries.addAll(
          jsonData.map((json) => CommandLogEntry.fromJson(json as Map<String, dynamic>)),
        );
        
        // 按时间戳排序（最新的在前）
        _logEntries.sort((a, b) => b.timestamp.compareTo(a.timestamp));
        
        // 构建结果缓存
        for (final entry in _logEntries) {
          if (entry.success && entry.result != null) {
            _resultCache[entry.fullCommand] = entry;
          }
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('加载命令日志失败: $e');
      }
    }
  }
  
  Future<void> _saveLogEntries() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$_logFileName');
      
      final jsonData = _logEntries.map((entry) => entry.toJson()).toList();
      await file.writeAsString(jsonEncode(jsonData));
    } catch (e) {
      if (kDebugMode) {
        print('保存命令日志失败: $e');
      }
    }
  }
  
  String _generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString() + 
           '_' + 
           (logEntries.length + 1).toString();
  }
  
  void dispose() {
    _cleanupTimer?.cancel();
    _logController.close();
  }
}