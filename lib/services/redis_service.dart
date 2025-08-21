import 'dart:async';
import 'package:redis/redis.dart';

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
      // Ignore disconnect errors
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

  Future<List<String>> getKeys({String pattern = '*', int count = 100}) async {
    if (_client == null || _currentConnection == null) {
      throw Exception('Not connected to Redis');
    }

    try {
      // 模拟获取键列表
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
      ].take(count).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<String> getKeyType(String key) async {
    if (_client == null || _currentConnection == null) {
      throw Exception('Not connected to Redis');
    }

    try {
      // 模拟获取键类型
      await Future.delayed(const Duration(milliseconds: 100));
      return 'string';
    } catch (e) {
      rethrow;
    }
  }

  Future<int> getKeyTTL(String key) async {
    if (_client == null || _currentConnection == null) {
      throw Exception('Not connected to Redis');
    }

    try {
      // 模拟获取TTL
      await Future.delayed(const Duration(milliseconds: 100));
      return 3600;
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> deleteKey(String key) async {
    if (_client == null || _currentConnection == null) {
      throw Exception('Not connected to Redis');
    }

    try {
      // 模拟删除键
      await Future.delayed(const Duration(milliseconds: 100));
      return true;
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> setKeyTTL(String key, int seconds) async {
    if (_client == null || _currentConnection == null) {
      throw Exception('Not connected to Redis');
    }

    try {
      // 模拟设置TTL
      await Future.delayed(const Duration(milliseconds: 100));
      return true;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, String>> getInfo() async {
    if (_client == null || _currentConnection == null) {
      throw Exception('Not connected to Redis');
    }

    try {
      // 模拟获取Redis信息
      await Future.delayed(const Duration(milliseconds: 200));
      return {
        'redis_version': '6.2.0',
        'os': 'Darwin 22.6.0 x86_64',
        'arch_bits': '64',
        'multiplexing_api': 'kqueue',
        'atomicvar_api': 'atomic-builtin',
        'gcc_version': '4.2.1',
        'process_id': '12345',
        'run_id': 'abc123def456',
        'tcp_port': '6379',
        'uptime_in_seconds': '3600',
        'uptime_in_days': '0',
        'hz': '10',
        'lru_clock': '1234567',
        'executable': '/usr/local/bin/redis-server',
        'config_file': '/usr/local/etc/redis.conf',
        'connected_clients': '1',
        'client_recent_max_input_buffer': '2',
        'client_recent_max_output_buffer': '0',
        'blocked_clients': '0',
        'used_memory': '1234567',
        'used_memory_human': '1.18M',
        'used_memory_rss': '2345678',
        'used_memory_rss_human': '2.24M',
        'used_memory_peak': '3456789',
        'used_memory_peak_human': '3.30M',
        'used_memory_peak_perc': '35.71%',
        'used_memory_overhead': '123456',
        'used_memory_startup': '987654',
        'used_memory_dataset': '1111111',
        'used_memory_dataset_perc': '90.00%',
        'total_system_memory': '17179869184',
        'total_system_memory_human': '16.00G',
        'used_memory_lua': '37888',
        'used_memory_lua_human': '37.00K',
        'maxmemory': '0',
        'maxmemory_human': '0B',
        'maxmemory_policy': 'noeviction',
        'mem_fragmentation_ratio': '1.90',
        'mem_allocator': 'libc',
        'active_defrag_running': '0',
        'lazyfree_pending_objects': '0',
        'lazyfreed_objects': '0',
        'mem_fragmentation_bytes': '1111111',
        'mem_not_counted_for_evict': '0',
        'mem_replication_backlog': '0',
        'mem_clients_slaves': '0',
        'mem_clients_normal': '123456',
        'mem_aof_buffer': '0',
        'mem_allocator_frag': '123456',
        'mem_allocator_frag_bytes': '123456',
        'mem_allocator_frag_ratio': '0.10',
        'mem_allocator_rss': '1111111',
        'mem_allocator_rss_bytes': '1111111',
        'mem_allocator_rss_ratio': '0.90',
        'mem_program_startup': '987654',
        'mem_program_startup_bytes': '987654',
        'mem_program_startup_ratio': '0.80',
        'mem_replication_backlog_bytes': '0',
        'mem_replication_backlog_ratio': '0.00',
        'mem_clients_slaves_bytes': '0',
        'mem_clients_slaves_ratio': '0.00',
        'mem_clients_normal_bytes': '123456',
        'mem_clients_normal_ratio': '0.10',
        'mem_aof_buffer_bytes': '0',
        'mem_aof_buffer_ratio': '0.00',
        'loading': '0',
        'rdb_changes_since_last_save': '0',
        'rdb_bgsave_in_progress': '0',
        'rdb_last_save_time': '1640995200',
        'rdb_last_bgsave_status': 'ok',
        'rdb_last_bgsave_time_sec': '0',
        'rdb_current_bgsave_time_sec': '-1',
        'rdb_last_cow_size': '0',
        'rdb_last_load_keys_expired': '0',
        'rdb_last_load_keys_loaded': '0',
        'aof_enabled': '0',
        'aof_rewrite_in_progress': '0',
        'aof_rewrite_scheduled': '0',
        'aof_last_rewrite_time_sec': '-1',
        'aof_current_rewrite_time_sec': '-1',
        'aof_last_bgrewrite_status': 'ok',
        'aof_last_write_status': 'ok',
        'aof_last_cow_size': '0',
        'aof_current_size': '0',
        'aof_base_size': '0',
        'aof_pending_rewrite': '0',
        'aof_buffer_length': '0',
        'aof_rewrite_buffer_length': '0',
        'aof_pending_bio_fsync': '0',
        'aof_delayed_fsync': '0',
        'total_connections_received': '10',
        'total_commands_processed': '1000',
        'instantaneous_ops_per_sec': '0',
        'total_net_input_bytes': '123456',
        'total_net_output_bytes': '234567',
        'instantaneous_input_kbps': '0.00',
        'instantaneous_output_kbps': '0.00',
        'rejected_connections': '0',
        'sync_full': '0',
        'sync_partial_ok': '0',
        'sync_partial_err': '0',
        'expired_keys': '0',
        'expired_stale_perc': '0.00',
        'expired_time_cap_reached_count': '0',
        'evicted_keys': '0',
        'keyspace_hits': '500',
        'keyspace_misses': '50',
        'pubsub_channels': '0',
        'pubsub_patterns': '0',
        'latest_fork_usec': '0',
        'migrate_cached_sockets': '0',
        'slave_expires_tracked_keys': '0',
        'active_defrag_hits': '0',
        'active_defrag_misses': '0',
        'active_defrag_key_hits': '0',
        'active_defrag_key_misses': '0',
        'tracking_total_keys': '0',
        'tracking_total_items': '0',
        'tracking_total_prefixes': '0',
        'unexpected_error_replies': '0',
        'total_error_replies': '0',
        'dump_payload_sanitizations': '0',
        'total_reads_processed': '1000',
        'total_writes_processed': '1000',
        'io_threaded_reads_processed': '0',
        'io_threaded_writes_processed': '0',
        'role': 'master',
        'connected_slaves': '0',
        'master_replid': '0000000000000000000000000000000000000000',
        'master_replid2': '0000000000000000000000000000000000000000',
        'master_repl_offset': '0',
        'second_repl_offset': '-1',
        'repl_backlog_active': '0',
        'repl_backlog_size': '1048576',
        'repl_backlog_first_byte_offset': '0',
        'repl_backlog_histlen': '0',
        'used_cpu_sys': '0.123456',
        'used_cpu_user': '0.234567',
        'used_cpu_sys_children': '0.000000',
        'used_cpu_user_children': '0.000000',
        'used_cpu_sys_main_thread': '0.123456',
        'used_cpu_user_main_thread': '0.234567',
        'server_time_usec': '1640995200000000',
        'keyspace': 'db0:keys=10,expires=0,avg_ttl=0',
      };
    } catch (e) {
      rethrow;
    }
  }

  void dispose() {
    disconnect();
    _connectionStatusController.close();
  }
}
