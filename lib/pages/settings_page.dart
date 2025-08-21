import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers/providers.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(themeProvider);
    final languageState = ref.watch(languageProvider);

    return ScaffoldPage(
      header: const PageHeader(
        title: Text('Settings'),
      ),
      content: ListView(
        children: [
          Card(
            child: ListTile(
              title: const Text('Theme Mode'),
              subtitle: Text(themeState.isDarkMode ? 'Dark' : 'Light'),
              trailing: ToggleSwitch(
                checked: themeState.isDarkMode,
                onChanged: (value) {
                  ref.read(themeProvider.notifier).toggleTheme();
                },
              ),
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Language'),
              subtitle: Text(languageState.languageCode.toUpperCase()),
              trailing: ToggleSwitch(
                checked: languageState.languageCode == 'zh',
                onChanged: (value) {
                  final newLang = value ? 'zh' : 'en';
                  ref.read(languageProvider.notifier).setLanguage(newLang);
                },
                content: Text(languageState.languageCode.toUpperCase()),
              ),
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Scale Factor'),
              subtitle: Text('${themeState.scaleFactor.toStringAsFixed(2)}x'),
              trailing: Slider(
                value: themeState.scaleFactor,
                min: 0.5,
                max: 2.0,
                divisions: 15,
                onChanged: (value) {
                  ref.read(themeProvider.notifier).setScaleFactor(value);
                },
                label: '${themeState.scaleFactor.toStringAsFixed(2)}x',
              ),
            ),
          ),
        ],
      ),
    );
  }
}