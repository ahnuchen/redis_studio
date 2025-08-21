import 'package:json_annotation/json_annotation.dart';
import 'dart:convert';

part 'redis_value.g.dart';

@JsonSerializable()
class RedisValue {
  final String key;
  final String type;
  final dynamic value;
  final int size;
  final DateTime? lastModified;
  final String? encoding;
  final int? ttl;

  RedisValue({
    required this.key,
    required this.type,
    required this.value,
    this.size = 0,
    this.lastModified,
    this.encoding,
    this.ttl,
  });

  factory RedisValue.fromJson(Map<String, dynamic> json) =>
      _$RedisValueFromJson(json);
  Map<String, dynamic> toJson() => _$RedisValueToJson(this);

  // 获取值的显示文本
  String get displayText {
    if (value == null) return 'null';

    switch (type.toLowerCase()) {
      case 'string':
        return value.toString();
      case 'hash':
        if (value is Map) {
          return value.entries.map((e) => '${e.key}: ${e.value}').join('\n');
        }
        return value.toString();
      case 'list':
        if (value is List) {
          return value
              .asMap()
              .entries
              .map((e) => '${e.key}: ${e.value}')
              .join('\n');
        }
        return value.toString();
      case 'set':
        if (value is List) {
          return value.join('\n');
        }
        return value.toString();
      case 'zset':
        if (value is List) {
          return value
              .asMap()
              .entries
              .map((e) => '${e.key}: ${e.value}')
              .join('\n');
        }
        return value.toString();
      case 'stream':
        return value.toString();
      case 'rejson':
        return value.toString();
      default:
        return value.toString();
    }
  }

  // 获取值的预览文本（截断）
  String get previewText {
    final text = displayText;
    if (text.length <= 100) return text;
    return '${text.substring(0, 100)}...';
  }

  // 判断是否为JSON格式
  bool get isJson {
    if (type.toLowerCase() == 'rejson') return true;
    if (type.toLowerCase() == 'string') {
      final text = value.toString().trim();
      return (text.startsWith('{') && text.endsWith('}')) ||
          (text.startsWith('[') && text.endsWith(']'));
    }
    return false;
  }

  // 获取格式化后的JSON
  String? get formattedJson {
    if (!isJson) return null;
    try {
      if (type.toLowerCase() == 'rejson') {
        return const JsonEncoder.withIndent('  ').convert(value);
      }
      if (type.toLowerCase() == 'string') {
        final parsed = jsonDecode(value.toString());
        return const JsonEncoder.withIndent('  ').convert(parsed);
      }
    } catch (e) {
      return null;
    }
    return null;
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

  // 获取大小显示文本
  String get sizeText {
    if (size < 1024) return '${size}B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(1)}KB';
    if (size < 1024 * 1024 * 1024) {
      return '${(size / (1024 * 1024)).toStringAsFixed(1)}MB';
    }
    return '${(size / (1024 * 1024 * 1024)).toStringAsFixed(1)}GB';
  }

  // 复制并修改属性
  RedisValue copyWith({
    String? key,
    String? type,
    dynamic value,
    int? size,
    DateTime? lastModified,
    String? encoding,
    int? ttl,
  }) {
    return RedisValue(
      key: key ?? this.key,
      type: type ?? this.type,
      value: value ?? this.value,
      size: size ?? this.size,
      lastModified: lastModified ?? this.lastModified,
      encoding: encoding ?? this.encoding,
      ttl: ttl ?? this.ttl,
    );
  }

  @override
  String toString() {
    return 'RedisValue(key: $key, type: $type, size: $size)';
  }
}

// Hash字段模型
class HashField {
  final String field;
  final String value;

  HashField({required this.field, required this.value});

  @override
  String toString() {
    return 'HashField(field: $field, value: $value)';
  }
}

// List项模型
class ListItem {
  final int index;
  final String value;

  ListItem({required this.index, required this.value});

  @override
  String toString() {
    return 'ListItem(index: $index, value: $value)';
  }
}

// Set项模型
class SetItem {
  final String value;

  SetItem({required this.value});

  @override
  String toString() {
    return 'SetItem(value: $value)';
  }
}

// ZSet项模型
class ZSetItem {
  final String member;
  final double score;

  ZSetItem({required this.member, required this.score});

  @override
  String toString() {
    return 'ZSetItem(member: $member, score: $score)';
  }
}

// Stream项模型
class StreamItem {
  final String id;
  final Map<String, String> fields;

  StreamItem({required this.id, required this.fields});

  @override
  String toString() {
    return 'StreamItem(id: $id, fields: $fields)';
  }
}
