import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/providers.dart';
import '../../models/redis_key.dart';

class TabBar extends ConsumerStatefulWidget {
  const TabBar({super.key});

  @override
  ConsumerState<TabBar> createState() => _TabBarState();
}

class _TabBarState extends ConsumerState<TabBar> {
  @override
  Widget build(BuildContext context) {
    final tabState = ref.watch(redisConnectionProvider);
    
    return Container(
      height: 32,
      decoration: BoxDecoration(
        color: Colors.grey[20],
        border: Border(bottom: BorderSide(color: Colors.grey[30]!)),
      ),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _buildTab('Console', true, () => ref.read(redisConnectionProvider.notifier).selectTab('console'), () {}, tabState.selectedTab == 'console'),
          _buildTab('Monitor', true, () => ref.read(redisConnectionProvider.notifier).selectTab('monitor'), () {}, tabState.selectedTab == 'monitor'),
          _buildTab('Slow Log', true, () => ref.read(redisConnectionProvider.notifier).selectTab('slowlog'), () {}, tabState.selectedTab == 'slowlog'),
          _buildTab('Memory', true, () => ref.read(redisConnectionProvider.notifier).selectTab('memory'), () {}, tabState.selectedTab == 'memory'),
          _buildTab('TTL', true, () => ref.read(redisConnectionProvider.notifier).selectTab('ttl'), () {}, tabState.selectedTab == 'ttl'),
          _buildTab('Import/Export', true, () => ref.read(redisConnectionProvider.notifier).selectTab('importexport'), () {}, tabState.selectedTab == 'importexport'),
          _buildTab('Batch Ops', true, () => ref.read(redisConnectionProvider.notifier).selectTab('batchops'), () {}, tabState.selectedTab == 'batchops'),
          _buildTab('CLI', true, () => ref.read(redisConnectionProvider.notifier).selectTab('cli'), () {}, tabState.selectedTab == 'cli'),
          ...tabState.openTabs.map((key) => _buildTab(
            key.key,
            false,
            () => ref.read(redisConnectionProvider.notifier).selectKey(key),
            () => ref.read(redisConnectionProvider.notifier).closeTab(key.key),
            tabState.selectedKey?.key == key.key,
          )),
        ],
      ),
    );
  }

  Widget _buildTab(
    String title,
    bool isConsole,
    VoidCallback onTap,
    VoidCallback onClose,
    bool isSelected,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue : Colors.transparent,
          borderRadius: BorderRadius.circular(2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: isSelected ? Colors.white : Colors.white,
              ),
            ),
            if (!isConsole) ...[
              const SizedBox(width: 8),
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: onClose,
                  child: Icon(
                    FluentIcons.chrome_close,
                    size: 12,
                    color: isSelected ? Colors.white : Colors.grey[60],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}