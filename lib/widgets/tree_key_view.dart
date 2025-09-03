import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/redis_key.dart';
import '../core/services/redis_service.dart';

class TreeKeyView extends ConsumerStatefulWidget {
  final RedisService redisService;
  final Function(String) onKeySelected;
  final String separator;
  final List<RedisKey> keys;

  const TreeKeyView({
    super.key,
    required this.redisService,
    required this.onKeySelected,
    this.separator = ':',
    required this.keys,
  });

  @override
  ConsumerState<TreeKeyView> createState() => _TreeKeyViewState();
}

class _TreeKeyViewState extends ConsumerState<TreeKeyView> {
  late Map<String, TreeNode> _treeData = {};
  bool _isLoading = false;
  String _searchPattern = '*';
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _separatorController = TextEditingController(text: ':');
  bool _showCounts = true;

  @override
  void initState() {
    super.initState();
    _separatorController.text = widget.separator;
    _buildTree(widget.keys);
  }

  @override
  void didUpdateWidget(TreeKeyView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.keys != widget.keys) {
      _buildTree(widget.keys);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _separatorController.dispose();
    super.dispose();
  }

  Future<void> _loadKeys() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final keys = await widget.redisService.getKeys(pattern: _searchPattern);
      _buildTree(keys);
    } catch (e) {
      // 处理错误
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _buildTree(List<RedisKey> keys) {
    final tree = <String, TreeNode>{};
    final separator = _separatorController.text;

    for (final key in keys) {
      final parts = key.key.split(separator);
      var currentLevel = tree;
      var currentPath = '';

      for (var i = 0; i < parts.length; i++) {
        final part = parts[i];
        final isLeaf = i == parts.length - 1;
        
        if (currentPath.isEmpty) {
          currentPath = part;
        } else {
          currentPath = '$currentPath$separator$part';
        }

        if (!currentLevel.containsKey(part)) {
          currentLevel[part] = TreeNode(
            name: part,
            fullPath: currentPath,
            isLeaf: isLeaf,
            key: isLeaf ? key : null,
            children: {},
          );
        }

        if (!isLeaf) {
          currentLevel = currentLevel[part]!.children;
        } else {
          currentLevel[part]!.key = key;
        }
      }
    }

    setState(() {
      _treeData = tree;
    });
  }

  void _refreshTree() {
    _loadKeys();
  }

  void _toggleShowCounts() {
    setState(() {
      _showCounts = !_showCounts;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildHeader(),
        const SizedBox(height: 8),
        Expanded(
          child: _isLoading
              ? const Center(child: ProgressRing())
              : _buildTreeView(),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(8.0),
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
                  placeholder: '搜索模式 (例如: user:*)',
                  onSubmitted: (value) {
                    _searchPattern = value.isEmpty ? '*' : value;
                    _loadKeys();
                  },
                ),
              ),
              IconButton(
                icon: const Icon(FluentIcons.search),
                onPressed: () {
                  _searchPattern = _searchController.text.isEmpty ? '*' : _searchController.text;
                  _loadKeys();
                },
              ),
              IconButton(
                icon: const Icon(FluentIcons.refresh),
                onPressed: _refreshTree,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              SizedBox(
                width: 100,
                child: TextBox(
                  controller: _separatorController,
                  placeholder: '分隔符',
                  onSubmitted: (value) {
                    if (value.isNotEmpty) {
                      _buildTree(_flattenTree(_treeData));
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              ToggleSwitch(
                checked: _showCounts,
                onChanged: (value) => _toggleShowCounts(),
                content: Text('显示数量'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<RedisKey> _flattenTree(Map<String, TreeNode> tree) {
    final keys = <RedisKey>[];
    for (final node in tree.values) {
      keys.addAll(_getAllKeys(node));
    }
    return keys;
  }

  List<RedisKey> _getAllKeys(TreeNode node) {
    final keys = <RedisKey>[];
    if (node.isLeaf && node.key != null) {
      keys.add(node.key!);
    }
    for (final child in node.children.values) {
      keys.addAll(_getAllKeys(child));
    }
    return keys;
  }

  Widget _buildTreeView() {
    if (_treeData.isEmpty) {
      return Center(
        child: Text(
          '没有找到匹配的键',
          style: FluentTheme.of(context).typography.body,
        ),
      );
    }

    return TreeView(
      selectionMode: TreeViewSelectionMode.single,
      items: _buildTreeItems(_treeData),
      onItemInvoked: (item, reason) async {
        final node = item.value as TreeNode;
        if (node.isLeaf && node.key != null) {
          widget.onKeySelected(node.key!.key);
        }
      },
    );
  }

  List<TreeViewItem> _buildTreeItems(Map<String, TreeNode> nodes) {
    final items = <TreeViewItem>[];
    for (final entry in nodes.entries) {
      final node = entry.value;
      final item = TreeViewItem(
        content: Row(
          children: [
            Icon(node.isLeaf 
                ? FluentIcons.file_code 
                : FluentIcons.folder_horizontal),
            const SizedBox(width: 8),
            Text(node.name),
            if (_showCounts && !node.isLeaf) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.grey[30],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _getNodeCount(node).toString(),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[150],
                  ),
                ),
              ),
            ],
          ],
        ),
        value: node,
        children: node.isLeaf ? [] : _buildTreeItems(node.children),
      );
      items.add(item);
    }
    return items;
  }

  int _getNodeCount(TreeNode node) {
    if (node.isLeaf) {
      return 1;
    }
    int count = 0;
    for (final child in node.children.values) {
      count += _getNodeCount(child);
    }
    return count;
  }
}

class TreeNode {
  final String name;
  final String fullPath;
  final bool isLeaf;
  RedisKey? key;
  final Map<String, TreeNode> children;

  TreeNode({
    required this.name,
    required this.fullPath,
    required this.isLeaf,
    this.key,
    required this.children,
  });
}