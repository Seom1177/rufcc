import 'package:flutter/material.dart';
import 'package:rufcc/src/bindings/signals/signals.dart' as rust;

ThemeData getTheme(Color seedColor) {
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: seedColor,
      surface: Colors.white,
    ),
    scaffoldBackgroundColor: Colors.white,
  );
}

ThemeData getDarkTheme(Color seedColor) {
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.dark,
      surface: Colors.black,
    ),
    scaffoldBackgroundColor: Colors.black,
    // canvasColor: Colors.black,
  );
}

ThemeMode getThemeMode(rust.ThemeMode? mode) {
  final themeMode = switch (mode) {
    rust.ThemeMode.system => ThemeMode.system,
    rust.ThemeMode.light => ThemeMode.light,
    rust.ThemeMode.dark => ThemeMode.dark,
    null => ThemeMode.system,
  };

  return themeMode;
}
