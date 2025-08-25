import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/redis_json.dart';
import '../core/services/redis_service.dart';

class JsonEditor extends StatefulWidget {
  final String keyName;
  final RedisService redisService;

  const JsonEditor({
    Key? key,
    required this.keyName,
    required this.redisService,
  }) : super(key: key);

  @override
  State<JsonEditor> createState() => _JsonEditorState();
}

class _JsonEditorState extends State<JsonEditor> {
  dynamic _jsonData;
  bool _isLoading = false;
  final TextEditingController _pathController = TextEditingController(text: '\$');
  final TextEditingController _valueController = TextEditingController();
  final TextEditingController _queryController = TextEditingController();
  String _currentPath = '\$';

  @override
  void initState() {
    super.initState();
    _loadJsonData();
  }

  @override
  void dispose() {
    _pathController.dispose();
    _valueController.dispose();
    _queryController.dispose();
    super.dispose();
  }

  Future<void> _loadJsonData({String path = '\$'}) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final data = await widget.redisService.jsonGet(widget.keyName, path: path);
      setState(() {
        _jsonData = data;
        _currentPath = path;
        _pathController.text = path;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载JSON数据失败: $e')),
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

  Future<void> _setJsonValue(String path, dynamic value) async {
    try {
      final success = await widget.redisService.jsonSet(widget.keyName, path, value);
      if (success) {
        _loadJsonData(path: path);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('设置JSON值失败: $e')),
        );
      }
    }
  }

  Future<void> _deleteJsonPath(String path) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除路径 "$path" 吗？'),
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
      final result = await widget.redisService.jsonDel(widget.keyName, path: path);
      if (result != null && result > 0) {
        _loadJsonData();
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
        _buildPathBar(),
        const SizedBox(height: 16),
        Expanded(child: _buildJsonView()),
      ],
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'JSON: ${widget.keyName}',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => _loadJsonData(),
              tooltip: '刷新',
            ),
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: _showAddValueDialog,
              tooltip: '添加值',
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPathBar() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _pathController,
                decoration: const InputDecoration(
                  labelText: 'JSON路径',
                  hintText: '\$.path.to.value',
                ),
                onSubmitted: (path) => _loadJsonData(path: path),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () => _loadJsonData(path: _pathController.text),
              child: const Text('查询'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJsonView() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Card(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '路径: $_currentPath',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                ElevatedButton(
                  onPressed: () => _showRawJsonDialog(),
                  child: const Text('查看原始JSON'),
                ),
              ],
            ),
          ),
          Expanded(
            child: _jsonData != null
                ? _buildJsonTree(_jsonData, _currentPath)
                : const Center(child: Text('暂无数据')),
          ),
        ],
      ),
    );
  }

  Widget _buildJsonTree(dynamic data, String currentPath) {
    if (data is Map<String, dynamic>) {
      return ListView(
        children: data.entries.map((entry) => _buildJsonNode(
          entry.key,
          entry.value,
          '$currentPath.${entry.key}',
        )).toList(),
      );
    } else if (data is List) {
      return ListView.builder(
        itemCount: data.length,
        itemBuilder: (context, index) => _buildJsonNode(
          '[$index]',
          data[index],
          '$currentPath[$index]',
        ),
      );
    } else {
      return Center(
        child: Text(
          data.toString(),
          style: const TextStyle(fontFamily: 'monospace'),
        ),
      );
    }
  }

  Widget _buildJsonNode(String key, dynamic value, String path) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        title: Text(key, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          value.toString(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue),
              onPressed: () => _showEditDialog(path, value),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _deleteJsonPath(path),
            ),
          ],
        ),
        onTap: () {
          if (value is Map || value is List) {
            _pathController.text = path;
            _loadJsonData(path: path);
          }
        },
      ),
    );
  }

  void _showAddValueDialog() {
    final keyController = TextEditingController();
    final valueController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('添加JSON值'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: keyController,
                decoration: const InputDecoration(
                  labelText: '键名',
                  hintText: '输入键名',
                ),
              ),
              TextField(
                controller: valueController,
                decoration: const InputDecoration(
                  labelText: '值',
                  hintText: '输入值',
                ),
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
                final key = keyController.text.trim();
                final value = valueController.text.trim();
                
                if (key.isEmpty || value.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('请输入键和值')),
                  );
                  return;
                }

                // 尝试解析值为JSON
                dynamic jsonValue = value;
                try {
                  jsonValue = jsonDecode(value);
                } catch (_) {
                  // 保持为字符串
                }

                await _setJsonValue('$_currentPath.$key', jsonValue);
                if (mounted) {
                  Navigator.pop(context);
                }
              },
              child: const Text('添加'),
            ),
          ],
        );
      },
    );
  }

  void _showEditDialog(String path, dynamic currentValue) {
    final controller = TextEditingController(text: jsonEncode(currentValue));

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('编辑: $path'),
          content: TextField(
            controller: controller,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: '新值',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () async {
                try {
                  dynamic newValue = jsonDecode(controller.text);
                  await _setJsonValue(path, newValue);
                  if (mounted) {
                    Navigator.pop(context);
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('无效的JSON格式')),
                  );
                }
              },
              child: const Text('保存'),
            ),
          ],
        );
      },
    );
  }

  void _showRawJsonDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('原始JSON'),
          content: SizedBox(
            width: 600,
            height: 400,
            child: SelectableText(
              jsonEncode(_jsonData),
              style: const TextStyle(fontFamily: 'monospace'),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('关闭'),
            ),
            TextButton(
              onPressed: () {
                _valueController.text = jsonEncode(_jsonData);
                _showEditDialog(_currentPath, _jsonData);
                Navigator.pop(context);
              },
              child: const Text('编辑'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildJsonPathQuery() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'JSON路径查询',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _queryController,
              decoration: const InputDecoration(
                labelText: 'JSONPath查询',
                hintText: '\$.users[*].name',
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () async {
                final result = await widget.redisService.jsonGet(
                  widget.keyName,
                  path: _queryController.text,
                );
                if (mounted) {
                  setState(() {
                    _jsonData = result;
                    _currentPath = _queryController.text;
                  });
                }
              },
              child: const Text('执行查询'),
            ),
          ],
        ),
      ),
    );
  }
}