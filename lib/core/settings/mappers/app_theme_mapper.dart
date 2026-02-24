import 'package:flutter/material.dart';
import 'package:rufcc/core/settings/cubit/settings_state.dart';

class AppThemeMapper {
  static ThemeData toLight(int accentColor) {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: Color(accentColor),
        surface: Colors.white,
      ),
      scaffoldBackgroundColor: Colors.white,
    );
  }

  static ThemeData toDark(int accentColor) {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: Color(accentColor),
        brightness: Brightness.dark,
        surface: Colors.black,
      ),
      scaffoldBackgroundColor: Colors.black,
    );
  }

  static ThemeMode toThemeMode(AppThemeMode mode) {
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
