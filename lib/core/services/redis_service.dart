import 'dart:async';
import 'dart:convert';
import 'package:redis/redis.dart' as redis;
import '../../models/redis_connection.dart';
import '../../models/redis_key.dart';
import '../../models/connection_config.dart';
import '../../models/redis_stream.dart';
import '../../models/redis_json.dart';
import 'ssh_service.dart';
import 'ssh_tunnel_service.dart';
import 'command_log_service.dart';

class RedisService {
  RedisConnection? _currentConnection;
  redis.Command? _command;
  final SshService _sshService = SshService();
  final SshTunnelService _sshTunnelService = SshTunnelService();
  final CommandLogService _logService = CommandLogService();
  int? _currentTunnelPort;

  RedisConnection? get currentConnection => _currentConnection;
  bool get isConnected => _command != null;

  Future<void> connect(ConnectionConfig config) async {
    try {
      String host = config.host;
      int port = config.port;

      _currentConnection = RedisConnection(
        id: config.id,
        name: config.name,
        host: host,
        port: port,
        password: config.password,
        db: config.database,
      );

      final conn = redis.RedisConnection();
      
      _command = await conn.connect(host, port);

      // Authenticate if needed
      if (config.password != null) {
        await _command!.send_object(['AUTH', config.password]);
      }

      // Select database
      if (config.database != 0) {
        await _command!.send_object(['SELECT', config.database.toString()]);
      }

    } catch (e) {
      _command = null;
      _currentConnection = null;
      throw Exception('Failed to connect: $e');
    }
  }

  Future<void> connectWithSsh(RedisConnection connection) async {
    try {
      String host = connection.host;
      int port = connection.port;

      // Create SSH tunnel if enabled
      if (connection.useSshTunnel) {
        final tunnelPort = await _sshTunnelService.createTunnel(connection);
        host = '127.0.0.1';
        port = tunnelPort;
        _currentTunnelPort = tunnelPort;
      }

      _currentConnection = connection;

      final conn = redis.RedisConnection();
      
      _command = await conn.connect(host, port);

      // Authenticate if needed
      if (connection.password != null) {
        await _command!.send_object(['AUTH', connection.password]);
      }

      // Select database
      if (connection.db != 0) {
        await _command!.send_object(['SELECT', connection.db.toString()]);
      }

    } catch (e) {
      _command = null;
      _currentConnection = null;
      throw Exception('Failed to connect: $e');
    }
  }

  Future<void> disconnect() async {
    try {
      await _command?.get_connection().close();
      
      // Close SSH tunnel if exists
      if (_currentConnection != null) {
        await _sshTunnelService.closeTunnel(_currentConnection!.id);
        _currentTunnelPort = null;
      }
    } finally {
      _command = null;
      _currentConnection = null;
    }
  }

  Future<void> switchDatabase(int database) async {
    if (_command == null) return;
    await _command!.send_object(['SELECT', database]);
  }

  Future<List<RedisKey>> getKeys({String pattern = '*'}) async {
    if (_command == null) return [];
    
    try {
      final keys = await _command!.send_object(['KEYS', pattern]) as List;
      final keyList = <RedisKey>[];

      for (final key in keys) {
        try {
          final type = await _command!.send_object(['TYPE', key]) as String;
          final ttl = await _command!.send_object(['TTL', key]) as int;
          
          keyList.add(RedisKey(
            key: key,
            type: type,
            ttl: ttl,
          ));
        } catch (e) {
          print('Error getting key info for $key: $e');
        }
      }

      return keyList;
    } catch (e) {
      print('Failed to get keys with pattern $pattern: $e');
      return [];
    }
  }

  Future<int?> getKeyTTL(String key) async {
    if (_command == null) return null;
    return await _command!.send_object(['TTL', key]) as int;
  }

  Future<void> deleteKey(String key) async {
    if (_command == null) return;
    await _command!.send_object(['DEL', key]);
  }

  Future<String?> getStringValue(String key) async {
    if (_command == null) return null;
    return await _command!.send_object(['GET', key]) as String?;
  }

  Future<Map<String, dynamic>?> getHashValue(String key) async {
    if (_command == null) return null;
    final result = await _command!.send_object(['HGETALL', key]) as List;
    final map = <String, dynamic>{};
    for (var i = 0; i < result.length; i += 2) {
      map[result[i]] = result[i + 1];
    }
    return map;
  }

  Future<List<String>?> getListValue(String key) async {
    if (_command == null) return null;
    return await _command!.send_object(['LRANGE', key, 0, -1]) as List<String>?;
  }

  Future<List<String>?> getSetValue(String key) async {
    if (_command == null) return null;
    return await _command!.send_object(['SMEMBERS', key]) as List<String>?;
  }

  Future<List<Map<String, dynamic>>?> getZSetValue(String key) async {
    if (_command == null) return null;
    final result = await _command!.send_object(['ZRANGE', key, 0, -1, 'WITHSCORES']) as List;
    final list = <Map<String, dynamic>>[];
    for (var i = 0; i < result.length; i += 2) {
      list.add({
        'member': result[i],
        'score': double.tryParse(result[i + 1].toString()) ?? 0.0,
      });
    }
    return list;
  }

  Future<void> setStringValue(String key, String value) async {
    if (_command == null) return;
    await _command!.send_object(['SET', key, value]);
  }

  Future<void> setHashValue(String key, Map<String, dynamic> value) async {
    if (_command == null) return;
    for (final entry in value.entries) {
      await _command!.send_object(['HSET', key, entry.key, entry.value]);
    }
  }

  Future<void> setListValue(String key, List<String> value) async {
    if (_command == null) return;
    await _command!.send_object(['DEL', key]); // Clear existing list
    for (final item in value) {
      await _command!.send_object(['RPUSH', key, item]);
    }
  }

  Future<void> setSetValue(String key, List<String> value) async {
    if (_command == null) return;
    await _command!.send_object(['DEL', key]); // Clear existing set
    for (final item in value) {
      await _command!.send_object(['SADD', key, item]);
    }
  }

  Future<void> setZSetValue(String key, List<Map<String, dynamic>> value) async {
    if (_command == null) return;
    await _command!.send_object(['DEL', key]); // Clear existing zset
    for (final item in value) {
      await _command!.send_object(['ZADD', key, item['score'], item['member']]);
    }
  }

  Future<void> setKeyTTL(String key, int ttl) async {
    if (_command == null) return;
    if (ttl > 0) {
      await _command!.send_object(['EXPIRE', key, ttl]);
    } else if (ttl == 0) {
      await _command!.send_object(['PERSIST', key]);
    }
  }

  String _formatTTL(int ttl) {
    if (ttl == -1) return '永不过期';
    if (ttl == -2) return '键不存在';
    if (ttl == 0) return '已过期';

    final days = ttl ~/ 86400;
    final hours = (ttl % 86400) ~/ 3600;
    final minutes = (ttl % 3600) ~/ 60;

    if (days > 0) return '$days天${hours}小时';
    if (hours > 0) return '$hours小时${minutes}分钟';
    return '$minutes分钟';
  }

  Future<Map<String, dynamic>> getServerInfo() async {
    if (_command == null) return {};
    
    try {
      final info = await _command!.send_object(['INFO']) as String;
      final sections = <String, dynamic>{};
      
      final lines = info.split('\r\n');
      String currentSection = '';
      
      for (final line in lines) {
        if (line.isEmpty || line.startsWith('#')) continue;
        
        if (line.startsWith('# ')) {
          currentSection = line.substring(2);
          sections[currentSection] = <String, String>{};
        } else {
          final parts = line.split(':');
          if (parts.length == 2) {
            (sections[currentSection] as Map<String, String>)[parts[0]] = parts[1];
          }
        }
      }
      
      return sections;
    } catch (e) {
      return {};
    }
  }

  Future<List<String>> executeCommand(String command) async {
    if (_command == null) return [];
    
    final stopwatch = Stopwatch()..start();
    final parts = command.split(' ');
    final commandName = parts.isNotEmpty ? parts[0] : '';
    final args = parts.length > 1 ? parts.sublist(1) : <String>[];
    
    try {
      final result = await _command!.send_object(parts);
      stopwatch.stop();
      
      List<String> resultStrings;
      if (result is List) {
        resultStrings = result.map((item) => item.toString()).toList();
      } else {
        resultStrings = [result.toString()];
      }
      
      // 记录命令日志
      _logCommand(
        command: commandName,
        args: args,
        executionTime: stopwatch.elapsed,
        success: true,
        result: resultStrings.join('\n'),
        connectionId: _currentConnection?.id ?? '',
        database: _currentConnection?.db ?? 0,
      );
      
      return resultStrings;
    } catch (e) {
      stopwatch.stop();
      
      // 记录失败的命令
      _logCommand(
        command: commandName,
        args: args,
        executionTime: stopwatch.elapsed,
        success: false,
        error: e.toString(),
        connectionId: _currentConnection?.id ?? '',
        database: _currentConnection?.db ?? 0,
      );
      
      return ['Error: $e'];
    }
  }

  void _logCommand({
    required String command,
    required List<String> args,
    required Duration executionTime,
    required bool success,
    String? result,
    String? error,
    required String connectionId,
    required int database,
  }) {
    // 初始化日志服务（如果还没有初始化）
    _logService.initialize().then((_) {
      _logService.logCommand(
        command: command,
        args: args,
        executionTime: executionTime,
        success: success,
        result: result,
        error: error,
        connectionId: connectionId,
        database: database,
      );
    });
  }

  Future<List<String>> getSlowLog() async {
    if (_command == null) return [];
    
    try {
      final log = await _command!.send_object(['SLOWLOG', 'GET', 100]) as List;
      return log.map((item) => item.toString()).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> flushDatabase() async {
    if (_command == null) return;
    await _command!.send_object(['FLUSHDB']);
  }

  Future<void> flushAll() async {
    if (_command == null) return;
    await _command!.send_object(['FLUSHALL']);
  }

  Future<Map<String, dynamic>> getMemoryUsage() async {
    if (_command == null) return {};
    
    try {
      final info = await getServerInfo();
      final memoryInfo = info['Memory'] as Map<String, String>? ?? {};
      return {
        'used_memory': memoryInfo['used_memory'] ?? '0',
        'used_memory_human': memoryInfo['used_memory_human'] ?? '0B',
        'used_memory_peak': memoryInfo['used_memory_peak'] ?? '0',
        'used_memory_peak_human': memoryInfo['used_memory_peak_human'] ?? '0B',
        'used_memory_lua': memoryInfo['used_memory_lua'] ?? '0',
        'mem_fragmentation_ratio': memoryInfo['mem_fragmentation_ratio'] ?? '1.0',
      };
    } catch (e) {
      return {};
    }
  }

  Future<int> getKeyCount() async {
    if (_command == null) return 0;
    
    try {
      final count = await _command!.send_object(['DBSIZE']) as int;
      return count;
    } catch (e) {
      return 0;
    }
  }

  Future<List<int>> getDatabaseSizes() async {
    if (_command == null) return [];
    
    try {
      final info = await getServerInfo();
      final dbInfo = info['Keyspace'] as Map<String, String>? ?? {};
      final sizes = <int>[];
      
      for (var i = 0; i < 16; i++) {
        final dbKey = 'db$i';
        if (dbInfo.containsKey(dbKey)) {
          final dbStr = dbInfo[dbKey]!;
          final parts = dbStr.split(',');
          if (parts.length > 0) {
            final keys = int.tryParse(parts[0].split('=')[1]) ?? 0;
            sizes.add(keys);
          }
        } else {
          sizes.add(0);
        }
      }
      
      return sizes;
    } catch (e) {
      return List.filled(16, 0);
    }
  }

  Future<List<String>> getClients() async {
    if (_command == null) return [];
    
    try {
      final clients = await _command!.send_object(['CLIENT', 'LIST']) as String;
      return clients.split('\n').where((client) => client.isNotEmpty).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> killClient(String clientId) async {
    if (_command == null) return;
    await _command!.send_object(['CLIENT', 'KILL', clientId]);
  }

  Future<void> renameKey(String oldKey, String newKey) async {
    if (_command == null) return;
    await _command!.send_object(['RENAME', oldKey, newKey]);
  }

  Future<void> moveKey(String key, int database) async {
    if (_command == null) return;
    await _command!.send_object(['MOVE', key, database]);
  }

  Future<void> copyKey(String key, String newKey) async {
    if (_command == null) return;
    await _command!.send_object(['COPY', key, newKey]);
  }

  Future<void> expireKey(String key, int seconds) async {
    if (_command == null) return;
    await _command!.send_object(['EXPIRE', key, seconds]);
  }

  Future<void> persistKey(String key) async {
    if (_command == null) return;
    await _command!.send_object(['PERSIST', key]);
  }

  Future<int> getKeyMemoryUsage(String key) async {
    if (_command == null) return 0;
    
    try {
      final result = await _command!.send_object(['MEMORY', 'USAGE', key]) as int?;
      return result ?? 0;
    } catch (e) {
      return 0;
    }
  }

  Future<String> getKeyType(String key) async {
    if (_command == null) return 'unknown';
    
    try {
      final result = await _command!.send_object(['TYPE', key]) as String;
      return result;
    } catch (e) {
      return 'unknown';
    }
  }

  Future<List<String>> scanKeys({String pattern = '*', int count = 100}) async {
    if (_command == null) return [];
    
    try {
      final result = await _command!.send_object(['SCAN', 0, 'MATCH', pattern, 'COUNT', count]) as List;
      return (result[1] as List).map((item) => item.toString()).toList();
    } catch (e) {
      return [];
    }
  }

  // Redis Streams methods
  Future<List<RedisStreamEntry>> xRead(String key, {String start = '0', int count = 100}) async {
    if (_command == null) return [];
    
    try {
      final result = await _command!.send_object(['XREAD', 'STREAMS', key, start]) as List?;
      if (result == null || result.isEmpty) return [];
      
      final entries = <RedisStreamEntry>[];
      for (final stream in result) {
        final streamName = stream[0] as String;
        final messages = stream[1] as List;
        for (final message in messages) {
          final id = message[0] as String;
          final fields = message[1] as List;
          final data = <String, String>{};
          for (var i = 0; i < fields.length; i += 2) {
            data[fields[i]] = fields[i + 1];
          }
          entries.add(RedisStreamEntry(id: id, fields: data));
        }
      }
      return entries;
    } catch (e) {
      return [];
    }
  }

  Future<int> xLen(String key) async {
    if (_command == null) return 0;
    
    try {
      final result = await _command!.send_object(['XLEN', key]) as int?;
      return result ?? 0;
    } catch (e) {
      return 0;
    }
  }

  Future<String?> xAdd(String key, Map<String, String> fields, {String? id = '*'}) async {
    if (_command == null) return null;
    
    try {
      final args = ['XADD', key, id!];
      fields.forEach((k, v) {
        args.addAll([k, v]);
      });
      
      final result = await _command!.send_object(args) as String?;
      return result;
    } catch (e) {
      return null;
    }
  }

  Future<int> xDel(String key, List<String> ids) async {
    if (_command == null) return 0;
    
    try {
      final args = ['XDEL', key, ...ids];
      final result = await _command!.send_object(args) as int?;
      return result ?? 0;
    } catch (e) {
      return 0;
    }
  }

  // Stream Groups methods
  Future<List<RedisStreamGroup>> xInfoGroups(String key) async {
    if (_command == null) return [];
    
    try {
      final result = await _command!.send_object(['XINFO', 'GROUPS', key]) as List?;
      if (result == null) return [];
      
      final groups = <RedisStreamGroup>[];
      for (final group in result) {
        final groupData = group as List;
        groups.add(RedisStreamGroup(
          name: groupData[1] as String,
          consumers: int.parse(groupData[3].toString()),
          pending: int.parse(groupData[5].toString()),
          lastDeliveredId: groupData[7] as String,
        ));
      }
      return groups;
    } catch (e) {
      return [];
    }
  }

  Future<List<RedisStreamConsumer>> xInfoConsumers(String key, String groupName) async {
    if (_command == null) return [];
    
    try {
      final result = await _command!.send_object(['XINFO', 'CONSUMERS', key, groupName]) as List?;
      if (result == null) return [];
      
      final consumers = <RedisStreamConsumer>[];
      for (final consumer in result) {
        final consumerData = consumer as List;
        consumers.add(RedisStreamConsumer(
          name: consumerData[1] as String,
          group: '', // Default empty group
          pendingMessages: int.parse(consumerData[3].toString()),
          lastDeliveredId: '0-0', // Default
        ));
      }
      return consumers;
    } catch (e) {
      return [];
    }
  }

  Future<bool> xGroupCreate(String key, String groupName, {String id = '0'}) async {
    if (_command == null) return false;
    
    try {
      await _command!.send_object(['XGROUP', 'CREATE', key, groupName, id, 'MKSTREAM']);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> xGroupDestroy(String key, String groupName) async {
    if (_command == null) return false;
    
    try {
      await _command!.send_object(['XGROUP', 'DESTROY', key, groupName]);
      return true;
    } catch (e) {
      return false;
    }
  }

  // RedisJSON methods
  Future<dynamic> jsonGet(String key, {String path = r'$'}) async {
    if (_command == null) return null;
    
    try {
      final result = await _command!.send_object(['JSON.GET', key, path]);
      if (result == null) return null;
      
      if (result is String) {
        return jsonDecode(result);
      }
      return result;
    } catch (e) {
      return null;
    }
  }

  Future<bool> jsonSet(String key, String path, dynamic value) async {
    if (_command == null) return false;
    
    try {
      final jsonValue = jsonEncode(value);
      await _command!.send_object(['JSON.SET', key, path, jsonValue]);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<int> jsonDel(String key, {String path = r'$'}) async {
    if (_command == null) return 0;
    
    try {
      final result = await _command!.send_object(['JSON.DEL', key, path]) as int?;
      return result ?? 0;
    } catch (e) {
      return 0;
    }
  }

  Future<List<String>> jsonObjKeys(String key, {String path = r'$'}) async {
    if (_command == null) return [];
    
    try {
      final result = await _command!.send_object(['JSON.OBJKEYS', key, path]) as List?;
      return result?.map((e) => e.toString()).toList() ?? [];
    } catch (e) {
      return [];
    }
  }

  Future<int> jsonObjLen(String key, {String path = r'$'}) async {
    if (_command == null) return 0;
    
    try {
      final result = await _command!.send_object(['JSON.OBJLEN', key, path]) as int?;
      return result ?? 0;
    } catch (e) {
      return 0;
    }
  }
}