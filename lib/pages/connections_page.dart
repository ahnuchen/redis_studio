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
  bool _isConnecting = false;
  String? _connectingConnectionId;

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
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.grey[20],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                const Icon(FluentIcons.database, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                Text(
                  '欢迎使用 Redis Studio',
                  style: FluentTheme.of(context).typography.title,
                ),
                const SizedBox(height: 8),
                Text(
                  '添加一个新的Redis连接来开始使用',
                  style: FluentTheme.of(context).typography.body,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => _showConnectionDialog(),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(FluentIcons.add),
                      SizedBox(width: 8),
                      Text('添加第一个连接'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Button(
            onPressed: () {
              // 显示快速开始指南
              showDialog(
                context: context,
                builder: (context) => ContentDialog(
                  title: const Text('快速开始'),
                  content: const Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('1. 点击"添加连接"按钮'),
                      SizedBox(height: 8),
                      Text('2. 填写Redis服务器信息'),
                      SizedBox(height: 8),
                      Text('3. 测试连接并保存'),
                      SizedBox(height: 8),
                      Text('4. 开始管理您的Redis数据'),
                    ],
                  ),
                  actions: [
                    Button(
                      child: const Text('知道了'),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              );
            },
            child: const Text('查看快速开始指南'),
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
                margin: const EdgeInsets.only(bottom: 12),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: isCurrentConnection 
                          ? Colors.green 
                          : Colors.grey[30]!,
                      width: isCurrentConnection ? 2 : 1,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ListTile(
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(
                            connection.name,
                            style: TextStyle(
                              fontWeight: isCurrentConnection 
                                  ? FontWeight.w600 
                                  : FontWeight.normal,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        if (isCurrentConnection)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green.lightest,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  FluentIcons.accept, 
                                  size: 12, 
                                  color: Colors.green
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '已连接',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.green.darkest,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${connection.host}:${connection.port}',
                          style: TextStyle(
                            color: Colors.grey[100],
                          ),
                        ),
                        if (connection.db != null && connection.db! > 0)
                          Text(
                            '数据库: ${connection.db}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[100],
                            ),
                          ),
                      ],
                    ),
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isCurrentConnection 
                            ? Colors.green.lightest 
                            : Colors.grey[20],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        isCurrentConnection
                            ? FluentIcons.plug_connected
                            : FluentIcons.plug_disconnected,
                        color: isCurrentConnection ? Colors.green : Colors.grey,
                        size: 20,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!isCurrentConnection)
                          _isConnecting && _connectingConnectionId == connection.id
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: ProgressRing(),
                                )
                              : Button(
                                  onPressed: () => _connectToRedis(connection),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(FluentIcons.plug_connected, size: 14),
                                      SizedBox(width: 4),
                                      Text('连接'),
                                    ],
                                  ),
                                ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(FluentIcons.more),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) => ContentDialog(
                                title: const Text('连接操作'),
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Button(
                                      onPressed: () {
                                        Navigator.pop(context);
                                        _showConnectionDialog(
                                          config: ConnectionConfig(
                                            id: connection.id,
                                            name: connection.name,
                                            host: connection.host,
                                            port: connection.port,
                                            password: connection.password,
                                            database: connection.db,
                                          ),
                                        );
                                      },
                                      child: const Text('编辑'),
                                    ),
                                    const SizedBox(height: 8),
                                    Button(
                                      onPressed: () {
                                        Navigator.pop(context);
                                        _showConnectionDialog(
                                          config: ConnectionConfig(
                                            id: '',
                                            name: '${connection.name} (副本)',
                                            host: connection.host,
                                            port: connection.port,
                                            password: connection.password,
                                            database: connection.db,
                                          ),
                                        );
                                      },
                                      child: const Text('复制'),
                                    ),
                                    const SizedBox(height: 8),
                                    Button(
                                      onPressed: () {
                                        Navigator.pop(context);
                                        _showDeleteConfirmation(connection);
                                      },
                                      child: const Text('删除'),
                                    ),
                                  ],
                                ),
                                actions: [
                                  Button(
                                    child: const Text('取消'),
                                    onPressed: () => Navigator.pop(context),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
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
    if (_isConnecting) return;

    setState(() {
      _isConnecting = true;
      _connectingConnectionId = connection.id;
    });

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
    } finally {
      if (mounted) {
        setState(() {
          _isConnecting = false;
          _connectingConnectionId = null;
        });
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
