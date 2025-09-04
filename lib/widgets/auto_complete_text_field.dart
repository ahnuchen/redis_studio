import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/services/auto_complete_service.dart';
import '../core/providers/providers.dart';

class AutoCompleteTextField extends ConsumerStatefulWidget {
  final String placeholder;
  final Function(String) onSubmitted;
  final Function(String)? onChanged;
  final TextEditingController? controller;
  final bool showCommandHelp;
  
  const AutoCompleteTextField({
    super.key,
    required this.placeholder,
    required this.onSubmitted,
    this.onChanged,
    this.controller,
    this.showCommandHelp = true,
  });

  @override
  ConsumerState<AutoCompleteTextField> createState() => _AutoCompleteTextFieldState();
}

class _AutoCompleteTextFieldState extends ConsumerState<AutoCompleteTextField> {
  late final TextEditingController _controller;
  late final AutoCompleteService _autoCompleteService;
  final FocusNode _focusNode = FocusNode();
  final ScrollController _suggestionScrollController = ScrollController();
  
  List<String> _suggestions = [];
  bool _showSuggestions = false;
  int _selectedIndex = -1;
  int _cursorPosition = 0;
  
  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _autoCompleteService = AutoCompleteService();
    
    _controller.addListener(() {
      _cursorPosition = _controller.selection.baseOffset;
      _updateSuggestions();
      
      if (widget.onChanged != null) {
        widget.onChanged!(_controller.text);
      }
    });
    
    _focusNode.addListener(() {
      setState(() {
        _showSuggestions = _focusNode.hasFocus && _suggestions.isNotEmpty;
      });
    });
  }
  
  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    _focusNode.dispose();
    _suggestionScrollController.dispose();
    super.dispose();
  }
  
  void _updateSuggestions() {
    final context = _autoCompleteService.parseCommandLine(_controller.text, _cursorPosition);
    final connectionState = ref.read(redisConnectionProvider);
    final availableKeys = connectionState.keys.map((key) => key.key).toList();
    
    final newSuggestions = _autoCompleteService.getSuggestions(context, availableKeys);
    
    setState(() {
      _suggestions = newSuggestions;
      _selectedIndex = -1;
      _showSuggestions = _focusNode.hasFocus && _suggestions.isNotEmpty;
    });
  }
  
  void _selectSuggestion(String suggestion) {
    final context = _autoCompleteService.parseCommandLine(_controller.text, _cursorPosition);
    
    if (context.command == null) {
      // 正在输入命令
      _controller.text = suggestion;
    } else {
      // 正在输入参数
      final tokens = List<String>.from(context.tokens);
      if (tokens.length > context.paramIndex + 1) {
        tokens[context.paramIndex + 1] = suggestion;
      } else {
        tokens.add(suggestion);
      }
      _controller.text = tokens.join(' ');
    }
    
    _controller.selection = TextSelection.fromPosition(
      TextPosition(offset: _controller.text.length),
    );
    
    setState(() {
      _showSuggestions = false;
      _selectedIndex = -1;
    });
    
    _focusNode.requestFocus();
  }
  
  void _handleKeyDown(KeyEvent event) {
    if (!_showSuggestions || _suggestions.isEmpty) return;
    
    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      setState(() {
        _selectedIndex = (_selectedIndex + 1) % _suggestions.length;
      });
      _scrollToSelected();
    } else if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      setState(() {
        _selectedIndex = _selectedIndex <= 0 ? _suggestions.length - 1 : _selectedIndex - 1;
      });
      _scrollToSelected();
    } else if (event.logicalKey == LogicalKeyboardKey.enter) {
      if (_selectedIndex >= 0 && _selectedIndex < _suggestions.length) {
        _selectSuggestion(_suggestions[_selectedIndex]);
      } else {
        widget.onSubmitted(_controller.text);
        setState(() {
          _showSuggestions = false;
          _selectedIndex = -1;
        });
      }
    } else if (event.logicalKey == LogicalKeyboardKey.escape) {
      setState(() {
        _showSuggestions = false;
        _selectedIndex = -1;
      });
    } else if (event.logicalKey == LogicalKeyboardKey.tab) {
      if (_suggestions.isNotEmpty) {
        _selectSuggestion(_suggestions[0]);
      }
    }
  }
  
  void _scrollToSelected() {
    if (_selectedIndex >= 0 && _selectedIndex < _suggestions.length) {
      final itemHeight = 40.0;
      final offset = _selectedIndex * itemHeight;
      
      _suggestionScrollController.animateTo(
        offset.clamp(
          0.0,
          _suggestionScrollController.position.maxScrollExtent,
        ),
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
      );
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: FocusNode(),
      onKeyEvent: _handleKeyDown,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextBox(
                  controller: _controller,
                  placeholder: widget.placeholder,
                  focusNode: _focusNode,
                  maxLines: 1,
                  onSubmitted: (value) {
                    widget.onSubmitted(value);
                    setState(() {
                      _showSuggestions = false;
                      _selectedIndex = -1;
                    });
                  },
                ),
              ),
              if (widget.showCommandHelp && _controller.text.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(left: 8),
                  child: Tooltip(
                    message: _getCommandHelp(),
                    child: IconButton(
                      icon: const Icon(FluentIcons.help),
                      onPressed: () => _showCommandHelpDialog(),
                    ),
                  ),
                ),
            ],
          ),
          
          // 自动补全建议
          if (_showSuggestions && _suggestions.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: 4),
              constraints: const BoxConstraints(maxHeight: 300),
              decoration: BoxDecoration(
                color: FluentTheme.of(context).cardColor,
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(4),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ListView.builder(
                controller: _suggestionScrollController,
                shrinkWrap: true,
                itemCount: _suggestions.length,
                itemBuilder: (context, index) {
                  final suggestion = _suggestions[index];
                  final isSelected = index == _selectedIndex;
                  
                  return Container(
                    color: isSelected 
                        ? FluentTheme.of(context).accentColor.withOpacity(0.2)
                        : null,
                    child: ListTile.selectable(
                      title: Text(suggestion),
                      onPressed: () => _selectSuggestion(suggestion),
                      selected: isSelected,
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
  
  String _getCommandHelp() {
    final command = _controller.text.split(' ').first.toUpperCase();
    final template = _autoCompleteService.getCommandTemplate(command);
    final description = _autoCompleteService.getCommandDescription(command);
    
    if (template != null || description != null) {
      return '${description ?? ""}\n\n用法: ${template ?? ""}';
    }
    return '获取命令帮助';
  }
  
  void _showCommandHelpDialog() {
    final command = _controller.text.split(' ').first.toUpperCase();
    final template = _autoCompleteService.getCommandTemplate(command);
    final description = _autoCompleteService.getCommandDescription(command);
    
    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        title: Text('命令帮助: $command'),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (description != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(description),
              ),
            if (template != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  '用法: $template',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
          ],
        ),
        actions: [
          Button(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }
}