import 'package:fluent_ui/fluent_ui.dart';
import 'package:get/get.dart';
import '../routes/app_routes.dart';
import '../pages/connections_page.dart';
import '../pages/console_page.dart';
import '../pages/monitor_page.dart';
import '../pages/settings_page.dart';
import '../controllers/theme_controller.dart';

class NavigationController extends GetxController {
  var currentRoute = AppRoutes.connections.obs;

  void navigateTo(String route) {
    currentRoute.value = route;
  }
}

class MainLayout extends StatelessWidget {
  const MainLayout({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(NavigationController());
    return const MainPage();
  }
}

class MainPage extends StatelessWidget {
  const MainPage({super.key});

  @override
  Widget build(BuildContext context) {
    final navigationController = Get.find<NavigationController>();
    final themeController = Get.find<ThemeController>();

    return FluentTheme(
      data: themeController.getCurrentTheme(),
      child: NavigationView(
      pane: NavigationPane(
        selected: _getSelectedIndex(navigationController.currentRoute.value),
        onChanged: (index) {
          final routes = [
            AppRoutes.connections,
            AppRoutes.console,
            AppRoutes.monitor,
            AppRoutes.settings,
          ];
          if (index < routes.length) {
            navigationController.navigateTo(routes[index]);
          }
        },
        items: [
          PaneItem(
            icon: const Icon(FluentIcons.database),
            title: Text('connections'.tr),
            body: _buildContent(AppRoutes.connections),
          ),
          PaneItem(
            icon: const Icon(FluentIcons.command_prompt),
            title: Text('console'.tr),
            body: _buildContent(AppRoutes.console),
          ),
          PaneItem(
            icon: const Icon(FluentIcons.chart),
            title: Text('monitor'.tr),
            body: _buildContent(AppRoutes.monitor),
          ),
        ],
        footerItems: [
          PaneItem(
            icon: const Icon(FluentIcons.settings),
            title: Text('settings'.tr),
            body: _buildContent(AppRoutes.settings),
          ),
        ],
      ),
      ),
    );
  }

  int _getSelectedIndex(String route) {
    switch (route) {
      case AppRoutes.connections:
        return 0;
      case AppRoutes.console:
        return 1;
      case AppRoutes.monitor:
        return 2;
      case AppRoutes.settings:
        return 3;
      default:
        return 0;
    }
  }

  Widget _buildContent(String route) {
    switch (route) {
      case AppRoutes.connections:
        return const ConnectionsPage();
      case AppRoutes.console:
        return const ConsolePage();
      case AppRoutes.monitor:
        return const MonitorPage();
      case AppRoutes.settings:
        return const SettingsPage();
      default:
        return const ConnectionsPage();
    }
  }
}
