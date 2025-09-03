import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/connection_config.dart';
import '../core/localization/app_localizations.dart';

class ConnectionEditor extends ConsumerStatefulWidget {
  final ConnectionConfig? config;
  final Function(ConnectionConfig) onSave;

  const ConnectionEditor({
    super.key,
    this.config,
    required this.onSave,
  });

  @override
  ConsumerState<ConnectionEditor> createState() => _ConnectionEditorState();
}

class _ConnectionEditorState extends ConsumerState<ConnectionEditor> {
  late final TextEditingController _nameController;
  late final TextEditingController _hostController;
  late final TextEditingController _portController;
  late final TextEditingController _passwordController;
  late final TextEditingController _usernameController;
  late final TextEditingController _databaseController;

  // SSH Configuration
  bool _useSshTunnel = false;
  late final TextEditingController _sshHostController;
  late final TextEditingController _sshPortController;
  late final TextEditingController _sshUsernameController;
  late final TextEditingController _sshPasswordController;
  late final TextEditingController _sshPrivateKeyController;
  late final TextEditingController _sshPassphraseController;

  // SSL Configuration
  bool _useSsl = false;
  late final TextEditingController _sslCaCertController;
  late final TextEditingController _sslClientCertController;
  late final TextEditingController _sslClientKeyController;
  late final TextEditingController _sslServerNameController;
  bool _sslVerifyServerCert = true;

  // Color and Tag Configuration
  String? _selectedColor;
  late final TextEditingController _tagController;
  late final TextEditingController _groupController;

  @override
  void initState() {
    super.initState();
    final config = widget.config;
    
    _nameController = TextEditingController(text: config?.name ?? 'New Connection');
    _hostController = TextEditingController(text: config?.host ?? 'localhost');
    _portController = TextEditingController(text: (config?.port ?? 6379).toString());
    _passwordController = TextEditingController(text: config?.password ?? '');
    _usernameController = TextEditingController(text: config?.username ?? '');
    _databaseController = TextEditingController(text: (config?.database ?? 0).toString());

    // SSH Configuration
    _useSshTunnel = config?.useSshTunnel ?? false;
    _sshHostController = TextEditingController(text: config?.sshHost ?? '');
    _sshPortController = TextEditingController(text: (config?.sshPort ?? 22).toString());
    _sshUsernameController = TextEditingController(text: config?.sshUsername ?? '');
    _sshPasswordController = TextEditingController(text: config?.sshPassword ?? '');
    _sshPrivateKeyController = TextEditingController(text: config?.sshPrivateKey ?? '');
    _sshPassphraseController = TextEditingController(text: config?.sshPassphrase ?? '');

    // SSL Configuration
    _useSsl = config?.useSsl ?? false;
    _sslCaCertController = TextEditingController(text: config?.sslCaCert ?? '');
    _sslClientCertController = TextEditingController(text: config?.sslClientCert ?? '');
    _sslClientKeyController = TextEditingController(text: config?.sslClientKey ?? '');
    _sslServerNameController = TextEditingController(text: config?.sslServerName ?? '');
    _sslVerifyServerCert = config?.sslVerifyServerCert ?? true;

    // Color and Tag Configuration
    _selectedColor = config?.color;
    _tagController = TextEditingController(text: config?.tag ?? '');
    _groupController = TextEditingController(text: config?.group ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _hostController.dispose();
    _portController.dispose();
    _passwordController.dispose();
    _usernameController.dispose();
    _databaseController.dispose();
    _sshHostController.dispose();
    _sshPortController.dispose();
    _sshUsernameController.dispose();
    _sshPasswordController.dispose();
    _sshPrivateKeyController.dispose();
    _sshPassphraseController.dispose();
    _sslCaCertController.dispose();
    _sslClientCertController.dispose();
    _sslClientKeyController.dispose();
    _sslServerNameController.dispose();
    _tagController.dispose();
    _groupController.dispose();
    super.dispose();
  }

  Widget _buildColorOption(String? color, String label) {
  final isSelected = _selectedColor == color;
  
  return GestureDetector(
    onTap: () => setState(() => _selectedColor = color),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isSelected ? 
            (color != null ? Color(int.parse(color.replaceFirst('#', '0xFF'))) : Colors.grey[200]) : 
            Colors.transparent,
        border: Border.all(
          color: isSelected ? Colors.blue : Colors.grey[300]!,
          width: isSelected ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (color != null)
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: Color(int.parse(color.replaceFirst('#', '0xFF'))),
                shape: BoxShape.circle,
              ),
            ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.black,
              fontSize: 12,
            ),
          ),
        ],
      ),
    ),
  );
}

  void _save() {
    final config = ConnectionConfig(
      id: widget.config?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text,
      host: _hostController.text,
      port: int.tryParse(_portController.text) ?? 6379,
      password: _passwordController.text.isEmpty ? null : _passwordController.text,
      username: _usernameController.text.isEmpty ? null : _usernameController.text,
      database: int.tryParse(_databaseController.text) ?? 0,
      useSshTunnel: _useSshTunnel,
      sshHost: _useSshTunnel ? _sshHostController.text : null,
      sshPort: _useSshTunnel ? int.tryParse(_sshPortController.text) ?? 22 : null,
      sshUsername: _useSshTunnel ? _sshUsernameController.text : null,
      sshPassword: _useSshTunnel ? _sshPasswordController.text : null,
      sshPrivateKey: _useSshTunnel ? _sshPrivateKeyController.text : null,
      sshPassphrase: _useSshTunnel ? _sshPassphraseController.text : null,
      useSsl: _useSsl,
      sslCaCert: _useSsl ? _sslCaCertController.text : null,
      sslClientCert: _useSsl ? _sslClientCertController.text : null,
      sslClientKey: _useSsl ? _sslClientKeyController.text : null,
      sslServerName: _useSsl ? _sslServerNameController.text : null,
      sslVerifyServerCert: _sslVerifyServerCert,
      color: _selectedColor,
      tag: _tagController.text.isEmpty ? null : _tagController.text,
      group: _groupController.text.isEmpty ? null : _groupController.text,
    );
    
    widget.onSave(config);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextBox(
              placeholder: AppLocalizations.of(context)!.connectionName,
              controller: _nameController,
            ),
            const SizedBox(height: 16),
            
            // Basic Configuration
            Text(AppLocalizations.of(context)!.basicSettings, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextBox(
                    placeholder: AppLocalizations.of(context)!.host,
                    controller: _hostController,
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 100,
                  child: TextBox(
                    placeholder: AppLocalizations.of(context)!.port,
                    controller: _portController,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextBox(
              placeholder: AppLocalizations.of(context)!.password,
              controller: _passwordController,
              obscureText: true,
            ),
            const SizedBox(height: 8),
            TextBox(
              placeholder: AppLocalizations.of(context)!.username,
              controller: _usernameController,
            ),
            const SizedBox(height: 8),
            TextBox(
              placeholder: AppLocalizations.of(context)!.database,
              controller: _databaseController,
            ),
            
            const SizedBox(height: 24),
            
            // SSH Tunnel Configuration
            Expander(
              header: Row(
                children: [
                  Checkbox(
                    checked: _useSshTunnel,
                    onChanged: (value) => setState(() => _useSshTunnel = value ?? false),
                  ),
                  Text(AppLocalizations.of(context)!.useSshTunnel),
                ],
              ),
              content: _useSshTunnel ? Column(
                children: [
                  TextBox(
                    placeholder: AppLocalizations.of(context)!.sshHost,
                    controller: _sshHostController,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextBox(
                          placeholder: AppLocalizations.of(context)!.sshPort,
                          controller: _sshPortController,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextBox(
                          placeholder: AppLocalizations.of(context)!.sshUsername,
                          controller: _sshUsernameController,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextBox(
                    placeholder: AppLocalizations.of(context)!.sshPassword,
                    controller: _sshPasswordController,
                    obscureText: true,
                  ),
                  const SizedBox(height: 8),
                  TextBox(
                    placeholder: AppLocalizations.of(context)!.sshPrivateKey,
                    controller: _sshPrivateKeyController,
                    maxLines: 5,
                  ),
                  const SizedBox(height: 8),
                  TextBox(
                    placeholder: AppLocalizations.of(context)!.sshPassphrase,
                    controller: _sshPassphraseController,
                    obscureText: true,
                  ),
                ],
              ) : const SizedBox(),
            ),
            
            const SizedBox(height: 24),
            
            // SSL Configuration
            Expander(
              header: Row(
                children: [
                  Checkbox(
                    checked: _useSsl,
                    onChanged: (value) => setState(() => _useSsl = value ?? false),
                  ),
                  Text(AppLocalizations.of(context)!.useSsl),
                ],
              ),
              content: _useSsl ? Column(
                children: [
                  TextBox(
                    placeholder: AppLocalizations.of(context)!.sslCaCert,
                    controller: _sslCaCertController,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 8),
                  TextBox(
                    placeholder: AppLocalizations.of(context)!.sslClientCert,
                    controller: _sslClientCertController,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 8),
                  TextBox(
                    placeholder: AppLocalizations.of(context)!.sslClientKey,
                    controller: _sslClientKeyController,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 8),
                  TextBox(
                    placeholder: AppLocalizations.of(context)!.sslServerName,
                    controller: _sslServerNameController,
                  ),
                  const SizedBox(height: 8),
                  Checkbox(
                    checked: _sslVerifyServerCert,
                    onChanged: (value) => setState(() => _sslVerifyServerCert = value ?? true),
                    content: Text(AppLocalizations.of(context)!.sslVerifyServer),
                  ),
                ],
              ) : const SizedBox(),
            ),
            
            const SizedBox(height: 24),
            
            // Visual Configuration
            Expander(
              header: const Text('视觉配置', style: TextStyle(fontWeight: FontWeight.bold)),
              content: Column(
                children: [
                  // Color Selection
                  Row(
                    children: [
                      const Text('连接颜色: '),
                      const SizedBox(width: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          _buildColorOption(null, '默认'),
                          _buildColorOption('#FF0000', '红色'),
                          _buildColorOption('#00FF00', '绿色'),
                          _buildColorOption('#0000FF', '蓝色'),
                          _buildColorOption('#FFFF00', '黄色'),
                          _buildColorOption('#FF00FF', '紫色'),
                          _buildColorOption('#00FFFF', '青色'),
                          _buildColorOption('#FFA500', '橙色'),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // Tag Input
                  TextBox(
                    placeholder: '标签 (用逗号分隔多个标签)',
                    controller: _tagController,
                  ),
                  const SizedBox(height: 8),
                  
                  // Group Input
                  TextBox(
                    placeholder: '分组名称',
                    controller: _groupController,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Button(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(AppLocalizations.of(context)!.cancel),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _save,
                  child: Text(AppLocalizations.of(context)!.save),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}