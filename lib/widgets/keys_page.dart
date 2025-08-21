import 'package:fluent_ui/fluent_ui.dart';
import 'package:get/get.dart';
import '../controllers/redis_controller.dart';
import '../models/redis_key.dart';

class KeysPage extends StatefulWidget {
  const KeysPage({super.key});

  @override
  State<KeysPage> createState() => _KeysPageState();
}

class _KeysPageState extends State<KeysPage> {
  int _selectedTabIndex = 0;
  bool _autoRefresh = false;
  String _searchPattern = '*';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.text = _searchPattern;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final redisController = Get.find<RedisController>();

    return ScaffoldPage(
      header: PageHeader(
        title: const Text('keys'),
        commandBar: CommandBar(
          primaryItems: [
            CommandBarButton(
              onPressed: redisController.isConnected.value
                  ? () => redisController.loadKeys(pattern: _searchPattern)
                  : null,
              icon: const Icon(FluentIcons.refresh),
              label: const Text('refresh'),
            ),
            CommandBarButton(
              onPressed: () => _showNewKeyDialog(context),
              icon: const Icon(FluentIcons.add),
              label: const Text('add_new_key'),
            ),
          ],
        ),
      ),
      content: _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final redisController = Get.find<RedisController>();

    return Obx(() {
      if (redisController.currentConnection.value == null) {
        return const Center(child: Text('Please connect to Redis first'));
      }

      if (!redisController.isConnected.value) {
        return const Center(child: Text('Redis is disconnected'));
      }

      if (redisController.isLoading.value) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const ProgressRing(),
              const SizedBox(height: 16),
              const Text('Loading...'),
            ],
          ),
        );
      }

      return Column(
        children: [
          // 搜索和过滤栏
          _buildSearchBar(),

          // 自动刷新开关
          _buildAutoRefreshToggle(),

          const SizedBox(height: 16),

          // 标签页内容
          Expanded(
            child: TabView(
              currentIndex: _selectedTabIndex,
              onChanged: (index) => setState(() => _selectedTabIndex = index),
              tabs: [
                Tab(
                  text: const Text('List View'),
                  body: _buildListView(redisController),
                ),
                Tab(
                  text: const Text('Tree View'),
                  body: _buildTreeView(redisController),
                ),
                Tab(
                  text: const Text('Table View'),
                  body: _buildTableView(redisController),
                ),
              ],
            ),
          ),
        ],
      );
    });
  }

  Widget _buildSearchBar() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Expanded(
              child: TextFormBox(
                controller: _searchController,
                // header: 'searchPattern'.tr, // 暂时注释掉
                placeholder: '输入搜索模式，如: user:*',
                suffix: IconButton(
                  icon: const Icon(FluentIcons.search),
                  onPressed: () {
                    setState(() {
                      _searchPattern = _searchController.text;
                    });
                    final redisController = Get.find<RedisController>();
                    redisController.loadKeys(pattern: _searchPattern);
                  },
                ),
              ),
            ),
            const SizedBox(width: 16),
            ToggleSwitch(
              checked: _autoRefresh,
              onChanged: (value) => setState(() => _autoRefresh = value),
              content: const Text('Auto Refresh'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAutoRefreshToggle() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          children: [
            Icon(FluentIcons.timer, size: 16),
            const SizedBox(width: 8),
            const Text('Auto Refresh'),
            const Spacer(),
            ToggleSwitch(
              checked: _autoRefresh,
              onChanged: (value) => setState(() => _autoRefresh = value),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListView(RedisController redisController) {
    if (redisController.keys.isEmpty) {
      return const Center(child: Text('No keys found'));
    }

    return ListView.builder(
      itemCount: redisController.keys.length,
      itemBuilder: (context, index) {
        final key = redisController.keys[index];
        return ListTile(
          leading: Icon(_getKeyTypeIcon(key.type)),
          title: Text(key.key),
          subtitle: Text('${key.type} • ${key.ttlText}'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_formatTTL(key.ttl)),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(FluentIcons.delete),
                onPressed: () => _showDeleteDialog(context, key.key),
              ),
            ],
          ),
          // onTap: () => _openKeyDetail(context, key.key), // 暂时注释掉
        );
      },
    );
  }

  Widget _buildTreeView(RedisController redisController) {
    if (redisController.keys.isEmpty) {
      return const Center(child: Text('No keys found'));
    }

    // 按前缀分组
    final Map<String, List<RedisKey>> groups = <String, List<RedisKey>>{};
    for (final key in redisController.keys) {
      final parts = key.key.split(':');
      if (parts.length > 1) {
        final prefix = parts[0];
        groups.putIfAbsent(prefix, () => []).add(key);
      } else {
        groups.putIfAbsent('root', () => []).add(key);
      }
    }

    return ListView.builder(
      itemCount: groups.length,
      itemBuilder: (context, index) {
        final entry = groups.entries.elementAt(index);
        return Expander(
          header: Text('${entry.key} (${entry.value.length})'),
          content: ListView.builder(
            shrinkWrap: true,
            itemCount: entry.value.length,
            itemBuilder: (context, keyIndex) {
              final key = entry.value[keyIndex];
              return ListTile(
                leading: Icon(_getKeyTypeIcon(key.type)),
                title: Text(key.key),
                trailing: IconButton(
                  icon: const Icon(FluentIcons.delete),
                  onPressed: () => _showDeleteDialog(context, key.key),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildTableView(RedisController redisController) {
    if (redisController.keys.isEmpty) {
      return const Center(child: Text('No keys found'));
    }

    return ListView.builder(
      itemCount: redisController.keys.length,
      itemBuilder: (context, index) {
        final key = redisController.keys[index];
        return Card(
          child: ListTile(
            leading: Icon(_getKeyTypeIcon(key.type)),
            title: Text(key.key),
            subtitle: Text('${key.type} • ${key.ttlText}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                FutureBuilder<int?>(
                  future: redisController.getKeyTTL(key.key),
                  builder: (context, snapshot) {
                    final ttl = snapshot.data ?? -1;
                    return Text(_formatTTL(ttl));
                  },
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(FluentIcons.edit),
                  onPressed: () => _openKeyDetail(context, key.key),
                ),
                IconButton(
                  icon: const Icon(FluentIcons.delete),
                  onPressed: () => _showDeleteDialog(context, key.key),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  IconData _getKeyTypeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'string':
        return FluentIcons.document;
      case 'hash':
        return FluentIcons.table;
      case 'list':
        return FluentIcons.list;
      case 'set':
        return FluentIcons.list;
      case 'zset':
        return FluentIcons.sort;
      case 'stream':
        return FluentIcons.flow;
      default:
        return FluentIcons.document;
    }
  }

  String _formatTTL(int ttl) {
    if (ttl == -1) return '永不过期';
    if (ttl == -2) return '键不存在';
    if (ttl == 0) return '已过期';

    final days = ttl ~/ 86400;
    final hours = (ttl % 86400) ~/ 3600;
    final minutes = (ttl % 3600) ~/ 60;

    if (days > 0) return '$days天${hours}小时';
    if (hours > 0) return '$hours小时${minutes}分钟';
    return '$minutes分钟';
  }

  void _showNewKeyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        title: const Text('New Key'),
        content: const SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [Text('新建键值功能开发中...')],
          ),
        ),
        actions: [
          Button(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          FilledButton(
            onPressed: () {
              // TODO: 实现新建键
              Navigator.of(context).pop();
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, String key) {
    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        title: const Text('Confirm Delete'),
        content: Text('Delete key $key?'),
        actions: [
          Button(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          FilledButton(
            onPressed: () {
              final redisController = Get.find<RedisController>();
              redisController.deleteKey(key);
              Navigator.of(context).pop();
            },
            child: const Text('Delete Key'),
          ),
        ],
      ),
    );
  }

  void _openKeyDetail(BuildContext context, String key) {
    // TODO: 打开键值详情页面
    displayInfoBar(
      context,
      builder: (context, close) {
        return InfoBar(
          title: const Text('打开键值'),
          content: Text('打开键值: $key'),
          severity: InfoBarSeverity.info,
          action: IconButton(
            icon: const Icon(FluentIcons.clear),
            onPressed: close,
          ),
        );
      },
    );
  }
}
