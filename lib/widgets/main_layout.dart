import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/split_view.dart';
import '../widgets/key_tree_view.dart';
import '../widgets/console_view.dart';
import '../widgets/monitoring_view.dart';
import '../widgets/slow_log_view.dart';
import '../widgets/memory_analysis_view.dart';
import '../widgets/ttl_manager_view.dart';
import '../widgets/import_export_view.dart';
import '../widgets/batch_operation_view.dart';
import '../widgets/cli_console_view.dart';
import '../features/formatter/custom_formatter_page.dart';
import '../widgets/key_value_editor.dart';
import '../widgets/database_selector.dart';
import '../widgets/key_filter_view.dart';
import '../widgets/tab_bar.dart';
import '../pages/connections_page.dart';
import '../pages/settings_page.dart';
import '../core/providers/providers.dart';
import '../core/localization/app_localizations.dart';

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
              title: Text(AppLocalizations.of(context)!.redisManager),
              body: _buildRedisManager(),
            ),
            PaneItem(
              icon: const Icon(FluentIcons.settings),
              title: Text(AppLocalizations.of(context)!.settings),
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
    return Column(
      children: [
        const DatabaseSelector(),
        const KeyFilterView(),
        const KeyTreeView(),
      ],
    );
  }

  Widget _buildRightPanel() {
    final connectionState = ref.watch(redisConnectionProvider);
    
    switch (connectionState.selectedTab) {
      case 'console':
        return const ConsoleView();
      case 'monitor':
        return const MonitoringView();
      case 'slowlog':
        return const SlowLogView();
      case 'memory':
        return const MemoryAnalysisView();
      case 'ttl':
        return const TTLManagerView();
      case 'importexport':
        return const ImportExportView();
      case 'batchops':
        return const BatchOperationView();
      case 'cli':
        return const CLIConsoleView();
      default:
        final selectedKey = connectionState.selectedKey;
        if (selectedKey != null) {
          return KeyValueEditor(redisKey: selectedKey);
        }
        return Center(child: Text(AppLocalizations.of(context)!.selectKeyToViewValue));
    }
  }
}
