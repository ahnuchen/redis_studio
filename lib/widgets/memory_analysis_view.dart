import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers/providers.dart';
import '../core/localization/app_localizations.dart';

class MemoryAnalysisView extends ConsumerStatefulWidget {
  const MemoryAnalysisView({super.key});

  @override
  ConsumerState<MemoryAnalysisView> createState() => _MemoryAnalysisViewState();
}

class _MemoryAnalysisViewState extends ConsumerState<MemoryAnalysisView> {
  bool _isAnalyzing = false;
  List<Map<String, dynamic>> _memoryResults = [];

  Future<void> _analyzeMemory() async {
    setState(() {
      _isAnalyzing = true;
      _memoryResults.clear();
    });

    try {
      final redisService = ref.read(redisServiceProvider);
      final keys = await redisService.scanKeys(count: 1000);
      
      for (final key in keys) {
        final usage = await redisService.getKeyMemoryUsage(key);
        final type = await redisService.executeCommand('TYPE $key');
        
        _memoryResults.add({
          'key': key,
          'type': type.firstOrNull ?? 'unknown',
          'size': usage,
        });
      }
      
      _memoryResults.sort((a, b) => b['size'].compareTo(a['size']));
      
    } catch (e) {
      // Handle error
    } finally {
      setState(() {
        _isAnalyzing = false;
      });
    }
  }

  String _formatBytes(int bytes) {
    if (bytes == 0) return '0 B';
    const units = ['B', 'KB', 'MB', 'GB'];
    int unitIndex = 0;
    double size = bytes.toDouble();
    
    while (size >= 1024 && unitIndex < units.length - 1) {
      size /= 1024;
      unitIndex++;
    }
    
    return '${size.toStringAsFixed(2)} ${units[unitIndex]}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[30]!),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey[20],
              border: Border(bottom: BorderSide(color: Colors.grey[30]!)),
            ),
            child: Row(
              children: [
                const Icon(FluentIcons.chart, size: 16),
                const SizedBox(width: 8),
                Text(AppLocalizations.of(context)?.memoryAnalysis ?? 'Memory Analysis'),
                const Spacer(),
                FilledButton(
                  onPressed: _isAnalyzing ? null : _analyzeMemory,
                  child: _isAnalyzing
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: ProgressRing(strokeWidth: 2),
                        )
                      : Text(AppLocalizations.of(context)?.startAnalysis ?? 'Start Analysis'),
                ),
              ],
            ),
          ),
          Expanded(
            child: _memoryResults.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(FluentIcons.chart, size: 48, color: Colors.grey),
                        const SizedBox(height: 16),
                        Text(AppLocalizations.of(context)?.noMemoryAnalysis ?? 'No memory analysis data'),
                        const SizedBox(height: 8),
                        FilledButton(
                          onPressed: _analyzeMemory,
                          child: Text(AppLocalizations.of(context)?.startAnalysis ?? 'Start Analysis'),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _memoryResults.length,
                    itemBuilder: (context, index) {
                      final item = _memoryResults[index];
                      return ListTile(
                        leading: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.blue,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            item['type'].toUpperCase(),
                            style: const TextStyle(fontSize: 10, color: Colors.white),
                          ),
                        ),
                        title: Text(item['key']),
                        subtitle: Text('${_formatBytes(item['size'])}'),
                        trailing: Text(
                          _formatBytes(item['size']),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}