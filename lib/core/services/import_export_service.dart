import 'dart:convert';
import '../services/redis_service.dart';

class ImportExportService {
  final RedisService _redisService;

  ImportExportService(this._redisService);

  /// 导出单个key的数据
  Future<Map<String, dynamic>> exportKey(String key) async {
    try {
      final type = await _getKeyType(key);
      final ttl = await _getKeyTTL(key);
      
      Map<String, dynamic> data = {
        'key': key,
        'type': type,
        'ttl': ttl,
      };

      switch (type.toLowerCase()) {
        case 'string':
          data['value'] = await _redisService.getStringValue(key);
          break;
        case 'hash':
          data['value'] = await _redisService.getHashValue(key);
          break;
        case 'list':
          data['value'] = await _redisService.getListValue(key);
          break;
        case 'set':
          data['value'] = await _redisService.getSetValue(key);
          break;
        case 'zset':
          data['value'] = await _redisService.getZSetValue(key);
          break;
        default:
          data['value'] = null;
      }

      return data;
    } catch (e) {
      throw Exception('导出key失败: $e');
    }
  }

  /// 批量导出keys
  Future<List<Map<String, dynamic>>> exportKeys(List<String> keys) async {
    final results = <Map<String, dynamic>>[];
    
    try {
      for (final key in keys) {
        final keyData = await exportKey(key);
        results.add(keyData);
      }
    } catch (e) {
      throw Exception('批量导出失败: $e');
    }
    
    return results;
  }

  /// 根据模式导出keys
  Future<List<Map<String, dynamic>>> exportKeysByPattern(String pattern) async {
    try {
      final keys = await _redisService.executeCommand('KEYS $pattern');
      return await exportKeys(keys);
    } catch (e) {
      throw Exception('按模式导出失败: $e');
    }
  }

  /// 导出为JSON格式
  Future<String> exportToJson(List<Map<String, dynamic>> data) async {
    return jsonEncode(data);
  }

  /// 导出为CSV格式（仅支持简单值）
  Future<String> exportToCSV(List<Map<String, dynamic>> data) async {
    final buffer = StringBuffer();
    buffer.writeln('Key,Type,TTL,Value');
    
    for (final item in data) {
      final key = item['key'];
      final type = item['type'];
      final ttl = item['ttl'];
      
      String valueStr;
      final value = item['value'];
      if (value == null) {
        valueStr = '';
      } else if (value is String) {
        valueStr = value.replaceAll('"', '""');
      } else if (value is List) {
        valueStr = value.join('|');
      } else {
        valueStr = value.toString();
      }
      
      buffer.writeln('"$key","$type",$ttl,"$valueStr"');
    }
    
    return buffer.toString();
  }

  /// 导入单个key
  Future<bool> importKey(Map<String, dynamic> data) async {
    try {
      final key = data['key'];
      final type = data['type'];
      final value = data['value'];
      final ttl = data['ttl'] ?? -1;

      switch (type.toLowerCase()) {
        case 'string':
          if (value != null) {
            await _redisService.setStringValue(key, value.toString());
          }
          break;
        case 'hash':
          if (value != null) {
            await _redisService.setHashValue(key, value);
          }
          break;
        case 'list':
          if (value != null) {
            await _redisService.setListValue(key, List.from(value));
          }
          break;
        case 'set':
          if (value != null) {
            await _redisService.setSetValue(key, List.from(value));
          }
          break;
        case 'zset':
          if (value != null) {
            await _redisService.setZSetValue(key, List.from(value));
          }
          break;
        default:
          return false;
      }

      if (ttl > 0) {
        await _redisService.setKeyTTL(key, ttl);
      }

      return true;
    } catch (e) {
      throw Exception('导入key失败: $e');
    }
  }

  /// 批量导入
  Future<Map<String, bool>> importKeys(List<Map<String, dynamic>> data) async {
    final results = <String, bool>{};
    
    try {
      for (final item in data) {
        final key = item['key'];
        final success = await importKey(item);
        results[key] = success;
      }
    } catch (e) {
      throw Exception('批量导入失败: $e');
    }
    
    return results;
  }

  /// 从JSON导入
  Future<Map<String, bool>> importFromJson(String jsonData) async {
    try {
      final data = jsonDecode(jsonData) as List;
      return await importKeys(data.map((item) => Map<String, dynamic>.from(item)).toList());
    } catch (e) {
      throw Exception('从JSON导入失败: $e');
    }
  }

  /// 获取数据库信息
  Future<Map<String, dynamic>> getDatabaseInfo() async {
    try {
      final result = await _redisService.executeCommand('INFO keyspace');
      final info = result.first;
      
      final lines = info.split('\r\n');
      final dbInfo = <String, dynamic>{};
      
      for (final line in lines) {
        if (line.startsWith('db')) {
          final parts = line.split(':');
          if (parts.length >= 2) {
            final db = parts[0];
            final stats = parts[1].split(',');
            final statsMap = <String, int>{};
            
            for (final stat in stats) {
              final statParts = stat.split('=');
              if (statParts.length >= 2) {
                statsMap[statParts[0]] = int.tryParse(statParts[1]) ?? 0;
              }
            }
            
            dbInfo[db] = statsMap;
          }
        }
      }
      
      return dbInfo;
    } catch (e) {
      throw Exception('获取数据库信息失败: $e');
    }
  }

  /// 备份整个数据库
  Future<String> backupDatabase({String? filename}) async {
    try {
      final keys = await _redisService.executeCommand('KEYS *');
      final data = await exportKeys(keys);
      
      final backup = {
        'timestamp': DateTime.now().toIso8601String(),
        'keys': data,
        'count': data.length,
      };
      
      return jsonEncode(backup);
    } catch (e) {
      throw Exception('备份数据库失败: $e');
    }
  }

  /// 恢复数据库
  Future<Map<String, bool>> restoreDatabase(String backupData) async {
    try {
      final backup = jsonDecode(backupData);
      final keys = backup['keys'] as List;
      
      return await importKeys(keys.map((item) => Map<String, dynamic>.from(item)).toList());
    } catch (e) {
      throw Exception('恢复数据库失败: $e');
    }
  }

  /// 获取导出预览
  Future<Map<String, dynamic>> getExportPreview(String pattern) async {
    try {
      final keys = await _redisService.executeCommand('KEYS $pattern');
      final preview = <Map<String, dynamic>>[];
      
      // 只预览前10个key
      final previewKeys = keys.take(10).toList();
      for (final key in previewKeys) {
        final data = await exportKey(key);
        preview.add(data);
      }
      
      return {
        'total': keys.length,
        'preview': preview,
        'sample_keys': previewKeys,
      };
    } catch (e) {
      throw Exception('获取预览失败: $e');
    }
  }

  /// 辅助方法：获取key类型
  Future<String> _getKeyType(String key) async {
    final result = await _redisService.executeCommand('TYPE $key');
    return result.first;
  }

  /// 辅助方法：获取key TTL
  Future<int> _getKeyTTL(String key) async {
    final result = await _redisService.executeCommand('TTL $key');
    return int.tryParse(result.first) ?? -1;
  }
}