import 'package:equatable/equatable.dart';

enum AppThemeMode { system, light, dark }

class SettingsState extends Equatable {
  const SettingsState({
    this.themeMode = AppThemeMode.system,
    this.accentColor = 0xFF2196F3,
    this.language,
  });

  final AppThemeMode themeMode;
  final int accentColor;
  final String? language;

  SettingsState copyWith({
    AppThemeMode? themeMode,
    int? accentColor,
    String? language,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      accentColor: accentColor ?? this.accentColor,
      language: language ?? this.language,
    );
  }

  @override
  List<Object?> get props => [themeMode, accentColor, language];
}
