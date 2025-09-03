import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers/providers.dart';
import '../core/services/redis_service.dart';
import '../models/connection_config.dart';
import '../models/redis_key.dart';

class TestRedisPage extends ConsumerStatefulWidget {
  const TestRedisPage({super.key});

  @override
  ConsumerState<TestRedisPage> createState() => _TestRedisPageState();
}

class _TestRedisPageState extends ConsumerState<TestRedisPage> {
  final TextEditingController _hostController = TextEditingController(text: 'localhost');
  final TextEditingController _portController = TextEditingController(text: '6379');
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  List<RedisKey> _keys = [];
  String? _error;

  @override
  void dispose() {
    _hostController.dispose();
    _portController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _testConnection() async {
    setState(() {
      _isLoading = true;
      _error = null;
      _keys = [];
    });

    try {
      final redisService = RedisService();
      
      final config = ConnectionConfig(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: 'Test Connection',
        host: _hostController.text,
        port: int.parse(_portController.text),
        password: _passwordController.text.isEmpty ? null : _passwordController.text,
        database: 0,
      );

      await redisService.connect(config);
      
      // Test getting keys
      final keys = await redisService.getKeys(pattern: '*');
      
      setState(() {
        _keys = keys;
        _isLoading = false;
      });

      // Add some test data if no keys exist
      if (keys.isEmpty) {
        await _addTestData(redisService);
        final newKeys = await redisService.getKeys(pattern: '*');
        setState(() {
          _keys = newKeys;
        });
      }

      await redisService.disconnect();
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _addTestData(RedisService redisService) async {
    try {
      await redisService.setStringValue('test:string', 'Hello Redis!');
      await redisService.setHashValue('test:hash', {
        'name': 'Redis Studio',
        'version': '1.0.0',
        'description': 'A powerful Redis client'
      });
      await redisService.setListValue('test:list', [
        'item1', 'item2', 'item3'
      ]);
      await redisService.setSetValue('test:set', [
        'member1', 'member2', 'member3'
      ]);
    } catch (e) {
      print('Failed to add test data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldPage(
      header: PageHeader(title: const Text('Redis连接测试')),
      content: Column(
        children: [
          // Connection Form
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[20],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('连接配置', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Column(
                  children: [
                    const Text('主机', style: TextStyle(fontWeight: FontWeight.w500)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: TextBox(
                            controller: _hostController,
                            placeholder: '主机地址',
                          ),
                        ),
                        const SizedBox(width: 16),
                        SizedBox(
                          width: 120,
                          child: TextBox(
                            controller: _portController,
                            placeholder: '端口',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Column(
                  children: [
                    const Text('密码', style: TextStyle(fontWeight: FontWeight.w500)),
                    const SizedBox(height: 4),
                    TextBox(
                      controller: _passwordController,
                      placeholder: '密码 (可选)',
                      obscureText: true,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FilledButton(
                      onPressed: _isLoading ? null : _testConnection,
                      child: _isLoading
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: ProgressRing(strokeWidth: 2),
                            )
                          : const Text('测试连接'),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _error!,
                        style: TextStyle(color: Colors.red),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Keys Display
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[20],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Keys列表 (${_keys.length})',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  if (_isLoading)
                    const Center(child: ProgressRing())
                  else if (_keys.isEmpty)
                    const Center(child: Text('没有找到keys，请确保Redis服务器正在运行'))
                  else
                    Expanded(
                      child: ListView.builder(
                        itemCount: _keys.length,
                        itemBuilder: (context, index) {
                          final key = _keys[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              title: Text(key.key),
                              subtitle: Text('类型: ${key.type} | TTL: ${key.ttl}'),
                              leading: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _getTypeColor(key.type),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  key.type.toUpperCase(),
                                  style: const TextStyle(color: Colors.white, fontSize: 12),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'string':
        return Colors.orange;
      case 'hash':
        return Colors.blue;
      case 'list':
        return Colors.green;
      case 'set':
        return Colors.purple;
      case 'zset':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}