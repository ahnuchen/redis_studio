import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers/providers.dart';
import '../core/localization/app_localizations.dart';

class KeyFilterView extends ConsumerStatefulWidget {
  const KeyFilterView({super.key});

  @override
  ConsumerState<KeyFilterView> createState() => _KeyFilterViewState();
}

class _KeyFilterViewState extends ConsumerState<KeyFilterView> {
  String _searchPattern = '*';
  String _selectedType = 'all';
  bool _showExpired = true;
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _applyFilters() {
    ref.read(redisConnectionProvider.notifier).loadKeys(pattern: _searchPattern);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey[20],
        border: Border(bottom: BorderSide(color: Colors.grey[30]!)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextBox(
              controller: _controller,
              placeholder: AppLocalizations.of(context)?.keyToSearch ?? 'Search keys...',
              onSubmitted: (value) {
                setState(() {
                  _searchPattern = value.isEmpty ? '*' : '*$value*';
                  _applyFilters();
                });
              },
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 120,
            child: ComboBox<String>(
              value: _selectedType,
              items: [
                ComboBoxItem(value: 'all', child: Text(AppLocalizations.of(context)?.allTypes ?? 'All Types')),
                ComboBoxItem(value: 'string', child: Text(AppLocalizations.of(context)?.string ?? 'String')),
                ComboBoxItem(value: 'hash', child: Text(AppLocalizations.of(context)?.hash ?? 'Hash')),
                ComboBoxItem(value: 'list', child: Text(AppLocalizations.of(context)?.list ?? 'List')),
                ComboBoxItem(value: 'set', child: Text(AppLocalizations.of(context)?.set ?? 'Set')),
                ComboBoxItem(value: 'zset', child: Text(AppLocalizations.of(context)?.zset ?? 'Sorted Set')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedType = value;
                  });
                }
              },
            ),
          ),
          const SizedBox(width: 8),
          ToggleSwitch(
            checked: _showExpired,
            onChanged: (value) {
              setState(() {
                _showExpired = value;
              });
            },
            content: Text(AppLocalizations.of(context)?.showExpired ?? 'Show Expired'),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: _applyFilters,
            child: Text(AppLocalizations.of(context)?.apply ?? 'Apply'),
          ),
        ],
      ),
    );
  }
}