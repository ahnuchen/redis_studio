import 'package:flutter/material.dart';
import '../models/redis_stream.dart';
import '../services/redis_service.dart';

class StreamView extends StatefulWidget {
  final String keyName;
  final RedisService redisService;

  const StreamView({
    Key? key,
    required this.keyName,
    required this.redisService,
  }) : super(key: key);

  @override
  State<StreamView> createState() => _StreamViewState();
}

class _StreamViewState extends State<StreamView> {
  List<RedisStreamEntry> _entries = [];
  bool _isLoading = false;
  int _totalLength = 0;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadStreamData();
  }

  Future<void> _loadStreamData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final results = await Future.wait([
        widget.redisService.xRead(widget.keyName),
        widget.redisService.xLen(widget.keyName),
      ]);
      
      final entries = results[0] as List<RedisStreamEntry>;
      final length = results[1] as int?;

      setState(() {
        _entries = entries;
        _totalLength = length ?? 0;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载Stream数据失败: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(),
        const SizedBox(height: 16),
        _buildStreamInfo(),
        const SizedBox(height: 16),
        Expanded(child: _buildEntriesList()),
      ],
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Stream: ${widget.keyName}',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _loadStreamData,
              tooltip: '刷新',
            ),
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: _showAddEntryDialog,
              tooltip: '添加消息',
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStreamInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Stream信息',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text('总消息数: $_totalLength'),
            const SizedBox(height: 8),
            Text('当前显示: ${_entries.length}条'),
          ],
        ),
      ),
    );
  }

  Widget _buildEntriesList() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_entries.isEmpty) {
      return const Center(
        child: Text('暂无消息'),
      );
    }

    return Card(
      child: Scrollbar(
        controller: _scrollController,
        child: ListView.builder(
          controller: _scrollController,
          itemCount: _entries.length,
          itemBuilder: (context, index) {
            final entry = _entries[index];
            return _buildEntryCard(entry);
          },
        ),
      ),
    );
  }

  Widget _buildEntryCard(RedisStreamEntry entry) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ExpansionTile(
        title: Text(
          'ID: ${entry.id}',
          style: const TextStyle(fontFamily: 'monospace'),
        ),
        subtitle: Text(
          '时间: ${_formatTimestamp(entry.timestamp)}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('字段:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ...entry.fields.entries.map((entry) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2.0),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          entry.key,
                          style: const TextStyle(fontFamily: 'monospace'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 3,
                        child: Text(
                          entry.value,
                          style: const TextStyle(fontFamily: 'monospace'),
                        ),
                      ),
                    ],
                  ),
                )),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => _deleteEntry(entry.id),
                      child: const Text('删除'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(DateTime? timestamp) {
    if (timestamp == null) return '未知';
    return '${timestamp.year}-${timestamp.month.toString().padLeft(2, '0')}-${timestamp.day.toString().padLeft(2, '0')} '
        '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}:${timestamp.second.toString().padLeft(2, '0')}';
  }

  void _showAddEntryDialog() {
    final fieldsController = TextEditingController();
    final idController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('添加Stream消息'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: idController,
                decoration: const InputDecoration(
                  labelText: '消息ID (可选)',
                  hintText: '留空自动生成',
                ),
              ),
              TextField(
                controller: fieldsController,
                decoration: const InputDecoration(
                  labelText: '字段',
                  hintText: 'key1=value1,key2=value2',
                ),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () async {
                final fields = _parseFields(fieldsController.text);
                if (fields.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('请输入有效的字段')),
                  );
                  return;
                }

                final success = await widget.redisService.xAdd(
                  widget.keyName,
                  fields,
                  id: idController.text.isEmpty ? null : idController.text,
                );

                if (success != null) {
                  if (mounted) {
                    Navigator.pop(context);
                    _loadStreamData();
                  }
                } else {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('添加消息失败')),
                    );
                  }
                }
              },
              child: const Text('添加'),
            ),
          ],
        );
      },
    );
  }

  Map<String, String> _parseFields(String input) {
    final fields = <String, String>{};
    final pairs = input.split(',');
    for (final pair in pairs) {
      final parts = pair.split('=');
      if (parts.length == 2) {
        fields[parts[0].trim()] = parts[1].trim();
      }
    }
    return fields;
  }

  Future<void> _deleteEntry(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除消息 $id 吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('删除'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await widget.redisService.xDel(widget.keyName, [id]);
      if (success != null && success > 0) {
        if (mounted) {
          _loadStreamData();
        }
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}