enum RedisKeyType {
  string,
  list,
  set,
  hash,
  zset,
  stream,
  unknown,
}

class RedisKey {
  final String key;
  final RedisKeyType type;
  final int ttl;
  final int size;
  final dynamic value;
  final DateTime? lastModified;

  RedisKey({
    required this.key,
    required this.type,
    this.ttl = -1,
    this.size = 0,
    this.value,
    this.lastModified,
  });

  factory RedisKey.fromJson(Map<String, dynamic> json) {
    return RedisKey(
      key: json['key'] as String,
      type: RedisKeyType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
        orElse: () => RedisKeyType.unknown,
      ),
      ttl: json['ttl'] as int? ?? -1,
      size: json['size'] as int? ?? 0,
      value: json['value'],
      lastModified: json['lastModified'] != null 
          ? DateTime.parse(json['lastModified'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'key': key,
      'type': type.toString().split('.').last,
      'ttl': ttl,
      'size': size,
      'value': value,
      'lastModified': lastModified?.toIso8601String(),
    };
  }

  bool get isExpired => ttl > 0 && ttl < DateTime.now().millisecondsSinceEpoch;

  String get typeDisplayName {
    switch (type) {
      case RedisKeyType.string:
        return 'String';
      case RedisKeyType.list:
        return 'List';
      case RedisKeyType.set:
        return 'Set';
      case RedisKeyType.hash:
        return 'Hash';
      case RedisKeyType.zset:
        return 'ZSet';
      case RedisKeyType.stream:
        return 'Stream';
      case RedisKeyType.unknown:
        return 'Unknown';
    }
  }

  String get ttlDisplay {
    if (ttl == -1) return 'No TTL';
    if (ttl == -2) return 'Expired';
    final duration = Duration(seconds: ttl);
    if (duration.inDays > 0) {
      return '${duration.inDays}d ${duration.inHours % 24}h';
    } else if (duration.inHours > 0) {
      return '${duration.inHours}h ${duration.inMinutes % 60}m';
    } else if (duration.inMinutes > 0) {
      return '${duration.inMinutes}m ${duration.inSeconds % 60}s';
    } else {
      return '${duration.inSeconds}s';
    }
  }
}
