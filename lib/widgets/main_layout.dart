import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../pages/connections_page.dart';
import '../pages/console_page.dart';
import '../pages/monitor_page.dart';
import '../pages/settings_page.dart';
import '../core/providers/providers.dart';

class MainLayout extends ConsumerWidget {
  const MainLayout({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const MainPage();
  }
}

class MainPage extends ConsumerStatefulWidget {
  const MainPage({super.key});

  @override
  ConsumerState<MainPage> createState() => _MainPageState();
}

class _MainPageState extends ConsumerState<MainPage> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final themeState = ref.watch(themeProvider);
    
    return FluentTheme(
      data: themeState.isDarkMode ? FluentThemeData.dark() : FluentThemeData.light(),
      child: NavigationView(
        pane: NavigationPane(
          selected: _currentIndex,
          onChanged: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          items: [
            PaneItem(
              icon: const Icon(FluentIcons.database),
              title: const Text('Connections'),
              body: const ConnectionsPage(),
            ),
            PaneItem(
              icon: const Icon(FluentIcons.command_prompt),
              title: const Text('Console'),
              body: const ConsolePage(),
            ),
            PaneItem(
              icon: const Icon(FluentIcons.chart),
              title: const Text('Monitor'),
              body: const MonitorPage(),
            ),
          ],
          footerItems: [
            PaneItem(
              icon: const Icon(FluentIcons.settings),
              title: const Text('Settings'),
              body: const SettingsPage(),
            ),
          ],
        ),
      ),
    );
  }
}
