import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum ShortcutAction {
  // 文件操作
  newConnection,
  openConnection,
  saveConnection,
  closeConnection,
  
  // 编辑操作
  copy,
  paste,
  cut,
  delete,
  find,
  replace,
  
  // 视图操作
  zoomIn,
  zoomOut,
  resetZoom,
  toggleFullscreen,
  
  // 导航操作
  goToKeys,
  goToConsole,
  goToMonitor,
  goToMemory,
  goToTTL,
  
  // Redis操作
  refreshKeys,
  newKey,
  deleteKey,
  executeCommand,
  
  // 窗口操作
  closeTab,
  nextTab,
  previousTab,
  reopenTab,
  
  // 其他
  showHelp,
  showSettings,
  toggleTheme,
}

class KeyboardShortcut {
  final ShortcutAction action;
  final KeyCombination keyCombination;
  final String description;
  final String category;
  
  const KeyboardShortcut({
    required this.action,
    required this.keyCombination,
    required this.description,
    required this.category,
  });
}

class KeyCombination {
  final LogicalKeyboardKey key;
  final Set<LogicalKeyboardKey> modifiers;
  
  KeyCombination({
    required this.key,
    this.modifiers = const {},
  });
  
  bool matches(KeyEvent event) {
    if (event.logicalKey != key) return false;
    
    final pressedModifiers = <LogicalKeyboardKey>{};
    if (HardwareKeyboard.instance.logicalKeysPressed.contains(LogicalKeyboardKey.control)) {
      pressedModifiers.add(LogicalKeyboardKey.control);
    }
    if (HardwareKeyboard.instance.logicalKeysPressed.contains(LogicalKeyboardKey.alt)) {
      pressedModifiers.add(LogicalKeyboardKey.alt);
    }
    if (HardwareKeyboard.instance.logicalKeysPressed.contains(LogicalKeyboardKey.shift)) {
      pressedModifiers.add(LogicalKeyboardKey.shift);
    }
    if (HardwareKeyboard.instance.logicalKeysPressed.contains(LogicalKeyboardKey.meta)) {
      pressedModifiers.add(LogicalKeyboardKey.meta);
    }
    
    return pressedModifiers.length == modifiers.length &&
           pressedModifiers.containsAll(modifiers);
  }
  
  String get displayName {
    final buffer = StringBuffer();
    
    if (modifiers.contains(LogicalKeyboardKey.control)) {
      buffer.write('Ctrl+');
    }
    if (modifiers.contains(LogicalKeyboardKey.alt)) {
      buffer.write('Alt+');
    }
    if (modifiers.contains(LogicalKeyboardKey.shift)) {
      buffer.write('Shift+');
    }
    if (modifiers.contains(LogicalKeyboardKey.meta)) {
      buffer.write('Cmd+');
    }
    
    buffer.write(_keyToString(key));
    return buffer.toString();
  }
  
  String _keyToString(LogicalKeyboardKey key) {
    if (key == LogicalKeyboardKey.space) return 'Space';
    if (key == LogicalKeyboardKey.enter) return 'Enter';
    if (key == LogicalKeyboardKey.escape) return 'Esc';
    if (key == LogicalKeyboardKey.tab) return 'Tab';
    if (key == LogicalKeyboardKey.delete) return 'Delete';
    if (key == LogicalKeyboardKey.backspace) return 'Backspace';
    if (key == LogicalKeyboardKey.insert) return 'Insert';
    if (key == LogicalKeyboardKey.home) return 'Home';
    if (key == LogicalKeyboardKey.end) return 'End';
    if (key == LogicalKeyboardKey.pageUp) return 'PageUp';
    if (key == LogicalKeyboardKey.pageDown) return 'PageDown';
    if (key == LogicalKeyboardKey.arrowUp) return '↑';
    if (key == LogicalKeyboardKey.arrowDown) return '↓';
    if (key == LogicalKeyboardKey.arrowLeft) return '←';
    if (key == LogicalKeyboardKey.arrowRight) return '→';
    if (key == LogicalKeyboardKey.f1) return 'F1';
    if (key == LogicalKeyboardKey.f2) return 'F2';
    if (key == LogicalKeyboardKey.f3) return 'F3';
    if (key == LogicalKeyboardKey.f4) return 'F4';
    if (key == LogicalKeyboardKey.f5) return 'F5';
    if (key == LogicalKeyboardKey.f6) return 'F6';
    if (key == LogicalKeyboardKey.f7) return 'F7';
    if (key == LogicalKeyboardKey.f8) return 'F8';
    if (key == LogicalKeyboardKey.f9) return 'F9';
    if (key == LogicalKeyboardKey.f10) return 'F10';
    if (key == LogicalKeyboardKey.f11) return 'F11';
    if (key == LogicalKeyboardKey.f12) return 'F12';
    
    return key.keyLabel.toUpperCase();
  }
}

class KeyboardShortcutManager {
  static final KeyboardShortcutManager _instance = KeyboardShortcutManager._internal();
  factory KeyboardShortcutManager() => _instance;
  KeyboardShortcutManager._internal();
  
  final Map<ShortcutAction, KeyboardShortcut> _shortcuts = {};
  final Map<ShortcutAction, Function> _handlers = {};
  bool _enabled = true;
  
  List<KeyboardShortcut> get shortcuts => _shortcuts.values.toList();
  
  void registerShortcut(KeyboardShortcut shortcut, Function handler) {
    _shortcuts[shortcut.action] = shortcut;
    _handlers[shortcut.action] = handler;
  }
  
  void unregisterShortcut(ShortcutAction action) {
    _shortcuts.remove(action);
    _handlers.remove(action);
  }
  
  void setEnabled(bool enabled) {
    _enabled = enabled;
  }
  
  bool handleKeyEvent(KeyEvent event) {
    if (!_enabled) return false;
    
    for (final shortcut in _shortcuts.values) {
      if (shortcut.keyCombination.matches(event)) {
        final handler = _handlers[shortcut.action];
        if (handler != null) {
          handler();
          return true;
        }
      }
    }
    
    return false;
  }
  
  KeyboardShortcut? getShortcut(ShortcutAction action) {
    return _shortcuts[action];
  }
  
  List<KeyboardShortcut> getShortcutsByCategory(String category) {
    return _shortcuts.values
        .where((shortcut) => shortcut.category == category)
        .toList();
  }
  
  void registerDefaultShortcuts() {
    // 文件操作
    registerShortcut(
      KeyboardShortcut(
        action: ShortcutAction.newConnection,
        keyCombination: KeyCombination(
          key: LogicalKeyboardKey.keyN,
          modifiers: {LogicalKeyboardKey.control},
        ),
        description: '新建连接',
        category: '文件操作',
      ),
      () => print('新建连接'),
    );
    
    registerShortcut(
      KeyboardShortcut(
        action: ShortcutAction.openConnection,
        keyCombination: KeyCombination(
          key: LogicalKeyboardKey.keyO,
          modifiers: {LogicalKeyboardKey.control},
        ),
        description: '打开连接',
        category: '文件操作',
      ),
      () => print('打开连接'),
    );
    
    registerShortcut(
      KeyboardShortcut(
        action: ShortcutAction.saveConnection,
        keyCombination: KeyCombination(
          key: LogicalKeyboardKey.keyS,
          modifiers: {LogicalKeyboardKey.control},
        ),
        description: '保存连接',
        category: '文件操作',
      ),
      () => print('保存连接'),
    );
    
    // 编辑操作
    registerShortcut(
      KeyboardShortcut(
        action: ShortcutAction.copy,
        keyCombination: KeyCombination(
          key: LogicalKeyboardKey.keyC,
          modifiers: {LogicalKeyboardKey.control},
        ),
        description: '复制',
        category: '编辑操作',
      ),
      () => print('复制'),
    );
    
    registerShortcut(
      KeyboardShortcut(
        action: ShortcutAction.paste,
        keyCombination: KeyCombination(
          key: LogicalKeyboardKey.keyV,
          modifiers: {LogicalKeyboardKey.control},
        ),
        description: '粘贴',
        category: '编辑操作',
      ),
      () => print('粘贴'),
    );
    
    registerShortcut(
      KeyboardShortcut(
        action: ShortcutAction.cut,
        keyCombination: KeyCombination(
          key: LogicalKeyboardKey.keyX,
          modifiers: {LogicalKeyboardKey.control},
        ),
        description: '剪切',
        category: '编辑操作',
      ),
      () => print('剪切'),
    );
    
    registerShortcut(
      KeyboardShortcut(
        action: ShortcutAction.find,
        keyCombination: KeyCombination(
          key: LogicalKeyboardKey.keyF,
          modifiers: {LogicalKeyboardKey.control},
        ),
        description: '查找',
        category: '编辑操作',
      ),
      () => print('查找'),
    );
    
    // 导航操作
    registerShortcut(
      KeyboardShortcut(
        action: ShortcutAction.goToKeys,
        keyCombination: KeyCombination(
          key: LogicalKeyboardKey.keyK,
          modifiers: {LogicalKeyboardKey.control},
        ),
        description: '转到键列表',
        category: '导航操作',
      ),
      () => print('转到键列表'),
    );
    
    registerShortcut(
      KeyboardShortcut(
        action: ShortcutAction.goToConsole,
        keyCombination: KeyCombination(
          key: LogicalKeyboardKey.keyT,
          modifiers: {LogicalKeyboardKey.control},
        ),
        description: '转到控制台',
        category: '导航操作',
      ),
      () => print('转到控制台'),
    );
    
    registerShortcut(
      KeyboardShortcut(
        action: ShortcutAction.goToMonitor,
        keyCombination: KeyCombination(
          key: LogicalKeyboardKey.keyM,
          modifiers: {LogicalKeyboardKey.control},
        ),
        description: '转到监控',
        category: '导航操作',
      ),
      () => print('转到监控'),
    );
    
    // Redis操作
    registerShortcut(
      KeyboardShortcut(
        action: ShortcutAction.refreshKeys,
        keyCombination: KeyCombination(
          key: LogicalKeyboardKey.f5,
        ),
        description: '刷新键列表',
        category: 'Redis操作',
      ),
      () => print('刷新键列表'),
    );
    
    registerShortcut(
      KeyboardShortcut(
        action: ShortcutAction.newKey,
        keyCombination: KeyCombination(
          key: LogicalKeyboardKey.keyN,
          modifiers: {LogicalKeyboardKey.control, LogicalKeyboardKey.shift},
        ),
        description: '新建键',
        category: 'Redis操作',
      ),
      () => print('新建键'),
    );
    
    registerShortcut(
      KeyboardShortcut(
        action: ShortcutAction.deleteKey,
        keyCombination: KeyCombination(
          key: LogicalKeyboardKey.delete,
        ),
        description: '删除键',
        category: 'Redis操作',
      ),
      () => print('删除键'),
    );
    
    // 窗口操作
    registerShortcut(
      KeyboardShortcut(
        action: ShortcutAction.closeTab,
        keyCombination: KeyCombination(
          key: LogicalKeyboardKey.keyW,
          modifiers: {LogicalKeyboardKey.control},
        ),
        description: '关闭标签页',
        category: '窗口操作',
      ),
      () => print('关闭标签页'),
    );
    
    registerShortcut(
      KeyboardShortcut(
        action: ShortcutAction.nextTab,
        keyCombination: KeyCombination(
          key: LogicalKeyboardKey.tab,
          modifiers: {LogicalKeyboardKey.control},
        ),
        description: '下一个标签页',
        category: '窗口操作',
      ),
      () => print('下一个标签页'),
    );
    
    registerShortcut(
      KeyboardShortcut(
        action: ShortcutAction.previousTab,
        keyCombination: KeyCombination(
          key: LogicalKeyboardKey.tab,
          modifiers: {LogicalKeyboardKey.control, LogicalKeyboardKey.shift},
        ),
        description: '上一个标签页',
        category: '窗口操作',
      ),
      () => print('上一个标签页'),
    );
    
    // 其他
    registerShortcut(
      KeyboardShortcut(
        action: ShortcutAction.showHelp,
        keyCombination: KeyCombination(
          key: LogicalKeyboardKey.f1,
        ),
        description: '显示帮助',
        category: '其他',
      ),
      () => print('显示帮助'),
    );
    
    registerShortcut(
      KeyboardShortcut(
        action: ShortcutAction.showSettings,
        keyCombination: KeyCombination(
          key: LogicalKeyboardKey.comma,
          modifiers: {LogicalKeyboardKey.control},
        ),
        description: '显示设置',
        category: '其他',
      ),
      () => print('显示设置'),
    );
    
    registerShortcut(
      KeyboardShortcut(
        action: ShortcutAction.toggleTheme,
        keyCombination: KeyCombination(
          key: LogicalKeyboardKey.keyD,
          modifiers: {LogicalKeyboardKey.control},
        ),
        description: '切换主题',
        category: '其他',
      ),
      () => print('切换主题'),
    );
  }
}