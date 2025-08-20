import 'dart:convert';
import 'dart:io';
import 'package:get/get.dart';
import '../models/redis_key.dart';
import 'redis_service.dart';

class KeyService extends GetxService {
  final RedisService _redisService = Get.find();
  final RxList<RedisKey> _keys = <RedisKey>[].obs;
  final RxList<KeyTreeNode> _keyTree = <KeyTreeNode>[].obs;
  final RxString _searchPattern = '*'.obs;
  final Rx<RedisKeyType?> _filterType = Rx<RedisKeyType?>(null);
  final RxInt _currentPage = 0.obs;
  final RxInt _pageSize = 1000.obs;
  final RxBool _isLoading = false.obs;
  final RxString _sortBy = 'key'.obs;
  final RxBool _sortAsc = true.obs;
  final RxBool _showTreeView = false.obs;
  final RxString _keySeparator = ':'.obs;

  List<RedisKey> get keys => _keys;
  List<KeyTreeNode> get keyTree => _keyTree;
  String get searchPattern => _searchPattern.value;
  RedisKeyType? get filterType => _filterType.value;
  int get currentPage => _currentPage.value;
  int get pageSize => _pageSize.value;
  bool get isLoading => _isLoading.value;
  String get sortBy => _sortBy.value;
  bool get sortAsc => _sortAsc.value;
  bool get showTreeView => _showTreeView.value;
  String get keySeparator => _keySeparator.value;

  @override
  void onInit() {
    super.onInit();
    _setupKeyService();
  }

  void _setupKeyService() {
    // Listen to connection changes
    ever(_redisService._isConnected, (connected) {
      if (connected) {
        refreshKeys();
      } else {
        _keys.clear();
        _keyTree.clear();
      }
    });
  }

  Future<void> refreshKeys() async {
    if (!_redisService.isConnected) return;
    
    _isLoading.value = true;
    try {
      final filter = KeyFilter(
        pattern: _searchPattern.value,
        type: _filterType.value,
        count: _pageSize.value,
      );
      
      final keys = await _redisService.getKeys(filter: filter);
      _keys.assignAll(keys);
      
      if (_showTreeView.value) {
        await _buildKeyTree();
      }
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> _buildKeyTree() async {
    if (_keys.isEmpty) {
      _keyTree.clear();
      return;
    }

    final root = KeyTreeNode(name: 'root', path: '');
    final separator = _keySeparator.value;
    
    for (final key in _keys) {
      final parts = key.key.split(separator);
      _addToTree(root, parts, key.key);
    }
    
    _keyTree.assignAll(root.children);
  }

  void _addToTree(KeyTreeNode parent, List<String> parts, String fullKey) {
    if (parts.isEmpty) return;
    
    final current = parts.first;
    final remaining = parts.sublist(1);
    final currentPath = parent.path.isEmpty ? current : '${parent.path}$keySeparator$current';
    
    var node = parent.children.firstWhere(
      (child) => child.name == current,
      orElse: () {
        final newNode = KeyTreeNode(
          name: current,
          path: currentPath,
          isLeaf: remaining.isEmpty,
          keyCount: 0,
          totalKeyCount: 0,
          separator: keySeparator,
        );
        parent.children.add(newNode);
        return newNode;
      },
    );
    
    if (remaining.isEmpty) {
      // This is a leaf node (actual key)
      node.keyCount++;
      node.totalKeyCount++;
    } else {
      // This is a branch node
      _addToTree(node, remaining, fullKey);
      node.totalKeyCount++;
    }
  }

  // Filtering and searching
  void setSearchPattern(String pattern) {
    _searchPattern.value = pattern;
    refreshKeys();
  }

  void setFilterType(RedisKeyType? type) {
    _filterType.value = type;
    refreshKeys();
  }

  void setKeySeparator(String separator) {
    _keySeparator.value = separator;
    if (_showTreeView.value) {
      _buildKeyTree();
    }
  }

  void toggleTreeView(bool enabled) {
    _showTreeView.value = enabled;
    if (enabled) {
      _buildKeyTree();
    }
  }

  // Sorting
  void setSortBy(String field) {
    if (_sortBy.value == field) {
      _sortAsc.value = !_sortAsc.value;
    } else {
      _sortBy.value = field;
      _sortAsc.value = true;
    }
    _sortKeys();
  }

  void _sortKeys() {
    _keys.sort((a, b) {
      int compare;
      switch (_sortBy.value) {
        case 'key':
          compare = a.key.compareTo(b.key);
          break;
        case 'type':
          compare = a.type.toString().compareTo(b.type.toString());
          break;
        case 'ttl':
          compare = a.ttl.compareTo(b.ttl);
          break;
        case 'size':
          compare = a.size.compareTo(b.size);
          break;
        case 'memory':
          compare = a.memory.compareTo(b.memory);
          break;
        default:
          compare = a.key.compareTo(b.key);
      }
      return _sortAsc.value ? compare : -compare;
    });
  }

  // Pagination
  void setPageSize(int size) {
    _pageSize.value = size;
    refreshKeys();
  }

  void nextPage() {
    if ((_currentPage.value + 1) * _pageSize.value < _keys.length) {
      _currentPage.value++;
    }
  }

  void previousPage() {
    if (_currentPage.value > 0) {
      _currentPage.value--;
    }
  }

  void goToPage(int page) {
    _currentPage.value = page;
  }

  // Key operations
  Future<bool> deleteKey(String key) async {
    try {
      final success = await _redisService.executeCommand(['DEL', key]);
      if (success is int && success > 0) {
        _keys.removeWhere((k) => k.key == key);
        if (_showTreeView.value) {
          _buildKeyTree();
        }
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteKeys(List<String> keys) async {
    try {
      final success = await _redisService.executeCommand(['DEL', ...keys]);
      if (success is int && success > 0) {
        _keys.removeWhere((k) => keys.contains(k.key));
        if (_showTreeView.value) {
          _buildKeyTree();
        }
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> renameKey(String oldKey, String newKey) async {
    try {
      final success = await _redisService.executeCommand(['RENAME', oldKey, newKey]);
      if (success == 'OK') {
        await refreshKeys();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> setKeyTTL(String key, int seconds) async {
    try {
      final success = await _redisService.executeCommand(['EXPIRE', key, seconds.toString()]);
      if (success is int && success > 0) {
        final index = _keys.indexWhere((k) => k.key == key);
        if (index != -1) {
          final updatedKey = _keys[index].copyWith(ttl: seconds);
          _keys[index] = updatedKey;
        }
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> removeKeyTTL(String key) async {
    try {
      final success = await _redisService.executeCommand(['PERSIST', key]);
      if (success is int && success > 0) {
        final index = _keys.indexWhere((k) => k.key == key);
        if (index != -1) {
          final updatedKey = _keys[index].copyWith(ttl: -1);
          _keys[index] = updatedKey;
        }
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> duplicateKey(String key, String newKey) async {
    try {
      final value = await _redisService.executeCommand(['DUMP', key]);
      if (value != null) {
        final success = await _redisService.executeCommand(['RESTORE', newKey, '0', value]);
        if (success == 'OK') {
          await refreshKeys();
          return true;
        }
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Key creation
  Future<bool> createKey(String key, String type, dynamic value, {int ttl = -1}) async {
    try {
      bool success = false;
      
      switch (type.toLowerCase()) {
        case 'string':
          success = await _redisService.executeCommand(['SET', key, value.toString()]) == 'OK';
          break;
        case 'list':
          if (value is List) {
            success = await _redisService.executeCommand(['LPUSH', key, ...value.map((v) => v.toString())]) > 0;
          }
          break;
        case 'set':
          if (value is List) {
            success = await _redisService.executeCommand(['SADD', key, ...value.map((v) => v.toString())]) > 0;
          }
          break;
        case 'hash':
          if (value is Map) {
            final args = [key];
            value.forEach((k, v) {
              args.add(k.toString());
              args.add(v.toString());
            });
            success = await _redisService.executeCommand(['HMSET', ...args]) == 'OK';
          }
          break;
        case 'zset':
          if (value is Map) {
            final args = [key];
            value.forEach((k, v) {
              args.add(v.toString());
              args.add(k.toString());
            });
            success = await _redisService.executeCommand(['ZADD', ...args]) > 0;
          }
          break;
      }
      
      if (success && ttl > 0) {
        await _redisService.executeCommand(['EXPIRE', key, ttl.toString()]);
      }
      
      if (success) {
        await refreshKeys();
      }
      
      return success;
    } catch (e) {
      return false;
    }
  }

  // Import/Export
  Future<String> exportKeys(List<String> keys, {String format = 'json'}) async {
    final exported = <Map<String, dynamic>>[];
    
    for (final key in keys) {
      try {
        final type = await _getKeyType(key);
        final ttl = await _getKeyTTL(key);
        final value = await _getKeyValue(key, type);
        
        exported.add({
          'key': key,
          'type': type.toString().split('.').last,
          'ttl': ttl,
          'value': value,
        });
      } catch (e) {
        continue;
      }
    }
    
    switch (format.toLowerCase()) {
      case 'json':
        return jsonEncode(exported);
      case 'csv':
        return _exportToCSV(exported);
      default:
        return jsonEncode(exported);
    }
  }

  Future<bool> importKeys(String data, {String format = 'json'}) async {
    try {
      List<Map<String, dynamic>> keys;
      if (format.toLowerCase() == 'json') {
        keys = List<Map<String, dynamic>>.from(jsonDecode(data));
      } else {
        return false;
      }
      
      int imported = 0;
      for (final item in keys) {
        final success = await createKey(
          item['key'],
          item['type'],
          item['value'],
          ttl: item['ttl'] ?? -1,
        );
        if (success) imported++;
      }
      
      await refreshKeys();
      return imported == keys.length;
    } catch (e) {
      return false;
    }
  }

  String _exportToCSV(List<Map<String, dynamic>> keys) {
    final csv = StringBuffer();
    csv.writeln('key,type,ttl,value');
    
    for (final key in keys) {
      final value = jsonEncode(key['value']);
      csv.writeln('${key['key']},${key['type']},${key['ttl']},"$value"');
    }
    
    return csv.toString();
  }

  // Helper methods
  Future<RedisKeyType> _getKeyType(String key) async {
    try {
      final response = await _redisService.executeCommand(['TYPE', key]);
      final typeStr = response.toString().toLowerCase();
      
      switch (typeStr) {
        case 'string':
          return RedisKeyType.string;
        case 'list':
          return RedisKeyType.list;
        case 'set':
          return RedisKeyType.set;
        case 'hash':
          return RedisKeyType.hash;
        case 'zset':
          return RedisKeyType.zset;
        case 'stream':
          return RedisKeyType.stream;
        default:
          return RedisKeyType.unknown;
      }
    } catch (e) {
      return RedisKeyType.unknown;
    }
  }

  Future<int> _getKeyTTL(String key) async {
    try {
      final response = await _redisService.executeCommand(['TTL', key]);
      return response is int ? response : -1;
    } catch (e) {
      return -1;
    }
  }

  Future<dynamic> _getKeyValue(String key, RedisKeyType type) async {
    try {
      String command;
      switch (type) {
        case RedisKeyType.string:
          return await _redisService.executeCommand(['GET', key]);
        case RedisKeyType.list:
          return await _redisService.executeCommand(['LRANGE', key, '0', '-1']);
        case RedisKeyType.set:
          return await _redisService.executeCommand(['SMEMBERS', key]);
        case RedisKeyType.hash:
          return await _redisService.executeCommand(['HGETALL', key]);
        case RedisKeyType.zset:
          return await _redisService.executeCommand(['ZRANGE', key, '0', '-1', 'WITHSCORES']);
        case RedisKeyType.stream:
          return await _redisService.executeCommand(['XRANGE', key, '-', '+']);
        default:
          return null;
      }
    } catch (e) {
      return null;
    }
  }

  // Get filtered and sorted keys
  List<RedisKey> getFilteredKeys({String? pattern, RedisKeyType? type}) {
    var filtered = _keys;
    
    if (pattern != null && pattern.isNotEmpty && pattern != '*') {
      filtered = filtered.where((key) => 
        key.key.toLowerCase().contains(pattern.toLowerCase())
      ).toList();
    }
    
    if (type != null) {
      filtered = filtered.where((key) => key.type == type).toList();
    }
    
    return filtered;
  }

  // Get paginated keys
  List<RedisKey> getPaginatedKeys(int page, int pageSize) {
    final start = page * pageSize;
    final end = start + pageSize;
    
    if (start >= _keys.length) return [];
    if (end > _keys.length) return _keys.skip(start).toList();
    
    return _keys.skip(start).take(pageSize).toList();
  }

  // Get tree nodes by path
  KeyTreeNode? getTreeNodeByPath(String path) {
    if (path.isEmpty) return null;
    
    final parts = path.split(keySeparator);
    KeyTreeNode? current;
    
    for (final node in _keyTree) {
      if (_findNodeByPath(node, parts)) {
        current = node;
        break;
      }
    }
    
    return current;
  }

  bool _findNodeByPath(KeyTreeNode node, List<String> parts) {
    if (parts.isEmpty) return false;
    
    if (node.name == parts.first) {
      if (parts.length == 1) return true;
      
      final remaining = parts.sublist(1);
      for (final child in node.children) {
        if (_findNodeByPath(child, remaining)) {
          return true;
        }
      }
    }
    
    return false;
  }

  // Get keys under tree node
  List<RedisKey> getKeysUnderTreeNode(KeyTreeNode node) {
    final prefix = node.path + keySeparator;
    return _keys.where((key) => key.key.startsWith(prefix)).toList();
  }

  // Search suggestions
  List<String> getSearchSuggestions(String query) {
    if (query.isEmpty) return [];
    
    final suggestions = <String>{};
    for (final key in _keys) {
      if (key.key.toLowerCase().contains(query.toLowerCase())) {
        suggestions.add(key.key);
      }
    }
    
    return suggestions.take(10).toList();
  }

  // Bulk operations
  Future<int> deleteKeysByPattern(String pattern) async {
    final keysToDelete = _keys.where((key) {
      final regex = RegExp(pattern.replaceAll('*', '.*'));
      return regex.hasMatch(key.key);
    }).map((key) => key.key).toList();
    
    if (keysToDelete.isEmpty) return 0;
    
    final deleted = await deleteKeys(keysToDelete);
    return deleted ? keysToDelete.length : 0;
  }

  Future<bool> exportKeysByPattern(String pattern, String filePath) async {
    final keysToExport = _keys.where((key) {
      final regex = RegExp(pattern.replaceAll('*', '.*'));
      return regex.hasMatch(key.key);
    }).map((key) => key.key).toList();
    
    final data = await exportKeys(keysToExport);
    
    try {
      final file = File(filePath);
      await file.writeAsString(data);
      return true;
    } catch (e) {
      return false;
    }
  }
}