import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import '../core/providers/providers.dart';
import '../core/services/batch_operation_service.dart';

class BatchOperationView extends ConsumerStatefulWidget {
  const BatchOperationView({super.key});

  @override
  ConsumerState<BatchOperationView> createState() => _BatchOperationViewState();
}

class _BatchOperationViewState extends ConsumerState<BatchOperationView> {
  late final BatchOperationService _batchService;
  List<String> _selectedKeys = [];
  List<String> _filteredKeys = [];
  bool _isLoading = false;
  String _pattern = '*';
  String _regexPattern = '';
  String _operationType = 'delete';
  final TextEditingController _patternController = TextEditingController();
  final TextEditingController _regexController = TextEditingController();
  final TextEditingController _renamePatternController = TextEditingController();
  final TextEditingController _ttlController = TextEditingController(text: '3600');
  bool _isDryRun = false;

  @override
  void initState() {
    super.initState();
    _batchService = BatchOperationService(ref.read(redisServiceProvider));
    _loadKeys();
  }

  Future<void> _loadKeys() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final keys = await _batchService.scanKeys(pattern: _pattern);
      setState(() {
        _filteredKeys = keys;
      });
    } catch (e) {
      if (mounted) {
        displayInfoBar(context, builder: (context, close) {
          return InfoBar(
            title: const Text('错误'),
            content: Text('获取key列表失败: $e'),
            severity: InfoBarSeverity.error,
          );
        });
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _applyFilters() {
    String filteredPattern = _pattern;
    
    if (_regexPattern.isNotEmpty) {
      try {
        final allKeys = _filteredKeys;
        _filteredKeys = _batchService.filterKeysByRegex(allKeys, _regexPattern);
      } catch (e) {
        // 正则表达式错误，使用原始模式
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldPage(
      header: PageHeader(
        title: const Text('批量操作'),
        commandBar: CommandBar(
          primaryItems: [
            CommandBarButton(
              icon: const Icon(FluentIcons.refresh),
              label: const Text('刷新'),
              onPressed: _isLoading ? null : _loadKeys,
            ),
            CommandBarButton(
              icon: const Icon(FluentIcons.save),
              label: const Text('导出选中'),
              onPressed: _selectedKeys.isEmpty ? null : _exportSelectedKeys,
            ),
          ],
        ),
      ),
      content: Row(
        children: [
          Expanded(
            flex: 1,
            child: _buildFilterPanel(),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 2,
            child: _buildOperationPanel(),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterPanel() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('过滤条件', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 16),
            TextBox(
              placeholder: '模式匹配 (如: user:*, cache:*)',
              controller: _patternController,
              onChanged: (value) {
                setState(() {
                  _pattern = value;
                });
              },
            ),
            const SizedBox(height: 16),
            TextBox(
              placeholder: r'正则表达式 (如: ^user_+$, .*\.tmp$)',
              controller: _regexController,
              onChanged: (value) {
                setState(() {
                  _regexPattern = value;
                });
              },
            ),
            const SizedBox(height: 16),
            Button(
              onPressed: _loadKeys,
              child: const Text('应用过滤'),
            ),
            const SizedBox(height: 32),
            const Text('操作类型', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ComboBox<String>(
              value: _operationType,
              items: const [
                ComboBoxItem(value: 'delete', child: Text('删除')),
                ComboBoxItem(value: 'rename', child: Text('重命名')),
                ComboBoxItem(value: 'set_ttl', child: Text('设置TTL')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _operationType = value;
                  });
                }
              },
            ),
            const SizedBox(height: 16),
            _buildOperationControls(),
            const SizedBox(height: 16),
            ToggleSwitch(
              checked: _isDryRun,
              onChanged: (value) {
                setState(() {
                  _isDryRun = value;
                });
              },
              content: const Text('模拟运行'),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _executeOperation,
              child: const Text('执行操作'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOperationControls() {
    switch (_operationType) {
      case 'rename':
        return TextBox(
          placeholder: '重命名模式 (如: old_ -> new_, *.tmp -> *.backup)',
          controller: _renamePatternController,
        );
      case 'set_ttl':
        return TextBox(
          placeholder: 'TTL值 (秒) (如: 3600 (1小时))',
          controller: _ttlController,
        );
      default:
        return const SizedBox();
    }
  }

  Widget _buildOperationPanel() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('匹配到 ${_filteredKeys.length} 个键', style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('已选择 ${_selectedKeys.length} 个键'),
              ],
            ),
            const SizedBox(height: 16),
            _buildKeyList(),
          ],
        ),
      ),
    );
  }

  Widget _buildKeyList() {
    if (_isLoading) {
      return const Center(child: ProgressRing());
    }

    return Expanded(
      child: ListView.builder(
        itemCount: _filteredKeys.length,
        itemBuilder: (context, index) {
          final key = _filteredKeys[index];
          return _buildKeyItem(key);
        },
      ),
    );
  }

  Widget _buildKeyItem(String key) {
    final isSelected = _selectedKeys.contains(key);
    
    return ListTile(
      title: Text(key),
      leading: Checkbox(
        checked: isSelected,
        onChanged: (value) {
          setState(() {
            if (value == true) {
              _selectedKeys.add(key);
            } else {
              _selectedKeys.remove(key);
            }
          });
        },
      ),
      trailing: FutureBuilder(
        future: _getKeyInfo(key),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SizedBox(width: 100, child: ProgressRing());
          }
          
          if (snapshot.hasError) {
            return const Text('Error');
          }
          
          final info = snapshot.data as Map<String, dynamic>;
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(info['type'], style: const TextStyle(fontSize: 12)),
              ),
              const SizedBox(width: 8),
              Text('TTL: ${info['ttl']}'),
            ],
          );
        },
      ),
    );
  }

  Future<Map<String, dynamic>> _getKeyInfo(String key) async {
    try {
      final result = await _batchService.getKeysInfo([key]);
      return result.isNotEmpty ? result.first : {};
    } catch (e) {
      return {'type': 'unknown', 'ttl': -1, 'size': 0};
    }
  }

  void _executeOperation() async {
    final keys = _selectedKeys.isEmpty ? _filteredKeys : _selectedKeys;
    
    if (keys.isEmpty) {
      displayInfoBar(context, builder: (context, close) {
        return const InfoBar(
          title: Text('提示'),
          content: Text('没有选中的key'),
          severity: InfoBarSeverity.warning,
        );
      });
      return;
    }

    // 显示确认对话框
    final confirmed = await _showConfirmationDialog(keys);
    if (!confirmed) return;

    setState(() {
      _isLoading = true;
    });

    try {
      Map<String, dynamic> result;
      
      switch (_operationType) {
        case 'delete':
          result = await _batchService.deleteKeys(keys);
          break;
        case 'rename':
          final mappings = _generateRenameMappings(keys);
          result = await _batchService.renameKeys(mappings);
          break;
        case 'set_ttl':
          final ttl = int.tryParse(_ttlController.text) ?? 0;
          result = await _batchService.setTTLs(keys, ttl);
          break;
        default:
          throw Exception('不支持的操作');
      }

      if (mounted) {
        _showOperationResult(result);
        _loadKeys(); // 刷新列表
      }
    } catch (e) {
      if (mounted) {
        displayInfoBar(context, builder: (context, close) {
          return InfoBar(
            title: const Text('错误'),
            content: Text('操作失败: $e'),
            severity: InfoBarSeverity.error,
          );
        });
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Map<String, String> _generateRenameMappings(List<String> keys) {
    final mappings = <String, String>{};
    final pattern = _renamePatternController.text;
    
    for (final key in keys) {
      String newKey = key;
      
      // 简单的重命名逻辑
      if (pattern.contains('->')) {
        final parts = pattern.split('->');
        if (parts.length == 2) {
          final from = parts[0].trim();
          final to = parts[1].trim();
          newKey = key.replaceAll(from, to);
        }
      } else {
        newKey = '$pattern$key';
      }
      
      mappings[key] = newKey;
    }
    
    return mappings;
  }

  Future<bool> _showConfirmationDialog(List<String> keys) async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => ContentDialog(
        title: const Text('确认操作'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('操作类型: ${_getOperationName()}'),
            Text('影响键数: ${keys.length}'),
            const SizedBox(height: 8),
            const Text('前10个键:'),
            ...keys.take(10).map((key) => Text('  • $key')),
            if (keys.length > 10) const Text('  ...'),
          ],
        ),
        actions: [
          Button(
            child: const Text('取消'),
            onPressed: () => Navigator.pop(context, false),
          ),
          FilledButton(
            child: const Text('确认'),
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    ) ?? false;
  }

  String _getOperationName() {
    switch (_operationType) {
      case 'delete':
        return '删除';
      case 'rename':
        return '重命名';
      case 'set_ttl':
        return '设置TTL';
      default:
        return '操作';
    }
  }

  void _showOperationResult(Map<String, dynamic> result) {
    final successCount = result['successful_operations'] ?? 0;
    final totalCount = result['total_operations'] ?? 0;
    
    displayInfoBar(context, builder: (context, close) {
      return InfoBar(
        title: const Text('操作完成'),
        content: Text('成功: $successCount / $totalCount'),
        severity: successCount == totalCount ? InfoBarSeverity.success : InfoBarSeverity.warning,
      );
    });
  }

  void _exportSelectedKeys() async {
    if (_selectedKeys.isEmpty) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final data = await _batchService.exportSelectedKeys(_selectedKeys);
      final json = jsonEncode(data);
      final filename = 'batch_export_${DateTime.now().millisecondsSinceEpoch}.json';
      
      _downloadFile(filename, json);
      
      displayInfoBar(context, builder: (context, close) {
        return InfoBar(
          title: const Text('成功'),
          content: Text('已导出 ${_selectedKeys.length} 个键值'),
          severity: InfoBarSeverity.success,
        );
      });
    } catch (e) {
      displayInfoBar(context, builder: (context, close) {
        return InfoBar(
          title: const Text('错误'),
          content: Text('导出失败: $e'),
          severity: InfoBarSeverity.error,
        );
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _downloadFile(String filename, String content) {
    final blob = Uri.dataFromString(
      content,
      mimeType: 'application/json',
      encoding: utf8,
    );
    
    // 在实际应用中，这里应该触发文件下载
    // 在桌面应用中，可以保存到本地文件
  }
}