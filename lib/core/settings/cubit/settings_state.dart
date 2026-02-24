import 'package:equatable/equatable.dart';

enum AppThemeMode { system, light, dark }

// Sentinel para poder pasar null explícitamente en copyWith
const _undefined = Object();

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
    Object? language = _undefined,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      accentColor: accentColor ?? this.accentColor,
      language: identical(language, _undefined)
          ? this.language
          : language as String?,
    );
  }

  @override
  List<Object?> get props => [themeMode, accentColor, language];
}
