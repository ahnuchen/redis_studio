import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import '../../../core/models/redis_connection.dart';
import '../../../core/services/redis_service.dart';
import '../../../core/services/storage_service.dart';

class ConnectionController extends GetxController {
  final RedisService _redisService = Get.find<RedisService>();
  final StorageService _storageService = Get.find<StorageService>();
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

  Future<void> _loadConnections() async {
    final connections = await _storageService.loadConnections();
    _connections.assignAll(connections);
  }

  Future<void> addConnection(RedisConnection connection) async {
    _isLoading.value = true;
    try {
      final newConnection = connection.copyWith(
        id: const Uuid().v4(),
      );
      _connections.add(newConnection);
      await _storageService.saveConnections(_connections);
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
        await _storageService.saveConnections(_connections);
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
      await _storageService.saveConnections(_connections);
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
