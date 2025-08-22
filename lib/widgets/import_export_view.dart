import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';
import '../core/providers/providers.dart';
import '../core/services/import_export_service.dart';

class ImportExportView extends ConsumerStatefulWidget {
  const ImportExportView({super.key});

  @override
  ConsumerState<ImportExportView> createState() => _ImportExportViewState();
}

class _ImportExportViewState extends ConsumerState<ImportExportView> {
  late final ImportExportService _importExportService;
  bool _isLoading = false;
  String _pattern = '*';
  String _exportFormat = 'json';
  int _exportCount = 0;
  List<Map<String, dynamic>> _previewData = [];
  List<String> _sampleKeys = [];

  @override
  void initState() {
    super.initState();
    _importExportService = ImportExportService(ref.read(redisServiceProvider));
    _loadPreview();
  }

  Future<void> _loadPreview() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final preview = await _importExportService.getExportPreview(_pattern);
      setState(() {
        _exportCount = preview['total'] as int;
        _previewData = List<Map<String, dynamic>>.from(preview['preview']);
        _sampleKeys = List<String>.from(preview['sample_keys']);
      });
    } catch (e) {
      if (mounted) {
        displayInfoBar(context, builder: (context, close) {
          return InfoBar(
            title: const Text('错误'),
            content: Text('获取预览失败: $e'),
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

  @override
  Widget build(BuildContext context) {
    return ScaffoldPage(
      header: PageHeader(
        title: const Text('导入/导出'),
        commandBar: CommandBar(
          primaryItems: [
            CommandBarButton(
              icon: const Icon(FluentIcons.refresh),
              label: const Text('刷新'),
              onPressed: _isLoading ? null : _loadPreview,
            ),
          ],
        ),
      ),
      content: Row(
        children: [
          Expanded(
            flex: 1,
            child: _buildExportSection(),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 1,
            child: _buildImportSection(),
          ),
        ],
      ),
    );
  }

  Widget _buildExportSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('导出数据', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 16),
            TextBox(
              header: '模式过滤',
              placeholder: '输入模式 (如: user:*, cache:*)',
              controller: TextEditingController(text: _pattern),
              onChanged: (value) {
                setState(() {
                  _pattern = value;
                });
              },
            ),
            const SizedBox(height: 16),
            ComboBox<String>(
              header: '格式',
              value: _exportFormat,
              items: const [
                ComboBoxItem(value: 'json', child: Text('JSON')),
                ComboBoxItem(value: 'csv', child: Text('CSV')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _exportFormat = value;
                  });
                }
              },
            ),
            const SizedBox(height: 16),
            Text('将导出 $_exportCount 个键值'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _isLoading ? null : _exportData,
              child: const Text('导出数据'),
            ),
            const SizedBox(height: 16),
            const Text('预览:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Expanded(
              child: _isLoading
                  ? const Center(child: ProgressRing())
                  : _buildPreviewList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImportSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('导入数据', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 16),
            _buildImportOptions(),
            const SizedBox(height: 16),
            const Text('数据库信息:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            _buildDatabaseInfo(),
          ],
        ),
      ),
    );
  }

  Widget _buildImportOptions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FilledButton(
          onPressed: _importFromFile,
          child: const Text('从文件导入'),
        ),
        const SizedBox(height: 8),
        Button(
          onPressed: _showBackupDialog,
          child: const Text('备份数据库'),
        ),
        const SizedBox(height: 8),
        Button(
          onPressed: _showRestoreDialog,
          child: const Text('恢复数据库'),
        ),
      ],
    );
  }

  Widget _buildPreviewList() {
    if (_previewData.isEmpty) {
      return const Center(child: Text('暂无数据'));
    }

    return ListView.builder(
      itemCount: _previewData.length,
      itemBuilder: (context, index) {
        final item = _previewData[index];
        return _buildPreviewItem(item);
      },
    );
  }

  Widget _buildPreviewItem(Map<String, dynamic> item) {
    return ListTile(
      title: Text(item['key']),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('类型: ${item['type']}'),
          Text('TTL: ${item['ttl']}'),
        ],
      ),
    );
  }

  Widget _buildDatabaseInfo() {
    return FutureBuilder(
      future: _importExportService.getDatabaseInfo(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: ProgressRing());
        }

        if (snapshot.hasError) {
          return Text('错误: ${snapshot.error}');
        }

        final dbInfo = snapshot.data as Map<String, dynamic>;
        if (dbInfo.isEmpty) {
          return const Text('暂无数据库信息');
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: dbInfo.entries.map((entry) {
            return Text('${entry.key}: ${entry.value}');
          }).toList(),
        );
      },
    );
  }

  Future<void> _exportData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final data = await _importExportService.exportKeysByPattern(_pattern);
      String content;
      String filename;

      if (_exportFormat == 'json') {
        content = await _importExportService.exportToJson(data);
        filename = 'redis_export_${DateTime.now().millisecondsSinceEpoch}.json';
      } else {
        content = await _importExportService.exportToCSV(data);
        filename = 'redis_export_${DateTime.now().millisecondsSinceEpoch}.csv';
      }

      _downloadFile(filename, content);

      if (mounted) {
        displayInfoBar(context, builder: (context, close) {
          return InfoBar(
            title: const Text('成功'),
            content: Text('已导出 ${data.length} 个键值'),
            severity: InfoBarSeverity.success,
          );
        });
      }
    } catch (e) {
      if (mounted) {
        displayInfoBar(context, builder: (context, close) {
          return InfoBar(
            title: const Text('错误'),
            content: Text('导出失败: $e'),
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

  Future<void> _importFromFile() async {
    // 在实际应用中，这里应该打开文件选择器
    // 简化处理：使用文本输入
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        title: const Text('导入数据'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('粘贴JSON数据:'),
            const SizedBox(height: 16),
            TextBox(
              controller: controller,
              maxLines: 10,
              placeholder: '粘贴JSON格式的数据...',
            ),
          ],
        ),
        actions: [
          Button(
            child: const Text('取消'),
            onPressed: () => Navigator.pop(context),
          ),
          FilledButton(
            child: const Text('导入'),
            onPressed: () async {
              final jsonData = controller.text;
              if (jsonData.isNotEmpty) {
                try {
                  final results = await _importExportService.importFromJson(jsonData);
                  
                  if (mounted) {
                    Navigator.pop(context);
                    displayInfoBar(context, builder: (context, close) {
                      return InfoBar(
                        title: const Text('成功'),
                        content: Text('已导入 ${results.length} 个键值'),
                        severity: InfoBarSeverity.success,
                      );
                    });
                    
                    _loadPreview();
                  }
                } catch (e) {
                  if (mounted) {
                    displayInfoBar(context, builder: (context, close) {
                      return InfoBar(
                        title: const Text('错误'),
                        content: Text('导入失败: $e'),
                        severity: InfoBarSeverity.error,
                      );
                    });
                  }
                }
              }
            },
          ),
        ],
      ),
    );
  }

  Future<void> _showBackupDialog() async {
    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        title: const Text('备份数据库'),
        content: const Text('确定要备份整个数据库吗？'),
        actions: [
          Button(
            child: const Text('取消'),
            onPressed: () => Navigator.pop(context),
          ),
          FilledButton(
            child: const Text('备份'),
            onPressed: () async {
              try {
                final backup = await _importExportService.backupDatabase();
                final filename = 'redis_backup_${DateTime.now().millisecondsSinceEpoch}.json';
                _downloadFile(filename, backup);
                
                if (mounted) {
                  Navigator.pop(context);
                  displayInfoBar(context, builder: (context, close) {
                    return InfoBar(
                      title: const Text('成功'),
                      content: const Text('数据库备份完成'),
                      severity: InfoBarSeverity.success,
                    );
                  });
                }
              } catch (e) {
                if (mounted) {
                  displayInfoBar(context, builder: (context, close) {
                    return InfoBar(
                      title: const Text('错误'),
                      content: Text('备份失败: $e'),
                      severity: InfoBarSeverity.error,
                    );
                  });
                }
              }
            },
          ),
        ],
      ),
    );
  }

  Future<void> _showRestoreDialog() async {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        title: const Text('恢复数据库'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('粘贴备份数据:'),
            const SizedBox(height: 16),
            TextBox(
              controller: controller,
              maxLines: 10,
              placeholder: '粘贴备份JSON数据...',
            ),
          ],
        ),
        actions: [
          Button(
            child: const Text('取消'),
            onPressed: () => Navigator.pop(context),
          ),
          FilledButton(
            child: const Text('恢复'),
            onPressed: () async {
              final backupData = controller.text;
              if (backupData.isNotEmpty) {
                try {
                  final results = await _importExportService.restoreDatabase(backupData);
                  
                  if (mounted) {
                    Navigator.pop(context);
                    displayInfoBar(context, builder: (context, close) {
                      return InfoBar(
                        title: const Text('成功'),
                        content: Text('已恢复 ${results.length} 个键值'),
                        severity: InfoBarSeverity.success,
                      );
                    });
                    
                    _loadPreview();
                  }
                } catch (e) {
                  if (mounted) {
                    displayInfoBar(context, builder: (context, close) {
                      return InfoBar(
                        title: const Text('错误'),
                        content: Text('恢复失败: $e'),
                        severity: InfoBarSeverity.error,
                      );
                    });
                  }
                }
              }
            },
          ),
        ],
      ),
    );
  }

  void _downloadFile(String filename, String content) {
    final blob = Uri.dataFromString(
      content,
      mimeType: filename.endsWith('.json') ? 'application/json' : 'text/csv',
      encoding: utf8,
    );
    
    // 在实际应用中，这里应该触发文件下载
    // 在桌面应用中，可以保存到本地文件
  }
}