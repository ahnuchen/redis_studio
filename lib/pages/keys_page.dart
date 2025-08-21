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
    // 加载键列表
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final redisController = Get.find<RedisController>();
      if (redisController.isConnected.value) {
        redisController.loadKeys(pattern: _searchPattern);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final redisController = Get.find<RedisController>();

    return Column(
      children: [
        // 页面头部
        Container(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(FluentIcons.back),
                onPressed: () => Get.back(),
              ),
              const SizedBox(width: 8),
              const Icon(FluentIcons.database_view, size: 24),
              const SizedBox(width: 8),
              Text(
                'keys'.tr,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Obx(
                () => CommandBar(
                  primaryItems: [
                    CommandBarButton(
                      onPressed: redisController.isConnected.value
                          ? () => redisController.loadKeys(
                              pattern: _searchPattern,
                            )
                          : null,
                      icon: const Icon(FluentIcons.refresh),
                      label: Text('refresh'.tr),
                    ),
                    CommandBarButton(
                      onPressed: () => _showNewKeyDialog(context),
                      icon: const Icon(FluentIcons.add),
                      label: Text('add_new_key'.tr),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Divider(),
        // 页面内容
        Expanded(child: _buildContent(context)),
      ],
    );
  }

  Widget _buildContent(BuildContext context) {
    final redisController = Get.find<RedisController>();

    return Obx(() {
      if (redisController.currentConnection.value == null) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(FluentIcons.warning, size: 64, color: Colors.orange),
              const SizedBox(height: 16),
              Text('please_connect_first'.tr, style: TextStyle(fontSize: 18)),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => Get.back(),
                child: Text('go_back'.tr),
              ),
            ],
          ),
        );
      }

      if (!redisController.isConnected.value) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(FluentIcons.stop, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('redis_disconnected'.tr, style: TextStyle(fontSize: 18)),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => Get.back(),
                child: Text('go_back'.tr),
              ),
            ],
          ),
        );
      }

      if (redisController.isLoading.value) {
        return const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ProgressRing(),
              SizedBox(height: 16),
              Text('Loading...'),
            ],
          ),
        );
      }

      return Column(
        children: [
          // 搜索和过滤栏
          _buildSearchBar(),
          const SizedBox(height: 8),
          // 标签页内容
          Expanded(
            child: TabView(
              currentIndex: _selectedTabIndex,
              onChanged: (index) => setState(() => _selectedTabIndex = index),
              tabs: [
                Tab(
                  text: Text('list_view'.tr),
                  body: _buildListView(redisController),
                ),
                Tab(
                  text: Text('tree_view'.tr),
                  body: _buildTreeView(redisController),
                ),
                Tab(
                  text: Text('table_view'.tr),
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              Expanded(
                child: TextFormBox(
                  controller: _searchController,
                  placeholder: 'search_pattern_placeholder'.tr,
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
                content: Text('auto_refresh'.tr),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildListView(RedisController redisController) {
    if (redisController.keys.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(FluentIcons.search, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'no_keys_found'.tr,
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: redisController.keys.length,
      itemBuilder: (context, index) {
        final key = redisController.keys[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8.0),
          child: ListTile(
            leading: Icon(_getKeyTypeIcon(key.type)),
            title: Text(key.key),
            subtitle: Text('${key.type} • ${key.ttlText}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_formatTTL(key.ttl), style: const TextStyle(fontSize: 12)),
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
            onPressed: () => _openKeyDetail(context, key.key),
          ),
        );
      },
    );
  }

  Widget _buildTreeView(RedisController redisController) {
    if (redisController.keys.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(FluentIcons.search, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'no_keys_found'.tr,
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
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
      padding: const EdgeInsets.all(16.0),
      itemCount: groups.length,
      itemBuilder: (context, index) {
        final entry = groups.entries.elementAt(index);
        return Card(
          margin: const EdgeInsets.only(bottom: 8.0),
          child: Expander(
            header: Text('${entry.key} (${entry.value.length})'),
            content: ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: entry.value.length,
              itemBuilder: (context, keyIndex) {
                final key = entry.value[keyIndex];
                return ListTile(
                  leading: Icon(_getKeyTypeIcon(key.type)),
                  title: Text(key.key),
                  subtitle: Text('${key.type} • ${key.ttlText}'),
                  trailing: IconButton(
                    icon: const Icon(FluentIcons.delete),
                    onPressed: () => _showDeleteDialog(context, key.key),
                  ),
                  onPressed: () => _openKeyDetail(context, key.key),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildTableView(RedisController redisController) {
    if (redisController.keys.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(FluentIcons.search, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'no_keys_found'.tr,
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: redisController.keys.length,
      itemBuilder: (context, index) {
        final key = redisController.keys[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8.0),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                Icon(_getKeyTypeIcon(key.type)),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        key.key,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        key.type,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    _formatTTL(key.ttl),
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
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
    if (ttl == -1) return 'never_expires'.tr;
    if (ttl == -2) return 'key_not_exists'.tr;
    if (ttl == 0) return 'expired'.tr;

    final days = ttl ~/ 86400;
    final hours = (ttl % 86400) ~/ 3600;
    final minutes = (ttl % 3600) ~/ 60;

    if (days > 0) return '$days${'days'.tr}${hours}${'hours'.tr}';
    if (hours > 0) return '$hours${'hours'.tr}${minutes}${'minutes'.tr}';
    return '$minutes${'minutes'.tr}';
  }

  void _showNewKeyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        title: Text('new_key'.tr),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [Text('new_key_under_development'.tr)],
          ),
        ),
        actions: [
          Button(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('close'.tr),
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
        title: Text('confirm_delete'.tr),
        content: Text('${'delete_key_confirm'.tr} $key?'),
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
            child: Text('delete'.tr),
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
          title: Text('open_key'.tr),
          content: Text('${'open_key'.tr}: $key'),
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
