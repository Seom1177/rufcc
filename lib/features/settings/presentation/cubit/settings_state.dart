import 'package:flutter/material.dart';

class SettingsState {
  const SettingsState({
    this.themeMode = ThemeMode.system,
    this.accentColor = 0xFF3F51B5,
    this.language,
  });
  final ThemeMode themeMode;
  final int accentColor;

  /// If null, it means system language
  final String? language;

  ThemeData get theme => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: Color(accentColor),
      surface: Colors.white,
    ),
    scaffoldBackgroundColor: Colors.white,
  );

  ThemeData get darkTheme => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: Color(accentColor),
      brightness: Brightness.dark,
      surface: Colors.black,
    ),
    scaffoldBackgroundColor: Colors.black,
  );

  SettingsState copyWith({
    ThemeMode? themeMode,
    int? accentColor,
    String? language,
    bool clearLanguage = false,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      accentColor: accentColor ?? this.accentColor,
      language: clearLanguage ? null : (language ?? this.language),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SettingsState &&
          runtimeType == other.runtimeType &&
          themeMode == other.themeMode &&
          accentColor == other.accentColor &&
          language == other.language;

  @override
  int get hashCode => Object.hash(themeMode, accentColor, language);
}
