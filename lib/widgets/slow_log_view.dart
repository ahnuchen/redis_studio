import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers/providers.dart';
import '../core/localization/app_localizations.dart';

class SlowLogView extends ConsumerStatefulWidget {
  const SlowLogView({super.key});

  @override
  ConsumerState<SlowLogView> createState() => _SlowLogViewState();
}

class _SlowLogViewState extends ConsumerState<SlowLogView> {
  List<String> _slowLogs = [];
  bool _isLoading = false;

  Future<void> _loadSlowLogs() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final redisService = ref.read(redisServiceProvider);
      final logs = await redisService.getSlowLog();
      setState(() {
        _slowLogs = logs;
      });
    } catch (e) {
      // Handle error
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _loadSlowLogs();
  }

  String _formatLogEntry(String log) {
    try {
      // Parse the slow log format
      final parts = log.split(',');
      if (parts.length >= 3) {
        final timestamp = parts[0];
        final duration = parts[1];
        final command = parts[2];
        return '[$timestamp] ${duration}ms: $command';
      }
    } catch (e) {
      return log;
    }
    return log;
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
                const Icon(FluentIcons.speed_high, size: 16),
                const SizedBox(width: 8),
                Text(AppLocalizations.of(context)!.slowLog),
                const Spacer(),
                IconButton(
                  icon: _isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: ProgressRing(strokeWidth: 2),
                        )
                      : const Icon(FluentIcons.refresh),
                  onPressed: _loadSlowLogs,
                ),
              ],
            ),
          ),
          Expanded(
            child: _slowLogs.isEmpty
                ? Center(
                    child: Text(AppLocalizations.of(context)!.noSlowQueries),
                  )
                : ListView.builder(
                    itemCount: _slowLogs.length,
                    itemBuilder: (context, index) {
                      return ListTile(
                        title: Text(
                          _formatLogEntry(_slowLogs[index]),
                          style: const TextStyle(
                            fontFamily: 'Courier New',
                            fontSize: 12,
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