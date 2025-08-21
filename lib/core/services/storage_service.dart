import 'dart:convert';
import 'dart:io';
import 'package:get/get.dart';
import '../models/redis_connection.dart';

class StorageService extends GetxService {
  static const String _connectionsFile = 'redis_connections.json';
  static const String _settingsFile = 'redis_settings.json';
  
  late final Directory _appDir;
  
  @override
  void onInit() async {
    super.onInit();
    _appDir = await _getAppDirectory();
  }

  Future<Directory> _getAppDirectory() async {
    final homeDir = Platform.environment['HOME'] ?? 
                   Platform.environment['USERPROFILE'] ?? 
                   Directory.current.path;
    final appDir = Directory('$homeDir/.redis_studio');
    
    if (!await appDir.exists()) {
      await appDir.create(recursive: true);
    }
    
    return appDir;
  }

  String get _connectionsPath => '${_appDir.path}/$_connectionsFile';
  String get _settingsPath => '${_appDir.path}/$_settingsFile';

  Future<List<RedisConnection>> loadConnections() async {
    try {
      final file = File(_connectionsPath);
      if (!await file.exists()) {
        return [];
      }

      final content = await file.readAsString();
      final List<dynamic> jsonList = json.decode(content);
      
      return jsonList.map((json) => RedisConnection.fromJson(json)).toList();
    } catch (e) {
      print('加载连接配置失败: $e');
      return [];
    }
  }

  Future<bool> saveConnections(List<RedisConnection> connections) async {
    try {
      final file = File(_connectionsPath);
      final jsonList = connections.map((conn) => conn.toJson()).toList();
      await file.writeAsString(json.encode(jsonList));
      return true;
    } catch (e) {
      print('保存连接配置失败: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>> loadSettings() async {
    try {
      final file = File(_settingsPath);
      if (!await file.exists()) {
        return {};
      }

      final content = await file.readAsString();
      return json.decode(content);
    } catch (e) {
      print('加载设置失败: $e');
      return {};
    }
  }

  Future<bool> saveSettings(Map<String, dynamic> settings) async {
    try {
      final file = File(_settingsPath);
      await file.writeAsString(json.encode(settings));
      return true;
    } catch (e) {
      print('保存设置失败: $e');
      return false;
    }
  }

  Future<bool> deleteConnectionsFile() async {
    try {
      final file = File(_connectionsPath);
      if (await file.exists()) {
        await file.delete();
      }
      return true;
    } catch (e) {
      print('删除连接配置文件失败: $e');
      return false;
    }
  }

  Future<bool> deleteSettingsFile() async {
    try {
      final file = File(_settingsPath);
      if (await file.exists()) {
        await file.delete();
      }
      return true;
    } catch (e) {
      print('删除设置文件失败: $e');
      return false;
    }
  }
}