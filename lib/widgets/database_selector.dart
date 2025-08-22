import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers/providers.dart';
import '../core/localization/app_localizations.dart';

class DatabaseSelector extends ConsumerWidget {
  const DatabaseSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connectionState = ref.watch(redisConnectionProvider);
    final databaseSizes = connectionState.databaseSizes;
    
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey[20],
        border: Border(bottom: BorderSide(color: Colors.grey[30]!)),
      ),
      child: Row(
        children: [
          Text(AppLocalizations.of(context)!.database + ':'),
          const SizedBox(width: 8),
          ...List.generate(16, (index) {
            final keyCount = index < databaseSizes.length ? databaseSizes[index] : 0;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Button(
                style: ButtonStyle(
                  backgroundColor: ButtonState.resolveWith((states) {
                    if (states.contains(ButtonStates.selected)) {
                      return Colors.blue;
                    }
                    return connectionState.currentDatabase == index 
                        ? Colors.blue 
                        : Colors.grey[30];
                  }),
                ),
                onPressed: () {
                  ref.read(redisConnectionProvider.notifier).switchDatabase(index);
                },
                child: Text(
                  'DB$index',
                  style: TextStyle(
                    fontSize: 11,
                    color: connectionState.currentDatabase == index 
                        ? Colors.white 
                        : Colors.white,
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}