import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers/providers.dart';

class ConnectionsPage extends ConsumerWidget {
  const ConnectionsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connectionState = ref.watch(redisConnectionProvider);

    return ScaffoldPage(
      header: PageHeader(
        title: const Text('Redis Connections'),
        commandBar: CommandBar(
          primaryItems: [
            CommandBarButton(
              icon: const Icon(FluentIcons.add),
              label: const Text('New Connection'),
              onPressed: () {
                // TODO: Implement connection dialog
              },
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