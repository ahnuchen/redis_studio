import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/redis_sentinel.dart';
import '../core/localization/app_localizations.dart';

class SentinelConfigDialog extends ConsumerStatefulWidget {
  final RedisSentinel? initialConfig;

  const SentinelConfigDialog({super.key, this.initialConfig});

  @override
  ConsumerState<SentinelConfigDialog> createState() => _SentinelConfigDialogState();
}

class _SentinelConfigDialogState extends ConsumerState<SentinelConfigDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _hostController = TextEditingController();
  final _portController = TextEditingController(text: '6379');
  final _passwordController = TextEditingController();
  final _databaseController = TextEditingController(text: '0');
  final List<TextEditingController> _sentinelHostControllers = [];
  final List<TextEditingController> _sentinelPortControllers = [];

  @override
  void initState() {
    super.initState();
    if (widget.initialConfig != null) {
      _nameController.text = widget.initialConfig!.name;
      _hostController.text = widget.initialConfig!.host;
      _portController.text = widget.initialConfig!.port.toString();
      _passwordController.text = widget.initialConfig!.password ?? '';
      _databaseController.text = widget.initialConfig!.database.toString();

      for (final sentinel in widget.initialConfig!.sentinels) {
        _sentinelHostControllers.add(TextEditingController(text: sentinel.host));
        _sentinelPortControllers.add(TextEditingController(text: sentinel.port.toString()));
      }
    } else {
      // 添加默认的哨兵节点
      _sentinelHostControllers.add(TextEditingController(text: 'localhost'));
      _sentinelPortControllers.add(TextEditingController(text: '26379'));
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _hostController.dispose();
    _portController.dispose();
    _passwordController.dispose();
    _databaseController.dispose();
    for (final controller in _sentinelHostControllers) {
      controller.dispose();
    }
    for (final controller in _sentinelPortControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _addSentinelNode() {
    setState(() {
      _sentinelHostControllers.add(TextEditingController(text: 'localhost'));
      _sentinelPortControllers.add(TextEditingController(text: '26379'));
    });
  }

  void _removeSentinelNode(int index) {
    setState(() {
      _sentinelHostControllers[index].dispose();
      _sentinelPortControllers[index].dispose();
      _sentinelHostControllers.removeAt(index);
      _sentinelPortControllers.removeAt(index);
    });
  }

  void _saveConfig() {
    if (_formKey.currentState!.validate()) {
      final sentinels = <RedisSentinelNode>[];
      for (var i = 0; i < _sentinelHostControllers.length; i++) {
        sentinels.add(RedisSentinelNode(
          host: _sentinelHostControllers[i].text,
          port: int.parse(_sentinelPortControllers[i].text),
        ));
      }

      final config = RedisSentinel(
        id: widget.initialConfig?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text,
        host: _hostController.text,
        port: int.parse(_portController.text),
        password: _passwordController.text.isEmpty ? null : _passwordController.text,
        database: int.parse(_databaseController.text),
        sentinels: sentinels,
      );

      Navigator.of(context).pop(config);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ContentDialog(
      title: Text(widget.initialConfig != null 
          ? AppLocalizations.of(context)!.editSentinelConfig
          : AppLocalizations.of(context)!.addSentinelConfig),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextBox(
                header: AppLocalizations.of(context)!.name,
                controller: _nameController,
                placeholder: AppLocalizations.of(context)!.enterName,
              ),
              const SizedBox(height: 16),
              TextBox(
                header: AppLocalizations.of(context)!.host,
                controller: _hostController,
                placeholder: 'localhost',
              ),
              const SizedBox(height: 16),
              TextBox(
                header: AppLocalizations.of(context)!.port,
                controller: _portController,
                placeholder: '6379',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextBox(
                header: AppLocalizations.of(context)!.password,
                controller: _passwordController,
                placeholder: AppLocalizations.of(context)!.optional,
                obscureText: true,
              ),
              const SizedBox(height: 16),
              TextBox(
                header: AppLocalizations.of(context)!.database,
                controller: _databaseController,
                placeholder: '0',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 24),
              Text(
                AppLocalizations.of(context)!.sentinelNodes,
                style: FluentTheme.of(context).typography.bodyStrong,
              ),
              const SizedBox(height: 8),
              ...List.generate(_sentinelHostControllers.length, (index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextBox(
                          header: '${AppLocalizations.of(context)!.host} ${index + 1}',
                          controller: _sentinelHostControllers[index],
                          placeholder: 'localhost',
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 100,
                        child: TextBox(
                          header: AppLocalizations.of(context)!.port,
                          controller: _sentinelPortControllers[index],
                          placeholder: '26379',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(FluentIcons.delete),
                        onPressed: () => _removeSentinelNode(index),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: _addSentinelNode,
                child: Text(AppLocalizations.of(context)!.addSentinelNode),
              ),
            ],
          ),
        ),
      ),
      actions: [
        Button(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(AppLocalizations.of(context)!.cancel),
        ),
        FilledButton(
          onPressed: _saveConfig,
          child: Text(AppLocalizations.of(context)!.save),
        ),
      ],
    );
  }
}