import 'package:get/get.dart';
import 'package:flutter/material.dart';

class ThemesService extends GetxService {
  final RxString _currentTheme = 'light'.obs;
  final RxMap<String, AppTheme> _themes = <String, AppTheme>{}.obs;
  final RxBool _autoDarkMode = false.obs;

  String get currentTheme => _currentTheme.value;
  Map<String, AppTheme> get themes => _themes;
  bool get autoDarkMode => _autoDarkMode.value;

  @override
  void onInit() {
    super.onInit();
    _initializeThemes();
    _loadThemePreferences();
  }

  void _initializeThemes() {
    // Light theme
    _themes['light'] = AppTheme(
      name: 'Light',
      mode: ThemeMode.light,
      colors: ThemeColors(
        primary: const Color(0xFF1976D2),
        secondary: const Color(0xFF424242),
        background: const Color(0xFFF5F5F5),
        surface: Colors.white,
        error: const Color(0xFFD32F2F),
        onPrimary: Colors.white,
        onSecondary: Colors.black,
        onBackground: Colors.black,
        onSurface: Colors.black,
        onError: Colors.white,
      ),
      textStyles: TextStyles(
        headline1: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.black),
        headline2: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black),
        headline3: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black),
        bodyText1: const TextStyle(fontSize: 16, color: Colors.black87),
        bodyText2: const TextStyle(fontSize: 14, color: Colors.black54),
        caption: const TextStyle(fontSize: 12, color: Colors.black45),
        button: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.white),
      ),
    );

    // Dark theme
    _themes['dark'] = AppTheme(
      name: 'Dark',
      mode: ThemeMode.dark,
      colors: ThemeColors(
        primary: const Color(0xFF2196F3),
        secondary: const Color(0xFF80CBC4),
        background: const Color(0xFF121212),
        surface: const Color(0xFF1E1E1E),
        error: const Color(0xFFCF6679),
        onPrimary: Colors.black,
        onSecondary: Colors.black,
        onBackground: Colors.white,
        onSurface: Colors.white,
        onError: Colors.black,
      ),
      textStyles: TextStyles(
        headline1: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
        headline2: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
        headline3: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
        bodyText1: const TextStyle(fontSize: 16, color: Colors.white),
        bodyText2: const TextStyle(fontSize: 14, color: Colors.white70),
        caption: const TextStyle(fontSize: 12, color: Colors.white60),
        button: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black),
      ),
    );

    // High contrast theme
    _themes['high_contrast'] = AppTheme(
      name: 'High Contrast',
      mode: ThemeMode.light,
      colors: ThemeColors(
        primary: Colors.black,
        secondary: Colors.white,
        background: Colors.white,
        surface: Colors.white,
        error: Colors.black,
        onPrimary: Colors.white,
        onSecondary: Colors.black,
        onBackground: Colors.black,
        onSurface: Colors.black,
        onError: Colors.white,
      ),
      textStyles: TextStyles(
        headline1: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.black),
        headline2: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black),
        headline3: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black),
        bodyText1: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
        bodyText2: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
        caption: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black),
        button: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
      ),
    );

    // Material Design 3 themes
    _themes['material3_light'] = AppTheme(
      name: 'Material 3 Light',
      mode: ThemeMode.light,
      colors: ThemeColors(
        primary: const Color(0xFF006E1C),
        secondary: const Color(0xFF52634F),
        background: const Color(0xFFFCFDF6),
        surface: const Color(0xFFFCFDF6),
        error: const Color(0xFFBA1A1A),
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onBackground: const Color(0xFF1A1C18),
        onSurface: const Color(0xFF1A1C18),
        onError: Colors.white,
      ),
      textStyles: TextStyles(
        headline1: const TextStyle(fontSize: 32, fontWeight: FontWeight.w400, color: Color(0xFF1A1C18)),
        headline2: const TextStyle(fontSize: 28, fontWeight: FontWeight.w400, color: Color(0xFF1A1C18)),
        headline3: const TextStyle(fontSize: 24, fontWeight: FontWeight.w400, color: Color(0xFF1A1C18)),
        bodyText1: const TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: Color(0xFF1A1C18)),
        bodyText2: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: Color(0xFF1A1C18)),
        caption: const TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: Color(0xFF1A1C18)),
        button: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.white),
      ),
    );

    _themes['material3_dark'] = AppTheme(
      name: 'Material 3 Dark',
      mode: ThemeMode.dark,
      colors: ThemeColors(
        primary: const Color(0xFF7DDA7B),
        secondary: const Color(0xFFB8CCB8),
        background: const Color(0xFF1A1C18),
        surface: const Color(0xFF1A1C18),
        error: const Color(0xFFFFB4AB),
        onPrimary: const Color(0xFF00390F),
        onSecondary: const Color(0xFF213420),
        onBackground: const Color(0xFFE2E3DC),
        onSurface: const Color(0xFFE2E3DC),
        onError: const Color(0xFF690005),
      ),
      textStyles: TextStyles(
        headline1: const TextStyle(fontSize: 32, fontWeight: FontWeight.w400, color: Color(0xFFE2E3DC)),
        headline2: const TextStyle(fontSize: 28, fontWeight: FontWeight.w400, color: Color(0xFFE2E3DC)),
        headline3: const TextStyle(fontSize: 24, fontWeight: FontWeight.w400, color: Color(0xFFE2E3DC)),
        bodyText1: const TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: Color(0xFFE2E3DC)),
        bodyText2: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: Color(0xFFE2E3DC)),
        caption: const TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: Color(0xFFE2E3DC)),
        button: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF00390F)),
      ),
    );

    // Solarized themes
    _themes['solarized_light'] = AppTheme(
      name: 'Solarized Light',
      mode: ThemeMode.light,
      colors: ThemeColors(
        primary: const Color(0xFF268BD2),
        secondary: const Color(0xFF2AA198),
        background: const Color(0xFFFDF6E3),
        surface: const Color(0xFFFDF6E3),
        error: const Color(0xFFD30102),
        onPrimary: const Color(0xFFFDF6E3),
        onSecondary: const Color(0xFFFDF6E3),
        onBackground: const Color(0xFF657B83),
        onSurface: const Color(0xFF657B83),
        onError: const Color(0xFFFDF6E3),
      ),
      textStyles: TextStyles(
        headline1: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF586E75)),
        headline2: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF586E75)),
        headline3: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF586E75)),
        bodyText1: const TextStyle(fontSize: 16, color: Color(0xFF657B83)),
        bodyText2: const TextStyle(fontSize: 14, color: Color(0xFF839496)),
        caption: const TextStyle(fontSize: 12, color: Color(0xFF93A1A1)),
        button: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFFFDF6E3)),
      ),
    );

    _themes['solarized_dark'] = AppTheme(
      name: 'Solarized Dark',
      mode: ThemeMode.dark,
      colors: ThemeColors(
        primary: const Color(0xFF268BD2),
        secondary: const Color(0xFF2AA198),
        background: const Color(0xFF002B36),
        surface: const Color(0xFF002B36),
        error: const Color(0xFFDC322F),
        onPrimary: const Color(0xFF002B36),
        onSecondary: const Color(0xFF002B36),
        onBackground: const Color(0xFF839496),
        onSurface: const Color(0xFF839496),
        onError: const Color(0xFF002B36),
      ),
      textStyles: TextStyles(
        headline1: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF93A1A1)),
        headline2: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF93A1A1)),
        headline3: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF93A1A1)),
        bodyText1: const TextStyle(fontSize: 16, color: Color(0xFF839496)),
        bodyText2: const TextStyle(fontSize: 14, color: Color(0xFF586E75)),
        caption: const TextStyle(fontSize: 12, color: Color(0xFF657B83)),
        button: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF002B36)),
      ),
    );
  }

  void _loadThemePreferences() {
    // This would typically load from shared preferences
    // For now, we'll use defaults
  }

  // Set current theme
  Future<void> setTheme(String themeName) async {
    if (_themes.containsKey(themeName)) {
      _currentTheme.value = themeName;
      await _saveThemePreference(themeName);
    }
  }

  // Toggle between light and dark themes
  void toggleTheme() {
    final isDark = _currentTheme.value == 'dark';
    setTheme(isDark ? 'light' : 'dark');
  }

  // Get current theme
  AppTheme getCurrentTheme() {
    return _themes[_currentTheme.value] ?? _themes['light']!;
  }

  // Get Flutter theme data
  ThemeData getThemeData() {
    final theme = getCurrentTheme();
    return ThemeData(
      colorScheme: ColorScheme.light(
        primary: theme.colors.primary,
        secondary: theme.colors.secondary,
        background: theme.colors.background,
        surface: theme.colors.surface,
        error: theme.colors.error,
        onPrimary: theme.colors.onPrimary,
        onSecondary: theme.colors.onSecondary,
        onBackground: theme.colors.onBackground,
        onSurface: theme.colors.onSurface,
        onError: theme.colors.onError,
      ),
      textTheme: TextTheme(
        headlineMedium: theme.textStyles.headline1,
        headlineSmall: theme.textStyles.headline2,
        titleLarge: theme.textStyles.headline3,
        bodyLarge: theme.textStyles.bodyText1,
        bodyMedium: theme.textStyles.bodyText2,
        labelSmall: theme.textStyles.caption,
        labelLarge: theme.textStyles.button,
      ),
    );
  }

  // Get dark theme data
  ThemeData getDarkThemeData() {
    final theme = _themes['dark']!;
    return ThemeData.dark().copyWith(
      colorScheme: ColorScheme.dark(
        primary: theme.colors.primary,
        secondary: theme.colors.secondary,
        background: theme.colors.background,
        surface: theme.colors.surface,
        error: theme.colors.error,
        onPrimary: theme.colors.onPrimary,
        onSecondary: theme.colors.onSecondary,
        onBackground: theme.colors.onBackground,
        onSurface: theme.colors.onSurface,
        onError: theme.colors.onError,
      ),
    );
  }

  // Get available themes
  List<String> getAvailableThemes() {
    return _themes.keys.toList();
  }

  // Get theme by name
  AppTheme? getTheme(String name) {
    return _themes[name];
  }

  // Add custom theme
  void addCustomTheme(String name, AppTheme theme) {
    _themes[name] = theme;
  }

  // Remove custom theme
  void removeCustomTheme(String name) {
    if (_currentTheme.value == name) {
      setTheme('light');
    }
    _themes.remove(name);
  }

  // Enable/disable auto dark mode
  void setAutoDarkMode(bool enabled) {
    _autoDarkMode.value = enabled;
    _saveAutoDarkModePreference(enabled);
  }

  // Private methods
  Future<void> _saveThemePreference(String themeName) async {
    // Save to shared preferences
  }

  Future<void> _saveAutoDarkModePreference(bool enabled) async {
    // Save to shared preferences
  }
}

class AppTheme {
  final String name;
  final ThemeMode mode;
  final ThemeColors colors;
  final TextStyles textStyles;

  AppTheme({
    required this.name,
    required this.mode,
    required this.colors,
    required this.textStyles,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'mode': mode.toString(),
    'colors': colors.toJson(),
    'text_styles': textStyles.toJson(),
  };

  factory AppTheme.fromJson(Map<String, dynamic> json) {
    return AppTheme(
      name: json['name'],
      mode: ThemeMode.values.firstWhere((e) => e.toString() == json['mode']),
      colors: ThemeColors.fromJson(json['colors']),
      textStyles: TextStyles.fromJson(json['text_styles']),
    );
  }
}

class ThemeColors {
  final Color primary;
  final Color secondary;
  final Color background;
  final Color surface;
  final Color error;
  final Color onPrimary;
  final Color onSecondary;
  final Color onBackground;
  final Color onSurface;
  final Color onError;

  ThemeColors({
    required this.primary,
    required this.secondary,
    required this.background,
    required this.surface,
    required this.error,
    required this.onPrimary,
    required this.onSecondary,
    required this.onBackground,
    required this.onSurface,
    required this.onError,
  });

  Map<String, dynamic> toJson() => {
    'primary': primary.value,
    'secondary': secondary.value,
    'background': background.value,
    'surface': surface.value,
    'error': error.value,
    'on_primary': onPrimary.value,
    'on_secondary': onSecondary.value,
    'on_background': onBackground.value,
    'on_surface': onSurface.value,
    'on_error': onError.value,
  };

  factory ThemeColors.fromJson(Map<String, dynamic> json) {
    return ThemeColors(
      primary: Color(json['primary']),
      secondary: Color(json['secondary']),
      background: Color(json['background']),
      surface: Color(json['surface']),
      error: Color(json['error']),
      onPrimary: Color(json['on_primary']),
      onSecondary: Color(json['on_secondary']),
      onBackground: Color(json['on_background']),
      onSurface: Color(json['on_surface']),
      onError: Color(json['on_error']),
    );
  }
}

class TextStyles {
  final TextStyle headline1;
  final TextStyle headline2;
  final TextStyle headline3;
  final TextStyle bodyText1;
  final TextStyle bodyText2;
  final TextStyle caption;
  final TextStyle button;

  TextStyles({
    required this.headline1,
    required this.headline2,
    required this.headline3,
    required this.bodyText1,
    required this.bodyText2,
    required this.caption,
    required this.button,
  });

  Map<String, dynamic> toJson() => {
    'headline1': {
      'font_size': headline1.fontSize,
      'font_weight': headline1.fontWeight.toString(),
      'color': headline1.color?.value,
    },
    'headline2': {
      'font_size': headline2.fontSize,
      'font_weight': headline2.fontWeight.toString(),
      'color': headline2.color?.value,
    },
    'headline3': {
      'font_size': headline3.fontSize,
      'font_weight': headline3.fontWeight.toString(),
      'color': headline3.color?.value,
    },
    'body_text1': {
      'font_size': bodyText1.fontSize,
      'font_weight': bodyText1.fontWeight.toString(),
      'color': bodyText1.color?.value,
    },
    'body_text2': {
      'font_size': bodyText2.fontSize,
      'font_weight': bodyText2.fontWeight.toString(),
      'color': bodyText2.color?.value,
    },
    'caption': {
      'font_size': caption.fontSize,
      'font_weight': caption.fontWeight.toString(),
      'color': caption.color?.value,
    },
    'button': {
      'font_size': button.fontSize,
      'font_weight': button.fontWeight.toString(),
      'color': button.color?.value,
    },
  };

  factory TextStyles.fromJson(Map<String, dynamic> json) {
    return TextStyles(
      headline1: TextStyle(
        fontSize: json['headline1']['font_size'],
        fontWeight: FontWeight.values.firstWhere((e) => e.toString() == json['headline1']['font_weight']),
        color: Color(json['headline1']['color']),
      ),
      headline2: TextStyle(
        fontSize: json['headline2']['font_size'],
        fontWeight: FontWeight.values.firstWhere((e) => e.toString() == json['headline2']['font_weight']),
        color: Color(json['headline2']['color']),
      ),
      headline3: TextStyle(
        fontSize: json['headline3']['font_size'],
        fontWeight: FontWeight.values.firstWhere((e) => e.toString() == json['headline3']['font_weight']),
        color: Color(json['headline3']['color']),
      ),
      bodyText1: TextStyle(
        fontSize: json['body_text1']['font_size'],
        fontWeight: FontWeight.values.firstWhere((e) => e.toString() == json['body_text1']['font_weight']),
        color: Color(json['body_text1']['color']),
      ),
      bodyText2: TextStyle(
        fontSize: json['body_text2']['font_size'],
        fontWeight: FontWeight.values.firstWhere((e) => e.toString() == json['body_text2']['font_weight']),
        color: Color(json['body_text2']['color']),
      ),
      caption: TextStyle(
        fontSize: json['caption']['font_size'],
        fontWeight: FontWeight.values.firstWhere((e) => e.toString() == json['caption']['font_weight']),
        color: Color(json['caption']['color']),
      ),
      button: TextStyle(
        fontSize: json['button']['font_size'],
        fontWeight: FontWeight.values.firstWhere((e) => e.toString() == json['button']['font_weight']),
        color: Color(json['button']['color']),
      ),
    );
  }
}