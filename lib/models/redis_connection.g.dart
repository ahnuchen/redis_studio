// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'redis_connection.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RedisConnection _$RedisConnectionFromJson(Map<String, dynamic> json) =>
    RedisConnection(
      id: json['id'] as String,
      name: json['name'] as String,
      host: json['host'] as String,
      port: (json['port'] as num).toInt(),
      password: json['password'] as String?,
      db: (json['db'] as num?)?.toInt() ?? 0,
      lastConnected: json['lastConnected'] == null
          ? null
          : DateTime.parse(json['lastConnected'] as String),
    );

Map<String, dynamic> _$RedisConnectionToJson(RedisConnection instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'host': instance.host,
      'port': instance.port,
      'password': instance.password,
      'db': instance.db,
      'lastConnected': instance.lastConnected?.toIso8601String(),
    };
