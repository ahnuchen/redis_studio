class RedisStreamEntry {
  final String id;
  final Map<String, String> fields;
  final DateTime? timestamp;

  RedisStreamEntry({
    required this.id,
    required this.fields,
    this.timestamp,
  });

  factory RedisStreamEntry.fromMap(Map<String, dynamic> map) {
    return RedisStreamEntry(
      id: map['id'] ?? '',
      fields: Map<String, String>.from(map['fields'] ?? {}),
      timestamp: map['timestamp'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['timestamp'])
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fields': fields,
      'timestamp': timestamp?.millisecondsSinceEpoch,
    };
  }

  @override
  String toString() => 'RedisStreamEntry(id: $id, fields: $fields)';
}

class RedisStreamConsumer {
  final String name;
  final String group;
  final int pendingMessages;
  final String lastDeliveredId;

  RedisStreamConsumer({
    required this.name,
    required this.group,
    required this.pendingMessages,
    required this.lastDeliveredId,
  });

  factory RedisStreamConsumer.fromMap(Map<String, dynamic> map) {
    return RedisStreamConsumer(
      name: map['name'] ?? '',
      group: map['group'] ?? '',
      pendingMessages: map['pending'] ?? 0,
      lastDeliveredId: map['lastDeliveredId'] ?? '0-0',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'group': group,
      'pending': pendingMessages,
      'lastDeliveredId': lastDeliveredId,
    };
  }
}

class RedisStreamGroup {
  final String name;
  final String lastDeliveredId;
  final int consumers;
  final int pending;

  RedisStreamGroup({
    required this.name,
    required this.lastDeliveredId,
    required this.consumers,
    required this.pending,
  });

  factory RedisStreamGroup.fromMap(Map<String, dynamic> map) {
    return RedisStreamGroup(
      name: map['name'] ?? '',
      lastDeliveredId: map['lastDeliveredId'] ?? '0-0',
      consumers: map['consumers'] ?? 0,
      pending: map['pending'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'lastDeliveredId': lastDeliveredId,
      'consumers': consumers,
      'pending': pending,
    };
  }
}