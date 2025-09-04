import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter/material.dart' as material;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/services/keyboard_shortcut_service.dart';

class KeyboardShortcutHelp extends ConsumerStatefulWidget {
  final Widget child;
  
  const KeyboardShortcutHelp({
    super.key,
    required this.child,
  });

  @override
  ConsumerState<KeyboardShortcutHelp> createState() => _KeyboardShortcutHelpState();
}

class _KeyboardShortcutHelpState extends ConsumerState<KeyboardShortcutHelp> {
  final KeyboardShortcutManager _shortcutManager = KeyboardShortcutManager();
  bool _showHelp = false;
  OverlayEntry? _helpOverlay;
  
  @override
  void initState() {
    super.initState();
    _shortcutManager.registerDefaultShortcuts();
    
    // 注册显示帮助的快捷键
    _shortcutManager.registerShortcut(
      KeyboardShortcut(
        action: ShortcutAction.showHelp,
        keyCombination: KeyCombination(key: LogicalKeyboardKey.f1),
        description: '显示快捷键帮助',
        category: '帮助',
      ),
      _toggleHelp,
    );
  }
  
  @override
  void dispose() {
    _helpOverlay?.remove();
    super.dispose();
  }
  
  void _toggleHelp() {
    setState(() {
      _showHelp = !_showHelp;
    });
    
    if (_showHelp) {
      _showHelpOverlay();
    } else {
      _hideHelpOverlay();
    }
  }
  
  void _showHelpOverlay() {
    _helpOverlay = OverlayEntry(
      builder: (context) => KeyboardShortcutOverlay(
        onClose: _toggleHelp,
      ),
    );
    
    Overlay.of(context).insert(_helpOverlay!);
  }
  
  void _hideHelpOverlay() {
    _helpOverlay?.remove();
    _helpOverlay = null;
  }
  
  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: FocusNode(),
      onKeyEvent: (event) {
        _shortcutManager.handleKeyEvent(event);
      },
      child: widget.child,
    );
  }
}

class KeyboardShortcutOverlay extends StatelessWidget {
  final VoidCallback onClose;
  
  const KeyboardShortcutOverlay({
    super.key,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final shortcutManager = KeyboardShortcutManager();
    final shortcuts = shortcutManager.shortcuts;
    final grouped = <String, List<KeyboardShortcut>>{};
    
    for (final shortcut in shortcuts) {
      if (!grouped.containsKey(shortcut.category)) {
        grouped[shortcut.category] = [];
      }
      grouped[shortcut.category]!.add(shortcut);
    }
    
    return Positioned.fill(
      child: Container(
        color: Colors.black.withOpacity(0.5),
        child: GestureDetector(
          onTap: onClose,
          child: Center(
            child: GestureDetector(
              onTap: () {},
              child: Container(
                width: MediaQuery.of(context).size.width * 0.8,
                height: MediaQuery.of(context).size.height * 0.8,
                decoration: BoxDecoration(
                  color: FluentTheme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // 标题栏
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: FluentTheme.of(context).accentColor,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(8),
                          topRight: Radius.circular(8),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            FluentIcons.help,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              '键盘快捷键',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              FluentIcons.chrome_close,
                              color: Colors.white,
                            ),
                            onPressed: onClose,
                          ),
                        ],
                      ),
                    ),
                    
                    // 内容区域
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '常用快捷键',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            
                            // 常用快捷键网格
                            Wrap(
                              spacing: 12,
                              runSpacing: 8,
                              children: [
                                _buildShortcutCard('刷新', 'F5', FluentIcons.refresh),
                                _buildShortcutCard('查找', 'Ctrl+F', FluentIcons.search),
                                _buildShortcutCard('复制', 'Ctrl+C', FluentIcons.copy),
                                _buildShortcutCard('粘贴', 'Ctrl+V', FluentIcons.paste),
                                _buildShortcutCard('新建连接', 'Ctrl+N', FluentIcons.add),
                                _buildShortcutCard('关闭标签', 'Ctrl+W', FluentIcons.chrome_close),
                                _buildShortcutCard('下一个标签', 'Ctrl+Tab', FluentIcons.right_triangle),
                                _buildShortcutCard('上一个标签', 'Ctrl+Shift+Tab', FluentIcons.back),
                              ],
                            ),
                            
                            const SizedBox(height: 24),
                            
                            // 详细列表
                            for (final category in grouped.keys) ...[
                              Text(
                                category,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: material.Colors.blue,
                                ),
                              ),
                              const SizedBox(height: 8),
                              
                              ...grouped[category]!.map((shortcut) {
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 4),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(shortcut.description),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.grey[100],
                                          borderRadius: BorderRadius.circular(4),
                                          border: Border.all(
                                            color: Colors.grey[300]!,
                                          ),
                                        ),
                                        child: Text(
                                          shortcut.keyCombination.displayName,
                                          style: const TextStyle(
                                            fontFamily: 'monospace',
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                              
                              const SizedBox(height: 16),
                            ],
                            
                            const SizedBox(height: 16),
                            
                            Center(
                              child: Text(
                                '按 F1 关闭此帮助',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildShortcutCard(String title, String shortcut, IconData icon) {
    return Container(
      width: 120,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        children: [
          Icon(icon, size: 24, color: Colors.blue),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            shortcut,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}