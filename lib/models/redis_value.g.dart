// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'redis_value.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RedisValue _$RedisValueFromJson(Map<String, dynamic> json) => RedisValue(
  key: json['key'] as String,
  type: json['type'] as String,
  value: json['value'],
  size: (json['size'] as num?)?.toInt() ?? 0,
  lastModified: json['lastModified'] == null
      ? null
      : DateTime.parse(json['lastModified'] as String),
  encoding: json['encoding'] as String?,
  ttl: (json['ttl'] as num?)?.toInt(),
);

Map<String, dynamic> _$RedisValueToJson(RedisValue instance) =>
    <String, dynamic>{
      'key': instance.key,
      'type': instance.type,
      'value': instance.value,
      'size': instance.size,
      'lastModified': instance.lastModified?.toIso8601String(),
      'encoding': instance.encoding,
      'ttl': instance.ttl,
    };
