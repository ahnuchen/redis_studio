import 'package:json_annotation/json_annotation.dart';

part 'redis_connection.g.dart';

@JsonSerializable()
class RedisConnection {
  final String id;
  final String name;
  final String host;
  final int port;
  final String? password;
  final int db;
  final DateTime? lastConnected;

  RedisConnection({
    required this.id,
    required this.name,
    required this.host,
    required this.port,
    this.password,
    this.db = 0,
    this.lastConnected,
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
  }) {
    return RedisConnection(
      id: id ?? this.id,
      name: name ?? this.name,
      host: host ?? this.host,
      port: port ?? this.port,
      password: password ?? this.password,
      db: db ?? this.db,
      lastConnected: lastConnected ?? this.lastConnected,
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
