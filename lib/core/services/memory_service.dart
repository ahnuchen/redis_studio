import 'dart:convert';
import 'dart:io';
import 'package:get/get.dart';
import 'redis_service.dart';

class MemoryService extends GetxService {
  final RedisService _redisService = Get.find();
  final RxMap<String, dynamic> _serverInfo = <String, dynamic>{}.obs;
  final RxList<MemoryKeyInfo> _memoryKeys = <MemoryKeyInfo>[].obs;
  final RxBool _isAnalyzing = false.obs;
  final RxString _analysisStatus = ''.obs;

  Map<String, dynamic> get serverInfo => _serverInfo;
  List<MemoryKeyInfo> get memoryKeys => _memoryKeys;
  bool get isAnalyzing => _isAnalyzing.value;
  String get analysisStatus => _analysisStatus.value;

  @override
  void onInit() {
    super.onInit();
    _setupMemoryService();
  }

  void _setupMemoryService() {
    // Listen to connection changes
    ever(_redisService._isConnected, (connected) {
      if (connected) {
        refreshMemoryInfo();
      } else {
        _serverInfo.clear();
        _memoryKeys.clear();
      }
    });
  }

  Future<void> refreshMemoryInfo() async {
    if (!_redisService.isConnected) return;

    try {
      await _fetchServerInfo();
      await _analyzeMemory();
    } catch (e) {
      _analysisStatus.value = 'Failed to refresh memory info: $e';
    }
  }

  Future<void> _fetchServerInfo() async {
    try {
      final info = await _redisService.executeCommand(['INFO', 'memory']);
      if (info != null) {
        _serverInfo.assignAll(_parseInfo(info.toString()));
      }
    } catch (e) {
      throw Exception('Failed to fetch server info: $e');
    }
  }

  Future<void> _analyzeMemory() async {
    _isAnalyzing.value = true;
    _analysisStatus.value = 'Analyzing memory usage...';

    try {
      final keys = await _getAllKeysWithMemory();
      _memoryKeys.assignAll(keys);
      _analysisStatus.value = 'Memory analysis completed';
    } catch (e) {
      _analysisStatus.value = 'Memory analysis failed: $e';
    } finally {
      _isAnalyzing.value = false;
    }
  }

  Future<List<MemoryKeyInfo>> _getAllKeysWithMemory() async {
    final keys = <MemoryKeyInfo>[];
    
    // Get all keys
    final allKeys = await _redisService.executeCommand(['KEYS', '*']);
    if (allKeys is List) {
      const batchSize = 100;
      
      for (var i = 0; i < allKeys.length; i += batchSize) {
        final batch = allKeys.skip(i).take(batchSize).toList();
        final batchResults = await _processKeyBatch(batch);
        keys.addAll(batchResults);
      }
    }
    
    // Sort by memory usage
    keys.sort((a, b) => b.memory.compareTo(a.memory));
    return keys;
  }

  Future<List<MemoryKeyInfo>> _processKeyBatch(List<dynamic> keys) async {
    final results = <MemoryKeyInfo>[];
    
    for (final key in keys) {
      try {
        final keyStr = key.toString();
        final type = await _getKeyType(keyStr);
        final memory = await _getKeyMemory(keyStr);
        final ttl = await _getKeyTTL(keyStr);
        
        results.add(MemoryKeyInfo(
          key: keyStr,
          type: type,
          memory: memory,
          ttl: ttl,
        ));
      } catch (e) {
        continue;
      }
    }
    
    return results;
  }

  Future<String> _getKeyType(String key) async {
    try {
      final type = await _redisService.executeCommand(['TYPE', key]);
      return type?.toString() ?? 'unknown';
    } catch (e) {
      return 'unknown';
    }
  }

  Future<int> _getKeyMemory(String key) async {
    try {
      final memory = await _redisService.executeCommand(['MEMORY', 'USAGE', key]);
      return memory is int ? memory : 0;
    } catch (e) {
      return 0;
    }
  }

  Future<int> _getKeyTTL(String key) async {
    try {
      final ttl = await _redisService.executeCommand(['TTL', key]);
      return ttl is int ? ttl : -1;
    } catch (e) {
      return -1;
    }
  }

  Map<String, dynamic> _parseInfo(String info) {
    final parsed = <String, dynamic>{};
    final lines = info.split('\n');
    
    String currentSection = '';
    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.startsWith('#')) {
        currentSection = trimmed.substring(1).trim();
        parsed[currentSection] = <String, dynamic>{};
      } else if (trimmed.contains(':')) {
        final parts = trimmed.split(':');
        if (parts.length >= 2) {
          final key = parts[0];
          final value = parts[1];
          
          // Try to parse numeric values
          final numericValue = _parseNumericValue(value);
          if (currentSection.isNotEmpty) {
            parsed[currentSection][key] = numericValue;
          } else {
            parsed[key] = numericValue;
          }
        }
      }
    }
    
    return parsed;
  }

  dynamic _parseNumericValue(String value) {
    final trimmed = value.trim();
    
    // Handle memory units (B, KB, MB, GB)
    final memoryRegex = RegExp(r'^(\d+(?:\.\d+)?)([BKMG]?)$');
    final memoryMatch = memoryRegex.firstMatch(trimmed);
    if (memoryMatch != null) {
      final num = double.parse(memoryMatch.group(1)!);
      final unit = memoryMatch.group(2);
      
      switch (unit) {
        case 'K':
          return (num * 1024).toInt();
        case 'M':
          return (num * 1024 * 1024).toInt();
        case 'G':
          return (num * 1024 * 1024 * 1024).toInt();
        default:
          return num.toInt();
      }
    }
    
    // Try to parse as integer
    if (RegExp(r'^\d+$').hasMatch(trimmed)) {
      return int.parse(trimmed);
    }
    
    // Try to parse as double
    if (RegExp(r'^\d+\.\d+$').hasMatch(trimmed)) {
      return double.parse(trimmed);
    }
    
    return trimmed;
  }

  Future<List<MemoryKeyInfo>> getTopMemoryKeys({int limit = 100}) async {
    await _ensureMemoryAnalysis();
    return _memoryKeys.take(limit).toList();
  }

  Future<List<MemoryKeyInfo>> getKeysByType(String type, {int limit = 100}) async {
    await _ensureMemoryAnalysis();
    return _memoryKeys.where((key) => key.type == type).take(limit).toList();
  }

  Future<List<MemoryKeyInfo>> searchKeys(String pattern) async {
    await _ensureMemoryAnalysis();
    final regex = RegExp(pattern.replaceAll('*', '.*'), caseSensitive: false);
    return _memoryKeys.where((key) => regex.hasMatch(key.key)).toList();
  }

  Future<MemoryAnalysisResult> getMemoryAnalysis() async {
    await _ensureMemoryAnalysis();
    
    final typeStats = <String, int>{};
    final totalMemory = _memoryKeys.fold(0, (sum, key) => sum + key.memory);
    
    for (final key in _memoryKeys) {
      typeStats[key.type] = (typeStats[key.type] ?? 0) + key.memory;
    }
    
    return MemoryAnalysisResult(
      totalKeys: _memoryKeys.length,
      totalMemory: totalMemory,
      typeStats: typeStats,
      topKeys: _memoryKeys.take(10).toList(),
    );
  }

  Future<void> _ensureMemoryAnalysis() async {
    if (_memoryKeys.isEmpty && _redisService.isConnected) {
      await _analyzeMemory();
    }
  }

  Future<void> exportMemoryReport(String filePath) async {
    try {
      final analysis = await getMemoryAnalysis();
      final report = _generateMemoryReport(analysis);
      
      await File(filePath).writeAsString(report);
    } catch (e) {
      throw Exception('Failed to export memory report: $e');
    }
  }

  String _generateMemoryReport(MemoryAnalysisResult analysis) {
    final buffer = StringBuffer();
    
    buffer.writeln('Redis Memory Analysis Report');
    buffer.writeln('============================');
    buffer.writeln('Generated: ${DateTime.now()}');
    buffer.writeln();
    
    buffer.writeln('Summary:');
    buffer.writeln('  Total Keys: ${analysis.totalKeys}');
    buffer.writeln('  Total Memory: ${_formatBytes(analysis.totalMemory)}');
    buffer.writeln();
    
    buffer.writeln('Memory by Type:');
    analysis.typeStats.forEach((type, memory) {
      buffer.writeln('  $type: ${_formatBytes(memory)}');
    });
    buffer.writeln();
    
    buffer.writeln('Top Memory Keys:');
    for (final key in analysis.topKeys) {
      buffer.writeln('  ${key.key}: ${_formatBytes(key.memory)} (${key.type})');
    }
    
    return buffer.toString();
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB';
    return '${(bytes / 1024 / 1024 / 1024).toStringAsFixed(1)} GB';
  }

  Future<void> cleanupMemory() async {
    try {
      // Clean expired keys
      await _redisService.executeCommand(['EVAL', '''
        local keys = redis.call('keys', '*')
        local deleted = 0
        for i=1,#keys do
          if redis.call('ttl', keys[i]) == -2 then
            redis.call('del', keys[i])
            deleted = deleted + 1
          end
        end
        return deleted
      ''', '0']);
      
      await refreshMemoryInfo();
    } catch (e) {
      throw Exception('Failed to cleanup memory: $e');
    }
  }

  Future<MemoryUsageTrend> getMemoryUsageTrend({Duration period = const Duration(hours: 24)}) async {
    // This would need persistent storage for historical data
    // For now, return current usage
    final analysis = await getMemoryAnalysis();
    return MemoryUsageTrend(
      currentUsage: analysis.totalMemory,
      peakUsage: analysis.totalMemory,
      averageUsage: analysis.totalMemory,
      timestamp: DateTime.now(),
    );
  }
}

class MemoryKeyInfo {
  final String key;
  final String type;
  final int memory;
  final int ttl;

  MemoryKeyInfo({
    required this.key,
    required this.type,
    required this.memory,
    required this.ttl,
  });

  factory MemoryKeyInfo.fromJson(Map<String, dynamic> json) => MemoryKeyInfo(
    key: json['key'],
    type: json['type'],
    memory: json['memory'],
    ttl: json['ttl'],
  );

  Map<String, dynamic> toJson() => {
    'key': key,
    'type': type,
    'memory': memory,
    'ttl': ttl,
  };

  bool get hasTtl => ttl > 0;
  bool get isExpired => ttl == 0;
  bool get isPersistent => ttl == -1;
}

class MemoryAnalysisResult {
  final int totalKeys;
  final int totalMemory;
  final Map<String, int> typeStats;
  final List<MemoryKeyInfo> topKeys;
  final DateTime timestamp;

  MemoryAnalysisResult({
    required this.totalKeys,
    required this.totalMemory,
    required this.typeStats,
    required this.topKeys,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  factory MemoryAnalysisResult.fromJson(Map<String, dynamic> json) => MemoryAnalysisResult(
    totalKeys: json['totalKeys'],
    totalMemory: json['totalMemory'],
    typeStats: Map<String, int>.from(json['typeStats']),
    topKeys: List<MemoryKeyInfo>.from(
      json['topKeys'].map((x) => MemoryKeyInfo.fromJson(x)),
    ),
    timestamp: DateTime.parse(json['timestamp']),
  );

  Map<String, dynamic> toJson() => {
    'totalKeys': totalKeys,
    'totalMemory': totalMemory,
    'typeStats': typeStats,
    'topKeys': topKeys.map((x) => x.toJson()).toList(),
    'timestamp': timestamp.toIso8601String(),
  };
}

class MemoryUsageTrend {
  final int currentUsage;
  final int peakUsage;
  final int averageUsage;
  final DateTime timestamp;

  MemoryUsageTrend({
    required this.currentUsage,
    required this.peakUsage,
    required this.averageUsage,
    required this.timestamp,
  });

  factory MemoryUsageTrend.fromJson(Map<String, dynamic> json) => MemoryUsageTrend(
    currentUsage: json['currentUsage'],
    peakUsage: json['peakUsage'],
    averageUsage: json['averageUsage'],
    timestamp: DateTime.parse(json['timestamp']),
  );

  Map<String, dynamic> toJson() => {
    'currentUsage': currentUsage,
    'peakUsage': peakUsage,
    'averageUsage': averageUsage,
    'timestamp': timestamp.toIso8601String(),
  };
}