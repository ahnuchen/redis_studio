import 'dart:convert';
import 'package:get/get.dart';
import 'redis_service.dart';

class SlowLogService extends GetxService {
  final RedisService _redisService = Get.find();
  final RxList<SlowLogEntry> _slowLogs = <SlowLogEntry>[].obs;
  final RxInt _slowLogMaxLen = 128.obs;
  final RxInt _slowLogThreshold = 10000.obs;
  final RxBool _isLoading = false.obs;

  List<SlowLogEntry> get slowLogs => _slowLogs;
  int get slowLogMaxLen => _slowLogMaxLen.value;
  int get slowLogThreshold => _slowLogThreshold.value;
  bool get isLoading => _isLoading.value;

  @override
  void onInit() {
    super.onInit();
    _setupSlowLogService();
  }

  void _setupSlowLogService() {
    ever(_redisService._isConnected, (connected) {
      if (connected) {
        refreshSlowLogs();
      } else {
        _slowLogs.clear();
      }
    });
  }

  Future<void> refreshSlowLogs() async {
    if (!_redisService.isConnected) return;

    _isLoading.value = true;
    try {
      await _fetchSlowLogConfig();
      await _fetchSlowLogs();
    } catch (e) {
      _slowLogs.clear();
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> _fetchSlowLogConfig() async {
    try {
      final maxLen = await _redisService.executeCommand(['CONFIG', 'GET', 'slowlog-max-len']);
      if (maxLen is List && maxLen.length >= 2) {
        _slowLogMaxLen.value = int.tryParse(maxLen[1].toString()) ?? 128;
      }

      final threshold = await _redisService.executeCommand(['CONFIG', 'GET', 'slowlog-log-slower-than']);
      if (threshold is List && threshold.length >= 2) {
        _slowLogThreshold.value = int.tryParse(threshold[1].toString()) ?? 10000;
      }
    } catch (e) {
      // Use defaults if config fetch fails
    }
  }

  Future<void> _fetchSlowLogs() async {
    try {
      final logs = await _redisService.executeCommand(['SLOWLOG', 'GET', '100']);
      if (logs is List) {
        _slowLogs.assignAll(
          logs.map((log) => SlowLogEntry.fromRedisLog(log)).toList(),
        );
      }
    } catch (e) {
      throw Exception('Failed to fetch slow logs: $e');
    }
  }

  Future<void> setSlowLogThreshold(int microseconds) async {
    try {
      final result = await _redisService.executeCommand(['CONFIG', 'SET', 'slowlog-log-slower-than', microseconds.toString()]);
      if (result == 'OK') {
        _slowLogThreshold.value = microseconds;
      }
    } catch (e) {
      throw Exception('Failed to set slow log threshold: $e');
    }
  }

  Future<void> setSlowLogMaxLen(int maxLen) async {
    try {
      final result = await _redisService.executeCommand(['CONFIG', 'SET', 'slowlog-max-len', maxLen.toString()]);
      if (result == 'OK') {
        _slowLogMaxLen.value = maxLen;
      }
    } catch (e) {
      throw Exception('Failed to set slow log max length: $e');
    }
  }

  Future<void> resetSlowLogs() async {
    try {
      await _redisService.executeCommand(['SLOWLOG', 'RESET']);
      _slowLogs.clear();
    } catch (e) {
      throw Exception('Failed to reset slow logs: $e');
    }
  }

  List<SlowLogEntry> getFilteredLogs({
    String? commandFilter,
    int? minDuration,
    int? maxDuration,
    DateTime? startTime,
    DateTime? endTime,
  }) {
    return _slowLogs.where((log) {
      if (commandFilter != null && !log.command.toLowerCase().contains(commandFilter.toLowerCase())) {
        return false;
      }
      if (minDuration != null && log.duration < minDuration) {
        return false;
      }
      if (maxDuration != null && log.duration > maxDuration) {
        return false;
      }
      if (startTime != null && log.timestamp.isBefore(startTime)) {
        return false;
      }
      if (endTime != null && log.timestamp.isAfter(endTime)) {
        return false;
      }
      return true;
    }).toList();
  }

  Future<String> exportSlowLogs({String format = 'json'}) async {
    final logs = _slowLogs;
    
    switch (format.toLowerCase()) {
      case 'json':
        return jsonEncode(logs.map((log) => log.toJson()).toList());
      case 'csv':
        return _exportToCsv(logs);
      case 'txt':
        return _exportToText(logs);
      default:
        return jsonEncode(logs.map((log) => log.toJson()).toList());
    }
  }

  String _exportToCsv(List<SlowLogEntry> logs) {
    final buffer = StringBuffer();
    buffer.writeln('ID,Timestamp,Duration (μs),Command,Client IP,Client Name');
    
    for (final log in logs) {
      buffer.writeln('${log.id},${log.timestamp.toIso8601String()},${log.duration},"${log.command}","${log.clientIP}","${log.clientName}"');
    }
    
    return buffer.toString();
  }

  String _exportToText(List<SlowLogEntry> logs) {
    final buffer = StringBuffer();
    buffer.writeln('Redis Slow Log Report');
    buffer.writeln('====================');
    buffer.writeln('Generated: ${DateTime.now()}');
    buffer.writeln();
    
    for (final log in logs) {
      buffer.writeln('ID: ${log.id}');
      buffer.writeln('Timestamp: ${log.timestamp}');
      buffer.writeln('Duration: ${log.duration} μs');
      buffer.writeln('Command: ${log.command}');
      buffer.writeln('Client IP: ${log.clientIP}');
      buffer.writeln('Client Name: ${log.clientName}');
      buffer.writeln('---');
    }
    
    return buffer.toString();
  }

  SlowLogAnalytics getAnalytics() {
    if (_slowLogs.isEmpty) {
      return SlowLogAnalytics.empty();
    }

    final totalLogs = _slowLogs.length;
    final totalDuration = _slowLogs.fold(0, (sum, log) => sum + log.duration);
    final averageDuration = totalDuration ~/ totalLogs;
    final maxDuration = _slowLogs.map((log) => log.duration).reduce((a, b) => a > b ? a : b);
    final minDuration = _slowLogs.map((log) => log.duration).reduce((a, b) => a < b ? a : b);

    final commandStats = <String, int>{};
    for (final log in _slowLogs) {
      final command = log.command.split(' ').first.toUpperCase();
      commandStats[command] = (commandStats[command] ?? 0) + 1;
    }

    final durationDistribution = <String, int>{
      '< 100ms': 0,
      '100ms - 1s': 0,
      '1s - 5s': 0,
      '> 5s': 0,
    };

    for (final log in _slowLogs) {
      final durationMs = log.duration ~/ 1000;
      if (durationMs < 100) {
        durationDistribution['< 100ms'] = (durationDistribution['< 100ms'] ?? 0) + 1;
      } else if (durationMs < 1000) {
        durationDistribution['100ms - 1s'] = (durationDistribution['100ms - 1s'] ?? 0) + 1;
      } else if (durationMs < 5000) {
        durationDistribution['1s - 5s'] = (durationDistribution['1s - 5s'] ?? 0) + 1;
      } else {
        durationDistribution['> 5s'] = (durationDistribution['> 5s'] ?? 0) + 1;
      }
    }

    return SlowLogAnalytics(
      totalLogs: totalLogs,
      averageDuration: averageDuration,
      maxDuration: maxDuration,
      minDuration: minDuration,
      commandStats: commandStats,
      durationDistribution: durationDistribution,
    );
  }

  Future<List<String>> getCommonSlowCommands() async {
    final analytics = getAnalytics();
    final sortedCommands = analytics.commandStats.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sortedCommands.take(10).map((e) => e.key).toList();
  }

  Future<List<SlowLogEntry>> getMostExpensiveCommands({int limit = 10}) async {
    final sortedLogs = List<SlowLogEntry>.from(_slowLogs)
      ..sort((a, b) => b.duration.compareTo(a.duration));
    return sortedLogs.take(limit).toList();
  }
}

class SlowLogEntry {
  final int id;
  final DateTime timestamp;
  final int duration; // microseconds
  final String command;
  final String clientIP;
  final String clientName;

  SlowLogEntry({
    required this.id,
    required this.timestamp,
    required this.duration,
    required this.command,
    required this.clientIP,
    required this.clientName,
  });

  factory SlowLogEntry.fromRedisLog(List<dynamic> log) {
    return SlowLogEntry(
      id: log[0] as int,
      timestamp: DateTime.fromMillisecondsSinceEpoch(log[1] as int),
      duration: log[2] as int,
      command: log[3].toString(),
      clientIP: log[4]?.toString() ?? '',
      clientName: log[5]?.toString() ?? '',
    );
  }

  factory SlowLogEntry.fromJson(Map<String, dynamic> json) => SlowLogEntry(
    id: json['id'],
    timestamp: DateTime.parse(json['timestamp']),
    duration: json['duration'],
    command: json['command'],
    clientIP: json['clientIP'],
    clientName: json['clientName'],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'timestamp': timestamp.toIso8601String(),
    'duration': duration,
    'command': command,
    'clientIP': clientIP,
    'clientName': clientName,
  };

  String get formattedDuration {
    if (duration < 1000) {
      return '$duration μs';
    } else if (duration < 1000000) {
      return '${duration ~/ 1000} ms';
    } else {
      return '${duration ~/ 1000000} s';
    }
  }

  String get formattedTimestamp {
    return timestamp.toString().substring(0, 19);
  }
}

class SlowLogAnalytics {
  final int totalLogs;
  final int averageDuration;
  final int maxDuration;
  final int minDuration;
  final Map<String, int> commandStats;
  final Map<String, int> durationDistribution;

  SlowLogAnalytics({
    required this.totalLogs,
    required this.averageDuration,
    required this.maxDuration,
    required this.minDuration,
    required this.commandStats,
    required this.durationDistribution,
  });

  factory SlowLogAnalytics.empty() => SlowLogAnalytics(
    totalLogs: 0,
    averageDuration: 0,
    maxDuration: 0,
    minDuration: 0,
    commandStats: {},
    durationDistribution: {},
  );

  factory SlowLogAnalytics.fromJson(Map<String, dynamic> json) => SlowLogAnalytics(
    totalLogs: json['totalLogs'],
    averageDuration: json['averageDuration'],
    maxDuration: json['maxDuration'],
    minDuration: json['minDuration'],
    commandStats: Map<String, int>.from(json['commandStats']),
    durationDistribution: Map<String, int>.from(json['durationDistribution']),
  );

  Map<String, dynamic> toJson() => {
    'totalLogs': totalLogs,
    'averageDuration': averageDuration,
    'maxDuration': maxDuration,
    'minDuration': minDuration,
    'commandStats': commandStats,
    'durationDistribution': durationDistribution,
  };
}