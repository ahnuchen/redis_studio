import 'dart:async';
import 'package:redis/redis.dart' as redis;
import '../../models/redis_sentinel.dart';
import '../../models/redis_connection.dart';

class SentinelService {
  final Map<String, redis.Command> _sentinelConnections = {};

  Future<void> connectToSentinel(RedisSentinel sentinelConfig) async {
    try {
      // 连接到第一个可用的哨兵节点
      for (final sentinel in sentinelConfig.sentinels) {
        try {
          final conn = redis.RedisConnection();
          final command = await conn.connect(sentinel.host, sentinel.port);
          
          // 认证（如果需要）
          if (sentinelConfig.password != null) {
            await command.send_object(['AUTH', sentinelConfig.password]);
          }
          
          _sentinelConnections[sentinelConfig.id] = command;
          break;
        } catch (e) {
          continue; // 尝试下一个哨兵节点
        }
      }
    } catch (e) {
      throw Exception('无法连接到任何哨兵节点: $e');
    }
  }

  Future<List<RedisMasterInfo>> discoverMasters(String sentinelId) async {
    final command = _sentinelConnections[sentinelId];
    if (command == null) {
      throw Exception('哨兵连接不存在');
    }

    try {
      final result = await command.send_object(['SENTINEL', 'masters']) as List;
      final masters = <RedisMasterInfo>[];

      for (final masterData in result) {
        if (masterData is List) {
          final masterMap = <String, String>{};
          for (var i = 0; i < masterData.length; i += 2) {
            if (i + 1 < masterData.length) {
              masterMap[masterData[i] as String] = masterData[i + 1] as String;
            }
          }
          masters.add(RedisMasterInfo.fromMap(masterMap));
        }
      }

      return masters;
    } catch (e) {
      throw Exception('获取主节点信息失败: $e');
    }
  }

  Future<List<RedisSlaveInfo>> discoverSlaves(String sentinelId, String masterName) async {
    final command = _sentinelConnections[sentinelId];
    if (command == null) {
      throw Exception('哨兵连接不存在');
    }

    try {
      final result = await command.send_object(['SENTINEL', 'slaves', masterName]) as List;
      final slaves = <RedisSlaveInfo>[];

      for (final slaveData in result) {
        if (slaveData is List) {
          final slaveMap = <String, String>{};
          for (var i = 0; i < slaveData.length; i += 2) {
            if (i + 1 < slaveData.length) {
              slaveMap[slaveData[i] as String] = slaveData[i + 1] as String;
            }
          }
          slaves.add(RedisSlaveInfo.fromMap(slaveMap));
        }
      }

      return slaves;
    } catch (e) {
      throw Exception('获取从节点信息失败: $e');
    }
  }

  Future<Map<String, dynamic>> getMasterAddress(String sentinelId, String masterName) async {
    final command = _sentinelConnections[sentinelId];
    if (command == null) {
      throw Exception('哨兵连接不存在');
    }

    try {
      final result = await command.send_object(['SENTINEL', 'get-master-addr-by-name', masterName]) as List;
      if (result.length >= 2) {
        return {
          'host': result[0] as String,
          'port': int.tryParse(result[1] as String) ?? 6379,
        };
      }
      throw Exception('无法获取主节点地址');
    } catch (e) {
      throw Exception('获取主节点地址失败: $e');
    }
  }

  Future<bool> checkMasterHealth(String sentinelId, String masterName) async {
    try {
      final masters = await discoverMasters(sentinelId);
      final master = masters.firstWhere(
        (m) => m.name == masterName,
        orElse: () => throw Exception('主节点不存在'),
      );

      // 检查主节点状态
      final flags = master.flags;
      return (flags & 0x08) == 0; // 检查是否不是S_DOWN状态
    } catch (e) {
      return false;
    }
  }

  Future<RedisConnection> getActiveMasterConnection(
    RedisSentinel sentinelConfig,
    String masterName,
  ) async {
    try {
      // 获取当前主节点地址
      final masterAddress = await getMasterAddress(sentinelConfig.id, masterName);
      
      // 创建连接配置
      final connection = RedisConnection(
        id: '${sentinelConfig.id}_$masterName',
        name: '$masterName (Sentinel)',
        host: masterAddress['host'] as String,
        port: masterAddress['port'] as int,
        password: sentinelConfig.password,
        db: sentinelConfig.database,
      );

      return connection;
    } catch (e) {
      throw Exception('无法获取活动主节点连接: $e');
    }
  }

  Future<List<String>> getSentinelInfo(String sentinelId) async {
    final command = _sentinelConnections[sentinelId];
    if (command == null) {
      throw Exception('哨兵连接不存在');
    }

    try {
      final info = await command.send_object(['SENTINEL', 'info']) as String;
      return info.split('\r\n').where((line) => line.isNotEmpty).toList();
    } catch (e) {
      throw Exception('获取哨兵信息失败: $e');
    }
  }

  Future<void> disconnect(String sentinelId) async {
    final command = _sentinelConnections[sentinelId];
    if (command != null) {
      try {
        await command.get_connection().close();
      } finally {
        _sentinelConnections.remove(sentinelId);
      }
    }
  }

  Future<void> disconnectAll() async {
    for (final sentinelId in _sentinelConnections.keys.toList()) {
      await disconnect(sentinelId);
    }
  }

  List<String> getConnectedSentinels() {
    return _sentinelConnections.keys.toList();
  }

  bool isConnected(String sentinelId) {
    return _sentinelConnections.containsKey(sentinelId);
  }
}