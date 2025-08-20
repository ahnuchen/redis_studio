import 'dart:convert';
import 'dart:io';
import 'package:get/get.dart';
import '../models/redis_key.dart';
import 'redis_service.dart';
import 'key_service.dart';
import 'cli_service.dart';

class ImportExportService extends GetxService {
  final RedisService _redisService = Get.find();
  final KeyService _keyService = Get.find();
  final CliService _cliService = Get.find();

  final RxDouble _progress = 0.0.obs;
  final RxString _status = ''.obs;
  final RxBool _isWorking = false.obs;

  double get progress => _progress.value;
  String get status => _status.value;
  bool get isWorking => _isWorking.value;

  // Export formats
  static const SUPPORTED_EXPORT_FORMATS = {
    'json': 'JSON',
    'csv': 'CSV',
    'redis': 'Redis Protocol',
    'xml': 'XML',
    'yaml': 'YAML',
  };

  // Import formats
  static const SUPPORTED_IMPORT_FORMATS = {
    'json': 'JSON',
    'csv': 'CSV',
    'redis': 'Redis Protocol',
    'xml': 'XML',
    'yaml': 'YAML',
  };

  // Export keys
  Future<bool> exportKeys({
    required String filePath,
    String format = 'json',
    List<String>? keys,
    String? pattern,
    bool includeTTL = true,
    bool includeMetadata = true,
  }) async {
    _isWorking.value = true;
    _progress.value = 0.0;
    _status.value = 'Preparing export...';

    try {
      final targetKeys = keys ?? await _getKeysByPattern(pattern);
      if (targetKeys.isEmpty) {
        _status.value = 'No keys to export';
        return false;
      }

      final exportData = <Map<String, dynamic>>[];
      final totalKeys = targetKeys.length;

      for (var i = 0; i < targetKeys.length; i++) {
        final key = targetKeys[i];
        _status.value = 'Exporting key ${i + 1} of $totalKeys: $key';
        _progress.value = i / totalKeys;

        try {
          final keyData = await _exportKey(key, includeTTL, includeMetadata);
          if (keyData != null) {
            exportData.add(keyData);
          }
        } catch (e) {
          print('Error exporting key $key: $e');
        }
      }

      final formattedData = _formatExportData(exportData, format);
      await File(filePath).writeAsString(formattedData);

      _status.value = 'Export completed: ${exportData.length} keys exported';
      _progress.value = 1.0;
      return true;
    } catch (e) {
      _status.value = 'Export failed: $e';
      return false;
    } finally {
      _isWorking.value = false;
    }
  }

  // Import keys
  Future<ImportResult> importKeys({
    required String filePath,
    String? format,
    bool overwriteExisting = false,
    bool skipErrors = true,
  }) async {
    _isWorking.value = true;
    _progress.value = 0.0;
    _status.value = 'Reading import file...';

    try {
      final file = File(filePath);
      if (!file.existsSync()) {
        throw Exception('Import file not found');
      }

      final content = await file.readAsString();
      final detectedFormat = format ?? _detectFormat(filePath);
      
      final importData = _parseImportData(content, detectedFormat);
      if (importData.isEmpty) {
        return ImportResult.empty();
      }

      final totalKeys = importData.length;
      int imported = 0;
      int skipped = 0;
      int failed = 0;
      List<String> errors = [];

      for (var i = 0; i < importData.length; i++) {
        final item = importData[i];
        _status.value = 'Importing key ${i + 1} of $totalKeys: ${item['key']}';
        _progress.value = i / totalKeys;

        try {
          final success = await _importKey(item, overwriteExisting);
          if (success) {
            imported++;
          } else {
            skipped++;
          }
        } catch (e) {
          failed++;
          errors.add('Key ${item['key']}: $e');
          if (!skipErrors) {
            throw Exception('Import failed at key ${item['key']}: $e');
          }
        }
      }

      await _keyService.refreshKeys();

      _status.value = 'Import completed: $imported imported, $skipped skipped, $failed failed';
      _progress.value = 1.0;

      return ImportResult(
        imported: imported,
        skipped: skipped,
        failed: failed,
        errors: errors,
      );
    } catch (e) {
      _status.value = 'Import failed: $e';
      throw e;
    } finally {
      _isWorking.value = false;
    }
  }

  // Export CLI history
  Future<bool> exportCliHistory({
    required String filePath,
    String format = 'json',
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    try {
      final commands = _cliService.commandHistory;
      
      // Filter by date range
      final filteredCommands = commands.where((cmd) {
        if (fromDate != null && cmd.timestamp.isBefore(fromDate)) return false;
        if (toDate != null && cmd.timestamp.isAfter(toDate)) return false;
        return true;
      }).toList();

      final exportData = {
        'exported_at': DateTime.now().toIso8601String(),
        'total_commands': filteredCommands.length,
        'commands': filteredCommands.map((cmd) => cmd.toJson()).toList(),
      };

      String formattedData;
      switch (format.toLowerCase()) {
        case 'json':
          formattedData = jsonEncode(exportData);
          break;
        case 'csv':
          formattedData = _commandsToCsv(filteredCommands);
          break;
        case 'txt':
          formattedData = _commandsToText(filteredCommands);
          break;
        default:
          formattedData = jsonEncode(exportData);
      }

      await File(filePath).writeAsString(formattedData);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Import CLI history
  Future<bool> importCliHistory({
    required String filePath,
    bool append = true,
  }) async {
    try {
      final content = await File(filePath).readAsString();
      final data = jsonDecode(content);
      
      final commands = List<Map<String, dynamic>>.from(data['commands']);
      final newCommands = commands.map((cmd) => CliCommand.fromJson(cmd)).toList();

      if (!append) {
        _cliService.clearHistory();
      }

      for (final cmd in newCommands) {
        _cliService.executeCommand(cmd.command);
      }

      return true;
    } catch (e) {
      return false;
    }
  }

  // Export connection profiles
  Future<bool> exportConnectionProfiles({
    required String filePath,
    List<String>? profileNames,
  }) async {
    try {
      // This would typically come from a connection manager service
      final profiles = await _getConnectionProfiles(profileNames);
      
      final exportData = {
        'exported_at': DateTime.now().toIso8601String(),
        'profiles': profiles,
      };

      await File(filePath).writeAsString(jsonEncode(exportData));
      return true;
    } catch (e) {
      return false;
    }
  }

  // Import connection profiles
  Future<bool> importConnectionProfiles({
    required String filePath,
    bool overwriteExisting = false,
  }) async {
    try {
      final content = await File(filePath).readAsString();
      final data = jsonDecode(content);
      
      final profiles = List<Map<String, dynamic>>.from(data['profiles']);
      
      for (final profile in profiles) {
        await _importConnectionProfile(profile, overwriteExisting);
      }

      return true;
    } catch (e) {
      return false;
    }
  }

  // Private helper methods
  Future<List<String>> _getKeysByPattern(String? pattern) async {
    if (pattern == null || pattern == '*') {
      final result = await _redisService.executeCommand(['KEYS', '*']);
      return result is List ? result.map((k) => k.toString()).toList() : [];
    } else {
      final result = await _redisService.executeCommand(['KEYS', pattern]);
      return result is List ? result.map((k) => k.toString()).toList() : [];
    }
  }

  Future<Map<String, dynamic>?> _exportKey(String key, bool includeTTL, bool includeMetadata) async {
    try {
      final type = await _getKeyType(key);
      final ttl = includeTTL ? await _getKeyTTL(key) : null;
      final value = await _getKeyValue(key, type);
      
      if (value == null) return null;

      final exportData = {
        'key': key,
        'type': type.toString().split('.').last,
        'value': value,
      };

      if (includeTTL && ttl != null) {
        exportData['ttl'] = ttl;
      }

      if (includeMetadata) {
        exportData['metadata'] = {
          'exported_at': DateTime.now().toIso8601String(),
        };
      }

      return exportData;
    } catch (e) {
      return null;
    }
  }

  Future<RedisKeyType> _getKeyType(String key) async {
    final response = await _redisService.executeCommand(['TYPE', key]);
    final typeStr = response.toString().toLowerCase();
    
    switch (typeStr) {
      case 'string':
        return RedisKeyType.string;
      case 'list':
        return RedisKeyType.list;
      case 'set':
        return RedisKeyType.set;
      case 'hash':
        return RedisKeyType.hash;
      case 'zset':
        return RedisKeyType.zset;
      case 'stream':
        return RedisKeyType.stream;
      default:
        return RedisKeyType.unknown;
    }
  }

  Future<int> _getKeyTTL(String key) async {
    final response = await _redisService.executeCommand(['TTL', key]);
    return response is int ? response : -1;
  }

  Future<dynamic> _getKeyValue(String key, RedisKeyType type) async {
    switch (type) {
      case RedisKeyType.string:
        return await _redisService.executeCommand(['GET', key]);
      case RedisKeyType.list:
        return await _redisService.executeCommand(['LRANGE', key, '0', '-1']);
      case RedisKeyType.set:
        return await _redisService.executeCommand(['SMEMBERS', key]);
      case RedisKeyType.hash:
        return await _redisService.executeCommand(['HGETALL', key]);
      case RedisKeyType.zset:
        return await _redisService.executeCommand(['ZRANGE', key, '0', '-1', 'WITHSCORES']);
      case RedisKeyType.stream:
        return await _redisService.executeCommand(['XRANGE', key, '-', '+']);
      default:
        return null;
    }
  }

  String _formatExportData(List<Map<String, dynamic>> data, String format) {
    switch (format.toLowerCase()) {
      case 'json':
        return jsonEncode({
          'exported_at': DateTime.now().toIso8601String(),
          'version': '1.0',
          'keys': data,
        });
      case 'csv':
        return _keysToCsv(data);
      case 'redis':
        return _keysToRedisProtocol(data);
      case 'xml':
        return _keysToXml(data);
      case 'yaml':
        return _keysToYaml(data);
      default:
        return jsonEncode(data);
    }
  }

  List<Map<String, dynamic>> _parseImportData(String content, String format) {
    switch (format.toLowerCase()) {
      case 'json':
        final data = jsonDecode(content);
        if (data is List) {
          return List<Map<String, dynamic>>.from(data);
        } else if (data is Map && data.containsKey('keys')) {
          return List<Map<String, dynamic>>.from(data['keys']);
        }
        return [];
      case 'redis':
        return _parseRedisProtocol(content);
      default:
        throw Exception('Unsupported import format: $format');
    }
  }

  Future<bool> _importKey(Map<String, dynamic> item, bool overwriteExisting) async {
    final key = item['key'];
    final type = item['type'];
    final value = item['value'];
    final ttl = item['ttl'] ?? -1;

    // Check if key exists
    if (!overwriteExisting) {
      final exists = await _redisService.executeCommand(['EXISTS', key]);
      if (exists is int && exists > 0) {
        return false; // Skip existing key
      }
    }

    bool success = false;
    switch (type.toLowerCase()) {
      case 'string':
        success = await _redisService.executeCommand(['SET', key, value.toString()]) == 'OK';
        break;
      case 'list':
        if (value is List) {
          await _redisService.executeCommand(['DEL', key]); // Clear existing
          success = await _redisService.executeCommand(['RPUSH', key, ...value.map((v) => v.toString())]) > 0;
        }
        break;
      case 'set':
        if (value is List) {
          await _redisService.executeCommand(['DEL', key]);
          success = await _redisService.executeCommand(['SADD', key, ...value.map((v) => v.toString())]) > 0;
        }
        break;
      case 'hash':
        if (value is Map) {
          await _redisService.executeCommand(['DEL', key]);
          final args = [key, ...value.entries.expand((e) => [e.key.toString(), e.value.toString()])];
          success = await _redisService.executeCommand(['HMSET', ...args]) == 'OK';
        }
        break;
      case 'zset':
        if (value is List) {
          await _redisService.executeCommand(['DEL', key]);
          final args = [key, ...value.expand((e) => [e['score'].toString(), e['member'].toString()])];
          success = await _redisService.executeCommand(['ZADD', ...args]) > 0;
        }
        break;
      case 'stream':
        if (value is List) {
          await _redisService.executeCommand(['DEL', key]);
          for (final item in value) {
            final id = item['id'] ?? '*';
            final data = item['data'] as Map;
            final args = [key, id, ...data.entries.expand((e) => [e.key.toString(), e.value.toString()])];
            await _redisService.executeCommand(['XADD', ...args]);
          }
          success = true;
        }
        break;
    }

    if (success && ttl > 0) {
      await _redisService.executeCommand(['EXPIRE', key, ttl.toString()]);
    }

    return success;
  }

  String _keysToCsv(List<Map<String, dynamic>> keys) {
    final csv = StringBuffer();
    csv.writeln('key,type,ttl,value');
    
    for (final key in keys) {
      final value = jsonEncode(key['value']);
      final ttl = key['ttl'] ?? -1;
      csv.writeln('${key['key']},${key['type']},$ttl,"$value"');
    }
    
    return csv.toString();
  }

  String _keysToRedisProtocol(List<Map<String, dynamic>> keys) {
    final buffer = StringBuffer();
    
    for (final key in keys) {
      final type = key['type'];
      final keyName = key['key'];
      final value = key['value'];
      final ttl = key['ttl'];

      // Add TTL if specified
      if (ttl != null && ttl > 0) {
        buffer.writeln('EXPIRE $keyName $ttl');
      }

      switch (type.toLowerCase()) {
        case 'string':
          buffer.writeln('SET $keyName ${value.toString().replaceAll('\n', '\\n')}');
          break;
        case 'list':
          if (value is List) {
            for (final item in value) {
              buffer.writeln('RPUSH $keyName ${item.toString()}');
            }
          }
          break;
        case 'set':
          if (value is List) {
            for (final item in value) {
              buffer.writeln('SADD $keyName ${item.toString()}');
            }
          }
          break;
        case 'hash':
          if (value is Map) {
            value.forEach((k, v) {
              buffer.writeln('HSET $keyName $k ${v.toString()}');
            });
          }
          break;
        case 'zset':
          if (value is List) {
            for (final item in value) {
              buffer.writeln('ZADD $keyName ${item['score']} ${item['member']}');
            }
          }
          break;
      }
    }
    
    return buffer.toString();
  }

  String _keysToXml(List<Map<String, dynamic>> keys) {
    final buffer = StringBuffer();
    buffer.writeln('<?xml version="1.0" encoding="UTF-8"?>');
    buffer.writeln('<redis_export timestamp="${DateTime.now().toIso8601String()}">');
    
    for (final key in keys) {
      buffer.writeln('  <key name="${key['key']}" type="${key['type']}" ttl="${key['ttl'] ?? -1}">');
      buffer.writeln('    <value><![CDATA[${jsonEncode(key['value'])}]]></value>');
      buffer.writeln('  </key>');
    }
    
    buffer.writeln('</redis_export>');
    return buffer.toString();
  }

  String _keysToYaml(List<Map<String, dynamic>> keys) {
    final buffer = StringBuffer();
    buffer.writeln('redis_export:');
    buffer.writeln('  timestamp: ${DateTime.now().toIso8601String()}');
    buffer.writeln('  keys:');
    
    for (final key in keys) {
      buffer.writeln('    - key: ${key['key']}');
      buffer.writeln('      type: ${key['type']}');
      buffer.writeln('      ttl: ${key['ttl'] ?? -1}');
      buffer.writeln('      value: ${jsonEncode(key['value'])}');
    }
    
    return buffer.toString();
  }

  String _commandsToCsv(List<CliCommand> commands) {
    final csv = StringBuffer();
    csv.writeln('command,timestamp');
    
    for (final cmd in commands) {
      csv.writeln('"${cmd.command}","${cmd.timestamp.toIso8601String()}"');
    }
    
    return csv.toString();
  }

  String _commandsToText(List<CliCommand> commands) {
    final buffer = StringBuffer();
    buffer.writeln('Redis CLI Command History');
    buffer.writeln('=========================');
    buffer.writeln('Exported: ${DateTime.now()}');
    buffer.writeln();
    
    for (final cmd in commands) {
      buffer.writeln('${cmd.timestamp}: ${cmd.command}');
    }
    
    return buffer.toString();
  }

  List<Map<String, dynamic>> _parseRedisProtocol(String content) {
    // Basic Redis protocol parser
    final lines = content.split('\n');
    final commands = <Map<String, dynamic>>[];
    
    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
      
      final parts = trimmed.split(' ');
      if (parts.length < 3) continue;
      
      final command = parts[0].toUpperCase();
      final key = parts[1];
      
      // Handle basic commands
      if (command == 'SET' && parts.length >= 3) {
        commands.add({
          'key': key,
          'type': 'string',
          'value': parts.sublist(2).join(' '),
        });
      }
    }
    
    return commands;
  }

  String _detectFormat(String filePath) {
    final extension = filePath.split('.').last.toLowerCase();
    if (SUPPORTED_IMPORT_FORMATS.containsKey(extension)) {
      return extension;
    }
    return 'json'; // Default
  }

  Future<List<Map<String, dynamic>>> _getConnectionProfiles(List<String>? profileNames) async {
    // This would normally fetch from connection manager
    return [];
  }

  Future<void> _importConnectionProfile(Map<String, dynamic> profile, bool overwriteExisting) async {
    // This would normally import to connection manager
  }
}

class ImportResult {
  final int imported;
  final int skipped;
  final int failed;
  final List<String> errors;

  ImportResult({
    required this.imported,
    required this.skipped,
    required this.failed,
    required this.errors,
  });

  factory ImportResult.empty() => ImportResult(
    imported: 0,
    skipped: 0,
    failed: 0,
    errors: [],
  );

  bool get success => failed == 0;
  double get successRate => (imported + skipped) / (imported + skipped + failed);
}