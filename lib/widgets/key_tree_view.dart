import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers/providers.dart';
import '../core/localization/app_localizations.dart';
import '../models/redis_key.dart';
import 'tree_key_view.dart';
import 'tree_settings_dialog.dart';
import 'search_box_with_history.dart';

class KeyTreeView extends ConsumerStatefulWidget {
  const KeyTreeView({super.key});

  @override
  ConsumerState<KeyTreeView> createState() => _KeyTreeViewState();
}

class _KeyTreeViewState extends ConsumerState<KeyTreeView> {
  final TextEditingController _searchController = TextEditingController();
  String _searchPattern = '*';
  bool _isLoading = false;
  bool _useTreeView = true;
  String _separator = ':';
  bool _showCounts = true;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshKeys() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await ref
          .read(redisConnectionProvider.notifier)
          .refreshKeys(_searchPattern);
    } catch (e) {
      // 处理错误
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _onSearchChanged(String value) {
    setState(() {
      _searchPattern = value.isEmpty ? '*' : '*$value*';
    });
  }

  void _onSearchSubmitted(String value) {
    _onSearchChanged(value);
    _refreshKeys();
  }

  void _toggleViewMode() {
    setState(() {
      _useTreeView = !_useTreeView;
    });

    // 显示切换提示
    if (mounted) {
      showDialog(
        context: context,
        builder: (context) => ContentDialog(
          title: Text(_useTreeView ? '已切换到树形视图' : '已切换到列表视图'),
          content: Text(
            _useTreeView ? '键值按层级结构显示，便于浏览复杂的数据结构' : '键值以列表形式显示，便于快速查找',
          ),
          actions: [
            Button(
              child: const Text('确定'),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      );
    }
  }

  void _showTreeSettings() {
    showDialog(
      context: context,
      builder: (context) => TreeSettingsDialog(
        currentSeparator: _separator,
        showCounts: _showCounts,
        onSettingsChanged: (separator, showCounts) {
          setState(() {
            _separator = separator;
            _showCounts = showCounts;
          });
        },
      ),
    );
  }

  Widget _buildKeyItem(RedisKey key, int level) {
    return Padding(
      padding: EdgeInsets.only(left: level * 16.0),
      child: ListTile.selectable(
        title: Text(
          key.key,
          style: TextStyle(
            fontSize: 13,
            color: key.ttl < 0 ? Colors.grey : Colors.white,
          ),
        ),
        subtitle: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: BoxDecoration(
                color: _getTypeColor(key.type),
                borderRadius: BorderRadius.circular(2),
              ),
              child: Text(
                key.type.toUpperCase(),
                style: const TextStyle(fontSize: 10, color: Colors.white),
              ),
            ),
            const SizedBox(width: 8),
            if (key.ttl > 0)
              Text(
                _formatTTL(key.ttl),
                style: TextStyle(fontSize: 11, color: Colors.grey[60]),
              ),
          ],
        ),
        leading: Icon(
          _getTypeIcon(key.type),
          size: 16,
          color: _getTypeColor(key.type),
        ),
        selected:
            ref.watch(redisConnectionProvider).selectedKey?.key == key.key,
        onPressed: () {
          ref.read(redisConnectionProvider.notifier).selectKey(key);
        },
      ),
    );
  }

  Color _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'string':
        return Colors.orange;
      case 'hash':
        return Colors.blue;
      case 'list':
        return Colors.green;
      case 'set':
        return Colors.purple;
      case 'zset':
        return Colors.red;
      case 'stream':
        return Colors.teal;
      case 'json':
      case 'rejson':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  IconData _getTypeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'string':
        return FluentIcons.text_field;
      case 'hash':
        return FluentIcons.dictionary;
      case 'list':
        return FluentIcons.list;
      case 'set':
        return FluentIcons.set_action;
      case 'zset':
        return FluentIcons.number_sequence;
      case 'stream':
        return FluentIcons.streaming;
      case 'json':
      case 'rejson':
        return FluentIcons.code;
      default:
        return FluentIcons.help;
    }
  }

  String _formatTTL(int ttl) {
    if (ttl == -1) return AppLocalizations.of(context)!.neverExpires;
    if (ttl == -2) return AppLocalizations.of(context)!.keyNotExists;
    if (ttl == 0) return AppLocalizations.of(context)!.expired;

    final days = ttl ~/ 86400;
    final hours = (ttl % 86400) ~/ 3600;
    final minutes = (ttl % 3600) ~/ 60;

    if (days > 0)
      return '$days${AppLocalizations.of(context)!.days}${hours}${AppLocalizations.of(context)!.hours}';
    if (hours > 0)
      return '$hours${AppLocalizations.of(context)!.hours}${minutes}${AppLocalizations.of(context)!.minutes}';
    return '$minutes${AppLocalizations.of(context)!.minutes}';
  }

  @override
  Widget build(BuildContext context) {
    final connectionState = ref.watch(redisConnectionProvider);
    final keys = connectionState.keys;
    final redisService = ref.read(redisServiceProvider);

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[30]!),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey[20],
              border: Border(bottom: BorderSide(color: Colors.grey[30]!)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: SearchBoxWithHistory(
                        placeholder: AppLocalizations.of(context)!.searchKeys,
                        controller: _searchController,
                        onSearch: _onSearchChanged,
                        onSearchSubmitted: _onSearchSubmitted,
                      ),
                    ),
                    IconButton(
                      icon: _isLoading
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: ProgressRing(strokeWidth: 2),
                            )
                          : const Icon(FluentIcons.refresh),
                      onPressed: _refreshKeys,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${keys.length} keys',
                      style: TextStyle(fontSize: 12, color: Colors.grey[60]),
                    ),
                    Row(
                      children: [
                        // 视图模式切换按钮
                        Tooltip(
                          message: _useTreeView ? '切换到列表视图' : '切换到树形视图',
                          child: IconButton(
                            icon: Icon(
                              _useTreeView
                                  ? FluentIcons.list
                                  : FluentIcons.folder_list,
                            ),
                            onPressed: _toggleViewMode,
                          ),
                        ),
                        // 树形视图设置按钮
                        if (_useTreeView)
                          Tooltip(
                            message: '树形视图设置',
                            child: IconButton(
                              icon: const Icon(FluentIcons.settings),
                              onPressed: _showTreeSettings,
                            ),
                          ),
                        // 添加新键按钮
                        Tooltip(
                          message: '添加新键',
                          child: IconButton(
                            icon: const Icon(FluentIcons.add),
                            onPressed: _showAddKeyDialog,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Key view
          Expanded(
            child: Stack(
              children: [
                keys.isEmpty
                    ? _buildEmptyState(connectionState)
                    : _useTreeView
                        ? TreeKeyView(
                            redisService: redisService,
                            onKeySelected: (key) {
                              final redisKey = keys.firstWhere((k) => k.key == key);
                              ref
                                  .read(redisConnectionProvider.notifier)
                                  .selectKey(redisKey);
                            },
                            separator: _separator,
                            keys: keys,
                          )
                        : ListView.builder(
                            itemCount: keys.length,
                            itemBuilder: (context, index) {
                              return _buildKeyItem(keys[index], 0);
                            },
                          ),
                if (_isLoading)
                  Positioned.fill(
                    child: Container(
                      color: Colors.black.withOpacity(0.1),
                      child: const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ProgressRing(),
                            SizedBox(height: 16),
                            Text('正在加载键...'),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(RedisConnectionState connectionState) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            connectionState.isConnected
                ? FluentIcons.search
                : FluentIcons.database,
            size: 48,
            color: Colors.grey,
          ),
          const SizedBox(height: 16),
          Text(
            connectionState.isConnected
                ? AppLocalizations.of(context)!.noKeysFound
                : AppLocalizations.of(context)!.notConnected,
            style: TextStyle(color: Colors.grey[60]),
          ),
          if (connectionState.isConnected) ...[
            const SizedBox(height: 8),
            Text(
              '尝试使用不同的搜索模式，如: * 或 user:*',
              style: TextStyle(fontSize: 12, color: Colors.grey[80]),
            ),
          ],
          if (!connectionState.isConnected) ...[
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () {
                // TODO: Navigate to connections page
              },
              child: Text(AppLocalizations.of(context)!.connectToRedis),
            ),
          ],
        ],
      ),
    );
  }

  void _showAddKeyDialog() {
    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        title: const Text('添加新键'),
        content: SizedBox(
          width: 400,
          height: 300,
          child: Column(
            children: [
              TextBox(
                placeholder: '键名 (例如: user:123)',
                onSubmitted: (value) {
                  if (value.isNotEmpty) {
                    // TODO: 实现添加新键的逻辑
                    Navigator.pop(context);
                  }
                },
              ),
              const SizedBox(height: 16),
              const Text('数据类型选择'),
            ],
          ),
        ),
        actions: [
          Button(
            child: const Text('取消'),
            onPressed: () => Navigator.pop(context),
          ),
          Button(
            child: const Text('添加'),
            onPressed: () {
              // TODO: 实现添加逻辑
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}
