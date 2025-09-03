import 'dart:convert';
import 'package:redis/redis.dart' as redis;

void main() async {
  print('开始测试Redis连接...');
  
  try {
    final conn = redis.RedisConnection();
    final command = await conn.connect('localhost', 6379);
    
    print('Redis连接成功');
    
    // 测试PING
    final pingResult = await command.send_object(['PING']);
    print('PING结果: $pingResult');
    
    // 测试获取keys
    final keys = await command.send_object(['KEYS', '*']) as List;
    print('找到 ${keys.length} 个keys:');
    for (final key in keys) {
      print('  - $key');
    }
    
    // 测试获取key类型和TTL
    for (final key in keys) {
      final type = await command.send_object(['TYPE', key]) as String;
      final ttl = await command.send_object(['TTL', key]) as int;
      print('Key: $key, Type: $type, TTL: $ttl');
    }
    
    await conn.close();
    print('测试完成');
    
  } catch (e) {
    print('Redis连接失败: $e');
  }
}