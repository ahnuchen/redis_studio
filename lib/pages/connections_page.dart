import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers/providers.dart';
import '../models/redis_connection.dart';

class ConnectionsPage extends ConsumerStatefulWidget {
  const ConnectionsPage({super.key});

  @override
  ConsumerState<ConnectionsPage> createState() => _ConnectionsPageState();
}

class _ConnectionsPageState extends ConsumerState<ConnectionsPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _hostController = TextEditingController();
  final TextEditingController _portController = TextEditingController(text: '6379');
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _hostController.dispose();
    _portController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showConnectionDialog({RedisConnection? connection}) {
    if (connection != null) {
      _nameController.text = connection.name;
      _hostController.text = connection.host;
      _portController.text = connection.port.toString();
      _passwordController.text = connection.password ?? '';
    } else {
      _nameController.clear();
      _hostController.clear();
      _portController.text = '6379';
      _passwordController.clear();
    }

    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        title: Text(connection != null ? 'Edit Connection' : 'New Connection'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextBox(
              controller: _nameController,
              placeholder: 'Connection Name',
            ),
            const SizedBox(height: 8),
            TextBox(
              controller: _hostController,
              placeholder: 'Host',
            ),
            const SizedBox(height: 8),
            TextBox(
              controller: _portController,
              placeholder: 'Port',
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 8),
            TextBox(
              controller: _passwordController,
              placeholder: 'Password (optional)',
              obscureText: true,
            ),
          ],
        ),
        actions: [
          Button(
            child: const Text('Cancel'),
            onPressed: () => Navigator.pop(context),
          ),
          FilledButton(
            child: const Text('Save'),
            onPressed: () {
              final newConnection = RedisConnection(
                id: connection?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                name: _nameController.text,
                host: _hostController.text,
                port: int.tryParse(_portController.text) ?? 6379,
                password: _passwordController.text.isEmpty ? null : _passwordController.text,
              );
              
              if (connection != null) {
                ref.read(redisConnectionProvider.notifier).removeConnection(connection);
              }
              
              ref.read(redisConnectionProvider.notifier).addConnection(newConnection);
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final connectionState = ref.watch(redisConnectionProvider);

    return ScaffoldPage(
      header: PageHeader(
        title: const Text('Redis Connections'),
        commandBar: CommandBar(
          primaryItems: [
            CommandBarButton(
              icon: const Icon(FluentIcons.add),
              label: const Text('New Connection'),
              onPressed: () => _showConnectionDialog(),
            ),
          ],
        ),
      ),
      content: connectionState.connections.isEmpty
          ? const Center(
              child: Text('No connections. Add a new Redis connection to get started.'),
            )
          : ListView.builder(
              itemCount: connectionState.connections.length,
              itemBuilder: (context, index) {
                final connection = connectionState.connections[index];
                return ListTile(
                  title: Text(connection.name),
                  subtitle: Text('${connection.host}:${connection.port}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (connectionState.isConnected && 
                          connectionState.currentConnection?.id == connection.id)
                        Icon(FluentIcons.accept, color: Colors.green),
                      IconButton(
                        icon: const Icon(FluentIcons.plug_connected),
                        onPressed: () => ref.read(redisConnectionProvider.notifier)
                            .connect(connection),
                      ),
                      IconButton(
                        icon: const Icon(FluentIcons.edit),
                        onPressed: () => _showConnectionDialog(connection: connection),
                      ),
                      IconButton(
                        icon: const Icon(FluentIcons.delete),
                        onPressed: () => ref.read(redisConnectionProvider.notifier)
                            .removeConnection(connection),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}