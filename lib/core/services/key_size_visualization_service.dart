import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../../models/redis_key.dart';

class KeySizeVisualizationService {
  static const int _maxSampleKeys = 1000;
  static const Duration _analysisTimeout = Duration(seconds: 30);
  
  List<Map<String, dynamic>> _keySizeData = [];
  Map<String, int> _typeDistribution = {};
  int _totalMemory = 0;
  int _totalKeys = 0;
  DateTime _lastAnalysis = DateTime.now();
  
  List<Map<String, dynamic>> get keySizeData => List.unmodifiable(_keySizeData);
  Map<String, int> get typeDistribution => Map.unmodifiable(_typeDistribution);
  int get totalMemory => _totalMemory;
  int get totalKeys => _totalKeys;
  DateTime get lastAnalysis => _lastAnalysis;
  
  Future<bool> analyzeKeySizes(
    List<RedisKey> keys,
    Future<int?> Function(String) getKeySize,
  ) async {
    try {
      _keySizeData.clear();
      _typeDistribution.clear();
      _totalMemory = 0;
      _totalKeys = 0;
      
      // 限制分析的键数量以提高性能
      final sampleKeys = keys.length > _maxSampleKeys 
          ? keys.take(_maxSampleKeys).toList() 
          : keys;
      
      final futures = <Future<Map<String, dynamic>>>[];
      
      for (final key in sampleKeys) {
        futures.add(_analyzeKey(key, getKeySize));
      }
      
      // 使用超时限制分析时间
      final results = await Future.wait(futures).timeout(_analysisTimeout);
      
      for (final result in results) {
        if (result['size'] != null && result['size'] > 0) {
          _keySizeData.add(result);
          _totalMemory += result['size'] as int;
          _totalKeys++;
          
          // 更新类型分布
          final type = result['type'] as String;
          _typeDistribution[type] = (_typeDistribution[type] ?? 0) + 1;
        }
      }
      
      // 按大小排序
      _keySizeData.sort((a, b) => (b['size'] as int).compareTo(a['size'] as int));
      
      _lastAnalysis = DateTime.now();
      
      if (kDebugMode) {
        print('键大小分析完成: 共分析 $_totalKeys 个键, 总内存使用: ${_formatBytes(_totalMemory)}');
      }
      
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('键大小分析失败: $e');
      }
      return false;
    }
  }
  
  Future<Map<String, dynamic>> _analyzeKey(
    RedisKey key,
    Future<int?> Function(String) getKeySize,
  ) async {
    try {
      final size = await getKeySize(key.key);
      
      return {
        'key': key.key,
        'type': key.type,
        'size': size ?? 0,
        'ttl': key.ttl,
        'database': key.database,
      };
    } catch (e) {
      return {
        'key': key.key,
        'type': key.type,
        'size': 0,
        'ttl': key.ttl,
        'database': key.database,
      };
    }
  }
  
  List<Map<String, dynamic>> getLargestKeys(int count) {
    return _keySizeData.take(count).toList();
  }
  
  List<Map<String, dynamic>> getKeysBySizeRange(int minSize, int maxSize) {
    return _keySizeData.where((key) {
      final size = key['size'] as int;
      return size >= minSize && size <= maxSize;
    }).toList();
  }
  
  List<Map<String, dynamic>> getKeysByType(String type) {
    return _keySizeData.where((key) => key['type'] == type).toList();
  }
  
  Map<String, dynamic> getSizeDistribution() {
    const sizeRanges = [
      {'name': '微小 (< 1KB)', 'min': 0, 'max': 1024},
      {'name': '小 (1KB - 10KB)', 'min': 1024, 'max': 10240},
      {'name': '中 (10KB - 100KB)', 'min': 10240, 'max': 102400},
      {'name': '大 (100KB - 1MB)', 'min': 102400, 'max': 1048576},
      {'name': '巨大 (> 1MB)', 'min': 1048576, 'max': double.infinity},
    ];
    
    final distribution = <String, int>{};
    
    for (final range in sizeRanges) {
      final count = _keySizeData.where((key) {
        final size = key['size'] as int;
        return size >= (range['min'] as num) && size < (range['max'] as num);
      }).length;
      
      distribution[range['name'] as String] = count;
    }
    
    return distribution;
  }
  
  List<Map<String, dynamic>> getMemoryUsageByType() {
    final memoryByType = <String, int>{};
    
    for (final keyData in _keySizeData) {
      final type = keyData['type'] as String;
      final size = keyData['size'] as int;
      memoryByType[type] = (memoryByType[type] ?? 0) + size;
    }
    
    // 转换为百分比
    final result = <Map<String, dynamic>>[];
    for (final entry in memoryByType.entries) {
      final percentage = _totalMemory > 0 ? (entry.value / _totalMemory * 100) : 0;
      result.add({
        'type': entry.key,
        'memory': entry.value,
        'percentage': percentage,
        'formattedMemory': _formatBytes(entry.value),
      });
    }
    
    // 按内存使用量排序
    result.sort((a, b) => (b['memory'] as int).compareTo(a['memory'] as int));
    
    return result;
  }
  
  String _formatBytes(int bytes) {
    if (bytes < 1024) return '${bytes}B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)}KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)}MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)}GB';
  }
  
  List<Map<String, dynamic>> getSizeBuckets(int bucketCount) {
    if (_keySizeData.isEmpty) return [];
    
    final maxSize = _keySizeData.first['size'] as int;
    final minSize = _keySizeData.last['size'] as int;
    final range = maxSize - minSize;
    final bucketSize = range / bucketCount;
    
    final buckets = List<Map<String, dynamic>>.generate(bucketCount, (index) {
      final bucketMin = minSize + (index * bucketSize).floor();
      final bucketMax = minSize + ((index + 1) * bucketSize).floor();
      
      return {
        'name': '${_formatBytes(bucketMin)} - ${_formatBytes(bucketMax)}',
        'min': bucketMin,
        'max': bucketMax,
        'count': 0,
        'totalSize': 0,
      };
    });
    
    for (final keyData in _keySizeData) {
      final size = keyData['size'] as int;
      final bucketIndex = min(((size - minSize) / bucketSize).floor(), bucketCount - 1);
      
      buckets[bucketIndex]['count']++;
      buckets[bucketIndex]['totalSize'] += size;
    }
    
    return buckets;
  }
  
  Map<String, dynamic> getStatistics() {
    if (_keySizeData.isEmpty) {
      return {
        'averageSize': 0,
        'medianSize': 0,
        'maxSize': 0,
        'minSize': 0,
        'totalKeys': 0,
        'totalMemory': 0,
      };
    }
    
    final sizes = _keySizeData.map((k) => k['size'] as int).toList();
    sizes.sort();
    
    final medianIndex = sizes.length ~/ 2;
    final medianSize = sizes.length % 2 == 0 
        ? (sizes[medianIndex - 1] + sizes[medianIndex]) ~/ 2 
        : sizes[medianIndex];
    
    return {
      'averageSize': _totalMemory ~/ _totalKeys,
      'medianSize': medianSize,
      'maxSize': sizes.last,
      'minSize': sizes.first,
      'totalKeys': _totalKeys,
      'totalMemory': _totalMemory,
      'formattedAverageSize': _formatBytes(_totalMemory ~/ _totalKeys),
      'formattedMedianSize': _formatBytes(medianSize),
      'formattedMaxSize': _formatBytes(sizes.last),
      'formattedMinSize': _formatBytes(sizes.first),
      'formattedTotalMemory': _formatBytes(_totalMemory),
    };
  }
}