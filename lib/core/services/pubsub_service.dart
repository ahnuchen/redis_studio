import 'dart:async';
import 'dart:convert';
import 'package:get/get.dart';
import 'redis_service.dart';

class PubSubService extends GetxService {
  final RedisService _redisService = Get.find();
  
  final RxList<PubSubChannel> _subscribedChannels = <PubSubChannel>[].obs;
  final RxList<PubSubMessage> _messages = <PubSubMessage>[].obs;
  final RxBool _isListening = false.obs;
  final RxString _lastError = ''.obs;
  final RxInt _totalMessages = 0.obs;

  StreamSubscription? _subscription;

  List<PubSubChannel> get subscribedChannels => _subscribedChannels;
  List<PubSubMessage> get messages => _messages;
  bool get isListening => _isListening.value;
  String get lastError => _lastError.value;
  int get totalMessages => _totalMessages.value;

  @override
  void onInit() {
    super.onInit();
    _setupPubSubService();
  }

  void _setupPubSubService() {
    ever(_redisService._isConnected, (connected) {
      if (!connected) {
        stopListening();
        _subscribedChannels.clear();
        _messages.clear();
      }
    });
  }

  // Subscribe to channels
  Future<bool> subscribe(String channel) async {
    if (!_redisService.isConnected) {
      _lastError.value = 'Not connected to Redis';
      return false;
    }

    try {
      final result = await _redisService.executeCommand(['SUBSCRIBE', channel]);
      if (result is List && result.isNotEmpty) {
        final channelName = result[1].toString();
        
        // Add to subscribed channels if not already there
        if (!_subscribedChannels.any((c) => c.name == channelName)) {
          _subscribedChannels.add(PubSubChannel(
            name: channelName,
            subscribedAt: DateTime.now(),
            messageCount: 0,
          ));
        }
        
        if (!_isListening.value) {
          startListening();
        }
        
        return true;
      }
      return false;
    } catch (e) {
      _lastError.value = 'Failed to subscribe: $e';
      return false;
    }
  }

  // Subscribe to patterns
  Future<bool> psubscribe(String pattern) async {
    if (!_redisService.isConnected) {
      _lastError.value = 'Not connected to Redis';
      return false;
    }

    try {
      final result = await _redisService.executeCommand(['PSUBSCRIBE', pattern]);
      if (result is List && result.isNotEmpty) {
        final patternName = result[1].toString();
        
        _subscribedChannels.add(PubSubChannel(
          name: patternName,
          subscribedAt: DateTime.now(),
          messageCount: 0,
          isPattern: true,
        )));
        
        if (!_isListening.value) {
          startListening();
        }
        
        return true;
      }
      return false;
    } catch (e) {
      _lastError.value = 'Failed to psubscribe: $e';
      return false;
    }
  }

  // Unsubscribe from channels
  Future<bool> unsubscribe(String channel) async {
    if (!_redisService.isConnected) {
      return false;
    }

    try {
      final result = await _redisService.executeCommand(['UNSUBSCRIBE', channel]);
      if (result is List) {
        _subscribedChannels.removeWhere((c) => c.name == channel);
        
        if (_subscribedChannels.isEmpty) {
          stopListening();
        }
        
        return true;
      }
      return false;
    } catch (e) {
      _lastError.value = 'Failed to unsubscribe: $e';
      return false;
    }
  }

  // Unsubscribe from patterns
  Future<bool> punsubscribe(String pattern) async {
    if (!_redisService.isConnected) {
      return false;
    }

    try {
      final result = await _redisService.executeCommand(['PUNSUBSCRIBE', pattern]);
      if (result is List) {
        _subscribedChannels.removeWhere((c) => c.name == pattern);
        
        if (_subscribedChannels.isEmpty) {
          stopListening();
        }
        
        return true;
      }
      return false;
    } catch (e) {
      _lastError.value = 'Failed to punsubscribe: $e';
      return false;
    }
  }

  // Unsubscribe from all channels
  Future<bool> unsubscribeAll() async {
    if (!_redisService.isConnected) {
      return false;
    }

    try {
      await _redisService.executeCommand(['UNSUBSCRIBE']);
      await _redisService.executeCommand(['PUNSUBSCRIBE']);
      
      _subscribedChannels.clear();
      stopListening();
      
      return true;
    } catch (e) {
      _lastError.value = 'Failed to unsubscribe all: $e';
      return false;
    }
  }

  // Publish message to channel
  Future<int> publish(String channel, String message) async {
    if (!_redisService.isConnected) {
      _lastError.value = 'Not connected to Redis';
      return 0;
    }

    try {
      final result = await _redisService.executeCommand(['PUBLISH', channel, message]);
      return result is int ? result : 0;
    } catch (e) {
      _lastError.value = 'Failed to publish: $e';
      return 0;
    }
  }

  // Start listening for messages
  void startListening() {
    if (_isListening.value) return;

    _isListening.value = true;
    _lastError.value = '';
    
    // In a real implementation, this would use Redis pub/sub subscription
    // For now, we'll simulate the listening state
  }

  // Stop listening for messages
  void stopListening() {
    _isListening.value = false;
    if (_subscription != null) {
      _subscription!.cancel();
      _subscription = null;
    }
  }

  // Add message (called when a message is received)
  void addMessage(PubSubMessage message) {
    _messages.insert(0, message);
    _totalMessages.value++;
    
    // Update channel message count
    final channel = _subscribedChannels.firstWhere(
      (c) => c.name == message.channel,
      orElse: () => PubSubChannel(name: message.channel),
    );
    
    if (channel.messageCount == 0) {
      _subscribedChannels.add(channel);
    }
    channel.messageCount++;

    // Limit message history
    if (_messages.length > 10000) {
      _messages.removeRange(5000, _messages.length);
    }
  }

  // Clear messages
  void clearMessages() {
    _messages.clear();
    _totalMessages.value = 0;
    
    for (final channel in _subscribedChannels) {
      channel.messageCount = 0;
    }
  }

  // Filter messages by channel
  List<PubSubMessage> getMessagesByChannel(String channel) {
    return _messages.where((msg) => msg.channel == channel).toList();
  }

  // Filter messages by pattern
  List<PubSubMessage> getMessagesByPattern(String pattern) {
    final regex = RegExp(pattern.replaceAll('*', '.*'));
    return _messages.where((msg) => regex.hasMatch(msg.channel)).toList();
  }

  // Export messages
  Future<bool> exportMessages(String filePath, {
    String format = 'json',
    String? channel,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    try {
      List<PubSubMessage> filteredMessages = _messages;
      
      // Apply filters
      if (channel != null) {
        filteredMessages = filteredMessages.where((msg) => msg.channel == channel).toList();
      }
      
      if (fromDate != null) {
        filteredMessages = filteredMessages.where((msg) => msg.timestamp.isAfter(fromDate)).toList();
      }
      
      if (toDate != null) {
        filteredMessages = filteredMessages.where((msg) => msg.timestamp.isBefore(toDate)).toList();
      }

      final exportData = {
        'exported_at': DateTime.now().toIso8601String(),
        'total_messages': filteredMessages.length,
        'filters': {
          if (channel != null) 'channel': channel,
          if (fromDate != null) 'from_date': fromDate.toIso8601String(),
          if (toDate != null) 'to_date': toDate.toIso8601String(),
        },
        'messages': filteredMessages.map((msg) => msg.toJson()).toList(),
      };

      String content;
      switch (format.toLowerCase()) {
        case 'json':
          content = jsonEncode(exportData);
          break;
        case 'csv':
          content = _messagesToCsv(filteredMessages);
          break;
        case 'txt':
          content = _messagesToText(filteredMessages);
          break;
        default:
          content = jsonEncode(exportData);
      }

      await File(filePath).writeAsString(content);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Get channel statistics
  Map<String, ChannelStats> getChannelStats() {
    final stats = <String, ChannelStats>{};
    
    for (final message in _messages) {
      stats.update(
        message.channel,
        (existing) => existing.increment(),
        ifAbsent: () => ChannelStats(message.channel, 1),
      );
    }
    
    return stats;
  }

  // Private helper methods
  String _messagesToCsv(List<PubSubMessage> messages) {
    final csv = StringBuffer();
    csv.writeln('channel,pattern,payload,timestamp');
    
    for (final msg in messages) {
      csv.writeln('"${msg.channel}","${msg.pattern ?? ''}","${msg.payload.replaceAll('"', '""')}","${msg.timestamp.toIso8601String()}"');
    }
    
    return csv.toString();
  }

  String _messagesToText(List<PubSubMessage> messages) {
    final buffer = StringBuffer();
    buffer.writeln('Redis Pub/Sub Message Log');
    buffer.writeln('=========================');
    buffer.writeln('Exported: ${DateTime.now()}');
    buffer.writeln('Total Messages: ${messages.length}');
    buffer.writeln();
    
    for (final msg in messages) {
      buffer.writeln('Channel: ${msg.channel}');
      if (msg.pattern != null) {
        buffer.writeln('Pattern: ${msg.pattern}');
      }
      buffer.writeln('Time: ${msg.timestamp}');
      buffer.writeln('Message: ${msg.payload}');
      buffer.writeln('---');
    }
    
    return buffer.toString();
  }
}

class PubSubChannel {
  final String name;
  final DateTime subscribedAt;
  int messageCount;
  final bool isPattern;

  PubSubChannel({
    required this.name,
    required this.subscribedAt,
    this.messageCount = 0,
    this.isPattern = false,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'subscribed_at': subscribedAt.toIso8601String(),
    'message_count': messageCount,
    'is_pattern': isPattern,
  };
}

class PubSubMessage {
  final String channel;
  final String? pattern;
  final String payload;
  final DateTime timestamp;

  PubSubMessage({
    required this.channel,
    this.pattern,
    required this.payload,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'channel': channel,
    'pattern': pattern,
    'payload': payload,
    'timestamp': timestamp.toIso8601String(),
  };
}

class ChannelStats {
  final String channel;
  final int messageCount;
  final DateTime firstMessage;
  final DateTime lastMessage;

  ChannelStats(this.channel, int count, [DateTime? first, DateTime? last])
      : messageCount = count,
        firstMessage = first ?? DateTime.now(),
        lastMessage = last ?? DateTime.now();

  ChannelStats increment() {
    return ChannelStats(channel, messageCount + 1, firstMessage, DateTime.now());
  }

  Map<String, dynamic> toJson() => {
    'channel': channel,
    'message_count': messageCount,
    'first_message': firstMessage.toIso8601String(),
    'last_message': lastMessage.toIso8601String(),
  };
}