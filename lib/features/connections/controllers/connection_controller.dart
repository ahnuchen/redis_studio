import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import '../../../core/models/connection.dart';
import '../../../core/services/redis_service.dart';

class ConnectionController extends GetxController {
  final RedisService _redisService = Get.find<RedisService>();
  final RxList<RedisConnection> _connections = <RedisConnection>[].obs;
  final Rx<RedisConnection?> _selectedConnection = Rx<RedisConnection?>(null);
  final RxBool _isLoading = false.obs;

  List<RedisConnection> get connections => _connections;
  RedisConnection? get selectedConnection => _selectedConnection.value;
  bool get isLoading => _isLoading.value;

  @override
  void onInit() {
    super.onInit();
    _loadConnections();
  }

  void _loadConnections() {
    // TODO: 从本地存储加载连接
    _connections.addAll([
      RedisConnection(
        id: const Uuid().v4(),
        name: '本地Redis',
        host: 'localhost',
        port: 6379,
      ),
      RedisConnection(
        id: const Uuid().v4(),
        name: '测试服务器',
        host: '192.168.1.100',
        port: 6379,
        password: 'password123',
      ),
    ]);
  }

  Future<void> addConnection(RedisConnection connection) async {
    _isLoading.value = true;
    try {
      final newConnection = connection.copyWith(
        id: const Uuid().v4(),
      );
      _connections.add(newConnection);
      // TODO: 保存到本地存储
      Get.back(); // 关闭对话框
      Get.snackbar('成功', '连接已添加');
    } catch (e) {
      Get.snackbar('错误', '添加连接失败: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> updateConnection(RedisConnection connection) async {
    _isLoading.value = true;
    try {
      final index = _connections.indexWhere((c) => c.id == connection.id);
      if (index != -1) {
        _connections[index] = connection;
        // TODO: 保存到本地存储
        Get.back(); // 关闭对话框
        Get.snackbar('成功', '连接已更新');
      }
    } catch (e) {
      Get.snackbar('错误', '更新连接失败: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> deleteConnection(String connectionId) async {
    try {
      _connections.removeWhere((c) => c.id == connectionId);
      if (_selectedConnection.value?.id == connectionId) {
        _selectedConnection.value = null;
      }
      // TODO: 保存到本地存储
      Get.snackbar('成功', '连接已删除');
    } catch (e) {
      Get.snackbar('错误', '删除连接失败: $e');
    }
  }

  Future<void> connectTo(RedisConnection connection) async {
    _isLoading.value = true;
    try {
      final success = await _redisService.connect(connection);
      if (success) {
        _selectedConnection.value = connection;
        Get.snackbar('成功', '已连接到 ${connection.name}');
      } else {
        Get.snackbar('错误', '连接失败');
      }
    } catch (e) {
      Get.snackbar('错误', '连接失败: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> disconnect() async {
    try {
      await _redisService.disconnect();
      _selectedConnection.value = null;
      Get.snackbar('成功', '已断开连接');
    } catch (e) {
      Get.snackbar('错误', '断开连接失败: $e');
    }
  }

  void selectConnection(RedisConnection? connection) {
    _selectedConnection.value = connection;
  }

  bool isConnected(RedisConnection connection) {
    return _selectedConnection.value?.id == connection.id && 
           _redisService.isConnected;
  }
}
