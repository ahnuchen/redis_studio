import 'package:flutter/material.dart' hide Checkbox, ListTile, FilledButton;
import 'package:fluent_ui/fluent_ui.dart';
import 'package:get/get.dart';
import '../../../core/models/redis_connection.dart';
import '../controllers/connection_controller.dart';

class ConnectionDialog extends StatefulWidget {
  final RedisConnection? connection; // 如果为null则是新建，否则是编辑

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
  final _usernameController = TextEditingController();
  final _databaseController = TextEditingController();
  
  bool _useSSL = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializeFields();
  }

  void _initializeFields() {
    if (widget.connection != null) {
      final conn = widget.connection!;
      _nameController.text = conn.name;
      _hostController.text = conn.host;
      _portController.text = conn.port.toString();
      _passwordController.text = conn.password ?? '';
      _usernameController.text = conn.username ?? '';
      _databaseController.text = conn.database?.toString() ?? '0';
      _useSSL = conn.sslConfig?.enabled ?? false;
    } else {
      _portController.text = '6379';
      _databaseController.text = '0';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _hostController.dispose();
    _portController.dispose();
    _passwordController.dispose();
    _usernameController.dispose();
    _databaseController.dispose();
    super.dispose();
  }

  Future<void> _saveConnection() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final connection = RedisConnection(
        id: widget.connection?.id ?? '',
        name: _nameController.text.trim(),
        host: _hostController.text.trim(),
        port: int.parse(_portController.text.trim()),
        password: _passwordController.text.trim().isEmpty ? null : _passwordController.text.trim(),
        database: int.tryParse(_databaseController.text.trim()),
        sslConfig: SSLConfig(enabled: _useSSL),
        username: _usernameController.text.trim().isEmpty ? null : _usernameController.text.trim(),
      );

      final controller = Get.find<ConnectionController>();
      
      if (widget.connection != null) {
        await controller.updateConnection(connection);
      } else {
        await controller.addConnection(connection);
      }
    } catch (e) {
      Get.snackbar('错误', '保存连接失败: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _testConnection() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final connection = RedisConnection(
        id: 'test',
        name: _nameController.text.trim(),
        host: _hostController.text.trim(),
        port: int.parse(_portController.text.trim()),
        password: _passwordController.text.trim().isEmpty ? null : _passwordController.text.trim(),
        database: int.tryParse(_databaseController.text.trim()),
        sslConfig: SSLConfig(enabled: _useSSL),
        username: _usernameController.text.trim().isEmpty ? null : _usernameController.text.trim(),
      );

      final controller = Get.find<ConnectionController>();
      await controller.connectTo(connection);
      await controller.disconnect();
      Get.snackbar('成功', '连接测试成功！');
    } catch (e) {
      Get.snackbar('错误', '连接测试失败: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ContentDialog(
      title: Text(widget.connection != null ? '编辑连接' : '新建连接'),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              InfoLabel(
                label: '连接名称',
                child: TextFormBox(
                  controller: _nameController,
                  placeholder: '输入连接名称',
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return '请输入连接名称';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 16),
              InfoLabel(
                label: '主机地址',
                child: TextFormBox(
                  controller: _hostController,
                  placeholder: 'localhost',
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return '请输入主机地址';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 16),
              InfoLabel(
                label: '端口',
                child: TextFormBox(
                  controller: _portController,
                  placeholder: '6379',
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return '请输入端口';
                    }
                    final port = int.tryParse(value);
                    if (port == null || port <= 0 || port > 65535) {
                      return '请输入有效的端口号';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 16),
              InfoLabel(
                label: '密码 (可选)',
                child: TextFormBox(
                  controller: _passwordController,
                  placeholder: '输入密码',
                  obscureText: true,
                ),
              ),
              const SizedBox(height: 16),
              InfoLabel(
                label: '用户名 (可选)',
                child: TextFormBox(
                  controller: _usernameController,
                  placeholder: '输入用户名',
                ),
              ),
              const SizedBox(height: 16),
              InfoLabel(
                label: '数据库',
                child: TextFormBox(
                  controller: _databaseController,
                  placeholder: '0',
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return '请输入数据库编号';
                    }
                    final db = int.tryParse(value);
                    if (db == null || db < 0) {
                      return '请输入有效的数据库编号';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 16),
              Checkbox(
                checked: _useSSL,
                onChanged: (value) {
                  setState(() {
                    _useSSL = value ?? false;
                  });
                },
                content: const Text('使用SSL连接'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        Button(
          onPressed: _isLoading ? null : () => Get.back(),
          child: const Text('取消'),
        ),
        Button(
          onPressed: _isLoading ? null : _testConnection,
          child: _isLoading 
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: ProgressRing(),
                )
              : const Text('测试连接'),
        ),
        FilledButton(
          onPressed: _isLoading ? null : _saveConnection,
          child: _isLoading 
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: ProgressRing(),
                )
              : Text(widget.connection != null ? '更新' : '保存'),
        ),
      ],
    );
  }
}
