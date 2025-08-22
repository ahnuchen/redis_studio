import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers/providers.dart';
import '../core/localization/app_localizations.dart';
import '../models/redis_key.dart';

class KeyTreeView extends ConsumerStatefulWidget {
  const KeyTreeView({super.key});

  @override
  ConsumerState<KeyTreeView> createState() => _KeyTreeViewState();
}

class _KeyTreeViewState extends ConsumerState<KeyTreeView> {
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
      await ref.read(redisConnectionProvider.notifier).refreshKeys(_searchPattern);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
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

    if (days > 0) return '$days${AppLocalizations.of(context)!.days}${hours}${AppLocalizations.of(context)!.hours}';
    if (hours > 0) return '$hours${AppLocalizations.of(context)!.hours}${minutes}${AppLocalizations.of(context)!.minutes}';
    return '$minutes${AppLocalizations.of(context)!.minutes}';
  }

  @override
  Widget build(BuildContext context) {
    final connectionState = ref.watch(redisConnectionProvider);
    final keys = connectionState.keys;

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
                      child: TextBox(
                        controller: _searchController,
                        placeholder: AppLocalizations.of(context)!.searchKeys,
                        suffix: IconButton(
                          icon: const Icon(FluentIcons.search),
                          onPressed: _refreshKeys,
                        ),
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
                    IconButton(
                      icon: const Icon(FluentIcons.add),
                      onPressed: () {
                        // TODO: Add new key dialog
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Key list
          Expanded(
            child: keys.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(FluentIcons.database, size: 48, color: Colors.grey),
                        const SizedBox(height: 16),
                        Text(
                          connectionState.isConnected
                              ? AppLocalizations.of(context)!.noKeysFound
                              : AppLocalizations.of(context)!.notConnected,
                          style: TextStyle(color: Colors.grey[60]),
                        ),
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
                  )
                : ListView.builder(
                    itemCount: keys.length,
                    itemBuilder: (context, index) {
                      return _buildKeyItem(keys[index], 0);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}