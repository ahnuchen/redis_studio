import 'package:flutter/material.dart' hide IconButton, ListTile, Card, showDialog, PopupMenuButton, PopupMenuItem, Colors;
import 'package:fluent_ui/fluent_ui.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../controllers/redis_controller.dart';
import '../controllers/theme_controller.dart';
import '../controllers/language_controller.dart';
import 'split_view_layout.dart';
import 'keys_page.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _selectedTabIndex = 0;
  final List<Widget> _tabs = [];
  final List<String> _tabNames = [];

  @override
  void initState() {
    super.initState();
    // Initialize with default tabs
    _addTab('Keys', const KeysPage());
    _addTab('Monitor', const MonitorPanel());
  }

  void _addTab(String name, Widget content) {
    setState(() {
      _tabs.add(content);
      _tabNames.add(name);
    });
  }

  void _closeTab(int index) {
    setState(() {
      if (index > 0) { // Don't close the first two tabs
        _tabs.removeAt(index);
        _tabNames.removeAt(index);
        if (_selectedTabIndex >= _tabs.length) {
          _selectedTabIndex = _tabs.length - 1;
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldPage(
      header: PageHeader(
        title: const Text('Redis Studio'),
        commandBar: CommandBar(
          primaryItems: [
            CommandBarButton(
              icon: GetBuilder<ThemeController>(
                builder: (themeController) => Icon(
                  themeController.currentTheme == ThemeMode.light
                      ? FluentIcons.contrast
                      : FluentIcons.brightness,
                ),
              ),
              onPressed: () {
                final themeController = Get.find<ThemeController>();
                themeController.toggleTheme();
              },
            ),
            CommandBarButton(
              icon: const Icon(FluentIcons.globe),
              onPressed: () {
                final languageController = Get.find<LanguageController>();
                languageController.toggleLanguage();
              },
            ),
          ],
        ),
      ),
      content: SplitViewLayout(
        leftPanel: const LeftPanel(),
        rightPanel: RightPanel(
          selectedIndex: _selectedTabIndex,
          onTabChanged: (index) => setState(() => _selectedTabIndex = index),
          tabs: _tabs,
          tabNames: _tabNames,
          onCloseTab: _closeTab,
        ),
      ),
    );
  }
}

class LeftPanel extends StatelessWidget {
  const LeftPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: FluentTheme.of(context).cardColor,
        border: Border(
          right: BorderSide(
            color: Colors.grey,
            width: 1.w,
          ),
        ),
      ),
      child: Column(
        children: [
          // Connection List
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: Colors.grey,
                  width: 1.w,
                ),
              ),
            ),
            child: Row(
              children: [
                Text(
                  'Connections',
                  style: FluentTheme.of(context).typography.bodyLarge,
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(FluentIcons.add),
                  onPressed: () {
                    // Show new connection dialog
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: GetBuilder<RedisController>(
              builder: (controller) => ListView.builder(
                padding: EdgeInsets.all(8.w),
                itemCount: controller.connections.length,
                itemBuilder: (context, index) {
                  final connection = controller.connections[index];
                  return _buildConnectionItem(context, connection, controller);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectionItem(BuildContext context, dynamic connection, RedisController controller) {
    final isCurrent = controller.currentConnection == connection;
    final isConnected = isCurrent && controller.isConnected;

    return Expander(
      header: Row(
        children: [
          Icon(
            FluentIcons.circle_fill,
            color: isConnected ? Colors.green : Colors.red,
            size: 12.w,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              connection.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Text(
            '${connection.host}:${connection.port}',
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(FluentIcons.more),
            onPressed: () {
              // Show context menu with fluent_ui components
            },
          ),
        ],
      ),
      content: isCurrent && isConnected
          ? Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text('Database: '),
                      ComboBox<int>(
                        value: controller.currentDb,
                        items: List.generate(
                          16,
                          (index) => ComboBoxItem<int>(
                            value: index,
                            child: Text('DB$index'),
                          ),
                        ),
                        onChanged: (value) {
                          if (value != null) {
                            controller.switchDatabase(value);
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text('Keys will appear here when connected...'),
                ],
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}

class RightPanel extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onTabChanged;
  final List<Widget> tabs;
  final List<String> tabNames;
  final Function(int) onCloseTab;

  const RightPanel({
    super.key,
    required this.selectedIndex,
    required this.onTabChanged,
    required this.tabs,
    required this.tabNames,
    required this.onCloseTab,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Tab bar
        Container(
          height: 40.h,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: Colors.grey,
                width: 1.w,
              ),
            ),
          ),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: tabs.length,
            itemBuilder: (context, index) {
              return _buildTab(context, index);
            },
          ),
        ),
        // Tab content
        Expanded(
          child: IndexedStack(
            index: selectedIndex,
            children: tabs,
          ),
        ),
      ],
    );
  }

  Widget _buildTab(BuildContext context, int index) {
    final isSelected = index == selectedIndex;
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
      decoration: BoxDecoration(
        border: Border.all(
          color: isSelected 
              ? FluentTheme.of(context).accentColor
              : Colors.grey,
          width: 1.w,
        ),
        borderRadius: BorderRadius.circular(4.w),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextButton(
            onPressed: () => onTabChanged(index),
            child: Text(tabNames[index]),
          ),
          if (index > 1) // Allow closing tabs after the first two
            IconButton(
              icon: const Icon(FluentIcons.chrome_close, size: 12),
              onPressed: () => onCloseTab(index),
            ),
        ],
      ),
    );
  }
}

class ConnectionsPanel extends StatelessWidget {
  const ConnectionsPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Connections Panel'));
  }
}

class MonitorPanel extends StatelessWidget {
  const MonitorPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Monitor Panel'));
  }
}