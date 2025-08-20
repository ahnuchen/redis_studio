import 'dart:convert';
import 'dart:typed_data';
import 'package:get/get.dart';
import '../models/redis_key.dart';
import 'redis_service.dart';

class DataViewerService extends GetxService {
  final RedisService _redisService = Get.find();

  // String operations
  Future<String?> getStringValue(String key) async {
    try {
      final result = await _redisService.executeCommand(['GET', key]);
      return result?.toString();
    } catch (e) {
      throw Exception('获取String值失败: $e');
    }
  }

  Future<bool> setStringValue(String key, String value, {int ttl = -1}) async {
    try {
      final result = await _redisService.executeCommand(['SET', key, value]);
      if (result == 'OK' && ttl > 0) {
        await _redisService.executeCommand(['EXPIRE', key, ttl.toString()]);
      }
      return result == 'OK';
    } catch (e) {
      throw Exception('设置String值失败: $e');
    }
  }

  // List operations
  Future<List<String>> getListValue(String key, {int start = 0, int end = -1}) async {
    try {
      final result = await _redisService.executeCommand(['LRANGE', key, start.toString(), end.toString()]);
      if (result is List) {
        return result.map((item) => item.toString()).toList();
      }
      return [];
    } catch (e) {
      throw Exception('获取List值失败: $e');
    }
  }

  Future<bool> addListItem(String key, String value, {bool prepend = false}) async {
    try {
      final command = prepend ? 'LPUSH' : 'RPUSH';
      final result = await _redisService.executeCommand([command, key, value]);
      return result is int && result > 0;
    } catch (e) {
      throw Exception('添加List项失败: $e');
    }
  }

  Future<bool> updateListItem(String key, int index, String value) async {
    try {
      final result = await _redisService.executeCommand(['LSET', key, index.toString(), value]);
      return result == 'OK';
    } catch (e) {
      throw Exception('更新List项失败: $e');
    }
  }

  Future<bool> removeListItem(String key, String value, {int count = 1}) async {
    try {
      final result = await _redisService.executeCommand(['LREM', key, count.toString(), value]);
      return result is int && result > 0;
    } catch (e) {
      throw Exception('移除List项失败: $e');
    }
  }

  // Set operations
  Future<Set<String>> getSetValue(String key) async {
    try {
      final result = await _redisService.executeCommand(['SMEMBERS', key]);
      if (result is List) {
        return result.map((item) => item.toString()).toSet();
      }
      return {};
    } catch (e) {
      throw Exception('获取Set值失败: $e');
    }
  }

  Future<bool> addSetItem(String key, String value) async {
    try {
      final result = await _redisService.executeCommand(['SADD', key, value]);
      return result is int && result > 0;
    } catch (e) {
      throw Exception('添加Set项失败: $e');
    }
  }

  Future<bool> removeSetItem(String key, String value) async {
    try {
      final result = await _redisService.executeCommand(['SREM', key, value]);
      return result is int && result > 0;
    } catch (e) {
      throw Exception('移除Set项失败: $e');
    }
  }

  // Hash operations
  Future<Map<String, String>> getHashValue(String key) async {
    try {
      final result = await _redisService.executeCommand(['HGETALL', key]);
      if (result is List) {
        final map = <String, String>{};
        for (var i = 0; i < result.length; i += 2) {
          if (i + 1 < result.length) {
            map[result[i].toString()] = result[i + 1].toString();
          }
        }
        return map;
      }
      return {};
    } catch (e) {
      throw Exception('获取Hash值失败: $e');
    }
  }

  Future<bool> setHashField(String key, String field, String value) async {
    try {
      final result = await _redisService.executeCommand(['HSET', key, field, value]);
      return result is int && result > 0;
    } catch (e) {
      throw Exception('设置Hash字段失败: $e');
    }
  }

  Future<bool> removeHashField(String key, String field) async {
    try {
      final result = await _redisService.executeCommand(['HDEL', key, field]);
      return result is int && result > 0;
    } catch (e) {
      throw Exception('移除Hash字段失败: $e');
    }
  }

  // Sorted Set operations
  Future<List<Map<String, dynamic>>> getSortedSetValue(String key, {int start = 0, int end = -1}) async {
    try {
      final result = await _redisService.executeCommand(['ZRANGE', key, start.toString(), end.toString(), 'WITHSCORES']);
      if (result is List) {
        final items = <Map<String, dynamic>>[];
        for (var i = 0; i < result.length; i += 2) {
          if (i + 1 < result.length) {
            items.add({
              'member': result[i].toString(),
              'score': double.tryParse(result[i + 1].toString()) ?? 0.0,
            });
          }
        }
        return items;
      }
      return [];
    } catch (e) {
      throw Exception('获取Sorted Set值失败: $e');
    }
  }

  Future<bool> addSortedSetItem(String key, String member, double score) async {
    try {
      final result = await _redisService.executeCommand(['ZADD', key, score.toString(), member]);
      return result is int && result > 0;
    } catch (e) {
      throw Exception('添加Sorted Set项失败: $e');
    }
  }

  Future<bool> removeSortedSetItem(String key, String member) async {
    try {
      final result = await _redisService.executeCommand(['ZREM', key, member]);
      return result is int && result > 0;
    } catch (e) {
      throw Exception('移除Sorted Set项失败: $e');
    }
  }

  // Stream operations
  Future<List<Map<String, dynamic>>> getStreamValue(String key, {String start = '-', String end = '+'}) async {
    try {
      final result = await _redisService.executeCommand(['XRANGE', key, start, end]);
      if (result is List) {
        final items = <Map<String, dynamic>>[];
        for (final item in result) {
          if (item is List && item.length >= 2) {
            final id = item[0].toString();
            final fields = item[1] as List;
            final data = <String, String>{};
            
            for (var i = 0; i < fields.length; i += 2) {
              if (i + 1 < fields.length) {
                data[fields[i].toString()] = fields[i + 1].toString();
              }
            }
            
            items.add({
              'id': id,
              'data': data,
            });
          }
        }
        return items;
      }
      return [];
    } catch (e) {
      throw Exception('获取Stream值失败: $e');
    }
  }

  Future<bool> addStreamItem(String key, Map<String, String> fields, {String? id}) async {
    try {
      final args = [key, id ?? '*'];
      fields.forEach((key, value) {
        args.add(key);
        args.add(value);
      });
      
      final result = await _redisService.executeCommand(['XADD', ...args]);
      return result != null;
    } catch (e) {
      throw Exception('添加Stream项失败: $e');
    }
  }

  // JSON operations (RedisJSON)
  Future<dynamic> getJsonValue(String key, {String path = '$'}) async {
    try {
      final result = await _redisService.executeCommand(['JSON.GET', key, path]);
      if (result != null) {
        return jsonDecode(result.toString());
      }
      return null;
    } catch (e) {
      throw Exception('获取JSON值失败: $e');
    }
  }

  Future<bool> setJsonValue(String key, dynamic value, {String path = '$'}) async {
    try {
      final jsonValue = jsonEncode(value);
      final result = await _redisService.executeCommand(['JSON.SET', key, path, jsonValue]);
      return result == 'OK';
    } catch (e) {
      throw Exception('设置JSON值失败: $e');
    }
  }

  Future<bool> deleteJsonPath(String key, String path) async {
    try {
      final result = await _redisService.executeCommand(['JSON.DEL', key, path]);
      return result is int && result > 0;
    } catch (e) {
      throw Exception('删除JSON路径失败: $e');
    }
  }

  // Binary data support
  Future<Uint8List?> getBinaryValue(String key) async {
    try {
      final result = await _redisService.executeCommand(['GET', key]);
      if (result != null) {
        if (result is String) {
          return Uint8List.fromList(result.codeUnits);
        } else if (result is List) {
          return Uint8List.fromList(result.cast<int>());
        }
      }
      return null;
    } catch (e) {
      throw Exception('获取二进制值失败: $e');
    }
  }

  Future<bool> setBinaryValue(String key, Uint8List value) async {
    try {
      final result = await _redisService.executeCommand(['SET', key, value]);
      return result == 'OK';
    } catch (e) {
      throw Exception('设置二进制值失败: $e');
    }
  }

  // Format detection and conversion
  String detectFormat(String value) {
    if (_isJson(value)) return 'json';
    if (_isXml(value)) return 'xml';
    if (_isUrl(value)) return 'url';
    if (_isBase64(value)) return 'base64';
    if (_isHex(value)) return 'hex';
    return 'text';
  }

  String formatValue(String value, String format) {
    switch (format.toLowerCase()) {
      case 'json':
        try {
          final decoded = jsonDecode(value);
          return const JsonEncoder.withIndent('  ').convert(decoded);
        } catch (e) {
          return value;
        }
      case 'xml':
        return _formatXml(value);
      case 'base64':
        return _decodeBase64(value);
      case 'hex':
        return _decodeHex(value);
      case 'url':
        return Uri.decodeFull(value);
      default:
        return value;
    }
  }

  // Validation methods
  bool _isJson(String value) {
    try {
      jsonDecode(value);
      return true;
    } catch (e) {
      return false;
    }
  }

  bool _isXml(String value) {
    return value.trim().startsWith('<') && value.trim().endsWith('>');
  }

  bool _isUrl(String value) {
    return value.startsWith('http://') || value.startsWith('https://');
  }

  bool _isBase64(String value) {
    try {
      base64Decode(value);
      return true;
    } catch (e) {
      return false;
    }
  }

  bool _isHex(String value) {
    return RegExp(r'^[0-9a-fA-F]+$').hasMatch(value) && value.length % 2 == 0;
  }

  String _formatXml(String xml) {
    // Simple XML formatting
    return xml.replaceAll('><', '>\n<').replaceAll('><', '>\n<');
  }

  String _decodeBase64(String base64) {
    try {
      final decoded = base64Decode(base64);
      return String.fromCharCodes(decoded);
    } catch (e) {
      return base64;
    }
  }

  String _decodeHex(String hex) {
    try {
      final bytes = hexToBytes(hex);
      return String.fromCharCodes(bytes);
    } catch (e) {
      return hex;
    }
  }

  List<int> hexToBytes(String hex) {
    final bytes = <int>[];
    for (var i = 0; i < hex.length; i += 2) {
      if (i + 1 < hex.length) {
        final byte = int.parse(hex.substring(i, i + 2), radix: 16);
        bytes.add(byte);
      }
    }
    return bytes;
  }

  // Data size estimation
  int estimateDataSize(dynamic value, {String type = 'string'}) {
    switch (type.toLowerCase()) {
      case 'string':
        return value.toString().length;
      case 'list':
        if (value is List) {
          return value.fold(0, (sum, item) => sum + item.toString().length);
        }
        return 0;
      case 'set':
        if (value is Set) {
          return value.fold(0, (sum, item) => sum + item.toString().length);
        }
        return 0;
      case 'hash':
        if (value is Map) {
          return value.entries.fold(0, (sum, entry) => 
            sum + entry.key.toString().length + entry.value.toString().length);
        }
        return 0;
      case 'sorted_set':
        if (value is List) {
          return value.fold(0, (sum, item) => 
            sum + item['member'].toString().length + item['score'].toString().length);
        }
        return 0;
      default:
        return value.toString().length;
    }
  }

  // Batch operations
  Future<bool> batchSet(Map<String, String> keyValuePairs) async {
    try {
      final pipeline = <Future>[];
      keyValuePairs.forEach((key, value) {
        pipeline.add(_redisService.executeCommand(['SET', key, value]));
      });
      
      await Future.wait(pipeline);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Compression detection
  bool isCompressed(String value) {
    if (value.isEmpty) return false;
    
    final bytes = Uint8List.fromList(value.codeUnits);
    
    // GZIP magic number
    if (bytes.length >= 2 && bytes[0] == 0x1F && bytes[1] == 0x8B) {
      return true;
    }
    
    // ZIP magic number
    if (bytes.length >= 2 && bytes[0] == 0x50 && bytes[1] == 0x4B) {
      return true;
    }
    
    return false;
  }
}