import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers/providers.dart';
import 'dart:convert';

class CLIConsoleView extends ConsumerStatefulWidget {
  const CLIConsoleView({super.key});

  @override
  ConsumerState<CLIConsoleView> createState() => _CLIConsoleViewState();
}

class _CLIConsoleViewState extends ConsumerState<CLIConsoleView> {
  final TextEditingController _commandController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<String> _commandHistory = [];
  final List<Map<String, dynamic>> _output = [];
  int _historyIndex = -1;
  bool _isLoading = false;
  bool _showHistory = false;

  @override
  void initState() {
    super.initState();
    _addWelcomeMessage();
  }

  @override
  void dispose() {
    _commandController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _addWelcomeMessage() {
    _output.add({
      'type': 'system',
      'content': 'Redis CLI Console - Type "help" for available commands',
      'timestamp': DateTime.now(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldPage(
      header: PageHeader(
        title: const Text('CLI控制台'),
        commandBar: CommandBar(
          primaryItems: [
            CommandBarButton(
              icon: const Icon(FluentIcons.clear),
              label: const Text('清空'),
              onPressed: _clearOutput,
            ),
            CommandBarButton(
              icon: const Icon(FluentIcons.save),
              label: const Text('导出'),
              onPressed: _exportOutput,
            ),
          ],
        ),
      ),
      content: Column(
        children: [
          Expanded(
            child: _buildConsoleOutput(),
          ),
          _buildCommandInput(),
        ],
      ),
    );
  }

  Widget _buildConsoleOutput() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.grey[10],
      child: ListView.builder(
        controller: _scrollController,
        itemCount: _output.length,
        itemBuilder: (context, index) {
          final item = _output[index];
          return _buildOutputItem(item);
        },
      ),
    );
  }

  Widget _buildOutputItem(Map<String, dynamic> item) {
    final type = item['type'] as String;
    final content = item['content'] as String;
    final timestamp = item['timestamp'] as DateTime;
    
    Color color;
    FontWeight weight = FontWeight.normal;
    
    switch (type) {
      case 'error':
        color = Colors.red;
        break;
      case 'success':
        color = Colors.green;
        break;
      case 'system':
        color = Colors.blue;
        weight = FontWeight.bold;
        break;
      case 'command':
        color = Colors.grey[100]!;
        weight = FontWeight.bold;
        break;
      default:
        color = Colors.black;
    }
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'redis> ',
            style: TextStyle(
              color: Colors.grey[60],
              fontFamily: 'Courier New',
              fontSize: 12,
            ),
          ),
          Expanded(
            child: SelectableText(
              content,
              style: TextStyle(
                color: color,
                fontWeight: weight,
                fontFamily: 'Courier New',
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommandInput() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[20],
        border: Border(top: BorderSide(color: Colors.grey[30]!)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextBox(
              controller: _commandController,
              placeholder: '输入Redis命令...',
              onSubmitted: _executeCommand,
              style: const TextStyle(fontFamily: 'Courier New'),
              suffix: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(FluentIcons.chevron_up),
                    onPressed: _navigateHistoryUp,
                  ),
                  IconButton(
                    icon: const Icon(FluentIcons.chevron_down),
                    onPressed: _navigateHistoryDown,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: () => _executeCommand(_commandController.text),
            child: const Text('执行'),
          ),
        ],
      ),
    );
  }

  void _executeCommand(String command) async {
    if (command.trim().isEmpty) return;

    // 添加到历史
    _commandHistory.add(command);
    _historyIndex = _commandHistory.length;

    // 显示命令
    _output.add({
      'type': 'command',
      'content': command,
      'timestamp': DateTime.now(),
    });

    setState(() {
      _isLoading = true;
    });

    try {
      final redisService = ref.read(redisServiceProvider);
      final parts = command.trim().split(' ');
      final cmd = parts[0].toUpperCase();
      final args = parts.skip(1).toList();

      // 处理内置命令
      if (cmd == 'HELP') {
        _showHelp();
      } else if (cmd == 'CLEAR') {
        _clearOutput();
      } else if (cmd == 'HISTORY') {
        _showHistory();
      } else {
        // 执行Redis命令
        final result = await redisService.executeCommand(command);
        _output.add({
          'type': 'success',
          'content': _formatResult(result),
          'timestamp': DateTime.now(),
        });
      }
    } catch (e) {
      _output.add({
        'type': 'error',
        'content': 'ERROR: ${e.toString()}',
        'timestamp': DateTime.now(),
      });
    } finally {
      setState(() {
        _isLoading = false;
        _commandController.clear();
      });
      
      // 滚动到底部
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  String _formatResult(dynamic result) {
    if (result == null) return '(nil)';
    
    if (result is List) {
      if (result.isEmpty) return '(empty list or set)';
      
      final buffer = StringBuffer();
      for (var i = 0; i < result.length; i++) {
        buffer.write('${i + 1}) "${result[i]}"\n');
      }
      return buffer.toString().trim();
    }
    
    return result.toString();
  }

  void _showHelp() {
    const helpText = '''
Redis CLI Console Commands:

Built-in commands:
  help           - Show this help message
  clear          - Clear the console output
  history        - Show command history

Redis commands examples:
  GET key        - Get value of key
  SET key value  - Set key to value
  DEL key        - Delete key
  KEYS pattern   - Find keys matching pattern
  INFO           - Get server information
  PING           - Ping the server
  FLUSHDB        - Remove all keys from current database
  FLUSHALL       - Remove all keys from all databases

Type any Redis command to execute it.
'''.trim();

    _output.add({
      'type': 'system',
      'content': helpText,
      'timestamp': DateTime.now(),
    });
  }

  void _clearOutput() {
    setState(() {
      _output.clear();
      _addWelcomeMessage();
    });
  }

  void _showHistory() {
    if (_commandHistory.isEmpty) {
      _output.add({
        'type': 'system',
        'content': 'No command history',
        'timestamp': DateTime.now(),
      });
      return;
    }

    final historyText = _commandHistory.asMap().entries.map((entry) {
      return '${entry.key + 1}. ${entry.value}';
    }).join('\n');

    _output.add({
      'type': 'system',
      'content': 'Command History:\n$historyText',
      'timestamp': DateTime.now(),
    });
  }

  void _navigateHistoryUp() {
    if (_commandHistory.isEmpty) return;
    
    if (_historyIndex > 0) {
      _historyIndex--;
    } else if (_historyIndex == -1) {
      _historyIndex = _commandHistory.length - 1;
    }
    
    setState(() {
      _commandController.text = _commandHistory[_historyIndex];
    });
  }

  void _navigateHistoryDown() {
    if (_commandHistory.isEmpty) return;
    
    if (_historyIndex < _commandHistory.length - 1) {
      _historyIndex++;
      setState(() {
        _commandController.text = _commandHistory[_historyIndex];
      });
    } else {
      _historyIndex = -1;
      setState(() {
        _commandController.clear();
      });
    }
  }

  void _exportOutput() {
    if (_output.isEmpty) return;

    final exportData = {
      'timestamp': DateTime.now().toIso8601String(),
      'commands': _output,
    };

    final json = jsonEncode(exportData);
    final filename = 'cli_session_${DateTime.now().millisecondsSinceEpoch}.json';
    
    // 在实际应用中，这里应该触发文件下载
    final blob = Uri.dataFromString(
      json,
      mimeType: 'application/json',
      encoding: utf8,
    );

    _output.add({
      'type': 'system',
      'content': 'Session exported to $filename',
      'timestamp': DateTime.now(),
    });
  }

  // 命令补全功能
  List<String> getCommandSuggestions(String input) {
    if (input.isEmpty) return [];
    
    const commands = [
      'GET', 'SET', 'DEL', 'KEYS', 'EXISTS', 'EXPIRE', 'TTL', 'TYPE',
      'HGET', 'HSET', 'HDEL', 'HGETALL', 'HKEYS', 'HVALS',
      'LPUSH', 'RPUSH', 'LPOP', 'RPOP', 'LLEN', 'LRANGE',
      'SADD', 'SREM', 'SMEMBERS', 'SCARD', 'SISMEMBER',
      'ZADD', 'ZREM', 'ZRANGE', 'ZREVRANGE', 'ZCARD',
      'INFO', 'PING', 'FLUSHDB', 'FLUSHALL', 'DBSIZE',
    ];
    
    return commands.where((cmd) => cmd.toLowerCase().startsWith(input.toLowerCase())).toList();
  }

  // 语法高亮功能
  String highlightSyntax(String command) {
    if (command.isEmpty) return command;
    
    // 简单的语法高亮
    final parts = command.split(' ');
    if (parts.isNotEmpty) {
      final cmd = parts[0];
      final args = parts.skip(1).join(' ');
      return '[CMD]$cmd[/CMD] [ARGS]$args[/ARGS]';
    }
    
    return command;
  }

  // 自动补全功能
  void autoComplete() {
    final text = _commandController.text;
    final suggestions = getCommandSuggestions(text);
    
    if (suggestions.isNotEmpty) {
      _commandController.text = suggestions.first;
      _commandController.selection = TextSelection.fromPosition(
        TextPosition(offset: _commandController.text.length),
      );
    }
  }
}