import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart';

class SearchHistoryService {
  static const String _historyFileName = 'search_history.json';
  static const int _maxHistoryItems = 50;
  
  final List<String> _searchHistory = [];
  
  List<String> get searchHistory => List.unmodifiable(_searchHistory);
  
  Future<void> loadHistory() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$_historyFileName');
      
      if (await file.exists()) {
        final content = await file.readAsString();
        final List<dynamic> decoded = json.decode(content);
        _searchHistory.clear();
        _searchHistory.addAll(decoded.cast<String>());
      }
    } catch (e) {
      if (kDebugMode) {
        print('加载搜索历史失败: $e');
      }
    }
  }
  
  Future<void> saveHistory() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$_historyFileName');
      
      await file.writeAsString(json.encode(_searchHistory));
    } catch (e) {
      if (kDebugMode) {
        print('保存搜索历史失败: $e');
      }
    }
  }
  
  void addSearchTerm(String term) {
    if (term.trim().isEmpty) return;
    
    // 移除已存在的相同搜索词
    _searchHistory.remove(term);
    
    // 添加到开头
    _searchHistory.insert(0, term);
    
    // 限制历史记录数量
    if (_searchHistory.length > _maxHistoryItems) {
      _searchHistory.removeRange(_maxHistoryItems, _searchHistory.length);
    }
    
    // 异步保存
    unawaited(saveHistory());
  }
  
  void removeSearchTerm(String term) {
    _searchHistory.remove(term);
    unawaited(saveHistory());
  }
  
  void clearHistory() {
    _searchHistory.clear();
    unawaited(saveHistory());
  }
  
  List<String> getRecentSearches(int count) {
    return _searchHistory.take(count).toList();
  }
  
  List<String> searchInHistory(String query) {
    if (query.isEmpty) return _searchHistory;
    
    return _searchHistory
        .where((term) => term.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }
}