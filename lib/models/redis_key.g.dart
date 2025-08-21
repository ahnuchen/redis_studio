// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'redis_key.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RedisKey _$RedisKeyFromJson(Map<String, dynamic> json) => RedisKey(
  key: json['key'] as String,
  type: json['type'] as String,
  ttl: (json['ttl'] as num?)?.toInt() ?? -1,
  size: (json['size'] as num?)?.toInt() ?? 0,
  lastModified: json['lastModified'] == null
      ? null
      : DateTime.parse(json['lastModified'] as String),
  isExpired: json['isExpired'] as bool? ?? false,
  children:
      (json['children'] as List<dynamic>?)
          ?.map((e) => RedisKey.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$RedisKeyToJson(RedisKey instance) => <String, dynamic>{
  'key': instance.key,
  'type': instance.type,
  'ttl': instance.ttl,
  'size': instance.size,
  'lastModified': instance.lastModified?.toIso8601String(),
  'isExpired': instance.isExpired,
  'children': instance.children,
};
