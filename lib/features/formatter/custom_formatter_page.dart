import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/custom_formatter_service.dart';
import '../../models/custom_formatter.dart';

class CustomFormatterPage extends ConsumerStatefulWidget {
  const CustomFormatterPage({super.key});

  @override
  ConsumerState<CustomFormatterPage> createState() => _CustomFormatterPageState();
}

class _CustomFormatterPageState extends ConsumerState<CustomFormatterPage> {
  final CustomFormatterService _formatterService = CustomFormatterService();
  List<CustomFormatter> _formatters = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadFormatters();
  }

  Future<void> _loadFormatters() async {
    setState(() => _isLoading = true);
    try {
      final builtIn = _formatterService.getBuiltInFormatters();
      final custom = await _formatterService.getFormatters();
      setState(() {
        _formatters = [...builtIn, ...custom];
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldPage(
      header: PageHeader(
        title: const Text('自定义格式化器'),
        commandBar: CommandBar(
          primaryItems: [
            CommandBarButton(
              icon: const Icon(FluentIcons.add),
              label: const Text('新建'),
              onPressed: () => _showCreateDialog(),
            ),
            CommandBarButton(
              icon: const Icon(FluentIcons.refresh),
              label: const Text('刷新'),
              onPressed: _isLoading ? null : _loadFormatters,
            ),
          ],
        ),
      ),
      content: _isLoading
          ? const Center(child: ProgressRing())
          : _buildContent(),
    );
  }

  Widget _buildContent() {
    if (_formatters.isEmpty) {
      return const Center(
        child: Text('暂无格式化器，点击"新建"创建'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _formatters.length,
      itemBuilder: (context, index) {
        final formatter = _formatters[index];
        return _buildFormatterCard(formatter);
      },
    );
  }

  Widget _buildFormatterCard(CustomFormatter formatter) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(formatter.name),
        subtitle: Text(formatter.description),
        leading: Icon(_getFormatterIcon(formatter.type)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!formatter.isBuiltIn)
              IconButton(
                icon: const Icon(FluentIcons.edit),
                onPressed: () => _showEditDialog(formatter),
              ),
            if (!formatter.isBuiltIn)
              IconButton(
                icon: const Icon(FluentIcons.delete),
                onPressed: () => _deleteFormatter(formatter),
              ),
            IconButton(
              icon: const Icon(FluentIcons.play),
              onPressed: () => _showTestDialog(formatter),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getFormatterIcon(FormatterType type) {
    switch (type) {
      case FormatterType.script:
        return FluentIcons.code;
      case FormatterType.external:
        return FluentIcons.command_prompt;
      case FormatterType.template:
        return FluentIcons.fabric_text_highlight;
    }
  }

  void _showCreateDialog() {
    _showFormatterDialog(null);
  }

  void _showEditDialog(CustomFormatter formatter) {
    _showFormatterDialog(formatter);
  }

  void _showFormatterDialog(CustomFormatter? existing) {
    final isEdit = existing != null;
    final nameController = TextEditingController(text: existing?.name ?? '');
    final descriptionController = TextEditingController(text: existing?.description ?? '');
    final scriptController = TextEditingController(text: existing?.script ?? '');
    final externalCommandController = TextEditingController(text: existing?.externalCommand ?? '');
    final templateController = TextEditingController(text: existing?.template ?? '');
    final parametersController = TextEditingController(
      text: existing?.parameters.join(', ') ?? '',
    );

    FormatterType selectedType = existing?.type ?? FormatterType.template;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => ContentDialog(
          title: Text(isEdit ? '编辑格式化器' : '新建格式化器'),
          content: SizedBox(
            width: 500,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextBox(
                  header: '名称',
                  controller: nameController,
                  placeholder: '格式化器名称',
                ),
                const SizedBox(height: 16),
                TextBox(
                  header: '描述',
                  controller: descriptionController,
                  placeholder: '格式化器描述',
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                const Text('类型'),
                ComboBox<FormatterType>(
                  value: selectedType,
                  items: FormatterType.values.map((type) => ComboBoxItem<FormatterType>(
                    value: type,
                    child: Text(_getFormatterTypeName(type)),
                  )).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => selectedType = value);
                    }
                  },
                ),
                const SizedBox(height: 16),
                if (selectedType == FormatterType.script)
                  TextBox(
                    header: '脚本代码',
                    controller: scriptController,
                    placeholder: '输入脚本代码',
                    maxLines: 5,
                  ),
                if (selectedType == FormatterType.external)
                  TextBox(
                    header: '外部命令',
                    controller: externalCommandController,
                    placeholder: '输入外部程序命令',
                  ),
                if (selectedType == FormatterType.template)
                  TextBox(
                    header: '模板',
                    controller: templateController,
                    placeholder: '输入模板内容',
                    maxLines: 3,
                  ),
                if (selectedType != FormatterType.script)
                  TextBox(
                    header: '参数',
                    controller: parametersController,
                    placeholder: '参数1, 参数2, 参数3...',
                  ),
              ],
            ),
          ),
          actions: [
            Button(
              child: const Text('取消'),
              onPressed: () => Navigator.pop(context),
            ),
            FilledButton(
              child: const Text('保存'),
              onPressed: () async {
                final formatter = CustomFormatter(
                  id: existing?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                  name: nameController.text,
                  description: descriptionController.text,
                  type: selectedType,
                  script: selectedType == FormatterType.script ? scriptController.text : null,
                  externalCommand: selectedType == FormatterType.external ? externalCommandController.text : null,
                  template: selectedType == FormatterType.template ? templateController.text : null,
                  parameters: parametersController.text
                      .split(',')
                      .map((p) => p.trim())
                      .where((p) => p.isNotEmpty)
                      .toList(),
                );

                await _formatterService.saveFormatter(formatter);
                if (context.mounted) {
                  Navigator.pop(context);
                  _loadFormatters();
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  String _getFormatterTypeName(FormatterType type) {
    switch (type) {
      case FormatterType.script:
        return '脚本';
      case FormatterType.external:
        return '外部程序';
      case FormatterType.template:
        return '模板';
    }
  }

  void _deleteFormatter(CustomFormatter formatter) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => ContentDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除格式化器 "${formatter.name}" 吗？'),
        actions: [
          Button(
            child: const Text('取消'),
            onPressed: () => Navigator.pop(context, false),
          ),
          FilledButton(
            child: const Text('删除'),
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );

    if (result == true) {
      await _formatterService.deleteFormatter(formatter.id);
      _loadFormatters();
    }
  }

  void _showTestDialog(CustomFormatter formatter) {
    final inputController = TextEditingController();
    final outputController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        title: const Text('测试格式化器'),
        content: SizedBox(
          width: 600,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextBox(
                header: '输入',
                controller: inputController,
                placeholder: '输入测试数据',
                maxLines: 5,
              ),
              const SizedBox(height: 16),
              TextBox(
                header: '输出',
                controller: outputController,
                placeholder: '格式化结果将显示在这里',
                maxLines: 10,
                readOnly: true,
              ),
            ],
          ),
        ),
        actions: [
          Button(
            child: const Text('取消'),
            onPressed: () => Navigator.pop(context),
          ),
          FilledButton(
            child: const Text('测试'),
            onPressed: () async {
              try {
                final result = await _formatterService.applyFormatter(
                  formatter,
                  inputController.text,
                );
                setState(() {
                  outputController.text = result;
                });
              } catch (e) {
                outputController.text = '错误: $e';
              }
            },
          ),
        ],
      ),
    );
  }
}