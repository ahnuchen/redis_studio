import 'package:fluent_ui/fluent_ui.dart';
import 'package:get/get.dart';
import '../controllers/redis_controller.dart';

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
        title: Text('keys'.tr),
        commandBar: CommandBar(
          primaryItems: [
            CommandBarButton(
              onPressed: redisController.isConnected
                  ? () => redisController.loadKeys(pattern: _searchPattern)
                  : null,
              icon: const Icon(FluentIcons.refresh),
              label: Text('refresh'.tr),
            ),
            CommandBarButton(
              onPressed: () => _showNewKeyDialog(context),
              icon: const Icon(FluentIcons.add),
              label: Text('newKey'.tr),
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
      if (redisController.currentConnection == null) {
        return Center(child: Text('pleaseConnectFirst'.tr));
      }

      if (!redisController.isConnected) {
        return Center(child: Text('redisDisconnected'.tr));
      }

      if (redisController.isLoading) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const ProgressRing(),
              const SizedBox(height: 16),
              Text('loading'.tr),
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
                  text: Text('listView'.tr),
                  body: _buildListView(redisController),
                ),
                Tab(
                  text: Text('treeView'.tr),
                  body: _buildTreeView(redisController),
                ),
                Tab(
                  text: Text('tableView'.tr),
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
              content: Text('autoRefresh'.tr),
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
            Text('autoRefresh'.tr),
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
      return Center(child: Text('noKeys'.tr));
    }

    return ListView.builder(
      itemCount: redisController.keys.length,
      itemBuilder: (context, index) {
        final key = redisController.keys[index];
        return ListTile(
          leading: Icon(_getKeyTypeIcon(key)),
          title: Text(key),
          subtitle: FutureBuilder<String?>(
            future: redisController.getKeyType(key),
            builder: (context, snapshot) {
              return Text(snapshot.data ?? 'unknown'.tr);
            },
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FutureBuilder<int?>(
                future: redisController.getKeyTTL(key),
                builder: (context, snapshot) {
                  final ttl = snapshot.data ?? -1;
                  return Text(_formatTTL(ttl));
                },
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(FluentIcons.delete),
                onPressed: () => _showDeleteDialog(context, key),
              ),
            ],
          ),
          // onTap: () => _openKeyDetail(context, key), // 暂时注释掉
        );
      },
    );
  }

  Widget _buildTreeView(RedisController redisController) {
    if (redisController.keys.isEmpty) {
      return Center(child: Text('noKeys'.tr));
    }

    // 按前缀分组
    final Map<String, List<String>> groups = {};
    for (final key in redisController.keys) {
      final parts = key.split(':');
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
                leading: Icon(_getKeyTypeIcon(key)),
                title: Text(key),
                trailing: IconButton(
                  icon: const Icon(FluentIcons.delete),
                  onPressed: () => _showDeleteDialog(context, key),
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
      return Center(child: Text('noKeys'.tr));
    }

    return ListView.builder(
      itemCount: redisController.keys.length,
      itemBuilder: (context, index) {
        final key = redisController.keys[index];
        return Card(
          child: ListTile(
            leading: Icon(_getKeyTypeIcon(key)),
            title: Text(key),
            subtitle: FutureBuilder<String?>(
              future: redisController.getKeyType(key),
              builder: (context, snapshot) {
                return Text(snapshot.data ?? 'unknown'.tr);
              },
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                FutureBuilder<int?>(
                  future: redisController.getKeyTTL(key),
                  builder: (context, snapshot) {
                    final ttl = snapshot.data ?? -1;
                    return Text(_formatTTL(ttl));
                  },
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(FluentIcons.edit),
                  onPressed: () => _openKeyDetail(context, key),
                ),
                IconButton(
                  icon: const Icon(FluentIcons.delete),
                  onPressed: () => _showDeleteDialog(context, key),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  IconData _getKeyTypeIcon(String key) {
    // 根据键名或类型返回图标
    if (key.contains('hash') || key.contains('h:')) return FluentIcons.table;
    if (key.contains('list') || key.contains('l:')) return FluentIcons.list;
    if (key.contains('set') || key.contains('s:')) return FluentIcons.link;
    if (key.contains('zset') || key.contains('z:')) return FluentIcons.chart;
    if (key.contains('stream') || key.contains('x:')) return FluentIcons.flow;
    return FluentIcons.document;
  }

  String _formatTTL(int ttl) {
    if (ttl == -1) return '永不过期';
    if (ttl == -2) return '键不存在';
    if (ttl == 0) return '已过期';

    final days = ttl ~/ 86400;
    final hours = (ttl % 86400) ~/ 3600;
    final minutes = (ttl % 3600) ~/ 60;

    if (days > 0) return '${days}天${hours}小时';
    if (hours > 0) return '${hours}小时${minutes}分钟';
    return '${minutes}分钟';
  }

  void _showNewKeyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        title: Text('newKey'.tr),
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
            child: Text('cancel'.tr),
          ),
          FilledButton(
            onPressed: () {
              // TODO: 实现新建键
              Navigator.of(context).pop();
            },
            child: Text('create'.tr),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, String key) {
    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        title: Text('confirmDelete'.tr),
        content: Text('confirmDeleteKey'.trParams({'key': key})),
        actions: [
          Button(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('cancel'.tr),
          ),
          FilledButton(
            onPressed: () {
              final redisController = Get.find<RedisController>();
              redisController.deleteKey(key);
              Navigator.of(context).pop();
            },
            child: Text('deleteKey'.tr),
          ),
        ],
      ),
    );
  }

  void _openKeyDetail(BuildContext context, String key) {
    // TODO: 打开键值详情页面
    Get.snackbar('打开键值', '打开键值: $key');
  }
}
