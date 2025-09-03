import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers/providers.dart';
import '../models/redis_connection.dart';
import '../models/redis_key.dart';
import 'connection_editor.dart';
import 'key_value_editor.dart';

class ConnectionTreePanel extends ConsumerStatefulWidget {
  const ConnectionTreePanel({super.key});

  @override
  ConsumerState<ConnectionTreePanel> createState() => _ConnectionTreePanelState();
}

class _ConnectionTreePanelState extends ConsumerState<ConnectionTreePanel> {
  String? _expandedConnectionId;
  String? _selectedConnectionId;
  Map<String, List<RedisKey>> _connectionKeys = {};
  Map<String, bool> _connectionLoading = {};

  @override
  Widget build(BuildContext context) {
    final connectionState = ref.watch(redisConnectionProvider);

    return Column(
      children: [
        // 顶部工具栏
        _buildTopToolbar(),
        
        // 连接列表
        Expanded(
          child: connectionState.connections.isEmpty
              ? _buildEmptyState()
              : _buildConnectionsList(connectionState),
        ),
      ],
    );
  }

  Widget _buildTopToolbar() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey[10],
        border: Border(bottom: BorderSide(color: Colors.grey[30]!)),
      ),
      child: Row(
        children: [
          Expanded(
            child: FilledButton(
              onPressed: _showNewConnectionDialog,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(FluentIcons.add),
                  const SizedBox(width: 8),
                  const Text('新建连接'),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(FluentIcons.settings),
            onPressed: () {
              // TODO: 打开设置对话框
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(FluentIcons.database, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text('没有连接', style: FluentTheme.of(context).typography.title),
          const SizedBox(height: 8),
          Text(
            '点击"新建连接"添加Redis连接',
            style: TextStyle(color: Colors.grey[80]),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectionsList(RedisConnectionState connectionState) {
    return ListView.builder(
      itemCount: connectionState.connections.length,
      itemBuilder: (context, index) {
        final connection = connectionState.connections[index];
        final isExpanded = _expandedConnectionId == connection.id;
        final isSelected = _selectedConnectionId == connection.id;
        final isConnected = connectionState.isConnected && 
                           connectionState.currentConnection?.id == connection.id;

        return _buildConnectionItem(
          connection,
          isExpanded,
          isSelected,
          isConnected,
          connectionState,
        );
      },
    );
  }

  Widget _buildConnectionItem(
    RedisConnection connection,
    bool isExpanded,
    bool isSelected,
    bool isConnected,
    RedisConnectionState connectionState,
  ) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Column(
        children: [
          // 连接头部
          ListTile(
            leading: Icon(
              isConnected ? FluentIcons.plug_connected : FluentIcons.plug_disconnected,
              color: isConnected ? Colors.green : Colors.grey,
            ),
            title: Text(
              connection.name,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
            subtitle: Text('${connection.host}:${connection.port}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!isConnected)
                  Button(
                    onPressed: () => _connectToRedis(connection),
                    child: const Text('连接'),
                  ),
                IconButton(
                  icon: Icon(
                    isExpanded ? FluentIcons.chevron_down : FluentIcons.chevron_right,
                  ),
                  onPressed: () => _toggleConnectionExpansion(connection.id),
                ),
              ],
            ),
            onPressed: () => _selectConnection(connection),
          ),
          
          // 展开的连接内容
          if (isExpanded)
            _buildConnectionContent(connection, connectionState),
        ],
      ),
    );
  }

  Widget _buildConnectionContent(
    RedisConnection connection,
    RedisConnectionState connectionState,
  ) {
    final isConnected = connectionState.isConnected && 
                       connectionState.currentConnection?.id == connection.id;
    final keys = isConnected ? connectionState.keys.cast<RedisKey>() : <RedisKey>[];
    final isLoading = _connectionLoading[connection.id] ?? false;

    return Container(
      margin: const EdgeInsets.only(left: 16, right: 8, bottom: 8),
      child: Column(
        children: [
          // 数据库选择器
          if (isConnected) ...[
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[5],
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                children: [
                  const Icon(FluentIcons.database, size: 16),
                  const SizedBox(width: 8),
                  Text('数据库 ${connectionState.currentDatabase}'),
                  const Spacer(),
                  Text('${keys.length} 个键'),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],

          // 键列表
          if (isLoading)
            const Center(child: ProgressRing())
          else if (keys.isEmpty && isConnected)
            _buildEmptyKeysState()
          else if (keys.isNotEmpty)
            _buildKeysList(keys, connection),
        ],
      ),
    );
  }

  Widget _buildEmptyKeysState() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: Column(
          children: [
            const Icon(FluentIcons.folder_list, size: 32, color: Colors.grey),
            const SizedBox(height: 8),
            Text('没有键', style: TextStyle(color: Colors.grey[80])),
          ],
        ),
      ),
    );
  }

  Widget _buildKeysList(List<RedisKey> keys, RedisConnection connection) {
    return Column(
      children: keys.map((key) => _buildKeyItem(key, connection)).toList(),
    );
  }

  Widget _buildKeyItem(RedisKey key, RedisConnection connection) {
    return ListTile(
      leading: Icon(
        _getKeyTypeIcon(key.type),
        size: 16,
        color: _getKeyTypeColor(key.type),
      ),
      title: Text(
        key.key,
        style: const TextStyle(fontSize: 12),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        '${key.type.toUpperCase()} • ${key.size} bytes',
        style: TextStyle(fontSize: 10, color: Colors.grey[80]),
      ),
      onPressed: () => _openKeyInTab(key),
    );
  }

  IconData _getKeyTypeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'string':
        return FluentIcons.edit;
      case 'hash':
        return FluentIcons.table;
      case 'list':
        return FluentIcons.list;
      case 'set':
        return FluentIcons.group_list;
      case 'zset':
        return FluentIcons.sort;
      case 'stream':
        return FluentIcons.flow;
      default:
        return FluentIcons.database;
    }
  }

  Color _getKeyTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'string':
        return Colors.blue;
      case 'hash':
        return Colors.green;
      case 'list':
        return Colors.orange;
      case 'set':
        return Colors.purple;
      case 'zset':
        return Colors.red;
      case 'stream':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  void _showNewConnectionDialog() {
    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        title: const Text('新建连接'),
        content: SizedBox(
          width: 600,
          height: 500,
          child: ConnectionEditor(
            config: null,
            onSave: (newConfig) {
              ref
                  .read(redisConnectionProvider.notifier)
                  .addConnectionFromConfig(newConfig);
              Navigator.of(context).pop();
            },
          ),
        ),
        actions: [
          Button(
            child: const Text('取消'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  void _toggleConnectionExpansion(String connectionId) {
    setState(() {
      if (_expandedConnectionId == connectionId) {
        _expandedConnectionId = null;
      } else {
        _expandedConnectionId = connectionId;
        _loadConnectionKeys(connectionId);
      }
    });
  }

  void _selectConnection(RedisConnection connection) {
    setState(() {
      _selectedConnectionId = connection.id;
    });
  }

  Future<void> _connectToRedis(RedisConnection connection) async {
    try {
      await ref.read(redisConnectionProvider.notifier).connect(connection);
      _loadConnectionKeys(connection.id);
    } catch (e) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => ContentDialog(
            title: const Text('连接失败'),
            content: Text('无法连接到Redis: $e'),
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
  }

  Future<void> _loadConnectionKeys(String connectionId) async {
    setState(() {
      _connectionLoading[connectionId] = true;
    });

    try {
      await ref.read(redisConnectionProvider.notifier).loadKeys();
      setState(() {
        _connectionLoading[connectionId] = false;
      });
    } catch (e) {
      setState(() {
        _connectionLoading[connectionId] = false;
      });
    }
  }

  void _openKeyInTab(RedisKey key) {
    ref.read(redisConnectionProvider.notifier).selectKey(key);
  }

  void _showKeyContextMenu(RedisKey key) {
    // TODO: 实现右键菜单
  }
}
