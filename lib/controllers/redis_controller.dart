import 'package:get/get.dart';
import '../services/redis_service.dart';

class RedisController extends GetxController {
  final RedisService _redisService = RedisService();
  
  // 响应式变量
  final Rx<RedisConnection?> _currentConnection = Rx<RedisConnection?>(null);
  final RxBool _isConnected = false.obs;
  final RxBool _isLoading = false.obs;
  final RxList<String> _keys = <String>[].obs;
  final RxString _errorMessage = ''.obs;

  // Getters
  RedisConnection? get currentConnection => _currentConnection.value;
  bool get isConnected => _isConnected.value;
  bool get isLoading => _isLoading.value;
  List<String> get keys => _keys;
  String get errorMessage => _errorMessage.value;
  RedisService get redisService => _redisService;

  @override
  void onInit() {
    super.onInit();
    // 监听连接状态变化
    _redisService.connectionStatusStream.listen((connected) {
      _isConnected.value = connected;
      if (!connected) {
        _currentConnection.value = null;
        _keys.clear();
      }
    });
  }

  @override
  void onClose() {
    _redisService.dispose();
    super.onClose();
  }

  // 连接Redis
  Future<void> connect(RedisConnection connection) async {
    try {
      _isLoading.value = true;
      _errorMessage.value = '';
      
      final success = await _redisService.connect(connection);
      if (success) {
        _currentConnection.value = connection;
        _isConnected.value = true;
        Get.snackbar(
          '连接成功',
          '已成功连接到 ${connection.name}',
          snackPosition: SnackPosition.TOP,
        );
      }
    } catch (e) {
      _errorMessage.value = e.toString();
      Get.snackbar(
        '连接失败',
        '无法连接到Redis: ${e.toString()}',
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      _isLoading.value = false;
    }
  }

  // 断开连接
  Future<void> disconnect() async {
    try {
      _isLoading.value = true;
      await _redisService.disconnect();
      _currentConnection.value = null;
      _isConnected.value = false;
      _keys.clear();
      Get.snackbar(
        '已断开',
        'Redis连接已断开',
        snackPosition: SnackPosition.TOP,
      );
    } catch (e) {
      _errorMessage.value = e.toString();
    } finally {
      _isLoading.value = false;
    }
  }

  // 测试连接
  Future<bool> testConnection(RedisConnection connection) async {
    try {
      _isLoading.value = true;
      final success = await _redisService.testConnection(connection);
      return success;
    } catch (e) {
      _errorMessage.value = e.toString();
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  // 获取键列表
  Future<void> loadKeys({String pattern = '*', int count = 100}) async {
    if (!_isConnected.value) {
      _errorMessage.value = 'Redis未连接';
      return;
    }

    try {
      _isLoading.value = true;
      _errorMessage.value = '';
      
      final keys = await _redisService.getKeys(pattern: pattern, count: count);
      _keys.assignAll(keys);
    } catch (e) {
      _errorMessage.value = e.toString();
      Get.snackbar(
        '加载失败',
        '无法加载键列表: ${e.toString()}',
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      _isLoading.value = false;
    }
  }

  // 获取键类型
  Future<String?> getKeyType(String key) async {
    if (!_isConnected.value) {
      _errorMessage.value = 'Redis未连接';
      return null;
    }

    try {
      return await _redisService.getKeyType(key);
    } catch (e) {
      _errorMessage.value = e.toString();
      return null;
    }
  }

  // 获取键的TTL
  Future<int?> getKeyTTL(String key) async {
    if (!_isConnected.value) {
      _errorMessage.value = 'Redis未连接';
      return null;
    }

    try {
      return await _redisService.getKeyTTL(key);
    } catch (e) {
      _errorMessage.value = e.toString();
      return null;
    }
  }

  // 删除键
  Future<bool> deleteKey(String key) async {
    if (!_isConnected.value) {
      _errorMessage.value = 'Redis未连接';
      return false;
    }

    try {
      final success = await _redisService.deleteKey(key);
      if (success) {
        _keys.remove(key);
        Get.snackbar(
          '删除成功',
          '键 $key 已删除',
          snackPosition: SnackPosition.TOP,
        );
      }
      return success;
    } catch (e) {
      _errorMessage.value = e.toString();
      Get.snackbar(
        '删除失败',
        '无法删除键: ${e.toString()}',
        snackPosition: SnackPosition.TOP,
      );
      return false;
    }
  }

  // 设置键过期时间
  Future<bool> setKeyTTL(String key, int seconds) async {
    if (!_isConnected.value) {
      _errorMessage.value = 'Redis未连接';
      return false;
    }

    try {
      final success = await _redisService.setKeyTTL(key, seconds);
      if (success) {
        Get.snackbar(
          '设置成功',
          '键 $key 的TTL已设置为 $seconds 秒',
          snackPosition: SnackPosition.TOP,
        );
      }
      return success;
    } catch (e) {
      _errorMessage.value = e.toString();
      Get.snackbar(
        '设置失败',
        '无法设置TTL: ${e.toString()}',
        snackPosition: SnackPosition.TOP,
      );
      return false;
    }
  }

  // 获取Redis信息
  Future<Map<String, String>?> getInfo() async {
    if (!_isConnected.value) {
      _errorMessage.value = 'Redis未连接';
      return null;
    }

    try {
      return await _redisService.getInfo();
    } catch (e) {
      _errorMessage.value = e.toString();
      return null;
    }
  }

  // 清除错误信息
  void clearError() {
    _errorMessage.value = '';
  }
}
