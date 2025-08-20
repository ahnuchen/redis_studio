import 'dart:async';
import 'dart:convert';
import 'package:get/get.dart';
import 'redis_service.dart';

class CliService extends GetxService {
  final RedisService _redisService = Get.find();
  final RxList<CliCommand> _commandHistory = <CliCommand>[].obs;
  final RxList<String> _outputLines = <String>[].obs;
  final RxString _currentInput = ''.obs;
  final RxInt _historyIndex = (-1).obs;
  final RxBool _isExecuting = false.obs;
  final RxList<String> _autoCompleteSuggestions = <String>[].obs;
  final RxString _lastError = ''.obs;

  // Redis commands for auto-completion
  static const _redisCommands = {
    'APPEND',
    'AUTH',
    'BGREWRITEAOF',
    'BGSAVE',
    'BITCOUNT',
    'BITFIELD',
    'BITOP',
    'BITPOS',
    'BLPOP',
    'BRPOP',
    'BRPOPLPUSH',
    'CLIENT',
    'CLUSTER',
    'COMMAND',
    'CONFIG',
    'DBSIZE',
    'DEBUG',
    'DECR',
    'DECRBY',
    'DEL',
    'DISCARD',
    'DUMP',
    'ECHO',
    'EVAL',
    'EVALSHA',
    'EXEC',
    'EXISTS',
    'EXPIRE',
    'EXPIREAT',
    'FLUSHALL',
    'FLUSHDB',
    'GEOADD',
    'GEODIST',
    'GEOHASH',
    'GEOPOS',
    'GEORADIUS',
    'GEORADIUSBYMEMBER',
    'GET',
    'GETBIT',
    'GETRANGE',
    'GETSET',
    'HDEL',
    'HEXISTS',
    'HGET',
    'HGETALL',
    'HINCRBY',
    'HINCRBYFLOAT',
    'HKEYS',
    'HLEN',
    'HMGET',
    'HMSET',
    'HSET',
    'HSETNX',
    'HSTRLEN',
    'HVALS',
    'INCR',
    'INCRBY',
    'INCRBYFLOAT',
    'INFO',
    'KEYS',
    'LASTSAVE',
    'LINDEX',
    'LINSERT',
    'LLEN',
    'LPOP',
    'LPUSH',
    'LPUSHX',
    'LRANGE',
    'LREM',
    'LSET',
    'LTRIM',
    'MEMORY',
    'MGET',
    'MIGRATE',
    'MONITOR',
    'MOVE',
    'MSET',
    'MSETNX',
    'MULTI',
    'OBJECT',
    'PERSIST',
    'PEXPIRE',
    'PEXPIREAT',
    'PFADD',
    'PFCOUNT',
    'PFMERGE',
    'PING',
    'PSETEX',
    'PSUBSCRIBE',
    'PTTL',
    'PUBLISH',
    'PUNSUBSCRIBE',
    'QUIT',
    'RANDOMKEY',
    'RENAME',
    'RENAMENX',
    'RESTORE',
    'ROLE',
    'RPOP',
    'RPOPLPUSH',
    'RPUSH',
    'RPUSHX',
    'SADD',
    'SAVE',
    'SCAN',
    'SCARD',
    'SCRIPT',
    'SDIFF',
    'SDIFFSTORE',
    'SELECT',
    'SET',
    'SETBIT',
    'SETEX',
    'SETNX',
    'SETRANGE',
    'SHUTDOWN',
    'SINTER',
    'SINTERSTORE',
    'SISMEMBER',
    'SLAVEOF',
    'SLOWLOG',
    'SMEMBERS',
    'SMOVE',
    'SORT',
    'SPOP',
    'SRANDMEMBER',
    'SREM',
    'STRLEN',
    'SUBSCRIBE',
    'SUNION',
    'SUNIONSTORE',
    'SWAPDB',
    'SYNC',
    'TIME',
    'TOUCH',
    'TTL',
    'TYPE',
    'UNSUBSCRIBE',
    'UNLINK',
    'UNWATCH',
    'WAIT',
    'WATCH',
    'XADD',
    'XDEL',
    'XGROUP',
    'XINFO',
    'XLEN',
    'XPENDING',
    'XRANGE',
    'XREAD',
    'XREADGROUP',
    'XREVRANGE',
    'XTRIM',
    'ZADD',
    'ZCARD',
    'ZCOUNT',
    'ZINCRBY',
    'ZINTERSTORE',
    'ZLEXCOUNT',
    'ZRANGE',
    'ZRANGEBYLEX',
    'ZRANGEBYSCORE',
    'ZRANK',
    'ZREM',
    'ZREMRANGEBYLEX',
    'ZREMRANGEBYRANK',
    'ZREMRANGEBYSCORE',
    'ZREVRANGE',
    'ZREVRANGEBYLEX',
    'ZREVRANGEBYSCORE',
    'ZREVRANK',
    'ZSCORE',
    'ZUNIONSTORE',
  };

  List<CliCommand> get commandHistory => _commandHistory;
  List<String> get outputLines => _outputLines;
  String get currentInput => _currentInput.value;
  int get historyIndex => _historyIndex.value;
  bool get isExecuting => _isExecuting.value;
  List<String> get autoCompleteSuggestions => _autoCompleteSuggestions;
  String get lastError => _lastError.value;

  @override
  void onInit() {
    super.onInit();
    _loadCommandHistory();
  }

  Future<void> executeCommand(String command) async {
    if (command.trim().isEmpty) return;

    final trimmedCommand = command.trim();
    _addToHistory(trimmedCommand);
    _addOutput('> $trimmedCommand', 'input');

    if (!_redisService.isConnected) {
      _addOutput('Error: Not connected to Redis', 'error');
      return;
    }

    _isExecuting.value = true;
    try {
      final startTime = DateTime.now();
      final result = await _redisService.executeCommand(_parseCommand(trimmedCommand));
      final duration = DateTime.now().difference(startTime);
      
      _addOutput(_formatResult(result), 'result');
      _addOutput('(${duration.inMilliseconds}ms)', 'info');
    } catch (e) {
      _lastError.value = e.toString();
      _addOutput('Error: ${e.toString()}', 'error');
    } finally {
      _isExecuting.value = false;
    }
  }

  List<String> _parseCommand(String command) {
    final parts = <String>[];
    final buffer = StringBuffer();
    bool inQuotes = false;
    bool inDoubleQuotes = false;
    bool escaped = false;

    for (final char in command.split('')) {
      if (escaped) {
        buffer.write(char);
        escaped = false;
        continue;
      }

      switch (char) {
        case '\\':
          escaped = true;
          break;
        case "'":
          if (!inDoubleQuotes) {
            inQuotes = !inQuotes;
          } else {
            buffer.write(char);
          }
          break;
        case '"':
          if (!inQuotes) {
            inDoubleQuotes = !inDoubleQuotes;
          } else {
            buffer.write(char);
          }
          break;
        case ' ':
          if (!inQuotes && !inDoubleQuotes) {
            if (buffer.isNotEmpty) {
              parts.add(buffer.toString());
              buffer.clear();
            }
          } else {
            buffer.write(char);
          }
          break;
        default:
          buffer.write(char);
          break;
      }
    }

    if (buffer.isNotEmpty) {
      parts.add(buffer.toString());
    }

    return parts;
  }

  void updateAutoComplete(String input) {
    _currentInput.value = input;
    
    if (input.isEmpty) {
      _autoCompleteSuggestions.clear();
      return;
    }

    final parts = _parseCommand(input);
    if (parts.isEmpty) {
      _autoCompleteSuggestions.clear();
      return;
    }

    final lastPart = parts.last.toLowerCase();
    
    if (parts.length == 1) {
      // Command completion
      _autoCompleteSuggestions.assignAll(
        _redisCommands
            .where((cmd) => cmd.toLowerCase().startsWith(lastPart))
            .take(10)
            .toList(),
      );
    } else {
      // Key completion
      _autoCompleteKeyNames(lastPart);
    }
  }

  Future<void> _autoCompleteKeyNames(String prefix) async {
    try {
      final result = await _redisService.executeCommand(['KEYS', '$prefix*']);
      if (result is List) {
        _autoCompleteSuggestions.assignAll(
          result.map((key) => key.toString()).take(10).toList(),
        );
      }
    } catch (e) {
      _autoCompleteSuggestions.clear();
    }
  }

  void navigateHistory(int direction) {
    if (_commandHistory.isEmpty) return;

    if (direction > 0) {
      // Next in history
      if (_historyIndex.value < _commandHistory.length - 1) {
        _historyIndex.value++;
        _currentInput.value = _commandHistory[_historyIndex.value].command;
      }
    } else {
      // Previous in history
      if (_historyIndex.value > 0) {
        _historyIndex.value--;
        _currentInput.value = _commandHistory[_historyIndex.value].command;
      } else if (_historyIndex.value == -1) {
        _historyIndex.value = _commandHistory.length - 1;
        _currentInput.value = _commandHistory[_historyIndex.value].command;
      }
    }
  }

  void setCurrentInput(String input) {
    _currentInput.value = input;
    _historyIndex.value = -1;
  }

  void clearHistory() {
    _commandHistory.clear();
    _historyIndex.value = -1;
    _saveCommandHistory();
  }

  void clearOutput() {
    _outputLines.clear();
  }

  Future<void> saveOutput(String filePath) async {
    try {
      final content = _outputLines.join('\n');
      await File(filePath).writeAsString(content);
    } catch (e) {
      _addOutput('Error saving output: ${e.toString()}', 'error');
    }
  }

  void _addToHistory(String command) {
    if (command.isEmpty) return;
    
    // Remove duplicates
    _commandHistory.removeWhere((cmd) => cmd.command == command);
    
    // Add new command
    _commandHistory.add(CliCommand(
      command: command,
      timestamp: DateTime.now(),
    ));
    
    // Limit history size
    if (_commandHistory.length > 1000) {
      _commandHistory.removeAt(0);
    }
    
    _historyIndex.value = -1;
    _saveCommandHistory();
  }

  void _addOutput(String text, String type) {
    _outputLines.add('[$type] $text');
    
    // Limit output lines
    if (_outputLines.length > 10000) {
      _outputLines.removeRange(0, _outputLines.length - 10000);
    }
  }

  String _formatResult(dynamic result) {
    if (result == null) return '(nil)';
    
    if (result is String) {
      return '"$result"';
    } else if (result is List) {
      return result.map(_formatResult).join('\n');
    } else if (result is Map) {
      return const JsonEncoder.withIndent('  ').convert(result);
    } else {
      return result.toString();
    }
  }

  Future<void> _saveCommandHistory() async {
    try {
      final historyJson = _commandHistory.map((cmd) => cmd.toJson()).toList();
      final prefs = GetStorage();
      await prefs.write('cli_history', historyJson);
    } catch (e) {
      // Ignore save errors
    }
  }

  Future<void> _loadCommandHistory() async {
    try {
      final prefs = GetStorage();
      final historyJson = prefs.read('cli_history') as List?;
      
      if (historyJson != null) {
        _commandHistory.assignAll(
          historyJson.map((json) => CliCommand.fromJson(json)).toList(),
        );
      }
    } catch (e) {
      // Ignore load errors
    }
  }

  // Monitoring
  StreamSubscription? _monitorSubscription;

  Future<void> startMonitor() async {
    if (_monitorSubscription != null) {
      await _monitorSubscription!.cancel();
    }

    try {
      _monitorSubscription = _redisService.executeCommand(['MONITOR']).asStream().listen(
        (event) {
          _addOutput(event.toString(), 'monitor');
        },
        onError: (error) {
          _addOutput('Monitor error: ${error.toString()}', 'error');
        },
      );
    } catch (e) {
      _addOutput('Failed to start monitor: ${e.toString()}', 'error');
    }
  }

  Future<void> stopMonitor() async {
    if (_monitorSubscription != null) {
      await _monitorSubscription!.cancel();
      _monitorSubscription = null;
    }
  }

  // Pub/Sub commands
  StreamSubscription? _pubSubSubscription;
  final RxList<String> _subscribedChannels = <String>[].obs;

  List<String> get subscribedChannels => _subscribedChannels;

  Future<void> subscribe(String channel) async {
    if (_subscribedChannels.contains(channel)) return;

    try {
      _subscribedChannels.add(channel);
      _addOutput("Subscribed to channel: $channel", 'info');
    } catch (e) {
      _addOutput('Subscribe error: ${e.toString()}', 'error');
    }
  }

  Future<void> unsubscribe(String channel) async {
    if (!_subscribedChannels.contains(channel)) return;

    try {
      _subscribedChannels.remove(channel);
      _addOutput("Unsubscribed from channel: $channel", 'info');
    } catch (e) {
      _addOutput('Unsubscribe error: ${e.toString()}', 'error');
    }
  }

  Future<void> publish(String channel, String message) async {
    try {
      final result = await _redisService.executeCommand(['PUBLISH', channel, message]);
      _addOutput("Published to $channel: $message", 'info');
    } catch (e) {
      _addOutput('Publish error: ${e.toString()}', 'error');
    }
  }

  // Batch operations
  Future<List<CliResult>> executeBatch(List<String> commands) async {
    final results = <CliResult>[];
    
    for (final command in commands) {
      try {
        final result = await _redisService.executeCommand(_parseCommand(command));
        results.add(CliResult(
          command: command,
          result: result,
          success: true,
        ));
      } catch (e) {
        results.add(CliResult(
          command: command,
          result: e.toString(),
          success: false,
        ));
      }
    }
    
    return results;
  }

  // Transaction support
  Future<bool> startTransaction() async {
    try {
      final result = await _redisService.executeCommand(['MULTI']);
      return result == 'OK';
    } catch (e) {
      return false;
    }
  }

  Future<dynamic> executeTransaction() async {
    try {
      return await _redisService.executeCommand(['EXEC']);
    } catch (e) {
      throw Exception('Transaction execution failed: $e');
    }
  }

  Future<bool> discardTransaction() async {
    try {
      final result = await _redisService.executeCommand(['DISCARD']);
      return result == 'OK';
    } catch (e) {
      return false;
    }
  }

  // Script support
  Future<dynamic> executeScript(String script, {List<dynamic> keys = const [], List<dynamic> args = const []}) async {
    try {
      final evalArgs = ['EVAL', script, keys.length.toString(), ...keys, ...args];
      return await _redisService.executeCommand(evalArgs);
    } catch (e) {
      throw Exception('Script execution failed: $e');
    }
  }

  // Configuration
  Future<Map<String, dynamic>> getConfig(String pattern) async {
    try {
      final result = await _redisService.executeCommand(['CONFIG', 'GET', pattern]);
      if (result is List) {
        final config = <String, dynamic>{};
        for (var i = 0; i < result.length; i += 2) {
          if (i + 1 < result.length) {
            config[result[i].toString()] = result[i + 1];
          }
        }
        return config;
      }
      return {};
    } catch (e) {
      throw Exception('Failed to get config: $e');
    }
  }

  Future<bool> setConfig(String parameter, String value) async {
    try {
      final result = await _redisService.executeCommand(['CONFIG', 'SET', parameter, value]);
      return result == 'OK';
    } catch (e) {
      throw Exception('Failed to set config: $e');
    }
  }
}

class CliCommand {
  final String command;
  final DateTime timestamp;

  CliCommand({
    required this.command,
    required this.timestamp,
  });

  factory CliCommand.fromJson(Map<String, dynamic> json) => CliCommand(
    command: json['command'],
    timestamp: DateTime.parse(json['timestamp']),
  );

  Map<String, dynamic> toJson() => {
    'command': command,
    'timestamp': timestamp.toIso8601String(),
  };
}

class CliResult {
  final String command;
  final dynamic result;
  final bool success;
  final DateTime timestamp;

  CliResult({
    required this.command,
    required this.result,
    required this.success,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  factory CliResult.fromJson(Map<String, dynamic> json) => CliResult(
    command: json['command'],
    result: json['result'],
    success: json['success'],
    timestamp: DateTime.parse(json['timestamp']),
  );

  Map<String, dynamic> toJson() => {
    'command': command,
    'result': result,
    'success': success,
    'timestamp': timestamp.toIso8601String(),
  };
}