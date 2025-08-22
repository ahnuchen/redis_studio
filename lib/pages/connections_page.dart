import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers/providers.dart';
import '../models/connection_config.dart';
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
        title: Text(config != null ? 'Edit Connection' : 'New Connection'),
        content: SizedBox(
          width: 600,
          height: 500,
          child: ConnectionEditor(
            config: config,
            onSave: (newConfig) {
              if (config != null) {
                ref.read(redisConnectionProvider.notifier).updateConnection(config.id, newConfig);
              } else {
                ref.read(redisConnectionProvider.notifier).addConnectionFromConfig(newConfig);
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
                        onPressed: () => _showConnectionDialog(config: ConnectionConfig(
                          id: connection.id,
                          name: connection.name,
                          host: connection.host,
                          port: connection.port,
                          password: connection.password,
                          database: connection.db,
                        )),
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