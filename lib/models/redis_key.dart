import 'package:json_annotation/json_annotation.dart';

part 'redis_key.g.dart';

@JsonSerializable()
class RedisKey {
  final String key;
  final String type;
  final int ttl;
  final int size;
  final DateTime? lastModified;
  final bool isExpired;
  final List<RedisKey> children; // 用于层级结构
  final int database; // 数据库索引

  RedisKey({
    required this.key,
    required this.type,
    this.ttl = -1,
    this.size = 0,
    this.lastModified,
    this.isExpired = false,
    this.children = const [],
    this.database = 0,
  });

  factory RedisKey.fromJson(Map<String, dynamic> json) =>
      _$RedisKeyFromJson(json);
  Map<String, dynamic> toJson() => _$RedisKeyToJson(this);

  // 获取键的显示名称（去掉前缀路径）
  String get displayName {
    final parts = key.split(':');
    return parts.last;
  }

  // 获取键的路径前缀
  String get pathPrefix {
    final parts = key.split(':');
    if (parts.length > 1) {
      return parts.take(parts.length - 1).join(':');
    }
    return '';
  }

  // 判断是否为文件夹（有子键）
  bool get isFolder => children.isNotEmpty;

  // 获取TTL显示文本
  String get ttlText {
    if (ttl == -1) return '永不过期';
    if (ttl == -2) return '键不存在';
    if (ttl == 0) return '已过期';

    final days = ttl ~/ 86400;
    final hours = (ttl % 86400) ~/ 3600;
    final minutes = (ttl % 3600) ~/ 60;
    final seconds = ttl % 60;

    if (days > 0) return '$days天${hours}小时';
    if (hours > 0) return '$hours小时${minutes}分钟';
    if (minutes > 0) return '$minutes分钟${seconds}秒';
    return '$seconds秒';
  }

  // 获取类型图标
  String get typeIcon {
    switch (type.toLowerCase()) {
      case 'string':
        return '📝';
      case 'hash':
        return '📋';
      case 'list':
        return '📜';
      case 'set':
        return '🔗';
      case 'zset':
        return '📊';
      case 'stream':
        return '🌊';
      case 'rejson':
        return '📄';
      default:
        return '❓';
    }
  }

  // 复制并修改属性
  RedisKey copyWith({
    String? key,
    String? type,
    int? ttl,
    int? size,
    DateTime? lastModified,
    bool? isExpired,
    List<RedisKey>? children,
    int? database,
  }) {
    return RedisKey(
      key: key ?? this.key,
      type: type ?? this.type,
      ttl: ttl ?? this.ttl,
      size: size ?? this.size,
      lastModified: lastModified ?? this.lastModified,
      isExpired: isExpired ?? this.isExpired,
      children: children ?? this.children,
      database: database ?? this.database,
    );
  }

  @override
  String toString() {
    return 'RedisKey(key: $key, type: $type, ttl: $ttl, size: $size)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RedisKey && other.key == key;
  }

  @override
  int get hashCode => key.hashCode;
}

// 键值分组模型
class KeyGroup {
  final String name;
  final String prefix;
  final List<RedisKey> keys;
  final List<KeyGroup> subGroups;

  KeyGroup({
    required this.name,
    required this.prefix,
    this.keys = const [],
    this.subGroups = const [],
  });

  // 获取总键数
  int get totalKeys {
    int count = keys.length;
    for (final group in subGroups) {
      count += group.totalKeys;
    }
    return count;
  }

  // 判断是否为文件夹
  bool get isFolder => subGroups.isNotEmpty || keys.any((key) => key.isFolder);

  @override
  String toString() {
    return 'KeyGroup(name: $name, prefix: $prefix, keys: ${keys.length}, subGroups: ${subGroups.length})';
  }
}
