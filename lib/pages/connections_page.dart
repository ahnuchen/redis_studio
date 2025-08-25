import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers/providers.dart';
import '../models/connection_config.dart';
import '../models/redis_connection.dart';
import '../widgets/connection_editor.dart';
import '../core/localization/app_localizations.dart';

class ConnectionsPage extends ConsumerStatefulWidget {
  const ConnectionsPage({super.key});

  @override
  ConsumerState<ConnectionsPage> createState() => _ConnectionsPageState();
}

class _ConnectionsPageState extends ConsumerState<ConnectionsPage> {
  void _showConnectionDialog({ConnectionConfig? config}) {
    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        title: Text(config != null ? '编辑连接' : '新建连接'),
        content: SizedBox(
          width: 600,
          height: 500,
          child: ConnectionEditor(
            config: config,
            onSave: (newConfig) {
              if (config != null) {
                ref
                    .read(redisConnectionProvider.notifier)
                    .updateConnection(config.id, newConfig);
              } else {
                ref
                    .read(redisConnectionProvider.notifier)
                    .addConnectionFromConfig(newConfig);
              }
              Navigator.of(context).pop();
            },
          ),
        ),
        actions: [
          Button(
            child: Text(AppLocalizations.of(context)!.cancel),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final connectionState = ref.watch(redisConnectionProvider);

    // 监听连接状态变化，连接成功后显示成功提示
    if (connectionState.isConnected &&
        connectionState.currentConnection != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showConnectionSuccessDialog(connectionState.currentConnection!);
      });
    }

    return ScaffoldPage(
      header: PageHeader(
        title: Text(AppLocalizations.of(context)!.redisConnections),
        commandBar: CommandBar(
          primaryItems: [
            CommandBarButton(
              icon: const Icon(FluentIcons.add),
              label: Text(AppLocalizations.of(context)!.newConnection),
              onPressed: () => _showConnectionDialog(),
            ),
          ],
        ),
      ),
      content: connectionState.connections.isEmpty
          ? _buildEmptyState()
          : _buildConnectionsList(connectionState),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(FluentIcons.database, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text('没有Redis连接', style: FluentTheme.of(context).typography.title),
          const SizedBox(height: 8),
          Text(
            '添加一个新的Redis连接来开始使用',
            style: FluentTheme.of(context).typography.body,
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => _showConnectionDialog(),
            child: const Text('添加连接'),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectionsList(RedisConnectionState connectionState) {
    return Column(
      children: [
        // 连接状态指示器
        if (connectionState.isConnected &&
            connectionState.currentConnection != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.green.lightest,
              border: Border.all(color: Colors.green.light),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              children: [
                Icon(FluentIcons.accept, color: Colors.green),
                const SizedBox(width: 8),
                Text(
                  '已连接到: ${connectionState.currentConnection!.name}',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                const Spacer(),
                Button(
                  onPressed: () =>
                      ref.read(redisConnectionProvider.notifier).disconnect(),
                  child: const Text('断开连接'),
                ),
              ],
            ),
          ),

        // 连接列表
        Expanded(
          child: ListView.builder(
            itemCount: connectionState.connections.length,
            itemBuilder: (context, index) {
              final connection = connectionState.connections[index];
              final isCurrentConnection =
                  connectionState.isConnected &&
                  connectionState.currentConnection?.id == connection.id;

              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Row(
                    children: [
                      Text(connection.name),
                      if (isCurrentConnection) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green.lightest,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '已连接',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.green.darkest,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  subtitle: Text('${connection.host}:${connection.port}'),
                  leading: Icon(
                    isCurrentConnection
                        ? FluentIcons.plug_connected
                        : FluentIcons.plug_disconnected,
                    color: isCurrentConnection ? Colors.green : Colors.grey,
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!isCurrentConnection)
                        Button(
                          onPressed: () => _connectToRedis(connection),
                          child: const Text('连接'),
                        ),
                      IconButton(
                        icon: const Icon(FluentIcons.edit),
                        onPressed: () => _showConnectionDialog(
                          config: ConnectionConfig(
                            id: connection.id,
                            name: connection.name,
                            host: connection.host,
                            port: connection.port,
                            password: connection.password,
                            database: connection.db,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(FluentIcons.delete),
                        onPressed: () => _showDeleteConfirmation(connection),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _connectToRedis(RedisConnection connection) async {
    try {
      await ref.read(redisConnectionProvider.notifier).connect(connection);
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

  void _showDeleteConfirmation(RedisConnection connection) {
    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        title: const Text('删除连接'),
        content: Text('确定要删除连接 "${connection.name}" 吗？'),
        actions: [
          Button(
            child: const Text('取消'),
            onPressed: () => Navigator.pop(context),
          ),
          Button(
            child: const Text('删除'),
            onPressed: () {
              ref
                  .read(redisConnectionProvider.notifier)
                  .removeConnection(connection);
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  void _showConnectionSuccessDialog(RedisConnection connection) {
    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        title: const Text('连接成功'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('已成功连接到: ${connection.name}'),
            const SizedBox(height: 8),
            const Text('现在您可以：'),
            const SizedBox(height: 8),
            const Text('• 浏览Redis键值'),
            const Text('• 使用控制台执行命令'),
            const Text('• 监控Redis性能'),
            const Text('• 管理TTL和内存'),
          ],
        ),
        actions: [
          Button(
            child: const Text('开始使用'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}
