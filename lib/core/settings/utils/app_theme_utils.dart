import 'package:flutter/material.dart';
import 'package:rufcc/core/settings/cubit/settings_state.dart';

class AppThemeUtils {
  static ThemeData getTheme(SettingsState state) {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: Color(state.accentColor),
        surface: Colors.white,
      ),
      scaffoldBackgroundColor: Colors.white,
    );
  }

  static ThemeData getDarkTheme(SettingsState state) {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: Color(state.accentColor),
        brightness: Brightness.dark,
        surface: Colors.black,
      ),
      scaffoldBackgroundColor: Colors.black,
    );
  }

  static ThemeMode getThemeMode(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.dark:
        return ThemeMode.dark;
      case AppThemeMode.system:
        return ThemeMode.system;
    }
  }
}
