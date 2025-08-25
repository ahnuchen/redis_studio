import '../services/redis_service.dart';
import 'dart:convert';

class BatchOperationService {
  final RedisService _redisService;

  BatchOperationService(this._redisService);

  /// 获取匹配模式的key列表
  Future<List<String>> getKeysByPattern(String pattern) async {
    try {
      final result = await _redisService.executeCommand('KEYS $pattern');
      return List<String>.from(result);
    } catch (e) {
      throw Exception('获取key列表失败: $e');
    }
  }

  /// 使用SCAN命令获取key列表（避免阻塞）
  Future<List<String>> scanKeys({String pattern = '*', int count = 1000}) async {
    final keys = <String>[];
    String cursor = '0';
    
    try {
      do {
        final result = await _redisService.executeCommand('SCAN $cursor MATCH $pattern COUNT $count');
        cursor = result[0].toString();
        final batchKeys = List<String>.from(result[1] as List);
        keys.addAll(batchKeys);
      } while (cursor != '0');
    } catch (e) {
      throw Exception('扫描key列表失败: $e');
    }
    
    return keys;
  }

  /// 使用正则表达式匹配key
  List<String> filterKeysByRegex(List<String> keys, String regexPattern) {
    final regex = RegExp(regexPattern);
    return keys.where((key) => regex.hasMatch(key)).toList();
  }

  /// 批量删除keys
  Future<Map<String, int>> deleteKeys(List<String> keys) async {
    final results = <String, int>{};
    
    try {
      if (keys.isEmpty) return results;
      
      // 分批处理，避免单次命令过大
      const batchSize = 1000;
      for (var i = 0; i < keys.length; i += batchSize) {
        final batch = keys.skip(i).take(batchSize).toList();
        final result = await _redisService.executeCommand('DEL ${batch.join(' ')}');
        results['batch_${i ~/ batchSize}'] = int.tryParse(result.first) ?? 0;
      }
    } catch (e) {
      throw Exception('批量删除失败: $e');
    }
    
    return results;
  }

  /// 批量重命名keys
  Future<Map<String, bool>> renameKeys(Map<String, String> keyMappings) async {
    final results = <String, bool>{};
    
    try {
      for (final entry in keyMappings.entries) {
        final oldKey = entry.key;
        final newKey = entry.value;
        
        try {
          final result = await _redisService.executeCommand('RENAME $oldKey $newKey');
          results[oldKey] = result.first == 'OK';
        } catch (e) {
          results[oldKey] = false;
        }
      }
    } catch (e) {
      throw Exception('批量重命名失败: $e');
    }
    
    return results;
  }

  /// 使用模式批量重命名
  Future<Map<String, bool>> renameKeysByPattern(String pattern, String replacement) async {
    final keys = await scanKeys(pattern: pattern);
    final mappings = <String, String>{};
    
    for (final key in keys) {
      final newKey = key.replaceAll(RegExp(pattern.replaceAll('*', '.*')), replacement);
      if (newKey != key) {
        mappings[key] = newKey;
      }
    }
    
    return await renameKeys(mappings);
  }

  /// 批量设置TTL
  Future<Map<String, bool>> setTTLs(List<String> keys, int seconds) async {
    final results = <String, bool>{};
    
    try {
      for (final key in keys) {
        try {
          final result = await _redisService.executeCommand('EXPIRE $key $seconds');
          results[key] = result.first == '1';
        } catch (e) {
          results[key] = false;
        }
      }
    } catch (e) {
      throw Exception('批量设置TTL失败: $e');
    }
    
    return results;
  }

  /// 批量获取key信息
  Future<List<Map<String, dynamic>>> getKeysInfo(List<String> keys) async {
    final results = <Map<String, dynamic>>[];
    
    try {
      for (final key in keys) {
        final info = await _getKeyInfo(key);
        results.add(info);
      }
    } catch (e) {
      throw Exception('批量获取key信息失败: $e');
    }
    
    return results;
  }

  /// 辅助方法：获取单个key的详细信息
  Future<Map<String, dynamic>> _getKeyInfo(String key) async {
    try {
      final typeResult = await _redisService.executeCommand('TYPE $key');
      final ttlResult = await _redisService.executeCommand('TTL $key');
      final sizeResult = await _redisService.executeCommand('MEMORY USAGE $key');
      
      return {
        'key': key,
        'type': typeResult.first,
        'ttl': int.tryParse(ttlResult.first) ?? -1,
        'size': int.tryParse(sizeResult.first) ?? 0,
      };
    } catch (e) {
      return {
        'key': key,
        'type': 'unknown',
        'ttl': -1,
        'size': 0,
        'error': e.toString(),
      };
    }
  }

  /// 预览批量操作结果
  Future<Map<String, dynamic>> previewBatchOperation(String pattern, String operation) async {
    final keys = await scanKeys(pattern: pattern);
    
    return {
      'keys': keys,
      'count': keys.length,
      'preview': keys.take(10).toList(), // 预览前10个
    };
  }

  /// 批量导出选中的key
  Future<List<Map<String, dynamic>>> exportSelectedKeys(List<String> keys) async {
    final results = <Map<String, dynamic>>[];
    
    try {
      for (final key in keys) {
        final info = await _getKeyInfo(key);
        
        // 获取value（根据类型）
        final type = info['type'];
        dynamic value;
        
        switch (type.toLowerCase()) {
          case 'string':
            final result = await _redisService.executeCommand('GET $key');
            value = result.isNotEmpty ? result.first : null;
            break;
          case 'hash':
            final result = await _redisService.executeCommand('HGETALL $key');
            value = _parseHashResult(result);
            break;
          case 'list':
            final result = await _redisService.executeCommand('LRANGE $key 0 -1');
            value = List<String>.from(result);
            break;
          case 'set':
            final result = await _redisService.executeCommand('SMEMBERS $key');
            value = List<String>.from(result);
            break;
          case 'zset':
            final result = await _redisService.executeCommand('ZRANGE $key 0 -1 WITHSCORES');
            value = _parseZSetResult(result);
            break;
          default:
            value = null;
        }
        
        info['value'] = value;
        results.add(info);
      }
    } catch (e) {
      throw Exception('批量导出失败: $e');
    }
    
    return results;
  }

  /// 辅助方法：解析hash结果
  Map<String, String> _parseHashResult(List<String> result) {
    final map = <String, String>{};
    for (var i = 0; i < result.length; i += 2) {
      if (i + 1 < result.length) {
        map[result[i]] = result[i + 1];
      }
    }
    return map;
  }

  /// 辅助方法：解析zset结果
  List<Map<String, dynamic>> _parseZSetResult(List<String> result) {
    final list = <Map<String, dynamic>>[];
    for (var i = 0; i < result.length; i += 2) {
      if (i + 1 < result.length) {
        list.add({
          'member': result[i],
          'score': double.tryParse(result[i + 1]) ?? 0.0,
        });
      }
    }
    return list;
  }

  /// 生成操作报告
  Map<String, dynamic> generateOperationReport(Map<String, dynamic> results) {
    return {
      'timestamp': DateTime.now().toIso8601String(),
      'total_operations': results.length,
      'successful_operations': results.values.where((v) => v == true || (v is int && v > 0)).length,
      'failed_operations': results.values.where((v) => v == false || (v is int && v == 0)).length,
      'details': results,
    };
  }

  /// 获取操作历史
  List<Map<String, dynamic>> getOperationHistory() {
    // 返回模拟的操作历史
    return [
      {
        'timestamp': DateTime.now().subtract(const Duration(hours: 1)).toIso8601String(),
        'operation': 'delete',
        'pattern': 'temp:*',
        'affected_keys': 150,
        'success_rate': 1.0,
      },
      {
        'timestamp': DateTime.now().subtract(const Duration(hours: 2)).toIso8601String(),
        'operation': 'rename',
        'pattern': 'old_* -> new_*',
        'affected_keys': 25,
        'success_rate': 0.96,
      },
    ];
  }

  /// 取消长时间运行的操作
  void cancelOperation() {
    // 在实际应用中，这里可以设置取消标志
  }

  /// 获取操作进度
  Map<String, dynamic> getOperationProgress() {
    return {
      'current': 0,
      'total': 0,
      'percentage': 0.0,
      'estimated_remaining': 0,
    };
  }

  /// 验证操作安全性
  Map<String, dynamic> validateOperation(String pattern, String operation, List<String> keys) {
    final warnings = <String>[];
    
    if (keys.length > 10000) {
      warnings.add('操作将影响超过10000个key，可能影响性能');
    }
    
    if (pattern == '*') {
      warnings.add('使用通配符*将匹配所有key，请谨慎操作');
    }
    
    return {
      'is_safe': warnings.isEmpty,
      'warnings': warnings,
      'key_count': keys.length,
    };
  }

  /// 创建操作快照
  Future<Map<String, dynamic>> createOperationSnapshot(List<String> keys) async {
    return {
      'keys': keys,
      'timestamp': DateTime.now().toIso8601String(),
      'count': keys.length,
    };
  }

  /// 恢复操作快照
  Future<void> restoreOperationSnapshot(Map<String, dynamic> snapshot) async {
    // 实现恢复逻辑
  }

  /// 获取系统限制信息
  Map<String, dynamic> getSystemLimits() {
    return {
      'max_keys_per_batch': 10000,
      'max_pattern_length': 1000,
      'max_operation_timeout': 300, // 5分钟
    };
  }

  /// 批量操作前的确认信息
  Map<String, dynamic> getConfirmationInfo(String pattern, String operation) {
    return {
      'operation': operation,
      'pattern': pattern,
      'affected_keys': 0,
      'estimated_time': 0,
      'backup_recommended': true,
    };
  }

  /// 执行批量操作
  Future<Map<String, dynamic>> executeBatchOperation({
    required String pattern,
    required String operation,
    Map<String, String>? renameMappings,
    int? ttlSeconds,
    bool dryRun = false,
  }) async {
    final keys = await scanKeys(pattern: pattern);
    
    if (dryRun) {
      return {
        'keys': keys,
        'count': keys.length,
        'operation': operation,
        'is_dry_run': true,
      };
    }
    
    Map<String, dynamic> results;
    
    switch (operation.toLowerCase()) {
      case 'delete':
        results = await deleteKeys(keys);
        break;
      case 'rename':
        if (renameMappings != null) {
          results = await renameKeys(renameMappings);
        } else {
          throw Exception('重命名操作需要提供映射关系');
        }
        break;
      case 'set_ttl':
        if (ttlSeconds != null) {
          results = await setTTLs(keys, ttlSeconds);
        } else {
          throw Exception('设置TTL操作需要提供TTL值');
        }
        break;
      default:
        throw Exception('不支持的操作: $operation');
    }
    
    return generateOperationReport(results);
  }
}