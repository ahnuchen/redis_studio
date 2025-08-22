import 'package:fluent_ui/fluent_ui.dart';
import '../core/localization/app_localizations.dart';

class TreeSettingsDialog extends StatefulWidget {
  final String currentSeparator;
  final bool showCounts;
  final Function(String, bool) onSettingsChanged;

  const TreeSettingsDialog({
    super.key,
    required this.currentSeparator,
    required this.showCounts,
    required this.onSettingsChanged,
  });

  @override
  State<TreeSettingsDialog> createState() => _TreeSettingsDialogState();
}

class _TreeSettingsDialogState extends State<TreeSettingsDialog> {
  late String _separator;
  late bool _showCounts;
  final TextEditingController _separatorController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _separator = widget.currentSeparator;
    _showCounts = widget.showCounts;
    _separatorController.text = _separator;
  }

  @override
  void dispose() {
    _separatorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ContentDialog(
      title: Text('树形视图设置'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextBox(
            placeholder: '键分隔符',
            controller: _separatorController,
            onChanged: (value) {
              setState(() {
                _separator = value;
              });
            },
          ),
          const SizedBox(height: 16),
          InfoBar(
            title: Text('提示'),
            content: Text('分隔符将用于分割键名以创建树形结构'),
            severity: InfoBarSeverity.info,
          ),
          const SizedBox(height: 16),
          ToggleSwitch(
            checked: _showCounts,
            onChanged: (value) {
              setState(() {
                _showCounts = value;
              });
            },
            content: Text('显示节点数量'),
          ),
        ],
      ),
      actions: [
        Button(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(AppLocalizations.of(context)!.cancel),
        ),
        FilledButton(
          onPressed: () {
            widget.onSettingsChanged(_separator, _showCounts);
            Navigator.of(context).pop();
          },
          child: Text(AppLocalizations.of(context)!.save),
        ),
      ],
    );
  }
}