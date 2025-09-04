import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter/material.dart' as material;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/services/search_history_service.dart';
import '../core/localization/app_localizations.dart';

class SearchBoxWithHistory extends ConsumerStatefulWidget {
  final String placeholder;
  final Function(String) onSearch;
  final Function(String)? onSearchSubmitted;
  final TextEditingController? controller;
  
  const SearchBoxWithHistory({
    super.key,
    required this.placeholder,
    required this.onSearch,
    this.onSearchSubmitted,
    this.controller,
  });

  @override
  ConsumerState<SearchBoxWithHistory> createState() => _SearchBoxWithHistoryState();
}

class _SearchBoxWithHistoryState extends ConsumerState<SearchBoxWithHistory> {
  late final TextEditingController _controller;
  late final SearchHistoryService _historyService;
  final FocusNode _focusNode = FocusNode();
  bool _showHistory = false;
  List<String> _filteredHistory = [];
  
  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _historyService = SearchHistoryService();
    
    // 加载搜索历史
    _historyService.loadHistory();
    
    _controller.addListener(() {
      setState(() {
        _filterHistory();
      });
    });
    
    _focusNode.addListener(() {
      setState(() {
        _showHistory = _focusNode.hasFocus;
      });
    });
  }
  
  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    _focusNode.dispose();
    super.dispose();
  }
  
  void _filterHistory() {
    final query = _controller.text.toLowerCase();
    if (query.isEmpty) {
      _filteredHistory = _historyService.searchHistory;
    } else {
      _filteredHistory = _historyService.searchInHistory(query);
    }
  }
  
  void _onSearchSubmitted(String value) {
    if (value.trim().isNotEmpty) {
      // 添加到搜索历史
      _historyService.addSearchTerm(value.trim());
      
      // 执行搜索
      widget.onSearchSubmitted?.call(value);
      widget.onSearch.call(value);
      
      // 隐藏历史记录
      setState(() {
        _showHistory = false;
      });
      
      // 失去焦点
      _focusNode.unfocus();
    }
  }
  
  void _onHistoryItemSelected(String term) {
    _controller.text = term;
    _onSearchSubmitted(term);
  }
  
  void _clearHistory() {
    material.showDialog(
      context: context,
      builder: (context) => ContentDialog(
        title: const Text('清除搜索历史'),
        content: const Text('确定要清除所有搜索历史记录吗？'),
        actions: [
          Button(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () {
              _historyService.clearHistory();
              setState(() {
                _filteredHistory.clear();
              });
              Navigator.of(context).pop();
            },
            child: const Text('清除'),
          ),
        ],
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextBox(
          controller: _controller,
          placeholder: widget.placeholder,
          focusNode: _focusNode,
          suffix: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_controller.text.isNotEmpty)
                IconButton(
                  icon: const Icon(FluentIcons.cancel),
                  onPressed: () {
                    _controller.clear();
                    widget.onSearch.call('');
                  },
                ),
              IconButton(
                icon: const Icon(FluentIcons.search),
                onPressed: () => _onSearchSubmitted(_controller.text),
              ),
            ],
          ),
          onSubmitted: (value) => _onSearchSubmitted(value),
        ),
        
        // 搜索历史下拉框
        if (_showHistory && _filteredHistory.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 4),
            decoration: BoxDecoration(
              color: FluentTheme.of(context).cardColor,
              border: Border.all(color: material.Colors.grey[300]!),
              borderRadius: BorderRadius.circular(4),
              boxShadow: [
                BoxShadow(
                  color: material.Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 历史记录标题
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '搜索历史',
                        style: TextStyle(
                          fontSize: 12,
                          color: material.Colors.grey[600],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Button(
                        onPressed: _clearHistory,
                        child: const Text(
                          '清除',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // 历史记录列表
                SizedBox(
                  height: 200,
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: _filteredHistory.length,
                    itemBuilder: (context, index) {
                      final term = _filteredHistory[index];
                      return ListTile(
                        title: Text(term),
                        onPressed: () => _onHistoryItemSelected(term),
                        trailing: IconButton(
                          icon: const Icon(FluentIcons.cancel, size: 16),
                          onPressed: () {
                            _historyService.removeSearchTerm(term);
                            setState(() {
                              _filterHistory();
                            });
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}