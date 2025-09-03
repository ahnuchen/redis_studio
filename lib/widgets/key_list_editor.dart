import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers/providers.dart';
import '../core/localization/app_localizations.dart';
import '../models/redis_key.dart';
import '../core/services/redis_service.dart';
import 'virtual_scroll_key_list.dart';

class KeyListEditor extends ConsumerStatefulWidget {
  const KeyListEditor({super.key});

  @override
  ConsumerState<KeyListEditor> createState() => _KeyListEditorState();
}

class _KeyListEditorState extends ConsumerState<KeyListEditor> {
  final TextEditingController _searchController = TextEditingController();
  String _searchPattern = '*';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchPattern = _searchController.text.isEmpty
            ? '*'
            : '*${_searchController.text}*';
      });
    });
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
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Widget _buildKeyItem(RedisKey key) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile.selectable(
        title: Text(
          key.key,
          style: TextStyle(
            fontSize: 14,
            color: key.ttl < 0 ? Colors.grey : Colors.white,
          ),
        ),
        subtitle: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: _getTypeColor(key.type),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                key.type.toUpperCase(),
                style: const TextStyle(fontSize: 11, color: Colors.white),
              ),
            ),
            const SizedBox(width: 8),
            if (key.ttl > 0)
              Text(
                _formatTTL(key.ttl),
                style: TextStyle(fontSize: 12, color: Colors.grey[60]),
              ),
          ],
        ),
        leading: Icon(
          _getTypeIcon(key.type),
          size: 20,
          color: _getTypeColor(key.type),
        ),
        selected: ref.watch(redisConnectionProvider).selectedKey?.key == key.key,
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

  @override
  Widget build(BuildContext context) {
    final connectionState = ref.watch(redisConnectionProvider);
    final keys = connectionState.keys;

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Expanded(
                child: TextBox(
                  controller: _searchController,
                  placeholder: '搜索键 (例如: user*)',
                  suffix: IconButton(
                    icon: const Icon(FluentIcons.search),
                    onPressed: _refreshKeys,
                  ),
                ),
              ),
              const SizedBox(width: 8),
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
                '${keys.length} 个键',
                style: TextStyle(fontSize: 12, color: Colors.grey[60]),
              ),
              FilledButton(
                onPressed: () {
                  // TODO: 实现添加新键
                },
                child: const Text('添加新键'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Key List
          if (!connectionState.isConnected)
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(FluentIcons.database, size: 48, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    '未连接到Redis',
                    style: TextStyle(color: Colors.grey[60]),
                  ),
                ],
              ),
            )
          else if (keys.isEmpty)
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(FluentIcons.search, size: 48, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    '没有找到匹配的键',
                    style: TextStyle(color: Colors.grey[60]),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '尝试使用不同的搜索模式，如: * 或 user:*',
                    style: TextStyle(fontSize: 12, color: Colors.grey[80]),
                  ),
                ],
              ),
            )
          else
            Expanded(
              child: VirtualScrollKeyList(
                keys: keys,
                onKeyTap: (key) {
                  ref.read(redisConnectionProvider.notifier).openKey(key);
                },
                onKeyLongPress: (key) {
                  _showKeyContextMenu(key);
                },
              ),
            ),
        ],
      ),
    );
  }
  
  void _showKeyContextMenu(RedisKey key) {
    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        title: Text('键操作: ${key.key}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('类型: ${key.type}'),
            if (key.size != null) Text('大小: ${_formatSize(key.size!)}'),
            if (key.ttl != null) Text('TTL: ${_formatTTL(key.ttl!)}'),
          ],
        ),
        actions: [
          Button(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          Button(
            onPressed: () {
              Navigator.of(context).pop();
              _deleteKey(key);
            },
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }
  
  void _deleteKey(RedisKey key) async {
    try {
      await ref.read(redisServiceProvider).executeCommand('DEL', [key.key]);
      await ref.read(redisConnectionProvider.notifier).refreshKeys(_searchPattern);
    } catch (e) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => ContentDialog(
            title: const Text('删除失败'),
            content: Text('删除键失败: $e'),
            actions: [
              Button(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('确定'),
              ),
            ],
          ),
        );
      }
    }
  }
  
  String _formatSize(int size) {
    if (size < 1024) return '${size}B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(1)}KB';
    if (size < 1024 * 1024 * 1024) return '${(size / (1024 * 1024)).toStringAsFixed(1)}MB';
    return '${(size / (1024 * 1024 * 1024)).toStringAsFixed(1)}GB';
  }
  
  }