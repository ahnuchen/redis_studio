class RedisSentinel {
  final String id;
  final String name;
  final String host;
  final int port;
  final String? password;
  final int database;
  final List<RedisSentinelNode> sentinels;

  RedisSentinel({
    required this.id,
    required this.name,
    required this.host,
    required this.port,
    this.password,
    this.database = 0,
    required this.sentinels,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'host': host,
      'port': port,
      'password': password,
      'database': database,
      'sentinels': sentinels.map((s) => s.toJson()).toList(),
    };
  }

  factory RedisSentinel.fromJson(Map<String, dynamic> json) {
    return RedisSentinel(
      id: json['id'],
      name: json['name'],
      host: json['host'],
      port: json['port'],
      password: json['password'],
      database: json['database'] ?? 0,
      sentinels: (json['sentinels'] as List)
          .map((s) => RedisSentinelNode.fromJson(s))
          .toList(),
    );
  }
}

class RedisSentinelNode {
  final String host;
  final int port;

  RedisSentinelNode({
    required this.host,
    required this.port,
  });

  Map<String, dynamic> toJson() {
    return {
      'host': host,
      'port': port,
    };
  }

  factory RedisSentinelNode.fromJson(Map<String, dynamic> json) {
    return RedisSentinelNode(
      host: json['host'],
      port: json['port'],
    );
  }
}

class RedisMasterInfo {
  final String name;
  final String ip;
  final int port;
  final String runId;
  final int flags;
  final String linkPendingCommands;
  final String linkRefcount;
  final String lastPingSent;
  final String lastOkayPingReply;
  final String downAfterMilliseconds;
  final String infoRefresh;
  final String roleReported;
  final String roleReportedTime;
  final String configEpoch;
  final String numSlaves;
  final String numOtherSentinels;
  final String quorum;
  final String failoverTimeout;
  final String parallelSyncs;

  RedisMasterInfo({
    required this.name,
    required this.ip,
    required this.port,
    required this.runId,
    required this.flags,
    required this.linkPendingCommands,
    required this.linkRefcount,
    required this.lastPingSent,
    required this.lastOkayPingReply,
    required this.downAfterMilliseconds,
    required this.infoRefresh,
    required this.roleReported,
    required this.roleReportedTime,
    required this.configEpoch,
    required this.numSlaves,
    required this.numOtherSentinels,
    required this.quorum,
    required this.failoverTimeout,
    required this.parallelSyncs,
  });

  factory RedisMasterInfo.fromMap(Map<String, String> map) {
    return RedisMasterInfo(
      name: map['name'] ?? '',
      ip: map['ip'] ?? '',
      port: int.tryParse(map['port'] ?? '0') ?? 0,
      runId: map['runid'] ?? '',
      flags: int.tryParse(map['flags'] ?? '0') ?? 0,
      linkPendingCommands: map['link-pending-commands'] ?? '',
      linkRefcount: map['link-refcount'] ?? '',
      lastPingSent: map['last-ping-sent'] ?? '',
      lastOkayPingReply: map['last-ok-ping-reply'] ?? '',
      downAfterMilliseconds: map['down-after-milliseconds'] ?? '',
      infoRefresh: map['info-refresh'] ?? '',
      roleReported: map['role-reported'] ?? '',
      roleReportedTime: map['role-reported-time'] ?? '',
      configEpoch: map['config-epoch'] ?? '',
      numSlaves: map['num-slaves'] ?? '',
      numOtherSentinels: map['num-other-sentinels'] ?? '',
      quorum: map['quorum'] ?? '',
      failoverTimeout: map['failover-timeout'] ?? '',
      parallelSyncs: map['parallel-syncs'] ?? '',
    );
  }
}

class RedisSlaveInfo {
  final String ip;
  final int port;
  final String runId;
  final int flags;
  final String linkPendingCommands;
  final String linkRefcount;
  final String lastPingSent;
  final String lastOkayPingReply;
  final String downAfterMilliseconds;
  final String infoRefresh;
  final String roleReported;
  final String roleReportedTime;
  final String masterLinkDownTime;
  final String masterLinkStatus;
  final String masterHost;
  final String masterPort;
  final String slavePriority;
  final String slaveReplOffset;

  RedisSlaveInfo({
    required this.ip,
    required this.port,
    required this.runId,
    required this.flags,
    required this.linkPendingCommands,
    required this.linkRefcount,
    required this.lastPingSent,
    required this.lastOkayPingReply,
    required this.downAfterMilliseconds,
    required this.infoRefresh,
    required this.roleReported,
    required this.roleReportedTime,
    required this.masterLinkDownTime,
    required this.masterLinkStatus,
    required this.masterHost,
    required this.masterPort,
    required this.slavePriority,
    required this.slaveReplOffset,
  });

  factory RedisSlaveInfo.fromMap(Map<String, String> map) {
    return RedisSlaveInfo(
      ip: map['ip'] ?? '',
      port: int.tryParse(map['port'] ?? '0') ?? 0,
      runId: map['runid'] ?? '',
      flags: int.tryParse(map['flags'] ?? '0') ?? 0,
      linkPendingCommands: map['link-pending-commands'] ?? '',
      linkRefcount: map['link-refcount'] ?? '',
      lastPingSent: map['last-ping-sent'] ?? '',
      lastOkayPingReply: map['last-ok-ping-reply'] ?? '',
      downAfterMilliseconds: map['down-after-milliseconds'] ?? '',
      infoRefresh: map['info-refresh'] ?? '',
      roleReported: map['role-reported'] ?? '',
      roleReportedTime: map['role-reported-time'] ?? '',
      masterLinkDownTime: map['master-link-down-time'] ?? '',
      masterLinkStatus: map['master-link-status'] ?? '',
      masterHost: map['master-host'] ?? '',
      masterPort: map['master-port'] ?? '',
      slavePriority: map['slave-priority'] ?? '',
      slaveReplOffset: map['slave-repl-offset'] ?? '',
    );
  }
}