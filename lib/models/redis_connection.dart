import 'package:json_annotation/json_annotation.dart';
import 'redis_sentinel.dart';

part 'redis_connection.g.dart';

enum ConnectionType {
  @JsonValue('direct')
  direct,
  @JsonValue('sentinel')
  sentinel,
  @JsonValue('cluster')
  cluster,
}

@JsonSerializable()
class RedisConnection {
  final String id;
  final String name;
  final String host;
  final int port;
  final String? password;
  final int db;
  final DateTime? lastConnected;
  final ConnectionType type;
  final List<RedisSentinelNode>? sentinels;
  final String? masterGroupName;
  final String? sentinelPassword;
  
  // SSH隧道配置
  final bool useSshTunnel;
  final String? sshHost;
  final int? sshPort;
  final String? sshUsername;
  final String? sshPassword;
  final String? sshPrivateKey;
  final String? sshPassphrase;
  final String? sshPrivateKeyFile;
  
  // 连接颜色和标签
  final String? color;
  final String? tag;
  final String? group;

  RedisConnection({
    required this.id,
    required this.name,
    required this.host,
    required this.port,
    this.password,
    this.db = 0,
    this.lastConnected,
    this.type = ConnectionType.direct,
    this.sentinels,
    this.masterGroupName,
    this.sentinelPassword,
    this.useSshTunnel = false,
    this.sshHost,
    this.sshPort = 22,
    this.sshUsername,
    this.sshPassword,
    this.sshPrivateKey,
    this.sshPassphrase,
    this.sshPrivateKeyFile,
    this.color,
    this.tag,
    this.group,
  });

  factory RedisConnection.fromJson(Map<String, dynamic> json) =>
      _$RedisConnectionFromJson(json);

  Map<String, dynamic> toJson() => _$RedisConnectionToJson(this);

  RedisConnection copyWith({
    String? id,
    String? name,
    String? host,
    int? port,
    String? password,
    int? db,
    DateTime? lastConnected,
    ConnectionType? type,
    List<RedisSentinelNode>? sentinels,
    String? masterGroupName,
    String? sentinelPassword,
    bool? useSshTunnel,
    String? sshHost,
    int? sshPort,
    String? sshUsername,
    String? sshPassword,
    String? sshPrivateKey,
    String? sshPassphrase,
    String? sshPrivateKeyFile,
    String? color,
    String? tag,
    String? group,
  }) {
    return RedisConnection(
      id: id ?? this.id,
      name: name ?? this.name,
      host: host ?? this.host,
      port: port ?? this.port,
      password: password ?? this.password,
      db: db ?? this.db,
      lastConnected: lastConnected ?? this.lastConnected,
      type: type ?? this.type,
      sentinels: sentinels ?? this.sentinels,
      masterGroupName: masterGroupName ?? this.masterGroupName,
      sentinelPassword: sentinelPassword ?? this.sentinelPassword,
      useSshTunnel: useSshTunnel ?? this.useSshTunnel,
      sshHost: sshHost ?? this.sshHost,
      sshPort: sshPort ?? this.sshPort,
      sshUsername: sshUsername ?? this.sshUsername,
      sshPassword: sshPassword ?? this.sshPassword,
      sshPrivateKey: sshPrivateKey ?? this.sshPrivateKey,
      sshPassphrase: sshPassphrase ?? this.sshPassphrase,
      sshPrivateKeyFile: sshPrivateKeyFile ?? this.sshPrivateKeyFile,
      color: color ?? this.color,
      tag: tag ?? this.tag,
      group: group ?? this.group,
    );
  }

  @override
  String toString() {
    return 'RedisConnection(id: $id, name: $name, host: $host, port: $port, db: $db)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RedisConnection && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
