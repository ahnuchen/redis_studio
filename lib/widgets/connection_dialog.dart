import 'package:fluent_ui/fluent_ui.dart';
import 'package:get/get.dart';
import '../controllers/redis_controller.dart';
import '../models/redis_connection.dart';

class ConnectionDialog extends StatefulWidget {
  final RedisConnection? connection;

  const ConnectionDialog({super.key, this.connection});

  @override
  State<ConnectionDialog> createState() => _ConnectionDialogState();
}

class _ConnectionDialogState extends State<ConnectionDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _hostController = TextEditingController();
  final _portController = TextEditingController();
  final _passwordController = TextEditingController();
  final _dbController = TextEditingController();

  bool _showPassword = false;
  final RedisController _redisController = Get.find<RedisController>();

  @override
  void initState() {
    super.initState();
    if (widget.connection != null) {
      _nameController.text = widget.connection!.name;
      _hostController.text = widget.connection!.host;
      _portController.text = widget.connection!.port.toString();
      _passwordController.text = widget.connection!.password ?? '';
      _dbController.text = widget.connection!.db.toString();
    } else {
      _portController.text = '6379';
      _dbController.text = '0';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _hostController.dispose();
    _portController.dispose();
    _passwordController.dispose();
    _dbController.dispose();
    super.dispose();
  }

  Future<void> _testConnection() async {
    if (!_formKey.currentState!.validate()) return;

    final connection = _buildConnection();
    final success = await _redisController.testConnection(connection);

    if (success) {
      if (mounted) {
        displayInfoBar(
          context,
          builder: (context, close) {
            return InfoBar(
              title: Text('testSuccess'.tr),
              content: Text('connectionSuccess'.tr),
              severity: InfoBarSeverity.success,
              action: IconButton(
                icon: const Icon(FluentIcons.clear),
                onPressed: close,
              ),
            );
          },
        );
      }
    } else {
      if (mounted) {
        displayInfoBar(
          context,
          builder: (context, close) {
            return InfoBar(
              title: Text('testFailed'.tr),
              content: Text('connectionFailed'.tr),
              severity: InfoBarSeverity.error,
              action: IconButton(
                icon: const Icon(FluentIcons.clear),
                onPressed: close,
              ),
            );
          },
        );
      }
    }
  }

  void _connect() {
    if (!_formKey.currentState!.validate()) return;
    final connection = _buildConnection();
    _redisController.connect(connection);
    Navigator.of(context).pop();
  }

  RedisConnection _buildConnection() {
    return RedisConnection(
      id:
          widget.connection?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      host: _hostController.text.trim(),
      port: int.parse(_portController.text.trim()),
      password: _passwordController.text.trim().isEmpty
          ? null
          : _passwordController.text.trim(),
      db: int.parse(_dbController.text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ContentDialog(
      title: Text(
        widget.connection != null ? 'editConnection'.tr : 'newConnection'.tr,
      ),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormBox(
                controller: _nameController,
                placeholder: '请输入连接名称',
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'connectionNameRequired'.tr;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormBox(
                controller: _hostController,
                placeholder: 'localhost',
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'hostRequired'.tr;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormBox(
                controller: _portController,
                placeholder: '6379',
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'portRequired'.tr;
                  }
                  final port = int.tryParse(value.trim());
                  if (port == null || port < 1 || port > 65535) {
                    return 'invalidPort'.tr;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormBox(
                controller: _passwordController,
                placeholder: '密码 (可选)',
                obscureText: !_showPassword,
                suffix: IconButton(
                  icon: Icon(
                    _showPassword ? FluentIcons.hide3 : FluentIcons.view,
                  ),
                  onPressed: () {
                    setState(() {
                      _showPassword = !_showPassword;
                    });
                  },
                ),
              ),
              const SizedBox(height: 16),
              TextFormBox(
                controller: _dbController,
                placeholder: '0',
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'databaseRequired'.tr;
                  }
                  final db = int.tryParse(value.trim());
                  if (db == null || db < 0) {
                    return 'invalidDatabase'.tr;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              Obx(
                () => SizedBox(
                  width: double.infinity,
                  child: Button(
                    onPressed: Get.find<RedisController>().isLoading.value
                        ? null
                        : _testConnection,
                    child: Get.find<RedisController>().isLoading.value
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const ProgressRing(),
                              const SizedBox(width: 8),
                              Text('testing'.tr),
                            ],
                          )
                        : Text('testConnection'.tr),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        Button(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('cancel'.tr),
        ),
        FilledButton(onPressed: _connect, child: Text('connect'.tr)),
      ],
    );
  }
}
