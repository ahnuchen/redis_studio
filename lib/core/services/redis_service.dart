import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:get/get.dart';
import 'package:redis/redis.dart' as redis_lib;
import 'package:redis_studio/core/models/redis_connection.dart';
import '../models/redis_key.dart';

class RedisService extends GetxService {
  redis_lib.Command? _command;
  RedisConnection? _currentConnection;
  final RxBool _isConnected = false.obs;
  final RxList<RedisKey> _keys = <RedisKey>[].obs;
  final RxString _status = ''.obs;
  final RxInt _currentDatabase = 0.obs;
  
  // SSH support
  Process? _sshProcess;
  int? _sshLocalPort;
  
  // Cluster support
  bool _isClusterMode = false;
  List<String>? _clusterNodes;
  
  // Sentinel support
  bool _isSentinelMode = false;
  String? _sentinelMasterAddress;

  bool get isConnected => _isConnected.value;
  List<RedisKey> get keys => _keys;
  String get status => _status.value;
  RedisConnection? get currentConnection => _currentConnection;
  int get currentDatabase => _currentDatabase.value;

  @override
  void onInit() {
    super.onInit();
    _status.value = '未连接';
  }

  @override
  void onClose() {
    disconnect();
    super.onClose();
  }

  Future<bool> connect(RedisConnection connection) async {
    try {
      _status.value = '正在连接...';
      
      // Handle different connection types
      if (connection.sshConfig != null) {
        return await _connectViaSSH(connection);
      } else if (connection.sentinelConfig != null) {
        return await _connectViaSentinel(connection);
      } else if (connection.isCluster) {
        return await _connectToCluster(connection);
      } else {
        return await _connectDirect(connection);
      }
    } catch (e) {
      _status.value = '连接失败: $e';
      _isConnected.value = false;
      return false;
    }
  }

  Future<bool> _connectDirect(RedisConnection connection) async {
    try {
      final conn = redis_lib.RedisConnection();
      
      // Configure SSL if enabled
      if (connection.sslConfig?.enabled ?? false) {
        SecurityContext? securityContext;
        if (connection.sslConfig?.certPath != null || 
            connection.sslConfig?.keyPath != null ||
            connection.sslConfig?.caPath != null) {
          securityContext = SecurityContext();
          
          if (connection.sslConfig?.certPath != null) {
            securityContext.useCertificateChain(connection.sslConfig!.certPath!);
          }
          if (connection.sslConfig?.keyPath != null) {
            securityContext.usePrivateKey(connection.sslConfig!.keyPath!);
          }
          if (connection.sslConfig?.caPath != null) {
            securityContext.setTrustedCertificates(connection.sslConfig!.caPath!);
          }
        }
        
        final socket = await SecureSocket.connect(
          connection.host,
          connection.port,
          context: securityContext,
          onBadCertificate: (certificate) => !connection.sslConfig!.rejectUnauthorized,
        );
        
        _command = await conn.connect(connection.host, connection.port);
      } else {
        _command = await conn.connect(connection.host, connection.port);
        if (connection.password != null) {
          await _command!.send_object(['AUTH', connection.password]);
        }
        if ((connection.database ?? 0) > 0) {
          await _command!.send_object(['SELECT', connection.database.toString()]);
        }
      }
      
      _currentConnection = connection;
      _isConnected.value = true;
      _currentDatabase.value = connection.database ?? 0;
      _status.value = '已连接到 ${connection.displayName}';
      
      return true;
    } catch (e) {
      throw Exception('连接失败: $e');
    }
  }

  Future<bool> _connectViaSSH(RedisConnection connection) async {
    try {
      final sshConfig = connection.sshConfig!;
      
      // Create SSH tunnel
      _sshLocalPort = await _findAvailablePort();
      if (_sshLocalPort == null) {
        throw Exception('无法找到可用端口');
      }
      
      final sshArgs = [
        '-L',
        '$_sshLocalPort:localhost:${connection.port}',
        '-p',
        sshConfig.port.toString(),
        '-N',
        '${sshConfig.username}@${sshConfig.host}',
      ];
      
      if (sshConfig.password != null) {
        // Use sshpass for password authentication
        _sshProcess = await Process.start('sshpass', ['-p', sshConfig.password!, 'ssh', ...sshArgs]);
      } else if (sshConfig.privateKeyPath != null) {
        // Use private key authentication
        final keyArgs = [
          '-i',
          sshConfig.privateKeyPath!,
        ];
        if (sshConfig.privateKeyPassword != null) {
          _sshProcess = await Process.start('sshpass', ['-P', 'passphrase', '-p', sshConfig.privateKeyPassword!, 'ssh', ...keyArgs, ...sshArgs]);
        } else {
          _sshProcess = await Process.start('ssh', [...keyArgs, ...sshArgs]);
        }
      } else {
        throw Exception('SSH配置错误: 需要提供密码或私钥');
      }
      
      // Wait for tunnel to be established
      await Future.delayed(Duration(seconds: 2));
      
      // Connect to local port
      final conn = redis_lib.RedisConnection();
      _command = await conn.connect('localhost', _sshLocalPort!);
      if (connection.password != null) {
        await _command!.send_object(['AUTH', connection.password]);
      }
      if ((connection.database ?? 0) > 0) {
        await _command!.send_object(['SELECT', connection.database.toString()]);
      }
      
      _currentConnection = connection;
      _isConnected.value = true;
      _currentDatabase.value = connection.database ?? 0;
      _status.value = '已通过SSH连接到 ${connection.displayName}';
      
      return true;
    } catch (e) {
      _cleanupSSH();
      throw Exception('SSH连接失败: $e');
    }
  }

  Future<bool> _connectViaSentinel(RedisConnection connection) async {
    try {
      final sentinelConfig = connection.sentinelConfig!;
      
      // Connect to first sentinel to get master address
      String? masterAddress;
      for (final sentinel in sentinelConfig.sentinelNodes) {
        try {
          final parts = sentinel.split(':');
          final host = parts[0];
          final port = parts.length > 1 ? int.parse(parts[1]) : 26379;
          
          final sentinelConn = redis_lib.RedisConnection();
          final sentinelCmd = await sentinelConn.connect(host, port);
          
          final response = await sentinelCmd.send_object([
            'SENTINEL',
            'get-master-addr-by-name',
            sentinelConfig.masterName
          ]);
          
          if (response is List && response.length >= 2) {
            masterAddress = '${response[0]}:${response[1]}';
            break;
          }
        } catch (e) {
          continue;
        }
      }
      
      if (masterAddress == null) {
        throw Exception('无法通过Sentinel获取主节点地址');
      }
      
      final parts = masterAddress.split(':');
      final masterHost = parts[0];
      final masterPort = int.parse(parts[1]);
      
      // Connect to master
      final conn = redis_lib.RedisConnection();
      _command = await conn.connect(masterHost, masterPort);
      final authPassword = sentinelConfig.nodePassword ?? connection.password;
      if (authPassword != null) {
        await _command!.send_object(['AUTH', authPassword]);
      }
      if ((connection.database ?? 0) > 0) {
        await _command!.send_object(['SELECT', connection.database.toString()]);
      }
      
      _currentConnection = connection;
      _isSentinelMode = true;
      _sentinelMasterAddress = masterAddress;
      _isConnected.value = true;
      _currentDatabase.value = connection.database ?? 0;
      _status.value = '已连接到Sentinel主节点 $masterAddress';
      
      return true;
    } catch (e) {
      throw Exception('Sentinel连接失败: $e');
    }
  }

  Future<bool> _connectToCluster(RedisConnection connection) async {
    try {
      // For cluster mode, we need to handle MOVED responses
      final conn = redis_lib.RedisConnection();
      _command = await conn.connect(connection.host, connection.port);
      if (connection.password != null) {
        await _command!.send_object(['AUTH', connection.password]);
      }
      // Cluster mode ignores database selection
      
      // Get cluster nodes
      final response = await _command!.send_object(['CLUSTER', 'NODES']);
      if (response is String) {
        _clusterNodes = response.split('\n').where((node) => node.isNotEmpty).toList();
      }
      
      _currentConnection = connection;
      _isClusterMode = true;
      _isConnected.value = true;
      _currentDatabase.value = 0;
      _status.value = '已连接到Redis集群 ${connection.displayName}';
      
      return true;
    } catch (e) {
      throw Exception('集群连接失败: $e');
    }
  }

  Future<int?> _findAvailablePort() async {
    try {
      final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final port = server.port;
      await server.close();
      return port;
    } catch (e) {
      return null;
    }
  }

  void _cleanupSSH() {
    if (_sshProcess != null) {
      _sshProcess!.kill();
      _sshProcess = null;
    }
    _sshLocalPort = null;
  }

  Future<void> disconnect() async {
    try {
      if (_command != null) {
        await _command!.get_connection().close();
        _command = null;
      }
      
      _cleanupSSH();
      _currentConnection = null;
      _isConnected.value = false;
      _isClusterMode = false;
      _isSentinelMode = false;
      _currentDatabase.value = 0;
      _status.value = '已断开连接';
      _keys.clear();
    } catch (e) {
      _status.value = '断开连接失败: $e';
    }
  }

  Future<List<RedisKey>> getKeys({KeyFilter? filter}) async {
    if (!isConnected || _command == null) {
      throw Exception('未连接到Redis');
    }

    try {
      _status.value = '正在获取键值...';
      
      final pattern = filter?.pattern ?? '*';
      final count = filter?.count ?? 1000;
      final typeFilter = filter?.type;
      
      List<String> keys = [];
      
      if (_isClusterMode) {
        keys = await _getClusterKeys(pattern, count);
      } else {
        keys = await _getKeysFromDatabase(pattern, count);
      }
      
      // Filter by type if specified
      final filteredKeys = <String>[];
      for (final key in keys) {
        if (typeFilter != null) {
          final keyType = await _getKeyType(key);
          if (keyType == typeFilter) {
            filteredKeys.add(key);
          }
        } else {
          filteredKeys.add(key);
        }
      }
      
      // Get key details in parallel
      final redisKeys = <RedisKey>[];
      final batchSize = 50;
      
      for (var i = 0; i < filteredKeys.length; i += batchSize) {
        final batch = filteredKeys.skip(i).take(batchSize).toList();
        final futures = batch.map((key) => _getKeyDetails(key));
        final results = await Future.wait(futures);
        redisKeys.addAll(results);
      }
      
      _keys.assignAll(redisKeys);
      _status.value = '获取到 ${redisKeys.length} 个键值';
      
      return redisKeys;
    } catch (e) {
      _status.value = '获取键值失败: $e';
      rethrow;
    }
  }

  Future<List<String>> _getKeysFromDatabase(String pattern, int count) async {
    final keys = <String>[];
    String cursor = '0';
    
    do {
      final response = await _command!.send_object([
        'SCAN', cursor, 'MATCH', pattern, 'COUNT', count.toString()
      ]);
      
      if (response is List && response.length >= 2) {
        cursor = response[0].toString();
        final batchKeys = response[1] as List;
        keys.addAll(batchKeys.map((k) => k.toString()));
      }
    } while (cursor != '0' && keys.length < count);
    
    return keys;
  }

  Future<List<String>> _getClusterKeys(String pattern, int count) async {
    final keys = <String>[];
    
    // Get cluster nodes
    final nodesResponse = await _command!.send_object(['CLUSTER', 'NODES']);
    if (nodesResponse is String) {
      final nodes = nodesResponse.split('\n');
      
      for (final node in nodes) {
        if (node.contains('master')) {
          final parts = node.split(' ');
          if (parts.length >= 2) {
            final nodeAddress = parts[1].split('@')[0];
            final addrParts = nodeAddress.split(':');
            if (addrParts.length == 2) {
              try {
                final nodeConn = redis_lib.RedisConnection();
                final nodeCmd = await nodeConn.connect(addrParts[0], int.parse(addrParts[1]));
                if (_currentConnection?.password != null) {
                  await nodeCmd.send_object(['AUTH', _currentConnection!.password]);
                }
                
                final nodeKeys = await _getKeysFromDatabase(pattern, count);
                keys.addAll(nodeKeys);
                
                await nodeCmd.get_connection().close();
              } catch (e) {
                continue;
              }
            }
          }
        }
      }
    }
    
    return keys.toSet().toList(); // Remove duplicates
  }

  Future<RedisKey> _getKeyDetails(String key) async {
    final type = await _getKeyType(key);
    final ttl = await _getKeyTTL(key);
    final size = await _getKeySize(key, type);
    final memory = await _getKeyMemory(key);
    final encoding = await _getKeyEncoding(key);
    
    return RedisKey(
      key: key,
      type: type,
      ttl: ttl,
      size: size,
      memory: memory,
      encoding: encoding,
      lastModified: DateTime.now(),
    );
  }

  Future<RedisKeyType> _getKeyType(String key) async {
    try {
      final response = await _command!.send_object(['TYPE', key]);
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
        case 'rejson':
          return RedisKeyType.rejson;
        default:
          return RedisKeyType.unknown;
      }
    } catch (e) {
      return RedisKeyType.unknown;
    }
  }

  Future<int> _getKeyTTL(String key) async {
    try {
      final response = await _command!.send_object(['TTL', key]);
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
      
      final response = await _command!.send_object([command, key]);
      return response is int ? response : 0;
    } catch (e) {
      return 0;
    }
  }

  Future<int> _getKeyMemory(String key) async {
    try {
      final response = await _command!.send_object(['MEMORY', 'USAGE', key]);
      return response is int ? response : 0;
    } catch (e) {
      return 0;
    }
  }

  Future<String?> _getKeyEncoding(String key) async {
    try {
      final response = await _command!.send_object(['OBJECT', 'ENCODING', key]);
      return response?.toString();
    } catch (e) {
      return null;
    }
  }

  // High-level operations
  Future<List<int>> getDatabases() async {
    if (!isConnected || _command == null) {
      throw Exception('未连接到Redis');
    }

    try {
      final response = await _command!.send_object(['CONFIG', 'GET', 'databases']);
      if (response is List && response.length >= 2) {
        final count = int.tryParse(response[1].toString()) ?? 16;
        return List.generate(count, (i) => i);
      }
      return List.generate(16, (i) => i);
    } catch (e) {
      return List.generate(16, (i) => i);
    }
  }

  Future<bool> selectDatabase(int db) async {
    if (!isConnected || _command == null) {
      throw Exception('未连接到Redis');
    }

    if (_isClusterMode) {
      throw Exception('集群模式不支持选择数据库');
    }

    try {
      final response = await _command!.send_object(['SELECT', db.toString()]);
      if (response == 'OK') {
        _currentDatabase.value = db;
        await getKeys();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<void> refreshKeys() async {
    await getKeys();
  }

  Future<bool> flushDatabase() async {
    if (!isConnected || _command == null) {
      throw Exception('未连接到Redis');
    }

    if (_isClusterMode) {
      throw Exception('集群模式不支持清空数据库');
    }

    try {
      final response = await _command!.send_object(['FLUSHDB']);
      return response == 'OK';
    } catch (e) {
      return false;
    }
  }

  Future<bool> flushAll() async {
    if (!isConnected || _command == null) {
      throw Exception('未连接到Redis');
    }

    try {
      final response = await _command!.send_object(['FLUSHALL']);
      return response == 'OK';
    } catch (e) {
      return false;
    }
  }

  // Add more methods as needed for key operations, memory analysis, etc.
}