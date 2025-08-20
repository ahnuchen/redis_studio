import 'package:get/get.dart';
import '../core/services/redis_service.dart';
import '../features/connections/controllers/connection_controller.dart';

class AppConfig {
  static void init() {
    // 注册服务
    Get.put(RedisService(), permanent: true);
    
    // 注册控制器
    Get.put(ConnectionController(), permanent: true);
  }
}
