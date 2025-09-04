import 'dart:convert';
import 'package:flutter/foundation.dart';

class AutoCompleteService {
  // Redis命令列表（包含常用命令）
  static const List<String> _redisCommands = [
    // String commands
    'GET', 'SET', 'SETNX', 'SETEX', 'PSETEX', 'MGET', 'MSET', 'MSETNX', 'GETSET',
    'STRLEN', 'APPEND', 'SETRANGE', 'GETRANGE', 'INCR', 'INCRBY', 'INCRBYFLOAT',
    'DECR', 'DECRBY',
    
    // Hash commands
    'HGET', 'HSET', 'HSETNX', 'HMGET', 'HMSET', 'HGETALL', 'HDEL', 'HEXISTS',
    'HINCRBY', 'HINCRBYFLOAT', 'HKEYS', 'HVALS', 'HLEN', 'HSCAN',
    
    // List commands
    'LPUSH', 'RPUSH', 'LPOP', 'RPOP', 'LLEN', 'LINDEX', 'LINSERT', 'LRANGE',
    'LSET', 'LTRIM', 'LREM', 'LPUSHX', 'RPUSHX', 'BLPOP', 'BRPOP', 'BRPOPLPUSH',
    
    // Set commands
    'SADD', 'SREM', 'SISMEMBER', 'SCARD', 'SMEMBERS', 'SRANDMEMBER', 'SPOP',
    'SMOVE', 'SINTER', 'SINTERSTORE', 'SUNION', 'SUNIONSTORE', 'SDIFF', 'SDIFFSTORE',
    'SSCAN',
    
    // Sorted Set commands
    'ZADD', 'ZREM', 'ZSCORE', 'ZINCRBY', 'ZCARD', 'ZCOUNT', 'ZRANGE', 'ZREVRANGE',
    'ZRANGEBYSCORE', 'ZREVRANGEBYSCORE', 'ZRANK', 'ZREVRANK', 'ZREMRANGEBYRANK',
    'ZREMRANGEBYSCORE', 'ZINTERSTORE', 'ZUNIONSTORE', 'ZSCAN',
    
    // Key commands
    'KEYS', 'EXISTS', 'DEL', 'TYPE', 'EXPIRE', 'EXPIREAT', 'TTL', 'PTTL', 'PERSIST',
    'RENAME', 'RENAMENX', 'MOVE', 'RANDOMKEY', 'SORT', 'SCAN',
    
    // Database commands
    'SELECT', 'SWAPDB', 'FLUSHDB', 'FLUSHALL',
    
    // Server commands
    'INFO', 'CONFIG', 'SLOWLOG', 'MONITOR', 'TIME', 'CLIENT', 'SHUTDOWN', 'SAVE', 'BGSAVE',
    
    // Stream commands
    'XADD', 'XREAD', 'XREADGROUP', 'XGROUP', 'XACK', 'XCLAIM', 'XDEL', 'XRANGE',
    'XREVRANGE', 'XLEN', 'XTRIM', 'XINFO', 'XSETID',
    
    // JSON commands (RedisJSON)
    'JSON.GET', 'JSON.SET', 'JSON.DEL', 'JSON.TYPE', 'JSON.MGET', 'JSON.MSET',
    'JSON.TOGGLE', 'JSON.STRAPPEND', 'JSON.STRLEN', 'JSON.ARRAPPEND', 'JSON.ARRINSERT',
    'JSON.ARRINDEX', 'JSON.ARRLEN', 'JSON.ARRTRIM', 'JSON.OBJLEN', 'JSON.OBJKEYS',
    'JSON.NUMINCRBY', 'JSON.NUMMULTBY', 'JSON.CLEAR', 'JSON.DEBUG', 'JSON.FORGET',
    
    // Transaction commands
    'MULTI', 'EXEC', 'DISCARD', 'WATCH', 'UNWATCH',
    
    // Pub/Sub commands
    'PUBLISH', 'SUBSCRIBE', 'UNSUBSCRIBE', 'PSUBSCRIBE', 'PUNSUBSCRIBE', 'PUBSUB',
    
    // Scripting commands
    'EVAL', 'EVALSHA', 'SCRIPT', 'FUNCTION',
    
    // Geo commands
    'GEOADD', 'GEODIST', 'GEOHASH', 'GEOPOS', 'GEORADIUS', 'GEORADIUSBYMEMBER',
    
    // HyperLogLog commands
    'PFADD', 'PFCOUNT', 'PFMERGE',
    
    // Bitmap commands
    'SETBIT', 'GETBIT', 'BITCOUNT', 'BITPOS', 'BITOP', 'BITFIELD',
    
    // Module commands
    'MODULE', 'MODULE LIST', 'MODULE LOAD', 'MODULE UNLOAD',
  ];
  
  // Redis命令参数模板
  static const Map<String, String> _commandTemplates = {
    'GET': 'GET key',
    'SET': 'SET key value [EX seconds|PX milliseconds|KEEPTTL] [NX|XX]',
    'HGET': 'HGET key field',
    'HSET': 'HSET key field value [field value ...]',
    'LPUSH': 'LPUSH key value [value ...]',
    'RPUSH': 'RPUSH key value [value ...]',
    'LLEN': 'LLEN key',
    'SADD': 'SADD key member [member ...]',
    'SCARD': 'SCARD key',
    'ZADD': 'ZADD key [NX|XX|CH|INCR] score member [score member ...]',
    'KEYS': 'KEYS pattern',
    'DEL': 'DEL key [key ...]',
    'EXPIRE': 'EXPIRE key seconds',
    'TTL': 'TTL key',
    'INFO': 'INFO [section]',
    'CONFIG': 'CONFIG GET parameter',
    'MULTI': 'MULTI',
    'EXEC': 'EXEC',
    'JSON.GET': 'JSON.GET key [path]',
    'JSON.SET': 'JSON.SET key path value',
    'XADD': 'XADD key ID field string [field string ...]',
    'XREAD': 'XREAD [COUNT count] [BLOCK milliseconds] STREAMS key [key ...] ID [ID ...]',
    'EVAL': 'EVAL script numkeys key [key ...] arg [arg ...]',
  };
  
  // 缓存的键名列表
  List<String> _cachedKeys = [];
  DateTime _lastKeyCacheUpdate = DateTime.now();
  static const Duration _keyCacheTimeout = Duration(minutes: 5);
  
  List<String> get redisCommands => List.unmodifiable(_redisCommands);
  
  Map<String, String> get commandTemplates => Map.unmodifiable(_commandTemplates);
  
  // 获取命令自动补全建议
  List<String> getCommandSuggestions(String query) {
    if (query.isEmpty) return _redisCommands.take(10).toList();
    
    final lowerQuery = query.toUpperCase();
    return _redisCommands
        .where((cmd) => cmd.startsWith(lowerQuery))
        .take(10)
        .toList();
  }
  
  // 获取键名自动补全建议
  List<String> getKeySuggestions(String query, List<String> availableKeys) {
    if (query.isEmpty) return availableKeys.take(10).toList();
    
    final lowerQuery = query.toLowerCase();
    return availableKeys
        .where((key) => key.toLowerCase().contains(lowerQuery))
        .take(10)
        .toList();
  }
  
  // 获取命令参数建议
  List<String> getParameterSuggestions(String command, String currentParam, List<String> availableKeys) {
    final suggestions = <String>[];
    
    switch (command.toUpperCase()) {
      case 'GET':
      case 'SET':
      case 'DEL':
      case 'EXPIRE':
      case 'TTL':
      case 'TYPE':
        if (currentParam.isNotEmpty) {
          suggestions.addAll(getKeySuggestions(currentParam, availableKeys));
        } else {
          suggestions.addAll(availableKeys.take(5));
        }
        break;
        
      case 'KEYS':
        if (currentParam.contains('*')) {
          suggestions.add(currentParam);
        } else {
          suggestions.add('$currentParam*');
          suggestions.add('*$currentParam*');
        }
        break;
        
      case 'SELECT':
        suggestions.addAll(['0', '1', '2', '3', '4', '5', '6', '7', '8', '9', '10', '11', '12', '13', '14', '15']);
        break;
        
      case 'FLUSHDB':
      case 'FLUSHALL':
        suggestions.add('确认执行此操作？');
        break;
    }
    
    return suggestions.take(10).toList();
  }
  
  // 解析命令行，获取当前正在输入的部分
  AutoCompleteContext parseCommandLine(String commandLine, int cursorPosition) {
    final tokens = _tokenizeCommand(commandLine);
    final currentToken = _getCurrentToken(commandLine, cursorPosition);
    
    String? command;
    String? currentParam;
    int paramIndex = 0;
    
    if (tokens.isNotEmpty) {
      command = tokens[0].toUpperCase();
      
      // 找到当前参数的索引
      for (int i = 1; i < tokens.length; i++) {
        if (tokens[i] == currentToken) {
          paramIndex = i - 1;
          break;
        }
      }
      
      currentParam = currentToken;
    }
    
    return AutoCompleteContext(
      command: command,
      currentParam: currentParam,
      paramIndex: paramIndex,
      tokens: tokens,
      cursorPosition: cursorPosition,
    );
  }
  
  // 获取自动补全建议
  List<String> getSuggestions(AutoCompleteContext context, List<String> availableKeys) {
    if (context.command == null) {
      // 正在输入命令
      return getCommandSuggestions(context.currentParam ?? '');
    } else {
      // 正在输入参数
      return getParameterSuggestions(context.command!, context.currentParam ?? '', availableKeys);
    }
  }
  
  // 获取命令模板
  String? getCommandTemplate(String command) {
    return _commandTemplates[command.toUpperCase()];
  }
  
  // 获取命令描述
  String? getCommandDescription(String command) {
    const descriptions = {
      'GET': '获取键的值',
      'SET': '设置键的值',
      'HGET': '获取哈希表中字段的值',
      'HSET': '设置哈希表中的字段值',
      'DEL': '删除一个或多个键',
      'KEYS': '查找所有匹配给定模式的键',
      'EXPIRE': '为键设置过期时间（秒）',
      'TTL': '获取键的剩余生存时间',
      'INFO': '获取Redis服务器的信息和统计',
      'FLUSHDB': '删除当前数据库中的所有键',
      'FLUSHALL': '删除所有数据库中的所有键',
      'MULTI': '标记一个事务块的开始',
      'EXEC': '执行所有事务块内的命令',
      'JSON.GET': '获取JSON值',
      'JSON.SET': '设置JSON值',
      'XADD': '向流添加条目',
      'XREAD': '从流中读取数据',
    };
    
    return descriptions[command.toUpperCase()];
  }
  
  // 辅助方法：分词
  List<String> _tokenizeCommand(String command) {
    final tokens = <String>[];
    final buffer = StringBuffer();
    bool inQuotes = false;
    bool inSingleQuotes = false;
    
    for (int i = 0; i < command.length; i++) {
      final char = command[i];
      
      if (char == '"') {
        inQuotes = !inQuotes;
        if (!inQuotes && buffer.isNotEmpty) {
          tokens.add(buffer.toString());
          buffer.clear();
        }
      } else if (char == "'") {
        inSingleQuotes = !inSingleQuotes;
        if (!inSingleQuotes && buffer.isNotEmpty) {
          tokens.add(buffer.toString());
          buffer.clear();
        }
      } else if (char == ' ' && !inQuotes && !inSingleQuotes) {
        if (buffer.isNotEmpty) {
          tokens.add(buffer.toString());
          buffer.clear();
        }
      } else {
        buffer.write(char);
      }
    }
    
    if (buffer.isNotEmpty) {
      tokens.add(buffer.toString());
    }
    
    return tokens;
  }
  
  // 辅助方法：获取当前token
  String _getCurrentToken(String text, int cursorPosition) {
    if (cursorPosition <= 0 || text.isEmpty) return '';
    
    final beforeCursor = text.substring(0, cursorPosition);
    final lastSpace = beforeCursor.lastIndexOf(' ');
    
    if (lastSpace == -1) {
      return beforeCursor;
    } else {
      return beforeCursor.substring(lastSpace + 1);
    }
  }
}

class AutoCompleteContext {
  final String? command;
  final String? currentParam;
  final int paramIndex;
  final List<String> tokens;
  final int cursorPosition;
  
  AutoCompleteContext({
    required this.command,
    required this.currentParam,
    required this.paramIndex,
    required this.tokens,
    required this.cursorPosition,
  });
}