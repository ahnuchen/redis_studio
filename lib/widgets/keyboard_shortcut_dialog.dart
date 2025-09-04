import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter/material.dart' as material;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/services/keyboard_shortcut_service.dart';

class KeyboardShortcutDialog extends ConsumerStatefulWidget {
  const KeyboardShortcutDialog({super.key});

  @override
  ConsumerState<KeyboardShortcutDialog> createState() => _KeyboardShortcutDialogState();
}

class _KeyboardShortcutDialogState extends ConsumerState<KeyboardShortcutDialog> {
  final KeyboardShortcutManager _shortcutManager = KeyboardShortcutManager();
  String _searchQuery = '';
  
  @override
  void initState() {
    super.initState();
  }
  
  List<KeyboardShortcut> get _filteredShortcuts {
    if (_searchQuery.isEmpty) {
      return _shortcutManager.shortcuts;
    }
    
    final query = _searchQuery.toLowerCase();
    return _shortcutManager.shortcuts.where((shortcut) {
      return shortcut.description.toLowerCase().contains(query) ||
             shortcut.category.toLowerCase().contains(query) ||
             shortcut.keyCombination.displayName.toLowerCase().contains(query);
    }).toList();
  }
  
  Map<String, List<KeyboardShortcut>> get _groupedShortcuts {
    final grouped = <String, List<KeyboardShortcut>>{};
    
    for (final shortcut in _filteredShortcuts) {
      if (!grouped.containsKey(shortcut.category)) {
        grouped[shortcut.category] = [];
      }
      grouped[shortcut.category]!.add(shortcut);
    }
    
    return grouped;
  }
  
  @override
  Widget build(BuildContext context) {
    return ContentDialog(
      title: const Text('键盘快捷键配置'),
      content: SizedBox(
        width: 600,
        height: 500,
        child: Column(
          children: [
            // 搜索框
            TextBox(
              placeholder: '搜索快捷键...',
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              prefix: const Icon(FluentIcons.search),
            ),
            
            const SizedBox(height: 16),
            
            // 快捷键列表
            Expanded(
              child: ListView(
                children: [
                  for (final category in _groupedShortcuts.keys) ...[
                    _buildCategoryHeader(category),
                    ..._groupedShortcuts[category]!.map((shortcut) {
                      return _buildShortcutItem(shortcut);
                    }),
                    const SizedBox(height: 16),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        Button(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('关闭'),
        ),
        FilledButton(
          onPressed: _resetToDefaults,
          child: const Text('重置为默认'),
        ),
      ],
    );
  }
  
  Widget _buildCategoryHeader(String category) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        category,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: material.Colors.blue,
        ),
      ),
    );
  }
  
  Widget _buildShortcutItem(KeyboardShortcut shortcut) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      child: Card(
        child: ListTile(
          title: Text(shortcut.description),
          subtitle: Text(shortcut.category),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: Colors.grey[300]!),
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
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(FluentIcons.edit, size: 16),
                onPressed: () => _editShortcut(shortcut),
              ),
              IconButton(
                icon: const Icon(FluentIcons.refresh, size: 16),
                onPressed: () => _resetShortcut(shortcut),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  void _editShortcut(KeyboardShortcut shortcut) {
    showDialog(
      context: context,
      builder: (context) => _ShortcutEditDialog(shortcut: shortcut),
    );
  }
  
  void _resetShortcut(KeyboardShortcut shortcut) {
    // 这里可以实现重置为默认快捷键的逻辑
    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        title: const Text('重置快捷键'),
        content: const Text('确定要将此快捷键重置为默认设置吗？'),
        actions: [
          Button(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              setState(() {}); // 刷新列表
            },
            child: const Text('重置'),
          ),
        ],
      ),
    );
  }
  
  void _resetToDefaults() {
    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        title: const Text('重置所有快捷键'),
        content: const Text('确定要将所有快捷键重置为默认设置吗？'),
        actions: [
          Button(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              setState(() {}); // 刷新列表
            },
            child: const Text('重置全部'),
          ),
        ],
      ),
    );
  }
}

class _ShortcutEditDialog extends ConsumerStatefulWidget {
  final KeyboardShortcut shortcut;
  
  const _ShortcutEditDialog({required this.shortcut});
  
  @override
  ConsumerState<_ShortcutEditDialog> createState() => _ShortcutEditDialogState();
}

class _ShortcutEditDialogState extends ConsumerState<_ShortcutEditDialog> {
  late KeyCombination _currentCombination;
  bool _isRecording = false;
  String _recordingText = '';
  
  @override
  void initState() {
    super.initState();
    _currentCombination = widget.shortcut.keyCombination;
  }
  
  @override
  Widget build(BuildContext context) {
    return ContentDialog(
      title: Text('编辑快捷键: ${widget.shortcut.description}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('当前快捷键: ${_currentCombination.displayName}'),
          const SizedBox(height: 16),
          
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _isRecording ? Colors.blue.withOpacity(0.1) : Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _isRecording ? Colors.blue : Colors.grey[300]!,
                width: 2,
              ),
            ),
            child: Column(
              children: [
                Text(
                  _isRecording ? '请按下快捷键...' : '点击下方按钮录制新的快捷键',
                  style: TextStyle(
                    color: _isRecording ? Colors.blue : Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                if (_recordingText.isNotEmpty)
                  Text(
                    _recordingText,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                const SizedBox(height: 8),
                Button(
                  onPressed: _toggleRecording,
                  child: Text(_isRecording ? '停止录制' : '录制快捷键'),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        Button(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: _saveShortcut,
          child: const Text('保存'),
        ),
      ],
    );
  }
  
  void _toggleRecording() {
    setState(() {
      _isRecording = !_isRecording;
      _recordingText = '';
      
      if (_isRecording) {
        // 开始监听键盘事件
        HardwareKeyboard.instance.addHandler(_handleKeyEvent);
      } else {
        // 停止监听
        HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
      }
    });
  }
  
  bool _handleKeyEvent(KeyEvent event) {
    if (!_isRecording) return false;
    
    if (event is KeyDownEvent) {
      final modifiers = <LogicalKeyboardKey>{};
      
      if (HardwareKeyboard.instance.logicalKeysPressed.contains(LogicalKeyboardKey.control)) {
        modifiers.add(LogicalKeyboardKey.control);
      }
      if (HardwareKeyboard.instance.logicalKeysPressed.contains(LogicalKeyboardKey.alt)) {
        modifiers.add(LogicalKeyboardKey.alt);
      }
      if (HardwareKeyboard.instance.logicalKeysPressed.contains(LogicalKeyboardKey.shift)) {
        modifiers.add(LogicalKeyboardKey.shift);
      }
      if (HardwareKeyboard.instance.logicalKeysPressed.contains(LogicalKeyboardKey.meta)) {
        modifiers.add(LogicalKeyboardKey.meta);
      }
      
      // 忽略单独的修饰键
      if (modifiers.contains(event.logicalKey)) {
        return false;
      }
      
      setState(() {
        _currentCombination = KeyCombination(
          key: event.logicalKey,
          modifiers: modifiers,
        );
        _recordingText = _currentCombination.displayName;
      });
      
      _toggleRecording();
      return true;
    }
    
    return false;
  }
  
  void _saveShortcut() {
    // 这里可以保存快捷键配置
    Navigator.of(context).pop();
  }
  
  @override
  void dispose() {
    if (_isRecording) {
      HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    }
    super.dispose();
  }
}