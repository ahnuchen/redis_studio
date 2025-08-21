import 'dart:async';
import 'dart:convert';
// import 'package:redis/redis.dart'; // 暂时注释掉，使用模拟实现

class RedisConnection {
  final String name;
  final String host;
  final int port;
  final String? password;
  final int db;
  final bool isConnected;
  final DateTime? lastConnected;

  RedisConnection({
    required this.name,
    required this.host,
    required this.port,
    this.password,
    this.db = 0,
    this.isConnected = false,
    this.lastConnected,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'host': host,
      'port': port,
      'password': password,
      'db': db,
      'isConnected': isConnected,
      'lastConnected': lastConnected?.toIso8601String(),
    };
  }

  factory RedisConnection.fromJson(Map<String, dynamic> json) {
    return RedisConnection(
      name: json['name'],
      host: json['host'],
      port: json['port'],
      password: json['password'],
      db: json['db'] ?? 0,
      isConnected: json['isConnected'] ?? false,
      lastConnected: json['lastConnected'] != null
          ? DateTime.parse(json['lastConnected'])
          : null,
    );
  }
}

class RedisService {
  RedisConnection? _currentConnection;
  RedisConnection? get currentConnection => _currentConnection;

  RedisConnection? _client;
  RedisConnection? get client => _client;

  bool get isConnected =>
      _client != null && _currentConnection?.isConnected == true;

  final StreamController<bool> _connectionStatusController =
      StreamController<bool>.broadcast();
  Stream<bool> get connectionStatusStream => _connectionStatusController.stream;

  Future<bool> connect(RedisConnection connection) async {
    try {
      await disconnect();

      // 模拟连接成功
      await Future.delayed(const Duration(milliseconds: 500));

      _currentConnection = RedisConnection(
        name: connection.name,
        host: connection.host,
        port: connection.port,
        password: connection.password,
        db: connection.db,
        isConnected: true,
        lastConnected: DateTime.now(),
      );

      _client = _currentConnection;
      _connectionStatusController.add(true);
      return true;
    } catch (e) {
      await disconnect();
      rethrow;
    }
  }

  Future<void> disconnect() async {
    try {
      _client = null;

      if (_currentConnection != null) {
        _currentConnection = RedisConnection(
          name: _currentConnection!.name,
          host: _currentConnection!.host,
          port: _currentConnection!.port,
          password: _currentConnection!.password,
          db: _currentConnection!.db,
          isConnected: false,
          lastConnected: _currentConnection!.lastConnected,
        );
      }

      _connectionStatusController.add(false);
    } catch (e) {
      // 忽略断开连接时的错误
    }
  }

  Future<bool> testConnection(RedisConnection connection) async {
    try {
      // 模拟连接测试
      await Future.delayed(const Duration(milliseconds: 300));
      return true;
    } catch (e) {
      return false;
    }
  }

  // 获取键列表
  Future<List<String>> getKeys({String pattern = '*', int count = 100}) async {
    if (_client == null) {
      throw Exception('Not connected to Redis');
    }

    // 模拟键列表
    await Future.delayed(const Duration(milliseconds: 200));
    return [
      'user:1',
      'user:2',
      'session:abc123',
      'cache:data',
      'config:app',
      'temp:file1',
      'temp:file2',
      'log:error',
      'log:info',
      'stats:visits',
      'hash:user:1',
      'list:queue:1',
      'set:tags',
      'zset:scores',
    ].take(count).toList();
  }

  // 获取键类型
  Future<String> getKeyType(String key) async {
    if (_client == null) {
      throw Exception('Not connected to Redis');
    }
    // 模拟键类型
    await Future.delayed(const Duration(milliseconds: 100));
    if (key.startsWith('hash:')) return 'hash';
    if (key.startsWith('list:')) return 'list';
    if (key.startsWith('set:')) return 'set';
    if (key.startsWith('zset:')) return 'zset';
    return 'string';
  }

  // 获取键的TTL
  Future<int> getKeyTTL(String key) async {
    if (_client == null) {
      throw Exception('Not connected to Redis');
    }
    // 模拟TTL
    await Future.delayed(const Duration(milliseconds: 100));
    return 3600; // 1小时
  }

  // 删除键
  Future<bool> deleteKey(String key) async {
    if (_client == null) {
      throw Exception('Not connected to Redis');
    }
    // 模拟删除
    await Future.delayed(const Duration(milliseconds: 200));
    return true;
  }

  // 设置键过期时间
  Future<bool> setKeyTTL(String key, int seconds) async {
    if (_client == null) {
      throw Exception('Not connected to Redis');
    }
    // 模拟设置TTL
    await Future.delayed(const Duration(milliseconds: 200));
    return true;
  }

  // 获取Redis信息
  Future<Map<String, String>> getInfo() async {
    if (_client == null) {
      throw Exception('Not connected to Redis');
    }

    // 模拟Redis信息
    await Future.delayed(const Duration(milliseconds: 200));
    return {
      'redis_version': '6.2.0',
      'os': 'Darwin 22.3.0 x86_64',
      'process_id': '12345',
      'used_memory': '3.79M',
      'used_memory_peak': '3.81M',
      'connected_clients': '2',
      'total_connections_received': '4',
      'total_commands_processed': '197',
    };
  }

  void dispose() {
    disconnect();
    _connectionStatusController.close();
  }
}
