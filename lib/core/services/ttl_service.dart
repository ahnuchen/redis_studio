import '../services/redis_service.dart';
import 'dart:convert';

class TTLService {
  final RedisService _redisService;

  TTLService(this._redisService);

  /// 获取单个key的TTL
  Future<int?> getTTL(String key) async {
    try {
      final result = await _redisService.executeCommand('TTL $key');
      return int.tryParse(result.first);
    } catch (e) {
      throw Exception('获取TTL失败: $e');
    }
  }

  /// 获取多个key的TTL
  Future<Map<String, int>> getTTLs(List<String> keys) async {
    final ttlMap = <String, int>{};
    
    try {
      for (final key in keys) {
        final ttl = await getTTL(key);
        if (ttl != null) {
          ttlMap[key] = ttl;
        }
      }
    } catch (e) {
      throw Exception('批量获取TTL失败: $e');
    }
    
    return ttlMap;
  }

  /// 设置单个key的TTL
  Future<bool> setTTL(String key, int seconds) async {
    try {
      final result = await _redisService.executeCommand('EXPIRE $key $seconds');
      return result.first == '1';
    } catch (e) {
      throw Exception('设置TTL失败: $e');
    }
  }

  /// 设置多个key的TTL
  Future<Map<String, bool>> setTTLs(Map<String, int> keyTTLs) async {
    final resultMap = <String, bool>{};
    
    try {
      for (final entry in keyTTLs.entries) {
        final success = await setTTL(entry.key, entry.value);
        resultMap[entry.key] = success;
      }
    } catch (e) {
      throw Exception('批量设置TTL失败: $e');
    }
    
    return resultMap;
  }

  /// 设置key的过期时间（Unix时间戳）
  Future<bool> setExpireAt(String key, int timestamp) async {
    try {
      final result = await _redisService.executeCommand('EXPIREAT $key $timestamp');
      return result.first == '1';
    } catch (e) {
      throw Exception('设置过期时间失败: $e');
    }
  }

  /// 移除key的TTL（永久有效）
  Future<bool> persist(String key) async {
    try {
      final result = await _redisService.executeCommand('PERSIST $key');
      return result.first == '1';
    } catch (e) {
      throw Exception('移除TTL失败: $e');
    }
  }

  /// 获取即将过期的key
  Future<List<Map<String, dynamic>>> getExpiringKeys({
    int threshold = 3600, // 1小时内过期
    String? pattern,
  }) async {
    final expiringKeys = <Map<String, dynamic>>[];
    
    try {
      List<String> keysToCheck;
      
      if (pattern != null) {
        final result = await _redisService.executeCommand('KEYS $pattern');
        keysToCheck = result;
      } else {
        final result = await _redisService.executeCommand('KEYS *');
        keysToCheck = result;
      }
      
      for (final key in keysToCheck) {
        final ttl = await getTTL(key);
        if (ttl != null && ttl > 0 && ttl <= threshold) {
          expiringKeys.add({
            'key': key,
            'ttl': ttl,
            'expires_at': DateTime.now().add(Duration(seconds: ttl)),
          });
        }
      }
    } catch (e) {
      throw Exception('获取即将过期key失败: $e');
    }
    
    return expiringKeys;
  }

  /// 批量延长TTL
  Future<Map<String, bool>> extendTTLs(List<String> keys, int additionalSeconds) async {
    final resultMap = <String, bool>{};
    
    try {
      for (final key in keys) {
        final currentTTL = await getTTL(key);
        if (currentTTL != null && currentTTL > 0) {
          final newTTL = currentTTL + additionalSeconds;
          final success = await setTTL(key, newTTL);
          resultMap[key] = success;
        }
      }
    } catch (e) {
      throw Exception('批量延长TTL失败: $e');
    }
    
    return resultMap;
  }

  /// 批量设置TTL模式（如设置所有key在特定时间后过期）
  Future<Map<String, bool>> setTTLsByPattern(String pattern, int seconds) async {
    final resultMap = <String, bool>{};
    
    try {
      final keys = await _redisService.executeCommand('KEYS $pattern');
      
      final keyTTLs = <String, int>{};
      for (final key in keys) {
        keyTTLs[key] = seconds;
      }
      
      return await setTTLs(keyTTLs);
    } catch (e) {
      throw Exception('按模式设置TTL失败: $e');
    }
  }

  /// 获取TTL统计信息
  Future<Map<String, dynamic>> getTTLStats({String? pattern}) async {
    final stats = {
      'total_keys': 0,
      'keys_with_ttl': 0,
      'keys_without_ttl': 0,
      'expired_keys': 0,
      'avg_ttl': 0,
      'min_ttl': 0,
      'max_ttl': 0,
      'ttl_distribution': {
        '0-1h': 0,
        '1-6h': 0,
        '6-24h': 0,
        '1-7d': 0,
        '7d+': 0,
      },
    };
    
    try {
      List<String> keys;
      if (pattern != null) {
        keys = await _redisService.executeCommand('KEYS $pattern');
      } else {
        keys = await _redisService.executeCommand('KEYS *');
      }
      
      if (keys.isEmpty) return stats;
      
      int totalTTL = 0;
      int minTTL = 999999999;
      int maxTTL = 0;
      
      for (final key in keys) {
        final ttl = await getTTL(key);
        if (ttl != null) {
          stats['total_keys'] = (stats['total_keys'] as int) + 1;
          
          if (ttl == -1) {
            stats['keys_without_ttl'] = (stats['keys_without_ttl'] as int) + 1;
          } else if (ttl == -2) {
            stats['expired_keys'] = (stats['expired_keys'] as int) + 1;
          } else {
            stats['keys_with_ttl'] = (stats['keys_with_ttl'] as int) + 1;
            totalTTL += ttl;
            minTTL = ttl < minTTL ? ttl : minTTL;
            maxTTL = ttl > maxTTL ? ttl : maxTTL;
            
            // 分类统计
            if (ttl <= 3600) {
              stats['ttl_distribution']['0-1h'] = (stats['ttl_distribution']['0-1h'] as int) + 1;
            } else if (ttl <= 21600) {
              stats['ttl_distribution']['1-6h'] = (stats['ttl_distribution']['1-6h'] as int) + 1;
            } else if (ttl <= 86400) {
              stats['ttl_distribution']['6-24h'] = (stats['ttl_distribution']['6-24h'] as int) + 1;
            } else if (ttl <= 604800) {
              stats['ttl_distribution']['1-7d'] = (stats['ttl_distribution']['1-7d'] as int) + 1;
            } else {
              stats['ttl_distribution']['7d+'] = (stats['ttl_distribution']['7d+'] as int) + 1;
            }
          }
        }
      }
      
      if ((stats['keys_with_ttl'] as int) > 0) {
        stats['avg_ttl'] = totalTTL ~/ (stats['keys_with_ttl'] as int);
        stats['min_ttl'] = minTTL;
        stats['max_ttl'] = maxTTL;
      }
    } catch (e) {
      throw Exception('获取TTL统计失败: $e');
    }
    
    return stats;
  }

  /// 导出TTL信息
  Future<String> exportTTLInfo({String? pattern}) async {
    final keys = pattern != null 
        ? await _redisService.executeCommand('KEYS $pattern')
        : await _redisService.executeCommand('KEYS *');
    
    final buffer = StringBuffer();
    buffer.writeln('Key,TTL,ExpiresAt');
    
    for (final key in keys) {
      final ttl = await getTTL(key);
      if (ttl != null) {
        final expiresAt = ttl > 0 
            ? DateTime.now().add(Duration(seconds: ttl)).toIso8601String()
            : 'Never';
        buffer.writeln('$key,$ttl,$expiresAt');
      }
    }
    
    return buffer.toString();
  }
}