import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/storage_service.dart';
import '../services/redis_service.dart';
import '../../models/redis_connection.dart';
import '../../models/redis_key.dart';

// Storage Service Provider
final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

// Redis Service Provider
final redisServiceProvider = Provider<RedisService>((ref) {
  return RedisService();
});

// Theme Provider
final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeState>((ref) {
  return ThemeNotifier(ref.read(storageServiceProvider));
});

// Language Provider
final languageProvider = StateNotifierProvider<LanguageNotifier, LanguageState>((ref) {
  return LanguageNotifier(ref.read(storageServiceProvider));
});

// Redis Connection Provider
final redisConnectionProvider = StateNotifierProvider<RedisConnectionNotifier, RedisConnectionState>((ref) {
  return RedisConnectionNotifier(
    ref.read(redisServiceProvider),
    ref.read(storageServiceProvider),
  );
});

// Theme State
class ThemeState {
  final bool isDarkMode;
  final double scaleFactor;

  ThemeState({
    this.isDarkMode = false,
    this.scaleFactor = 1.0,
  });

  ThemeState copyWith({
    bool? isDarkMode,
    double? scaleFactor,
  }) {
    return ThemeState(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      scaleFactor: scaleFactor ?? this.scaleFactor,
    );
  }
}

class ThemeNotifier extends StateNotifier<ThemeState> {
  final StorageService _storage;

  ThemeNotifier(this._storage) : super(ThemeState()) {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final isDark = await _storage.getThemeMode();
    final scale = await _storage.getScaleFactor();
    state = state.copyWith(
      isDarkMode: isDark,
      scaleFactor: scale,
    );
  }

  void toggleTheme() {
    state = state.copyWith(isDarkMode: !state.isDarkMode);
    _storage.setThemeMode(state.isDarkMode);
  }

  void setScaleFactor(double factor) {
    state = state.copyWith(scaleFactor: factor);
    _storage.setScaleFactor(factor);
  }
}

// Language State
class LanguageState {
  final String languageCode;

  LanguageState({this.languageCode = 'en'});

  LanguageState copyWith({String? languageCode}) {
    return LanguageState(languageCode: languageCode ?? this.languageCode);
  }
}

class LanguageNotifier extends StateNotifier<LanguageState> {
  final StorageService _storage;

  LanguageNotifier(this._storage) : super(LanguageState()) {
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    final language = await _storage.getLanguage();
    state = state.copyWith(languageCode: language);
  }

  void setLanguage(String languageCode) {
    state = state.copyWith(languageCode: languageCode);
    _storage.setLanguage(languageCode);
  }

  void toggleLanguage() {
    final current = state.languageCode;
    final next = current == 'en' ? 'zh' : 'en';
    setLanguage(next);
  }
}

// Redis Connection State
class RedisConnectionState {
  final List<RedisConnection> connections;
  final RedisConnection? currentConnection;
  final bool isConnected;
  final bool isLoading;
  final List<RedisKey> keys;
  final int currentDatabase;
  final String? error;

  RedisConnectionState({
    this.connections = const [],
    this.currentConnection,
    this.isConnected = false,
    this.isLoading = false,
    this.keys = const [],
    this.currentDatabase = 0,
    this.error,
  });

  RedisConnectionState copyWith({
    List<RedisConnection>? connections,
    RedisConnection? currentConnection,
    bool? isConnected,
    bool? isLoading,
    List<RedisKey>? keys,
    int? currentDatabase,
    String? error,
  }) {
    return RedisConnectionState(
      connections: connections ?? this.connections,
      currentConnection: currentConnection ?? this.currentConnection,
      isConnected: isConnected ?? this.isConnected,
      isLoading: isLoading ?? this.isLoading,
      keys: keys ?? this.keys,
      currentDatabase: currentDatabase ?? this.currentDatabase,
      error: error ?? this.error,
    );
  }
}

class RedisConnectionNotifier extends StateNotifier<RedisConnectionState> {
  final RedisService _redisService;
  final StorageService _storage;

  RedisConnectionNotifier(this._redisService, this._storage) : super(RedisConnectionState()) {
    _loadConnections();
  }

  Future<void> _loadConnections() async {
    final connections = await _storage.getConnections();
    state = state.copyWith(connections: connections);
  }

  Future<void> addConnection(RedisConnection connection) async {
    final updatedConnections = [...state.connections, connection];
    state = state.copyWith(connections: updatedConnections);
    await _storage.saveConnections(updatedConnections);
  }

  Future<void> removeConnection(RedisConnection connection) async {
    final updatedConnections = state.connections.where((c) => c.id != connection.id).toList();
    state = state.copyWith(connections: updatedConnections);
    await _storage.saveConnections(updatedConnections);
  }

  Future<void> connect(RedisConnection connection) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      await _redisService.connect(connection);
      state = state.copyWith(
        currentConnection: connection,
        isConnected: true,
        isLoading: false,
      );
      await loadKeys();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> disconnect() async {
    await _redisService.disconnect();
    state = state.copyWith(
      currentConnection: null,
      isConnected: false,
      keys: [],
    );
  }

  Future<void> loadKeys({String pattern = '*'}) async {
    if (!state.isConnected) return;
    
    try {
      state = state.copyWith(isLoading: true);
      final keys = await _redisService.getKeys(pattern: pattern);
      state = state.copyWith(
        keys: keys,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> switchDatabase(int database) async {
    if (!state.isConnected) return;
    
    try {
      await _redisService.switchDatabase(database);
      state = state.copyWith(currentDatabase: database);
      await loadKeys();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> deleteKey(String key) async {
    if (!state.isConnected) return;
    
    try {
      await _redisService.deleteKey(key);
      await loadKeys();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<int?> getKeyTTL(String key) async {
    if (!state.isConnected) return null;
    return await _redisService.getKeyTTL(key);
  }
}