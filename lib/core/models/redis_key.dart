enum RedisKeyType {
  string,
  list,
  set,
  hash,
  zset,
  stream,
  rejson,
  unknown,
}

class RedisKey {
  final String key;
  final RedisKeyType type;
  final int ttl;
  final int size;
  final dynamic value;
  final int memory;
  final String? encoding;
  final String? name;
  final String? keySeparator;
  final DateTime? lastModified;

  RedisKey({
    required this.key,
    required this.type,
    this.ttl = -1,
    this.size = 0,
    this.value,
    this.memory = 0,
    this.encoding,
    this.name,
    this.keySeparator,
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
      memory: json['memory'] as int? ?? 0,
      encoding: json['encoding'] as String?,
      name: json['name'] as String?,
      keySeparator: json['keySeparator'] as String?,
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
      'memory': memory,
      'encoding': encoding,
      'name': name,
      'keySeparator': keySeparator,
      'lastModified': lastModified?.toIso8601String(),
    };
  }

  bool get hasTtl => ttl > 0;
  bool get isExpired => ttl == 0;
  bool get isPersistent => ttl == -1;
  
  String get displayType => type.toString().split('.').last.toUpperCase();
  
  String get formattedSize {
    if (size == 0) return '0';
    if (size < 1024) return '$size B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(1)} KB';
    if (size < 1024 * 1024 * 1024) return '${(size / 1024 / 1024).toStringAsFixed(1)} MB';
    return '${(size / 1024 / 1024 / 1024).toStringAsFixed(1)} GB';
  }

  String get formattedMemory {
    if (memory == 0) return '0';
    if (memory < 1024) return '$memory B';
    if (memory < 1024 * 1024) return '${(memory / 1024).toStringAsFixed(1)} KB';
    if (memory < 1024 * 1024 * 1024) return '${(memory / 1024 / 1024).toStringAsFixed(1)} MB';
    return '${(memory / 1024 / 1024 / 1024).toStringAsFixed(1)} GB';
  }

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
        return 'Sorted Set';
      case RedisKeyType.stream:
        return 'Stream';
      case RedisKeyType.rejson:
        return 'ReJSON';
      case RedisKeyType.unknown:
        return 'Unknown';
    }
  }

  String get ttlDisplay {
    if (ttl == -1) return 'No TTL';
    if (ttl == -2) return 'Expired';
    if (ttl == 0) return 'Expired';
    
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

  String get ttlDisplayShort {
    if (ttl == -1) return '∞';
    if (ttl == -2 || ttl == 0) return 'Expired';
    
    final duration = Duration(seconds: ttl);
    if (duration.inDays > 0) return '${duration.inDays}d';
    if (duration.inHours > 0) return '${duration.inHours}h';
    if (duration.inMinutes > 0) return '${duration.inMinutes}m';
    return '${duration.inSeconds}s';
  }
}

class KeyFilter {
  final String pattern;
  final RedisKeyType? type;
  final int? database;
  final int count;
  final bool exactMatch;
  final bool caseSensitive;

  KeyFilter({
    this.pattern = '*',
    this.type,
    this.database,
    this.count = 1000,
    this.exactMatch = false,
    this.caseSensitive = false,
  });

  KeyFilter copyWith({
    String? pattern,
    RedisKeyType? type,
    int? database,
    int? count,
    bool? exactMatch,
    bool? caseSensitive,
  }) => KeyFilter(
    pattern: pattern ?? this.pattern,
    type: type ?? this.type,
    database: database ?? this.database,
    count: count ?? this.count,
    exactMatch: exactMatch ?? this.exactMatch,
    caseSensitive: caseSensitive ?? this.caseSensitive,
  );
}

class KeyTreeNode {
  final String name;
  final String path;
  final bool isLeaf;
  final List<KeyTreeNode> children;
  final int keyCount;
  final int totalKeyCount;
  final String? separator;

  KeyTreeNode({
    required this.name,
    required this.path,
    this.isLeaf = false,
    this.children = const [],
    this.keyCount = 0,
    this.totalKeyCount = 0,
    this.separator,
  });

  factory KeyTreeNode.fromJson(Map<String, dynamic> json) => KeyTreeNode(
    name: json['name'],
    path: json['path'],
    isLeaf: json['isLeaf'] ?? false,
    children: List<KeyTreeNode>.from(
      (json['children'] ?? []).map((x) => KeyTreeNode.fromJson(x)),
    ),
    keyCount: json['keyCount'] ?? 0,
    totalKeyCount: json['totalKeyCount'] ?? 0,
    separator: json['separator'],
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'path': path,
    'isLeaf': isLeaf,
    'children': children.map((x) => x.toJson()).toList(),
    'keyCount': keyCount,
    'totalKeyCount': totalKeyCount,
    'separator': separator,
  };

  KeyTreeNode copyWith({
    String? name,
    String? path,
    bool? isLeaf,
    List<KeyTreeNode>? children,
    int? keyCount,
    int? totalKeyCount,
    String? separator,
  }) => KeyTreeNode(
    name: name ?? this.name,
    path: path ?? this.path,
    isLeaf: isLeaf ?? this.isLeaf,
    children: children ?? this.children,
    keyCount: keyCount ?? this.keyCount,
    totalKeyCount: totalKeyCount ?? this.totalKeyCount,
    separator: separator ?? this.separator,
  );
}

class KeyStats {
  final int totalKeys;
  final int totalMemory;
  final Map<RedisKeyType, int> typeCounts;
  final Map<int, int> dbSize;

  KeyStats({
    required this.totalKeys,
    required this.totalMemory,
    required this.typeCounts,
    required this.dbSize,
  });

  factory KeyStats.fromJson(Map<String, dynamic> json) => KeyStats(
    totalKeys: json['totalKeys'] ?? 0,
    totalMemory: json['totalMemory'] ?? 0,
    typeCounts: Map<RedisKeyType, int>.fromEntries(
      (json['typeCounts'] as Map<String, dynamic>).entries.map((e) => MapEntry(
        RedisKeyType.values.firstWhere(
          (t) => t.toString().split('.').last == e.key,
          orElse: () => RedisKeyType.unknown,
        ),
        e.value as int,
      )),
    ),
    dbSize: Map<int, int>.from(
      (json['dbSize'] as Map<String, dynamic>).map((k, v) => MapEntry(int.parse(k), v as int)),
    ),
  );

  Map<String, dynamic> toJson() => {
    'totalKeys': totalKeys,
    'totalMemory': totalMemory,
    'typeCounts': typeCounts.map((k, v) => MapEntry(k.toString().split('.').last, v)),
    'dbSize': dbSize.map((k, v) => MapEntry(k.toString(), v)),
  };
}
