import 'package:get/get.dart';
import 'package:fluent_ui/fluent_ui.dart';
import '../services/redis_service.dart';
import '../models/redis_key.dart';
import '../models/redis_value.dart';
import '../models/redis_connection.dart';

class RedisController extends GetxController {
  final RedisService _redisService = RedisService();

  // 响应式变量 - 直接暴露
  var connections = <RedisConnection>[].obs;
  var currentConnection = Rx<RedisConnection?>(null);
  var isConnected = false.obs;
  var isLoading = false.obs;
  var keys = <RedisKey>[].obs;
  var errorMessage = ''.obs;
  var currentDb = 0.obs;

  RedisService get redisService => _redisService;

  @override
  void onInit() {
    super.onInit();
    // 加载保存的连接
    _loadConnections();

    // 监听连接状态变化
    _redisService.connectionStatusStream.listen((connected) {
      isConnected.value = connected;
      if (!connected) {
        currentConnection.value = null;
        keys.clear();
      }
    });
  }

  @override
  void onClose() {
    _redisService.dispose();
    super.onClose();
  }

  // 加载保存的连接
  void _loadConnections() {
    // TODO: 从本地存储加载连接配置
    // 暂时添加一些示例连接
    connections.addAll([
      RedisConnection(
        id: '1',
        name: '本地Redis',
        host: '127.0.0.1',
        port: 6379,
        password: null,
        db: 0,
      ),
      RedisConnection(
        id: '2',
        name: '测试服务器',
        host: '192.168.1.100',
        port: 6379,
        password: 'password123',
        db: 0,
      ),
    ]);
  }

  // 添加连接
  void addConnection(RedisConnection connection) {
    connections.add(connection);
    // TODO: 保存到本地存储
  }

  // 更新连接
  void updateConnection(RedisConnection connection) {
    final index = connections.indexWhere((c) => c.id == connection.id);
    if (index != -1) {
      connections[index] = connection;
      // TODO: 保存到本地存储
    }
  }

  // 删除连接
  void deleteConnection(String connectionId) {
    connections.removeWhere((c) => c.id == connectionId);
    // TODO: 保存到本地存储
  }

  // 连接Redis
  Future<void> connect(RedisConnection connection) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final success = await _redisService.connect(connection);
      if (success) {
        currentConnection.value = connection;
        isConnected.value = true;
        currentDb.value = connection.db;

        // 更新连接的最后连接时间
        final index = connections.indexWhere((c) => c.id == connection.id);
        if (index != -1) {
          connections[index] = connection.copyWith(
            lastConnected: DateTime.now(),
          );
        }

        // debugPrint('连接成功: 已成功连接到 ${connection.name}');

        // 加载键列表
        await loadKeys();
      }
    } catch (e) {
      errorMessage.value = e.toString();
      // debugPrint('连接失败: 无法连接到Redis: ${e.toString()}');
    } finally {
      isLoading.value = false;
    }
  }

  // 断开连接
  Future<void> disconnect() async {
    try {
      isLoading.value = true;
      await _redisService.disconnect();
      currentConnection.value = null;
      isConnected.value = false;
      keys.clear();
      // debugPrint('已断开: Redis连接已断开');
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  // 切换数据库
  Future<void> switchDatabase(int db) async {
    if (!isConnected.value) return;

    try {
      isLoading.value = true;
      final success = await _redisService.selectDatabase(db);
      if (success) {
        currentDb.value = db;
        await loadKeys();
      }
    } catch (e) {
      errorMessage.value = e.toString();
      // debugPrint('切换数据库失败: 无法切换到数据库 $db: ${e.toString()}');
    } finally {
      isLoading.value = false;
    }
  }

  // 测试连接
  Future<bool> testConnection(RedisConnection connection) async {
    try {
      isLoading.value = true;
      final success = await _redisService.testConnection(connection);
      return success;
    } catch (e) {
      errorMessage.value = e.toString();
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // 获取键列表
  Future<void> loadKeys({String pattern = '*', int count = 100}) async {
    if (!isConnected.value) {
      errorMessage.value = 'Redis未连接';
      return;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';

      final keys = await _redisService.getKeys(pattern: pattern, count: count);
      this.keys.assignAll(keys);
    } catch (e) {
      errorMessage.value = e.toString();
      // debugPrint('加载失败: 无法加载键列表: ${e.toString()}');
    } finally {
      isLoading.value = false;
    }
  }

  // 获取键值
  Future<RedisValue?> getKeyValue(String key) async {
    if (!isConnected.value) return null;

    try {
      return await _redisService.getKeyValue(key);
    } catch (e) {
      errorMessage.value = e.toString();
      return null;
    }
  }

  // 获取键的TTL
  Future<int?> getKeyTTL(String key) async {
    if (!isConnected.value) return null;

    try {
      return await _redisService.getKeyTTL(key);
    } catch (e) {
      errorMessage.value = e.toString();
      return null;
    }
  }

  // 设置键值
  Future<bool> setKeyValue(String key, String value, {int? ttl}) async {
    if (!isConnected.value) return false;

    try {
      final success = await _redisService.setKeyValue(key, value, ttl: ttl);
      if (success) {
        await loadKeys(); // 重新加载键列表
      }
      return success;
    } catch (e) {
      errorMessage.value = e.toString();
      return false;
    }
  }

  // 删除键
  Future<bool> deleteKey(String key) async {
    if (!isConnected.value) return false;

    try {
      final success = await _redisService.deleteKey(key);
      if (success) {
        keys.removeWhere((k) => k.key == key);
        // 使用 InfoBar 替代 snackbar
        if (Get.context != null) {
          try {
            displayInfoBar(
              Get.context!,
              builder: (context, close) {
                return InfoBar(
                  title: Text('delete_success'.tr),
                  content: Text('键 $key 已删除'),
                  severity: InfoBarSeverity.success,
                  action: IconButton(
                    icon: const Icon(FluentIcons.clear),
                    onPressed: close,
                  ),
                );
              },
            );
          } catch (e) {
            // 如果InfoBar显示失败，忽略错误
            print('InfoBar显示失败: $e');
          }
        }
      }
      return success;
    } catch (e) {
      errorMessage.value = e.toString();
      // 使用 InfoBar 替代 snackbar
      if (Get.context != null) {
        try {
          displayInfoBar(
            Get.context!,
            builder: (context, close) {
              return InfoBar(
                title: Text('delete_failed'.tr),
                content: Text('无法删除键: ${e.toString()}'),
                severity: InfoBarSeverity.error,
                action: IconButton(
                  icon: const Icon(FluentIcons.clear),
                  onPressed: close,
                ),
              );
            },
          );
        } catch (e) {
          // 如果InfoBar显示失败，忽略错误
          print('InfoBar显示失败: $e');
        }
      }
      return false;
    }
  }

  // 设置键的TTL
  Future<bool> setKeyTTL(String key, int seconds) async {
    if (!isConnected.value) return false;

    try {
      final success = await _redisService.setKeyTTL(key, seconds);
      if (success) {
        // 使用 InfoBar 替代 snackbar
        if (Get.context != null) {
          try {
            displayInfoBar(
              Get.context!,
              builder: (context, close) {
                return InfoBar(
                  title: const Text('设置成功'),
                  content: Text('键 $key 的TTL已设置为 $seconds 秒'),
                  severity: InfoBarSeverity.success,
                  action: IconButton(
                    icon: const Icon(FluentIcons.clear),
                    onPressed: close,
                  ),
                );
              },
            );
          } catch (e) {
            // 如果InfoBar显示失败，忽略错误
            print('InfoBar显示失败: $e');
          }
        }
        await loadKeys(); // 重新加载键列表以更新TTL显示
      }
      return success;
    } catch (e) {
      errorMessage.value = e.toString();
      return false;
    }
  }

  // 重命名键
  Future<bool> renameKey(String oldKey, String newKey) async {
    if (!isConnected.value) return false;

    try {
      final success = await _redisService.renameKey(oldKey, newKey);
      if (success) {
        await loadKeys(); // 重新加载键列表
      }
      return success;
    } catch (e) {
      errorMessage.value = e.toString();
      return false;
    }
  }

  // 执行Redis命令
  Future<String?> executeCommand(String command) async {
    if (!isConnected.value) return null;

    try {
      return await _redisService.executeCommand(command);
    } catch (e) {
      errorMessage.value = e.toString();
      return null;
    }
  }

  // 获取Redis信息
  Future<Map<String, dynamic>?> getRedisInfo() async {
    if (!isConnected.value) return null;

    try {
      return await _redisService.getRedisInfo();
    } catch (e) {
      errorMessage.value = e.toString();
      return null;
    }
  }

  // 清除错误信息
  void clearError() {
    errorMessage.value = '';
  }
}
