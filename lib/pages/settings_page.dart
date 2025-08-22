import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers/providers.dart';
import '../core/localization/app_localizations.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(themeProvider);
    final languageState = ref.watch(languageProvider);

    return ScaffoldPage(
      header: PageHeader(
        title: Text(AppLocalizations.of(context)!.settings),
      ),
      content: ListView(
        children: [
          Card(
            child: ListTile(
              title: Text(AppLocalizations.of(context)!.themeSelect),
              subtitle: Text(themeState.isDarkMode ? AppLocalizations.of(context)!.themeDark : AppLocalizations.of(context)!.themeLight),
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
              title: Text(AppLocalizations.of(context)!.selectLang),
              subtitle: Text(_getLanguageName(languageState.languageCode)),
              trailing: ComboBox<String>(
                value: languageState.languageCode,
                items: const [
                  ComboBoxItem(value: 'en', child: Text('English')),
                  ComboBoxItem(value: 'zh', child: Text('中文')),
                  ComboBoxItem(value: 'fr', child: Text('Français')),
                  ComboBoxItem(value: 'de', child: Text('Deutsch')),
                  ComboBoxItem(value: 'es', child: Text('Español')),
                  ComboBoxItem(value: 'it', child: Text('Italiano')),
                  ComboBoxItem(value: 'pt', child: Text('Português')),
                  ComboBoxItem(value: 'ru', child: Text('Русский')),
                  ComboBoxItem(value: 'ko', child: Text('한국어')),
                  ComboBoxItem(value: 'ja', child: Text('日本語')),
                  ComboBoxItem(value: 'vi', child: Text('Tiếng Việt')),
                  ComboBoxItem(value: 'tr', child: Text('Türkçe')),
                ],
                onChanged: (String? value) {
                  if (value != null) {
                    ref.read(languageProvider.notifier).setLanguage(value);
                  }
                },
              ),
            ),
          ),
          Card(
            child: ListTile(
              title: Text(AppLocalizations.of(context)!.pageZoom),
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

  String _getLanguageName(String code) {
    switch (code) {
      case 'en':
        return 'English';
      case 'zh':
        return '中文';
      case 'fr':
        return 'Français';
      case 'de':
        return 'Deutsch';
      case 'es':
        return 'Español';
      case 'it':
        return 'Italiano';
      case 'pt':
        return 'Português';
      case 'ru':
        return 'Русский';
      case 'ko':
        return '한국어';
      case 'ja':
        return '日本語';
      case 'vi':
        return 'Tiếng Việt';
      case 'tr':
        return 'Türkçe';
      default:
        return code.toUpperCase();
    }
  }
}