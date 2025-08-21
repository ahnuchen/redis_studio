import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'controllers/redis_controller.dart';
import 'controllers/theme_controller.dart';
import 'controllers/language_controller.dart';
import 'widgets/main_layout.dart';
import 'routes/app_pages.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 初始化控制器
  Get.put(ThemeController());
  Get.put(LanguageController());
  Get.put(RedisController());

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeController themeController = Get.find<ThemeController>();
    final LanguageController languageController =
        Get.find<LanguageController>();

    return ScreenUtilInit(
      designSize: const Size(1920, 1080),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return GetMaterialApp(
          title: 'Redis Studio',
          debugShowCheckedModeBanner: false,
          theme: themeController.getMaterialTheme(),
          locale: languageController.currentLocale.value,
          supportedLocales: FluentLocalizations.supportedLocales,
          localizationsDelegates: const [
            FluentLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          initialRoute: '/',
          getPages: AppPages.routes,
          home: const MainLayout(),
        );
      },
    );
  }
}
