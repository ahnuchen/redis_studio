import 'package:get/get.dart';
import 'package:fluent_ui/fluent_ui.dart';
import '../pages/connections_page.dart';
import '../pages/console_page.dart';
import '../pages/monitor_page.dart';
import '../pages/settings_page.dart';
import '../pages/keys_page.dart';
import '../controllers/theme_controller.dart';
import 'app_routes.dart';

class AppPages {
  static final routes = [
    GetPage(
      name: AppRoutes.connections,
      page: () => _wrapWithFluent(const ConnectionsPage()),
    ),
    GetPage(
      name: AppRoutes.console,
      page: () => _wrapWithFluent(const ConsolePage()),
    ),
    GetPage(
      name: AppRoutes.monitor,
      page: () => _wrapWithFluent(const MonitorPage()),
    ),
    GetPage(
      name: AppRoutes.settings,
      page: () => _wrapWithFluent(const SettingsPage()),
    ),
    GetPage(
      name: AppRoutes.keys,
      page: () => _wrapWithFluent(const KeysPage()),
    ),
  ];

  static Widget _wrapWithFluent(Widget child) {
    final theme = Get.find<ThemeController>().getCurrentTheme();
    return FluentTheme(data: theme, child: child);
  }
}
