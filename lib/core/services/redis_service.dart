import 'package:get/get.dart';
import 'package:redis/redis.dart';
import '../models/connection.dart';
import '../models/redis_key.dart';

class RedisService extends GetxService {
  RedisConnection? _currentConnection;
  RedisConnection? _redisClient;
  final RxBool _isConnected = false.obs;
  final RxList<RedisKey> _keys = <RedisKey>[].obs;
  final RxString _status = ''.obs;

  bool get isConnected => _isConnected.value;
  List<RedisKey> get keys => _keys;
  String get status => _status.value;
  RedisConnection? get currentConnection => _currentConnection;

  @override
  void onInit() {
    super.onInit();
    _status.value = '未连接';
  }

  Future<bool> connect(RedisConnection connection) async {
    try {
      _status.value = '正在连接...';
      
      // 创建Redis连接
      final conn = RedisConnection();
      await conn.connect(
        connection.host,
        connection.port,
        password: connection.password,
        database: connection.database ?? 0,
      );
      
      _redisClient = conn;
      _currentConnection = connection;
      _isConnected.value = true;
      _status.value = '已连接到 ${connection.name}';
      
      return true;
    } catch (e) {
      _status.value = '连接失败: $e';
      _isConnected.value = false;
      return false;
    }
  }

  Future<void> disconnect() async {
    try {
      if (_redisClient != null) {
        await _redisClient!.close();
        _redisClient = null;
      }
      _currentConnection = null;
      _isConnected.value = false;
      _status.value = '已断开连接';
      _keys.clear();
    } catch (e) {
      _status.value = '断开连接失败: $e';
    }
  }

  Future<List<RedisKey>> getKeys({String pattern = '*', int count = 100}) async {
    if (!isConnected || _redisClient == null) {
      throw Exception('未连接到Redis');
    }

    try {
      _status.value = '正在获取键值...';
      
      final cmd = _redisClient!.send_object(['SCAN', '0', 'MATCH', pattern, 'COUNT', count.toString()]);
      final response = await cmd;
      
      if (response is List && response.length >= 2) {
        final keys = response[1] as List;
        final redisKeys = <RedisKey>[];
        
        for (final key in keys) {
          final keyStr = key.toString();
          final type = await _getKeyType(keyStr);
          final ttl = await _getKeyTTL(keyStr);
          final size = await _getKeySize(keyStr, type);
          
          redisKeys.add(RedisKey(
            key: keyStr,
            type: type,
            ttl: ttl,
            size: size,
          ));
        }
        
        _keys.assignAll(redisKeys);
        _status.value = '获取到 ${_keys.length} 个键值';
        
        return _keys;
      }
      
      return [];
    } catch (e) {
      _status.value = '获取键值失败: $e';
      rethrow;
    }
  }

  Future<RedisKeyType> _getKeyType(String key) async {
    try {
      final cmd = _redisClient!.send_object(['TYPE', key]);
      final response = await cmd;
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
    } catch (e) {
      return RedisKeyType.unknown;
    }
  }

  Future<int> _getKeyTTL(String key) async {
    try {
      final cmd = _redisClient!.send_object(['TTL', key]);
      final response = await cmd;
      return response is int ? response : -1;
    } catch (e) {
      return -1;
    }
  }

  Future<int> _getKeySize(String key, RedisKeyType type) async {
    try {
      String command;
      switch (type) {
        case RedisKeyType.string:
          command = 'STRLEN';
          break;
        case RedisKeyType.list:
          command = 'LLEN';
          break;
        case RedisKeyType.set:
          command = 'SCARD';
          break;
        case RedisKeyType.hash:
          command = 'HLEN';
          break;
        case RedisKeyType.zset:
          command = 'ZCARD';
          break;
        case RedisKeyType.stream:
          command = 'XLEN';
          break;
        default:
          return 0;
      }
      
      final cmd = _redisClient!.send_object([command, key]);
      final response = await cmd;
      return response is int ? response : 0;
    } catch (e) {
      return 0;
    }
  }

  Future<dynamic> executeCommand(String command) async {
    if (!isConnected || _redisClient == null) {
      throw Exception('未连接到Redis');
    }

    try {
      _status.value = '执行命令: $command';
      
      final parts = command.trim().split(' ');
      final cmd = _redisClient!.send_object(parts);
      final response = await cmd;
      
      _status.value = '命令执行完成';
      return response;
    } catch (e) {
      _status.value = '命令执行失败: $e';
      rethrow;
    }
  }

  Future<dynamic> getKeyValue(String key) async {
    if (!isConnected || _redisClient == null) {
      throw Exception('未连接到Redis');
    }

    try {
      final type = await _getKeyType(key);
      String command;
      
      switch (type) {
        case RedisKeyType.string:
          command = 'GET';
          break;
        case RedisKeyType.list:
          command = 'LRANGE';
          break;
        case RedisKeyType.set:
          command = 'SMEMBERS';
          break;
        case RedisKeyType.hash:
          command = 'HGETALL';
          break;
        case RedisKeyType.zset:
          command = 'ZRANGE';
          break;
        case RedisKeyType.stream:
          command = 'XRANGE';
          break;
        default:
          throw Exception('不支持的数据类型');
      }
      
      final cmd = _redisClient!.send_object([command, key]);
      return await cmd;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getServerInfo() async {
    if (!isConnected || _redisClient == null) {
      throw Exception('未连接到Redis');
    }

    try {
      final cmd = _redisClient!.send_object(['INFO']);
      final response = await cmd;
      
      if (response is String) {
        final lines = response.split('\n');
        final info = <String, dynamic>{};
        
        for (final line in lines) {
          if (line.contains(':')) {
            final parts = line.split(':');
            if (parts.length >= 2) {
              info[parts[0]] = parts[1].trim();
            }
          }
        }
        
        return info;
      }
      
      return {};
    } catch (e) {
      return {};
    }
  }

  Future<void> refreshKeys() async {
    await getKeys();
  }

  Future<bool> deleteKey(String key) async {
    if (!isConnected || _redisClient == null) {
      throw Exception('未连接到Redis');
    }

    try {
      final cmd = _redisClient!.send_object(['DEL', key]);
      final response = await cmd;
      return response is int && response > 0;
    } catch (e) {
      return false;
    }
  }

  Future<bool> setKeyTTL(String key, int seconds) async {
    if (!isConnected || _redisClient == null) {
      throw Exception('未连接到Redis');
    }

    try {
      final cmd = _redisClient!.send_object(['EXPIRE', key, seconds.toString()]);
      final response = await cmd;
      return response is int && response > 0;
    } catch (e) {
      return false;
    }
  }
}
