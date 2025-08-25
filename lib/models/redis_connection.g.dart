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
      type:
          $enumDecodeNullable(_$ConnectionTypeEnumMap, json['type']) ??
          ConnectionType.direct,
      sentinels: (json['sentinels'] as List<dynamic>?)
          ?.map((e) => RedisSentinelNode.fromJson(e as Map<String, dynamic>))
          .toList(),
      masterGroupName: json['masterGroupName'] as String?,
      sentinelPassword: json['sentinelPassword'] as String?,
      useSshTunnel: json['useSshTunnel'] as bool? ?? false,
      sshHost: json['sshHost'] as String?,
      sshPort: (json['sshPort'] as num?)?.toInt() ?? 22,
      sshUsername: json['sshUsername'] as String?,
      sshPassword: json['sshPassword'] as String?,
      sshPrivateKey: json['sshPrivateKey'] as String?,
      sshPassphrase: json['sshPassphrase'] as String?,
      sshPrivateKeyFile: json['sshPrivateKeyFile'] as String?,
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
      'type': _$ConnectionTypeEnumMap[instance.type]!,
      'sentinels': instance.sentinels,
      'masterGroupName': instance.masterGroupName,
      'sentinelPassword': instance.sentinelPassword,
      'useSshTunnel': instance.useSshTunnel,
      'sshHost': instance.sshHost,
      'sshPort': instance.sshPort,
      'sshUsername': instance.sshUsername,
      'sshPassword': instance.sshPassword,
      'sshPrivateKey': instance.sshPrivateKey,
      'sshPassphrase': instance.sshPassphrase,
      'sshPrivateKeyFile': instance.sshPrivateKeyFile,
    };

const _$ConnectionTypeEnumMap = {
  ConnectionType.direct: 'direct',
  ConnectionType.sentinel: 'sentinel',
  ConnectionType.cluster: 'cluster',
};
