import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/redis_key.dart';

class VirtualScrollKeyList extends ConsumerStatefulWidget {
  final List<RedisKey> keys;
  final Function(RedisKey) onKeyTap;
  final Function(RedisKey)? onKeyLongPress;
  final double itemHeight;
  
  const VirtualScrollKeyList({
    super.key,
    required this.keys,
    required this.onKeyTap,
    this.onKeyLongPress,
    this.itemHeight = 60.0,
  });

  @override
  ConsumerState<VirtualScrollKeyList> createState() => _VirtualScrollKeyListState();
}

class _VirtualScrollKeyListState extends ConsumerState<VirtualScrollKeyList> {
  final ScrollController _scrollController = ScrollController();
  final Map<int, Widget> _cachedItems = <int, Widget>{};
  final Set<int> _visibleIndices = <int>{};
  
  // 虚拟滚动参数
  static const int _preloadCount = 5; // 预加载的项目数量
  static const int _cacheSize = 50; // 缓存大小
  
  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }
  
  @override
  void dispose() {
    _scrollController.dispose();
    _cachedItems.clear();
    _visibleIndices.clear();
    super.dispose();
  }
  
  void _onScroll() {
    if (!_scrollController.hasClients) return;
    
    final firstVisible = _calculateFirstVisibleIndex();
    final lastVisible = _calculateLastVisibleIndex();
    
    final newVisibleIndices = Set<int>();
    for (int i = firstVisible; i <= lastVisible; i++) {
      if (i >= 0 && i < widget.keys.length) {
        newVisibleIndices.add(i);
      }
    }
    
    // 检查可见项目是否发生变化
    if (newVisibleIndices.difference(_visibleIndices).isNotEmpty ||
        _visibleIndices.difference(newVisibleIndices).isNotEmpty) {
      setState(() {
        _visibleIndices.clear();
        _visibleIndices.addAll(newVisibleIndices);
        _cleanupCache();
      });
    }
  }
  
  int _calculateFirstVisibleIndex() {
    final offset = _scrollController.offset;
    return (offset / widget.itemHeight).floor() - _preloadCount;
  }
  
  int _calculateLastVisibleIndex() {
    final offset = _scrollController.offset;
    final viewportHeight = _scrollController.position.viewportDimension;
    final lastIndex = ((offset + viewportHeight) / widget.itemHeight).ceil();
    return lastIndex + _preloadCount;
  }
  
  void _cleanupCache() {
    // 清理不可见且超出缓存范围的项目
    final keysToRemove = <int>[];
    for (final index in _cachedItems.keys) {
      if (!_visibleIndices.contains(index) && 
          (_visibleIndices.isEmpty || 
           (index < _visibleIndices.first - _cacheSize || 
            index > _visibleIndices.last + _cacheSize))) {
        keysToRemove.add(index);
      }
    }
    
    for (final key in keysToRemove) {
      _cachedItems.remove(key);
    }
  }
  
  Widget _buildKeyItem(int index) {
    if (index < 0 || index >= widget.keys.length) {
      return const SizedBox.shrink();
    }
    
    final key = widget.keys[index];
    
    return Container(
      height: widget.itemHeight,
      child: KeyListItem(
        key: ValueKey(key.key),
        redisKey: key,
        onTap: () => widget.onKeyTap(key),
        onLongPress: widget.onKeyLongPress != null 
            ? () => widget.onKeyLongPress!(key) 
            : null,
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    if (widget.keys.isEmpty) {
      return const Center(
        child: Text('没有找到键'),
      );
    }
    
    return ListView.builder(
      controller: _scrollController,
      itemCount: widget.keys.length,
      itemExtent: widget.itemHeight,
      prototypeItem: _buildKeyItem(0),
      itemBuilder: (context, index) {
        // 如果项目在缓存中，直接返回
        if (_cachedItems.containsKey(index)) {
          return _cachedItems[index]!;
        }
        
        // 如果项目可见，构建并缓存
        if (_visibleIndices.contains(index)) {
          final item = _buildKeyItem(index);
          _cachedItems[index] = item;
          return item;
        }
        
        // 返回空白占位符
        return const SizedBox.shrink();
      },
    );
  }
}

class KeyListItem extends StatelessWidget {
  final RedisKey redisKey;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  
  const KeyListItem({
    super.key,
    required this.redisKey,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile.selectable(
      title: Text(
        redisKey.key,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
      subtitle: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: _getTypeColor(redisKey.type),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              redisKey.type.toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (redisKey.ttl != null && redisKey.ttl! > 0)
            Text(
              'TTL: ${_formatTTL(redisKey.ttl!)}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (redisKey.size != null && redisKey.size > 0)
            Text(
              _formatSize(redisKey.size),
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          const SizedBox(width: 8),
          const Icon(FluentIcons.chevron_right, size: 16),
        ],
      ),
      onPressed: onTap,
      onSecondaryTap: onLongPress,
    );
  }
  
  Color _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'string':
        return Colors.blue;
      case 'hash':
        return Colors.green;
      case 'list':
        return Colors.orange;
      case 'set':
        return Colors.purple;
      case 'zset':
        return Colors.red;
      case 'stream':
        return Colors.teal;
      case 'json':
      case 'rejson':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }
  
  String _formatTTL(int ttl) {
    if (ttl < 60) return '${ttl}s';
    if (ttl < 3600) return '${(ttl / 60).floor()}m';
    if (ttl < 86400) return '${(ttl / 3600).floor()}h';
    return '${(ttl / 86400).floor()}d';
  }
  
  String _formatSize(int size) {
    if (size < 1024) return '${size}B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(1)}KB';
    if (size < 1024 * 1024 * 1024) return '${(size / (1024 * 1024)).toStringAsFixed(1)}MB';
    return '${(size / (1024 * 1024 * 1024)).toStringAsFixed(1)}GB';
  }
}