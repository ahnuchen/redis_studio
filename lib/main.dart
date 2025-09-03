import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'widgets/main_layout.dart';
import 'pages/test_redis_page.dart';
import 'core/providers/providers.dart';
import 'package:redis_studio/l10n/generated/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(themeProvider);
    final languageState = ref.watch(languageProvider);

    return ScreenUtilInit(
      designSize: const Size(1920, 1080),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return FluentApp(
          title: 'Redis Studio',
          debugShowCheckedModeBanner: false,
          themeMode: themeState.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          darkTheme: FluentThemeData.dark(),
          theme: FluentThemeData.light(),
          locale: Locale(languageState.languageCode),
          supportedLocales: const [
            Locale('en'),
            Locale('zh', 'CN'),
            Locale('zh', 'TW'),
            Locale('de'),
            Locale('es'),
            Locale('fr'),
            Locale('it'),
            Locale('ko'),
            Locale('pt'),
            Locale('ru'),
            Locale('tr'),
            Locale('uk'),
            Locale('vi'),
          ],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            FluentLocalizations.delegate,
          ],
          home: const MainLayout(),
        );
      },
    );
  }
}
