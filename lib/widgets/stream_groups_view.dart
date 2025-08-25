import 'package:flutter/material.dart';
import '../models/redis_stream.dart';
import '../core/services/redis_service.dart';

class StreamGroupsView extends StatefulWidget {
  final String keyName;
  final RedisService redisService;

  const StreamGroupsView({
    Key? key,
    required this.keyName,
    required this.redisService,
  }) : super(key: key);

  @override
  State<StreamGroupsView> createState() => _StreamGroupsViewState();
}

class _StreamGroupsViewState extends State<StreamGroupsView> {
  List<RedisStreamGroup> _groups = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadGroups();
  }

  Future<void> _loadGroups() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final groups = await widget.redisService.xInfoGroups(widget.keyName);
      setState(() {
        _groups = groups;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载消费者组失败: $e')),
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
        Expanded(child: _buildGroupsList()),
      ],
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '消费者组管理',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _loadGroups,
              tooltip: '刷新',
            ),
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: _showCreateGroupDialog,
              tooltip: '创建消费者组',
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGroupsList() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_groups.isEmpty) {
      return const Center(
        child: Text('暂无消费者组'),
      );
    }

    return ListView.builder(
      itemCount: _groups.length,
      itemBuilder: (context, index) {
        final group = _groups[index];
        return _buildGroupCard(group);
      },
    );
  }

  Widget _buildGroupCard(RedisStreamGroup group) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: ExpansionTile(
        title: Text(
          group.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '消费者: ${group.consumers} | 待处理: ${group.pending}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _deleteGroup(group.name),
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('最后投递ID: ${group.lastDeliveredId}'),
                const SizedBox(height: 16),
                _buildConsumersSection(group.name),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConsumersSection(String groupName) {
    return FutureBuilder<List<RedisStreamConsumer>>(
      future: widget.redisService.xInfoConsumers(widget.keyName, groupName),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Text('暂无消费者');
        }

        final consumers = snapshot.data!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '消费者列表:',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            ...consumers.map((consumer) => ListTile(
              title: Text(consumer.name),
              subtitle: Text(
                '待处理消息: ${consumer.pendingMessages} | 最后ID: ${consumer.lastDeliveredId}',
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () => _deleteConsumer(groupName, consumer.name),
              ),
            )),
          ],
        );
      },
    );
  }

  void _showCreateGroupDialog() {
    final groupNameController = TextEditingController();
    final idController = TextEditingController(text: '0');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('创建消费者组'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: groupNameController,
                decoration: const InputDecoration(
                  labelText: '组名',
                  hintText: '输入消费者组名称',
                ),
              ),
              TextField(
                controller: idController,
                decoration: const InputDecoration(
                  labelText: '起始ID',
                  hintText: '0 或 \$',
                ),
              ),
              CheckboxListTile(
                title: const Text('如果Stream不存在则创建'),
                value: true,
                onChanged: (value) {},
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
                final groupName = groupNameController.text.trim();
                if (groupName.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('请输入消费者组名称')),
                  );
                  return;
                }

                final success = await widget.redisService.xGroupCreate(
                  widget.keyName,
                  groupName,
                  id: idController.text,
                );

                if (success) {
                  if (mounted) {
                    Navigator.pop(context);
                    _loadGroups();
                  }
                } else {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('创建消费者组失败')),
                    );
                  }
                }
              },
              child: const Text('创建'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteGroup(String groupName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除消费者组 "$groupName" 吗？'),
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
      final success = await widget.redisService.xGroupDestroy(
        widget.keyName,
        groupName,
      );
      if (success) {
        if (mounted) {
          _loadGroups();
        }
      }
    }
  }

  Future<void> _deleteConsumer(String groupName, String consumerName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除消费者 "$consumerName" 吗？'),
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
      // 注意：这里应该使用XGROUP DELCONSUMER命令，但我们的模拟服务中没有实现
      // 实际项目中需要添加这个方法
      if (mounted) {
        _loadGroups();
      }
    }
  }
}