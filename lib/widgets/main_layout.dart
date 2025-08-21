import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/split_view.dart';
import '../widgets/key_tree_view.dart';
import '../widgets/console_view.dart';
import '../widgets/monitoring_view.dart';
import '../widgets/tab_bar.dart';
import '../pages/connections_page.dart';
import '../pages/settings_page.dart';
import '../core/providers/providers.dart';
import '../models/redis_key.dart';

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
    final connectionState = ref.watch(redisConnectionProvider);
    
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
              title: const Text('Redis Manager'),
              body: _buildRedisManager(),
            ),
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

  Widget _buildRedisManager() {
    final connectionState = ref.watch(redisConnectionProvider);
    
    if (!connectionState.isConnected) {
      return const ConnectionsPage();
    }

    return Column(
      children: [
        const TabBar(),
        Expanded(
          child: SplitView(
            left: _buildLeftPanel(),
            right: _buildRightPanel(),
            initialRatio: 0.25,
            minLeftWidth: 200,
            minRightWidth: 300,
          ),
        ),
      ],
    );
  }

  Widget _buildLeftPanel() {
    return const KeyTreeView();
  }

  Widget _buildRightPanel() {
    final connectionState = ref.watch(redisConnectionProvider);
    
    switch (connectionState.selectedTab) {
      case 'console':
        return const ConsoleView();
      case 'monitor':
        return const MonitoringView();
      default:
        final selectedKey = connectionState.selectedKey;
        if (selectedKey != null) {
          return _buildKeyValueEditor(selectedKey);
        }
        return const Center(child: Text('Select a key to view its value'));
    }
  }

  Widget _buildKeyValueEditor(RedisKey key) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            key.key,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Text(
            'Type: ${key.type.toUpperCase()}',
            style: const TextStyle(fontSize: 14),
          ),
          const SizedBox(height: 8),
          Text(
            'TTL: ${key.ttl}',
            style: const TextStyle(fontSize: 14),
          ),
          const SizedBox(height: 16),
          const Text(
            'Key value editor will be implemented here',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
