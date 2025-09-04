import 'dart:async';
import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/localization/app_localizations.dart';
import '../../core/providers/providers.dart';

class MonitoringView extends ConsumerStatefulWidget {
  const MonitoringView({super.key});

  @override
  ConsumerState<MonitoringView> createState() => _MonitoringViewState();
}

class _MonitoringViewState extends ConsumerState<MonitoringView> {
  Timer? _refreshTimer;
  bool _isAutoRefresh = false;

  @override
  void initState() {
    super.initState();
    _startAutoRefresh();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  void _startAutoRefresh() {
    _refreshTimer?.cancel();
    if (_isAutoRefresh) {
      _refreshTimer = Timer.periodic(const Duration(seconds: 2), (_) {
        ref.read(redisConnectionProvider.notifier).refreshMonitoring();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final monitoringState = ref.watch(redisConnectionProvider);
    final serverInfo = monitoringState.serverInfo;
    final memoryInfo = monitoringState.memoryInfo;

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
                const Icon(FluentIcons.chart, size: 16),
                const SizedBox(width: 8),
                Text(AppLocalizations.of(context)?.redisMonitoring ?? 'Redis Monitoring'),
                const Spacer(),
                ToggleSwitch(
                  checked: _isAutoRefresh,
                  onChanged: (value) {
                    setState(() {
                      _isAutoRefresh = value;
                      _startAutoRefresh();
                    });
                  },
                  content: Text(AppLocalizations.of(context)?.autoRefresh ?? 'Auto Refresh'),
                ),
                IconButton(
                  icon: const Icon(FluentIcons.refresh),
                  onPressed: () {
                    ref.read(redisConnectionProvider.notifier).refreshMonitoring();
                  },
                ),
              ],
            ),
          ),
          
          // Monitoring content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Server Info
                  _buildSectionHeader(AppLocalizations.of(context)?.serverInformation ?? 'Server Information'),
                  const SizedBox(height: 8),
                  _buildInfoGrid([
                    [AppLocalizations.of(context)?.redisVersion ?? 'Redis Version', serverInfo['redis_version'] ?? 'Unknown'],
                    [AppLocalizations.of(context)?.processId ?? 'Process ID', serverInfo['process_id'] ?? 'Unknown'],
                    [AppLocalizations.of(context)?.uptime ?? 'Uptime', serverInfo['uptime_in_seconds'] ?? 'Unknown'],
                    [AppLocalizations.of(context)?.role ?? 'Role', serverInfo['role'] ?? 'Unknown'],
                    [AppLocalizations.of(context)?.mode ?? 'Mode', serverInfo['redis_mode'] ?? 'Unknown'],
                  ]),
                  
                  const SizedBox(height: 24),
                  
                  // Memory Info
                  _buildSectionHeader(AppLocalizations.of(context)?.memoryUsage ?? 'Memory Usage'),
                  const SizedBox(height: 8),
                  _buildMemoryProgress(
                    int.tryParse(memoryInfo['used_memory'] ?? '0') ?? 0,
                    int.tryParse(memoryInfo['used_memory_peak'] ?? '0') ?? 0,
                  ),
                  const SizedBox(height: 8),
                  _buildInfoGrid([
                    [AppLocalizations.of(context)?.usedMemory ?? 'Used Memory', memoryInfo['used_memory_human'] ?? '0B'],
                    [AppLocalizations.of(context)?.peakMemory ?? 'Peak Memory', memoryInfo['used_memory_peak_human'] ?? '0B'],
                    [AppLocalizations.of(context)?.luaMemory ?? 'Lua Memory', memoryInfo['used_memory_lua'] ?? '0B'],
                    [AppLocalizations.of(context)?.fragmentationRatio ?? 'Fragmentation Ratio', memoryInfo['mem_fragmentation_ratio'] ?? '1.0'],
                  ]),
                  
                  const SizedBox(height: 24),
                  
                  // Stats
                  _buildSectionHeader(AppLocalizations.of(context)?.statistics ?? 'Statistics'),
                  const SizedBox(height: 8),
                  _buildInfoGrid([
                    [AppLocalizations.of(context)?.connectedClients ?? 'Connected Clients', serverInfo['connected_clients'] ?? '0'],
                    [AppLocalizations.of(context)?.totalConnections ?? 'Total Connections', serverInfo['total_connections_received'] ?? '0'],
                    [AppLocalizations.of(context)?.totalCommands ?? 'Total Commands', serverInfo['total_commands_processed'] ?? '0'],
                    [AppLocalizations.of(context)?.keyspaceHits ?? 'Keyspace Hits', serverInfo['keyspace_hits'] ?? '0'],
                    [AppLocalizations.of(context)?.keyspaceMisses ?? 'Keyspace Misses', serverInfo['keyspace_misses'] ?? '0'],
                    [AppLocalizations.of(context)?.blockedClients ?? 'Blocked Clients', serverInfo['blocked_clients'] ?? '0'],
                  ]),
                  
                  const SizedBox(height: 24),
                  
                  // Keyspace
                  _buildSectionHeader(AppLocalizations.of(context)?.keyspace ?? 'Keyspace'),
                  const SizedBox(height: 8),
                  _buildKeyspaceTable(monitoringState.databaseSizes),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildInfoGrid(List<List<String>> items) {
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: items.map((item) => _buildInfoItem(item[0], item[1])).toList(),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey[20],
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[60],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMemoryProgress(int current, int peak) {
    final percentage = peak > 0 ? (current / peak).clamp(0, 1) : 0.0;
    
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${AppLocalizations.of(context)?.usedMemory ?? 'Used Memory'}: ${(current / 1024 / 1024).toStringAsFixed(2)} MB'),
            Text('${AppLocalizations.of(context)?.peakMemory ?? 'Peak Memory'}: ${(peak / 1024 / 1024).toStringAsFixed(2)} MB'),
          ],
        ),
        const SizedBox(height: 8),
        ProgressBar(
          value: percentage.toDouble(),
          strokeWidth: 8,
        ),
      ],
    );
  }

  Widget _buildKeyspaceTable(List<int> databaseSizes) {
    return Table(
      border: TableBorder.all(color: Colors.grey[30]!),
      children: [
        TableRow(
          children: [
            const Padding(
              padding: EdgeInsets.all(8),
              child: Text('Database', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            const Padding(
              padding: EdgeInsets.all(8),
              child: Text('Keys', style: TextStyle(fontWeight: FontWeight.bold))
            ),
          ],
        ),
        ...databaseSizes.asMap().entries.map((entry) {
          final dbIndex = entry.key;
          final keyCount = entry.value;
          
          return TableRow(
            children: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text('${AppLocalizations.of(context)?.database ?? 'Database'} $dbIndex'),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(keyCount.toString()),
              ),
            ],
          );
        }).toList(),
      ],
    );
  }
}