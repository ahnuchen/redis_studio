import 'dart:convert';

class ConnectionConfig {
  final String id;
  final String name;
  final String host;
  final int port;
  final String? password;
  final int database;
  final String? username;
  
  // SSH Tunnel Configuration
  final bool useSshTunnel;
  final String? sshHost;
  final int? sshPort;
  final String? sshUsername;
  final String? sshPassword;
  final String? sshPrivateKey;
  final String? sshPrivateKeyPath;
  final String? sshPassphrase;
  
  // SSL/TLS Configuration
  final bool useSsl;
  final String? sslCaCert;
  final String? sslClientCert;
  final String? sslClientKey;
  final bool sslVerifyServerCert;
  final String? sslServerName;
  
  // Cluster Configuration
  final bool isCluster;
  final List<String> clusterNodes;
  
  // Sentinel Configuration
  final bool useSentinel;
  final List<String> sentinelNodes;
  final String? sentinelMasterName;
  final String? sentinelPassword;
  
  // Visual Configuration
  final String? color;
  final String? tag;
  final String? group;
  
  ConnectionConfig({
    required this.id,
    required this.name,
    required this.host,
    required this.port,
    this.password,
    this.database = 0,
    this.username,
    this.useSshTunnel = false,
    this.sshHost,
    this.sshPort = 22,
    this.sshUsername,
    this.sshPassword,
    this.sshPrivateKey,
    this.sshPrivateKeyPath,
    this.sshPassphrase,
    this.useSsl = false,
    this.sslCaCert,
    this.sslClientCert,
    this.sslClientKey,
    this.sslVerifyServerCert = true,
    this.sslServerName,
    this.isCluster = false,
    this.clusterNodes = const [],
    this.useSentinel = false,
    this.sentinelNodes = const [],
    this.sentinelMasterName,
    this.sentinelPassword,
    this.color,
    this.tag,
    this.group,
  });

  ConnectionConfig copyWith({
    String? id,
    String? name,
    String? host,
    int? port,
    String? password,
    int? database,
    String? username,
    bool? useSshTunnel,
    String? sshHost,
    int? sshPort,
    String? sshUsername,
    String? sshPassword,
    String? sshPrivateKey,
    String? sshPrivateKeyPath,
    String? sshPassphrase,
    bool? useSsl,
    String? sslCaCert,
    String? sslClientCert,
    String? sslClientKey,
    bool? sslVerifyServerCert,
    String? sslServerName,
    bool? isCluster,
    List<String>? clusterNodes,
    bool? useSentinel,
    List<String>? sentinelNodes,
    String? sentinelMasterName,
    String? sentinelPassword,
    String? color,
    String? tag,
    String? group,
  }) {
    return ConnectionConfig(
      id: id ?? this.id,
      name: name ?? this.name,
      host: host ?? this.host,
      port: port ?? this.port,
      password: password ?? this.password,
      database: database ?? this.database,
      username: username ?? this.username,
      useSshTunnel: useSshTunnel ?? this.useSshTunnel,
      sshHost: sshHost ?? this.sshHost,
      sshPort: sshPort ?? this.sshPort,
      sshUsername: sshUsername ?? this.sshUsername,
      sshPassword: sshPassword ?? this.sshPassword,
      sshPrivateKey: sshPrivateKey ?? this.sshPrivateKey,
      sshPrivateKeyPath: sshPrivateKeyPath ?? this.sshPrivateKeyPath,
      sshPassphrase: sshPassphrase ?? this.sshPassphrase,
      useSsl: useSsl ?? this.useSsl,
      sslCaCert: sslCaCert ?? this.sslCaCert,
      sslClientCert: sslClientCert ?? this.sslClientCert,
      sslClientKey: sslClientKey ?? this.sslClientKey,
      sslVerifyServerCert: sslVerifyServerCert ?? this.sslVerifyServerCert,
      sslServerName: sslServerName ?? this.sslServerName,
      isCluster: isCluster ?? this.isCluster,
      clusterNodes: clusterNodes ?? this.clusterNodes,
      useSentinel: useSentinel ?? this.useSentinel,
      sentinelNodes: sentinelNodes ?? this.sentinelNodes,
      sentinelMasterName: sentinelMasterName ?? this.sentinelMasterName,
      sentinelPassword: sentinelPassword ?? this.sentinelPassword,
      color: color ?? this.color,
      tag: tag ?? this.tag,
      group: group ?? this.group,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'host': host,
        'port': port,
        'password': password,
        'database': database,
        'username': username,
        'useSshTunnel': useSshTunnel,
        'sshHost': sshHost,
        'sshPort': sshPort,
        'sshUsername': sshUsername,
        'sshPassword': sshPassword,
        'sshPrivateKey': sshPrivateKey,
        'sshPrivateKeyPath': sshPrivateKeyPath,
        'sshPassphrase': sshPassphrase,
        'useSsl': useSsl,
        'sslCaCert': sslCaCert,
        'sslClientCert': sslClientCert,
        'sslClientKey': sslClientKey,
        'sslVerifyServerCert': sslVerifyServerCert,
        'sslServerName': sslServerName,
        'isCluster': isCluster,
        'clusterNodes': clusterNodes,
        'useSentinel': useSentinel,
        'sentinelNodes': sentinelNodes,
        'sentinelMasterName': sentinelMasterName,
        'sentinelPassword': sentinelPassword,
        'color': color,
        'tag': tag,
        'group': group,
      };

  factory ConnectionConfig.fromJson(Map<String, dynamic> json) => ConnectionConfig(
        id: json['id'],
        name: json['name'],
        host: json['host'],
        port: json['port'],
        password: json['password'],
        database: json['database'] ?? 0,
        username: json['username'],
        useSshTunnel: json['useSshTunnel'] ?? false,
        sshHost: json['sshHost'],
        sshPort: json['sshPort'] ?? 22,
        sshUsername: json['sshUsername'],
        sshPassword: json['sshPassword'],
        sshPrivateKey: json['sshPrivateKey'],
        sshPrivateKeyPath: json['sshPrivateKeyPath'],
        sshPassphrase: json['sshPassphrase'],
        useSsl: json['useSsl'] ?? false,
        sslCaCert: json['sslCaCert'],
        sslClientCert: json['sslClientCert'],
        sslClientKey: json['sslClientKey'],
        sslVerifyServerCert: json['sslVerifyServerCert'] ?? true,
        sslServerName: json['sslServerName'],
        isCluster: json['isCluster'] ?? false,
        clusterNodes: List<String>.from(json['clusterNodes'] ?? []),
        useSentinel: json['useSentinel'] ?? false,
        sentinelNodes: List<String>.from(json['sentinelNodes'] ?? []),
        sentinelMasterName: json['sentinelMasterName'],
        sentinelPassword: json['sentinelPassword'],
        color: json['color'],
        tag: json['tag'],
        group: json['group'],
      );

  @override
  String toString() => 'ConnectionConfig(name: $name, host: $host:$port)';
}