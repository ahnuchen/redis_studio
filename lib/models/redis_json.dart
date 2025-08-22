class RedisJsonDocument {
  final dynamic data;
  final String path;

  RedisJsonDocument({
    required this.data,
    this.path = '\$',
  });

  factory RedisJsonDocument.fromJson(Map<String, dynamic> json) {
    return RedisJsonDocument(
      data: json['data'],
      path: json['path'] ?? '\$',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'data': data,
      'path': path,
    };
  }
}

class RedisJsonPath {
  final String path;
  final dynamic value;
  final String type;

  RedisJsonPath({
    required this.path,
    required this.value,
    required this.type,
  });

  factory RedisJsonPath.fromMap(Map<String, dynamic> map) {
    return RedisJsonPath(
      path: map['path'] ?? '',
      value: map['value'],
      type: map['type'] ?? 'unknown',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'path': path,
      'value': value,
      'type': type,
    };
  }
}

class JsonPathResult {
  final String path;
  final dynamic value;
  final String type;

  JsonPathResult({
    required this.path,
    required this.value,
    required this.type,
  });
}