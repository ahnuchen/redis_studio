import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/providers.dart';
import '../../core/localization/app_localizations.dart';

class ConsoleView extends ConsumerStatefulWidget {
  const ConsoleView({super.key});

  @override
  ConsumerState<ConsoleView> createState() => _ConsoleViewState();
}

class _ConsoleViewState extends ConsumerState<ConsoleView> {
  final TextEditingController _commandController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<String> _commandHistory = [];
  int _historyIndex = -1;

  @override
  void dispose() {
    _commandController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _executeCommand() async {
    final command = _commandController.text.trim();
    if (command.isEmpty) return;

    _commandController.clear();
    
    setState(() {
      _commandHistory.add(command);
      _historyIndex = _commandHistory.length;
    });

    ref.read(redisConnectionProvider.notifier).executeConsoleCommand(command);
    
    // Scroll to bottom
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    });
  }

  void _handleKeyUp() {
    if (_commandHistory.isEmpty) return;
    
    setState(() {
      _historyIndex = (_historyIndex - 1).clamp(0, _commandHistory.length - 1);
      _commandController.text = _commandHistory[_historyIndex];
      _commandController.selection = TextSelection.fromPosition(
        TextPosition(offset: _commandController.text.length),
      );
    });
  }

  void _handleKeyDown() {
    if (_commandHistory.isEmpty) return;
    
    setState(() {
      _historyIndex = (_historyIndex + 1).clamp(0, _commandHistory.length);
      if (_historyIndex < _commandHistory.length) {
        _commandController.text = _commandHistory[_historyIndex];
      } else {
        _commandController.clear();
      }
      _commandController.selection = TextSelection.fromPosition(
        TextPosition(offset: _commandController.text.length),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final consoleState = ref.watch(redisConnectionProvider);

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[30]!),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey[20],
              border: Border(bottom: BorderSide(color: Colors.grey[30]!)),
            ),
            child: Row(
              children: [
                const Icon(FluentIcons.command_prompt, size: 16),
                const SizedBox(width: 8),
                Text(AppLocalizations.of(context)?.redisConsole ?? 'Redis Console'),
                const Spacer(),
                IconButton(
                  icon: const Icon(FluentIcons.clear),
                  onPressed: () {
                    ref.read(redisConnectionProvider.notifier).clearConsole();
                  },
                ),
              ],
            ),
          ),
          
          // Console output
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(8),
              color: Colors.black,
              child: ListView.builder(
                controller: _scrollController,
                itemCount: consoleState.consoleOutput.length,
                itemBuilder: (context, index) {
                  final line = consoleState.consoleOutput[index];
                  final isError = line.contains('Error:') || line.contains('error');
                  final isCommand = line.startsWith('redis-cli >');
                  
                  return SelectableText(
                    line,
                    style: TextStyle(
                      fontFamily: 'Courier New',
                      fontSize: 12,
                      color: isError 
                          ? Colors.red 
                          : isCommand 
                              ? Colors.green 
                              : Colors.white,
                    ),
                  );
                },
              ),
            ),
          ),
          
          // Command input
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey[20],
              border: Border(top: BorderSide(color: Colors.grey[30]!)),
            ),
            child: Row(
              children: [
                const Text('redis-cli >', style: TextStyle(color: Color.fromARGB(255, 0, 128, 0))),
                const SizedBox(width: 8),
                Expanded(
                  child: TextBox(
                    controller: _commandController,
                    placeholder: AppLocalizations.of(context)?.enterToExec ?? 'Press Enter to execute',
                    onSubmitted: (_) => _executeCommand(),
                    style: const TextStyle(fontFamily: 'Courier New'),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _executeCommand,
                  child: Text(AppLocalizations.of(context)?.execute ?? 'Execute'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void didUpdateWidget(ConsoleView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Auto-scroll when new content is added
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 100),
          curve: Curves.easeOut,
        );
      }
    });
  }
}