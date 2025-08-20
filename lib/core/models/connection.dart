class RedisConnection {
  final String id;
  final String name;
  final String host;
  final int port;
  final String? password;
  final int? database;
  final bool useSSL;
  final String? username;
  final Map<String, dynamic>? options;

  RedisConnection({
    required this.id,
    required this.name,
    required this.host,
    required this.port,
    this.password,
    this.database,
    this.useSSL = false,
    this.username,
    this.options,
  });

  factory RedisConnection.fromJson(Map<String, dynamic> json) {
    return RedisConnection(
      id: json['id'] as String,
      name: json['name'] as String,
      host: json['host'] as String,
      port: json['port'] as int,
      password: json['password'] as String?,
      database: json['database'] as int?,
      useSSL: json['useSSL'] as bool? ?? false,
      username: json['username'] as String?,
      options: json['options'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'host': host,
      'port': port,
      'password': password,
      'database': database,
      'useSSL': useSSL,
      'username': username,
      'options': options,
    };
  }

  String get connectionString {
    final protocol = useSSL ? 'rediss' : 'redis';
    final auth = username != null && password != null 
        ? '$username:$password@' 
        : password != null ? '$password@' : '';
    return '$protocol://$auth$host:$port';
  }

  RedisConnection copyWith({
    String? id,
    String? name,
    String? host,
    int? port,
    String? password,
    int? database,
    bool? useSSL,
    String? username,
    Map<String, dynamic>? options,
  }) {
    return RedisConnection(
      id: id ?? this.id,
      name: name ?? this.name,
      host: host ?? this.host,
      port: port ?? this.port,
      password: password ?? this.password,
      database: database ?? this.database,
      useSSL: useSSL ?? this.useSSL,
      username: username ?? this.username,
      options: options ?? this.options,
    );
  }
}
