import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/storage_service.dart';
import '../services/redis_service.dart';
import '../services/sentinel_service.dart';
import '../services/memory_analysis_service.dart';
import '../services/data_viewer_service.dart';
import '../../models/redis_connection.dart';
import '../../models/redis_key.dart';
import '../../models/connection_config.dart';

// Storage Service Provider
final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

// Redis Service Provider
final redisServiceProvider = Provider<RedisService>((ref) {
  return RedisService();
});

// Sentinel Service Provider
final sentinelServiceProvider = Provider<SentinelService>((ref) {
  return SentinelService();
});

// Memory Analysis Service Provider
final memoryAnalysisServiceProvider = Provider<MemoryAnalysisService>((ref) {
  return MemoryAnalysisService();
});

// Data Viewer Service Provider
final dataViewerServiceProvider = Provider<DataViewerService>((ref) {
  return DataViewerService();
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
  
  // New features
  final List<RedisKey> openTabs;
  final RedisKey? selectedKey;
  final String selectedTab;
  final List<String> consoleOutput;
  final Map<String, String> serverInfo;
  final Map<String, String> memoryInfo;
  final List<int> databaseSizes;

  RedisConnectionState({
    this.connections = const [],
    this.currentConnection,
    this.isConnected = false,
    this.isLoading = false,
    this.keys = const [],
    this.currentDatabase = 0,
    this.error,
    this.openTabs = const [],
    this.selectedKey,
    this.selectedTab = 'console',
    this.consoleOutput = const [],
    this.serverInfo = const {},
    this.memoryInfo = const {},
    this.databaseSizes = const [],
  });

  RedisConnectionState copyWith({
    List<RedisConnection>? connections,
    RedisConnection? currentConnection,
    bool? isConnected,
    bool? isLoading,
    List<RedisKey>? keys,
    int? currentDatabase,
    String? error,
    List<RedisKey>? openTabs,
    RedisKey? selectedKey,
    String? selectedTab,
    List<String>? consoleOutput,
    Map<String, String>? serverInfo,
    Map<String, String>? memoryInfo,
    List<int>? databaseSizes,
  }) {
    return RedisConnectionState(
      connections: connections ?? this.connections,
      currentConnection: currentConnection ?? this.currentConnection,
      isConnected: isConnected ?? this.isConnected,
      isLoading: isLoading ?? this.isLoading,
      keys: keys ?? this.keys,
      currentDatabase: currentDatabase ?? this.currentDatabase,
      error: error ?? this.error,
      openTabs: openTabs ?? this.openTabs,
      selectedKey: selectedKey ?? this.selectedKey,
      selectedTab: selectedTab ?? this.selectedTab,
      consoleOutput: consoleOutput ?? this.consoleOutput,
      serverInfo: serverInfo ?? this.serverInfo,
      memoryInfo: memoryInfo ?? this.memoryInfo,
      databaseSizes: databaseSizes ?? this.databaseSizes,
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

  // Add connection from ConnectionConfig
  Future<void> addConnectionFromConfig(ConnectionConfig config) async {
    final connection = RedisConnection(
      id: config.id,
      name: config.name,
      host: config.host,
      port: config.port,
      password: config.password,
      db: config.database,
    );
    await addConnection(connection);
  }

  Future<void> updateConnection(String id, ConnectionConfig config) async {
    final updatedConnections = state.connections.map((connection) {
      if (connection.id == id) {
        return RedisConnection(
          id: id,
          name: config.name,
          host: config.host,
          port: config.port,
          password: config.password,
          db: config.database,
        );
      }
      return connection;
    }).toList();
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
      print('开始连接到Redis: ${connection.name}');
      state = state.copyWith(isLoading: true, error: null);
      
      await _redisService.connectWithSsh(connection);
      print('Redis连接成功');
      
      state = state.copyWith(
        currentConnection: connection,
        isConnected: true,
        isLoading: false,
      );
      
      print('开始加载keys...');
      await loadKeys();
      print('Keys加载完成，共 ${state.keys.length} 个keys');
    } catch (e) {
      print('Redis连接失败: $e');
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
    if (!state.isConnected) {
      print('未连接到Redis，无法加载keys');
      return;
    }
    
    try {
      print('开始加载keys，模式: $pattern');
      state = state.copyWith(isLoading: true);
      final keys = await _redisService.getKeys(pattern: pattern);
      print('从Redis获取到 ${keys.length} 个keys');
      state = state.copyWith(
        keys: keys,
        isLoading: false,
      );
    } catch (e) {
      print('加载keys失败: $e');
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> refreshKeys(String pattern) async {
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

  // New tab management methods
  void selectKey(RedisKey key) {
    final updatedTabs = [...state.openTabs];
    if (!updatedTabs.any((k) => k.key == key.key)) {
      updatedTabs.add(key);
    }
    state = state.copyWith(
      selectedKey: key,
      selectedTab: key.key,
      openTabs: updatedTabs,
    );
  }

  void selectTab(String tabId) {
    if (tabId == 'console') {
      state = state.copyWith(selectedTab: 'console', selectedKey: null);
    } else {
      final key = state.openTabs.firstWhere((k) => k.key == tabId);
      state = state.copyWith(selectedTab: tabId, selectedKey: key);
    }
  }

  void closeTab(String tabId) {
    final updatedTabs = state.openTabs.where((k) => k.key != tabId).toList();
    String? newSelectedTab = state.selectedTab;
    RedisKey? newSelectedKey = state.selectedKey;
    
    if (tabId == state.selectedTab) {
      if (updatedTabs.isNotEmpty) {
        newSelectedKey = updatedTabs.last;
        newSelectedTab = newSelectedKey.key;
      } else {
        newSelectedTab = 'console';
        newSelectedKey = null;
      }
    }
    
    state = state.copyWith(
      openTabs: updatedTabs,
      selectedTab: newSelectedTab,
      selectedKey: newSelectedKey,
    );
  }

  // Console methods
  Future<void> executeConsoleCommand(String command) async {
    if (!state.isConnected) {
      state = state.copyWith(
        consoleOutput: [...state.consoleOutput, 'Error: Not connected to Redis'],
      );
      return;
    }

    try {
      final result = await _redisService.executeCommand(command);
      state = state.copyWith(
        consoleOutput: [
          ...state.consoleOutput,
          'redis-cli > $command',
          ...result,
          '',
        ],
      );
    } catch (e) {
      state = state.copyWith(
        consoleOutput: [
          ...state.consoleOutput,
          'redis-cli > $command',
          'Error: $e',
          '',
        ],
      );
    }
  }

  void clearConsole() {
    state = state.copyWith(consoleOutput: []);
  }

  // Monitoring methods
  Future<void> refreshMonitoring() async {
    if (!state.isConnected) return;
    
    try {
      final serverInfo = await _redisService.getServerInfo();
      final memoryInfo = await _redisService.getMemoryUsage();
      final databaseSizes = await _redisService.getDatabaseSizes();
      
      state = state.copyWith(
        serverInfo: serverInfo['Server'] ?? {},
        memoryInfo: Map<String, String>.from(memoryInfo),
        databaseSizes: databaseSizes,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  // Open a key in a new tab
  void openKey(RedisKey key) {
    // Check if key is already open
    if (!state.openTabs.any((tab) => tab.key == key.key && tab.database == key.database)) {
      final updatedTabs = [...state.openTabs, key];
      state = state.copyWith(
        openTabs: updatedTabs,
        selectedTab: key.key,
        selectedKey: key,
      );
    } else {
      state = state.copyWith(
        selectedTab: key.key,
        selectedKey: key,
      );
    }
  }
}
