import 'dart:convert';

class RedisConnection {
  final String id;
  String name;
  String host;
  int port;
  String? password;
  String? username;
  int? database;
  String? keySeparator;
  String? connectionColor;
  String? customName;
  
  // SSH Configuration
  SSHConfig? sshConfig;
  
  // SSL Configuration
  SSLConfig? sslConfig;
  
  // Cluster Configuration
  bool isCluster;
  
  // Sentinel Configuration
  SentinelConfig? sentinelConfig;
  
  // ACL Configuration (Redis 6+)
  String? aclUsername;
  String? aclPassword;
  
  // Connection Options
  bool readonlyMode;
  bool saveConnection;
  
  RedisConnection({
    required this.id,
    required this.name,
    required this.host,
    required this.port,
    this.password,
    this.username,
    this.database = 0,
    this.keySeparator = ':',
    this.connectionColor,
    this.customName,
    this.sshConfig,
    this.sslConfig,
    this.isCluster = false,
    this.sentinelConfig,
    this.aclUsername,
    this.aclPassword,
    this.readonlyMode = false,
    this.saveConnection = true,
  });

  factory RedisConnection.fromJson(Map<String, dynamic> json) => RedisConnection(
    id: json['id'],
    name: json['name'],
    host: json['host'],
    port: json['port'],
    password: json['password'],
    username: json['username'],
    database: json['database'] ?? 0,
    keySeparator: json['keySeparator'] ?? ':',
    connectionColor: json['connectionColor'],
    customName: json['customName'],
    sshConfig: json['sshConfig'] != null ? SSHConfig.fromJson(json['sshConfig']) : null,
    sslConfig: json['sslConfig'] != null ? SSLConfig.fromJson(json['sslConfig']) : null,
    isCluster: json['isCluster'] ?? false,
    sentinelConfig: json['sentinelConfig'] != null ? SentinelConfig.fromJson(json['sentinelConfig']) : null,
    aclUsername: json['aclUsername'],
    aclPassword: json['aclPassword'],
    readonlyMode: json['readonlyMode'] ?? false,
    saveConnection: json['saveConnection'] ?? true,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'host': host,
    'port': port,
    'password': password,
    'username': username,
    'database': database,
    'keySeparator': keySeparator,
    'connectionColor': connectionColor,
    'customName': customName,
    'sshConfig': sshConfig?.toJson(),
    'sslConfig': sslConfig?.toJson(),
    'isCluster': isCluster,
    'sentinelConfig': sentinelConfig?.toJson(),
    'aclUsername': aclUsername,
    'aclPassword': aclPassword,
    'readonlyMode': readonlyMode,
    'saveConnection': saveConnection,
  };

  String get displayName => customName ?? name;
  String get connectionString => '$host:$port';
  
  RedisConnection copyWith({
    String? id,
    String? name,
    String? host,
    int? port,
    String? password,
    String? username,
    int? database,
    String? keySeparator,
    String? connectionColor,
    String? customName,
    SSHConfig? sshConfig,
    SSLConfig? sslConfig,
    bool? isCluster,
    SentinelConfig? sentinelConfig,
    String? aclUsername,
    String? aclPassword,
    bool? readonlyMode,
    bool? saveConnection,
  }) {
    return RedisConnection(
      id: id ?? this.id,
      name: name ?? this.name,
      host: host ?? this.host,
      port: port ?? this.port,
      password: password ?? this.password,
      username: username ?? this.username,
      database: database ?? this.database,
      keySeparator: keySeparator ?? this.keySeparator,
      connectionColor: connectionColor ?? this.connectionColor,
      customName: customName ?? this.customName,
      sshConfig: sshConfig ?? this.sshConfig,
      sslConfig: sslConfig ?? this.sslConfig,
      isCluster: isCluster ?? this.isCluster,
      sentinelConfig: sentinelConfig ?? this.sentinelConfig,
      aclUsername: aclUsername ?? this.aclUsername,
      aclPassword: aclPassword ?? this.aclPassword,
      readonlyMode: readonlyMode ?? this.readonlyMode,
      saveConnection: saveConnection ?? this.saveConnection,
    );
  }
  
  @override
  String toString() => connectionString;
}

class SSHConfig {
  final String host;
  final int port;
  final String username;
  String? password;
  String? privateKeyPath;
  String? privateKeyPassword;
  int timeout;

  SSHConfig({
    required this.host,
    required this.port,
    required this.username,
    this.password,
    this.privateKeyPath,
    this.privateKeyPassword,
    this.timeout = 30,
  });

  factory SSHConfig.fromJson(Map<String, dynamic> json) => SSHConfig(
    host: json['host'],
    port: json['port'] ?? 22,
    username: json['username'],
    password: json['password'],
    privateKeyPath: json['privateKeyPath'],
    privateKeyPassword: json['privateKeyPassword'],
    timeout: json['timeout'] ?? 30,
  );

  Map<String, dynamic> toJson() => {
    'host': host,
    'port': port,
    'username': username,
    'password': password,
    'privateKeyPath': privateKeyPath,
    'privateKeyPassword': privateKeyPassword,
    'timeout': timeout,
  };
}

class SSLConfig {
  final bool enabled;
  final String? keyPath;
  final String? certPath;
  final String? caPath;
  final bool rejectUnauthorized;

  SSLConfig({
    required this.enabled,
    this.keyPath,
    this.certPath,
    this.caPath,
    this.rejectUnauthorized = true,
  });

  factory SSLConfig.fromJson(Map<String, dynamic> json) => SSLConfig(
    enabled: json['enabled'] ?? false,
    keyPath: json['keyPath'],
    certPath: json['certPath'],
    caPath: json['caPath'],
    rejectUnauthorized: json['rejectUnauthorized'] ?? true,
  );

  Map<String, dynamic> toJson() => {
    'enabled': enabled,
    'keyPath': keyPath,
    'certPath': certPath,
    'caPath': caPath,
    'rejectUnauthorized': rejectUnauthorized,
  };
}

class SentinelConfig {
  final String masterName;
  final String? nodePassword;
  final List<String> sentinelNodes;

  SentinelConfig({
    required this.masterName,
    this.nodePassword,
    this.sentinelNodes = const [],
  });

  factory SentinelConfig.fromJson(Map<String, dynamic> json) => SentinelConfig(
    masterName: json['masterName'],
    nodePassword: json['nodePassword'],
    sentinelNodes: List<String>.from(json['sentinelNodes'] ?? []),
  );

  Map<String, dynamic> toJson() => {
    'masterName': masterName,
    'nodePassword': nodePassword,
    'sentinelNodes': sentinelNodes,
  };
}