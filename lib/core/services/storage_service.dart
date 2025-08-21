import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/redis_connection.dart';

class StorageService {
  static const String _connectionsKey = 'redis_connections';
  static const String _themeKey = 'app_theme';
  static const String _languageKey = 'app_language';
  static const String _scaleKey = 'app_scale';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  // Connection management
  Future<List<RedisConnection>> getConnections() async {
    final prefs = await _prefs;
    final connectionsJson = prefs.getStringList(_connectionsKey) ?? [];
    return connectionsJson
        .map((json) => RedisConnection.fromJson(jsonDecode(json)))
        .toList();
  }

  Future<void> saveConnections(List<RedisConnection> connections) async {
    final prefs = await _prefs;
    final connectionsJson = connections
        .map((conn) => jsonEncode(conn.toJson()))
        .toList();
    await prefs.setStringList(_connectionsKey, connectionsJson);
  }

  // Theme settings
  Future<bool> getThemeMode() async {
    final prefs = await _prefs;
    return prefs.getBool(_themeKey) ?? false;
  }

  Future<void> setThemeMode(bool isDark) async {
    final prefs = await _prefs;
    await prefs.setBool(_themeKey, isDark);
  }

  // Language settings
  Future<String> getLanguage() async {
    final prefs = await _prefs;
    return prefs.getString(_languageKey) ?? 'en';
  }

  Future<void> setLanguage(String languageCode) async {
    final prefs = await _prefs;
    await prefs.setString(_languageKey, languageCode);
  }

  // Scale settings
  Future<double> getScaleFactor() async {
    final prefs = await _prefs;
    return prefs.getDouble(_scaleKey) ?? 1.0;
  }

  Future<void> setScaleFactor(double factor) async {
    final prefs = await _prefs;
    await prefs.setDouble(_scaleKey, factor);
  }

  // Clear all data
  Future<void> clearAll() async {
    final prefs = await _prefs;
    await prefs.clear();
  }
}