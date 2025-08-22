import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/services/custom_formatter_service.dart';
import '../models/custom_formatter.dart';

class FormatterSelector extends ConsumerStatefulWidget {
  final String value;
  final ValueChanged<String> onFormatted;

  const FormatterSelector({
    super.key,
    required this.value,
    required this.onFormatted,
  });

  @override
  ConsumerState<FormatterSelector> createState() => _FormatterSelectorState();
}

class _FormatterSelectorState extends ConsumerState<FormatterSelector> {
  final CustomFormatterService _formatterService = CustomFormatterService();
  List<CustomFormatter> _formatters = [];
  CustomFormatter? _selectedFormatter;
  String _formattedValue = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadFormatters();
  }

  Future<void> _loadFormatters() async {
    final builtIn = _formatterService.getBuiltInFormatters();
    final custom = await _formatterService.getFormatters();
    setState(() {
      _formatters = [...builtIn, ...custom];
    });
  }

  @override
  void didUpdateWidget(FormatterSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value && _selectedFormatter != null) {
      _applyFormatter();
    }
  }

  Future<void> _applyFormatter() async {
    if (_selectedFormatter == null) return;

    setState(() => _isLoading = true);
    try {
      final result = await _formatterService.applyFormatter(_selectedFormatter!, widget.value);
      setState(() {
        _formattedValue = result;
        widget.onFormatted(result);
      });
    } catch (e) {
      setState(() {
        _formattedValue = '格式化错误: $e';
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('格式化器: ', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(width: 8),
            Expanded(
              child: ComboBox<CustomFormatter?>(
                value: _selectedFormatter,
                placeholder: const Text('选择格式化器'),
                items: [
                  const ComboBoxItem<CustomFormatter?>(
                    value: null,
                    child: Text('无格式化'),
                  ),
                  ..._formatters.map((formatter) => ComboBoxItem<CustomFormatter?>(
                    value: formatter,
                    child: Text(formatter.name),
                  )),
                ],
                onChanged: (formatter) {
                  setState(() {
                    _selectedFormatter = formatter;
                    if (formatter != null) {
                      _applyFormatter();
                    } else {
                      _formattedValue = widget.value;
                      widget.onFormatted(widget.value);
                    }
                  });
                },
              ),
            ),
            const SizedBox(width: 8),
            Button(
              child: const Text('管理'),
              onPressed: () => _openFormatterManager(),
            ),
          ],
        ),
        if (_selectedFormatter != null) ...[
          const SizedBox(height: 8),
          if (_isLoading)
            const ProgressBar()
          else
            Text(
              _selectedFormatter!.description,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[60],
              ),
            ),
        ],
      ],
    );
  }

  void _openFormatterManager() {
    // 在实际应用中，这里可以导航到格式化器管理页面
    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        title: const Text('格式化器管理'),
        content: const Text('格式化器管理页面将在应用中集成'),
        actions: [
          Button(
            child: const Text('确定'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}