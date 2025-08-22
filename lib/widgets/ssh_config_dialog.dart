import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';
import '../../core/services/ssh_tunnel_service.dart';

class SshConfigDialog extends ConsumerStatefulWidget {
  final Function(Map<String, dynamic>) onConfigSaved;
  final Map<String, dynamic>? initialConfig;

  const SshConfigDialog({
    super.key,
    required this.onConfigSaved,
    this.initialConfig,
  });

  @override
  ConsumerState<SshConfigDialog> createState() => _SshConfigDialogState();
}

class _SshConfigDialogState extends ConsumerState<SshConfigDialog> {
  final _formKey = GlobalKey<FormState>();
  final _sshHostController = TextEditingController();
  final _sshPortController = TextEditingController(text: '22');
  final _sshUsernameController = TextEditingController();
  final _sshPasswordController = TextEditingController();
  final _sshPrivateKeyController = TextEditingController();
  final _sshPassphraseController = TextEditingController();
  
  bool _usePrivateKey = false;
  bool _savePassword = false;
  bool _isTesting = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialConfig != null) {
      final config = widget.initialConfig!;
      _sshHostController.text = config['sshHost'] ?? '';
      _sshPortController.text = config['sshPort']?.toString() ?? '22';
      _sshUsernameController.text = config['sshUsername'] ?? '';
      _sshPasswordController.text = config['sshPassword'] ?? '';
      _sshPrivateKeyController.text = config['sshPrivateKey'] ?? '';
      _sshPassphraseController.text = config['sshPassphrase'] ?? '';
      _usePrivateKey = config['sshPrivateKey'] != null;
      _savePassword = config['savePassword'] ?? false;
    }
  }

  @override
  void dispose() {
    _sshHostController.dispose();
    _sshPortController.dispose();
    _sshUsernameController.dispose();
    _sshPasswordController.dispose();
    _sshPrivateKeyController.dispose();
    _sshPassphraseController.dispose();
    super.dispose();
  }

  Future<void> _testConnection() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isTesting = true);
    
    try {
      final config = {
        'sshHost': _sshHostController.text,
        'sshPort': int.parse(_sshPortController.text),
        'sshUsername': _sshUsernameController.text,
        'sshPassword': _usePrivateKey ? null : _sshPasswordController.text,
        'sshPrivateKey': _usePrivateKey ? _sshPrivateKeyController.text : null,
        'sshPassphrase': _usePrivateKey ? _sshPassphraseController.text : null,
      };

      final success = await SshTunnelService.testSshConnectionConfig(config);
      
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => ContentDialog(
            title: Text(success ? '连接成功' : '连接失败'),
            content: Text(success 
                ? 'SSH连接测试成功！' 
                : 'SSH连接测试失败，请检查配置。'),
            actions: [
              Button(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('确定'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => ContentDialog(
            title: const Text('测试失败'),
            content: Text('连接测试失败: ${e.toString()}'),
            actions: [
              Button(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('确定'),
              ),
            ],
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isTesting = false);
    }
  }

  Future<void> _generateKey() async {
    try {
      final keyPair = await SshTunnelService.generateKeyPair();
      final privateKey = keyPair.privateKeyPem;
      
      setState(() {
        _sshPrivateKeyController.text = privateKey;
        _usePrivateKey = true;
      });
    } catch (e) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => ContentDialog(
            title: const Text('生成失败'),
            content: Text('密钥生成失败: ${e.toString()}'),
            actions: [
              Button(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('确定'),
              ),
            ],
          ),
        );
      }
    }
  }

  Future<void> _selectPrivateKeyFile() async {
    try {
      final filePath = await _showFilePicker();
      if (filePath != null) {
        final privateKey = await SshTunnelService.readPrivateKeyFile(filePath);
        
        if (SshTunnelService.isValidPrivateKey(privateKey)) {
          setState(() {
            _sshPrivateKeyController.text = privateKey;
            _usePrivateKey = true;
          });
        } else {
          if (mounted) {
            showDialog(
              context: context,
              builder: (context) => ContentDialog(
                title: const Text('无效密钥'),
                content: const Text('选择的文件不是有效的SSH私钥。'),
                actions: [
                  Button(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('确定'),
                  ),
                ],
              ),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => ContentDialog(
            title: const Text('读取失败'),
            content: Text('读取私钥文件失败: ${e.toString()}'),
            actions: [
              Button(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('确定'),
              ),
            ],
          ),
        );
      }
    }
  }

  Future<string?> _showFilePicker() async {
    // 这里应该使用文件选择器，暂时返回null
    return null;
  }

  void _saveConfig() {
    if (_formKey.currentState!.validate()) {
      final config = {
        'sshHost': _sshHostController.text,
        'sshPort': int.parse(_sshPortController.text),
        'sshUsername': _sshUsernameController.text,
        'sshPassword': _usePrivateKey ? null : _sshPasswordController.text,
        'sshPrivateKey': _usePrivateKey ? _sshPrivateKeyController.text : null,
        'sshPassphrase': _usePrivateKey ? _sshPassphraseController.text : null,
        'savePassword': _savePassword,
        'usePrivateKey': _usePrivateKey,
      };

      widget.onConfigSaved(config);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ContentDialog(
      title: const Text('SSH隧道配置'),
      content: SizedBox(
        width: 600,
        height: 500,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const InfoBar(
                  title: Text('SSH隧道'),
                  content: Text('通过SSH隧道安全连接到Redis服务器'),
                  severity: InfoBarSeverity.info,
                ),
                const SizedBox(height: 16),
                
                TextBox(
                  header: 'SSH主机',
                  controller: _sshHostController,
                  placeholder: 'ssh.example.com',
                ),
                const SizedBox(height: 8),
                
                TextBox(
                  header: 'SSH端口',
                  controller: _sshPortController,
                  placeholder: '22',
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 8),
                
                TextBox(
                  header: '用户名',
                  controller: _sshUsernameController,
                  placeholder: 'username',
                ),
                const SizedBox(height: 16),
                
                ToggleSwitch(
                  checked: _usePrivateKey,
                  onChanged: (value) {
                    setState(() => _usePrivateKey = value);
                  },
                  content: const Text('使用私钥认证'),
                ),
                const SizedBox(height: 8),
                
                if (!_usePrivateKey) ...[
                  TextBox(
                    header: '密码',
                    controller: _sshPasswordController,
                    placeholder: 'SSH密码',
                    obscureText: true,
                  ),
                ] else ...[
                  Row(
                    children: [
                      Expanded(
                        child: TextBox(
                          header: '私钥',
                          controller: _sshPrivateKeyController,
                          placeholder: '粘贴私钥内容',
                          maxLines: 5,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        children: [
                          IconButton(
                            icon: const Icon(FluentIcons.folder),
                            onPressed: _selectPrivateKeyFile,
                            tooltip: '选择私钥文件',
                          ),
                          IconButton(
                            icon: const Icon(FluentIcons.add),
                            onPressed: _generateKey,
                            tooltip: '生成密钥',
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (_sshPrivateKeyController.text.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    TextBox(
                      header: '私钥密码短语',
                      controller: _sshPassphraseController,
                      placeholder: '可选',
                      obscureText: true,
                    ),
                  ],
                ],
                const SizedBox(height: 16),
                
                ToggleSwitch(
                  checked: _savePassword,
                  onChanged: (value) {
                    setState(() => _savePassword = value);
                  },
                  content: const Text('保存密码（不安全）'),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        Button(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: _isTesting ? null : _testConnection,
          child: _isTesting 
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: ProgressRing(strokeWidth: 2),
                )
              : const Text('测试连接'),
        ),
        FilledButton(
          onPressed: _saveConfig,
          child: const Text('保存'),
        ),
      ],
    );
  }
}