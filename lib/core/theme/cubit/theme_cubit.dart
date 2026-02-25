// ignore: avoid_flutter_imports
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:equatable/equatable.dart';

part 'theme_state.dart';

class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit() : super(ThemeState.initial()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = SharedPreferencesAsync();
    final themeIndex =
        await prefs.getInt('theme_mode') ?? state.themeMode.index;
    final accentColor = await prefs.getInt('accent_color') ?? state.seedColor;

    final (lightTheme, darkTheme) = _buildThemes(accentColor);

    emit(
      state.copyWith(
        themeMode: ThemeMode.values[themeIndex],
        lightTheme: lightTheme,
        darkTheme: darkTheme,
        seedColor: accentColor,
      ),
    );
  }

  Future<void> updateThemeMode(ThemeMode mode) async {
    final prefs = SharedPreferencesAsync();
    await prefs.setInt('theme_mode', mode.index);
    emit(state.copyWith(themeMode: mode));
  }

  Future<void> updateAccentColor(int accentColor) async {
    final prefs = SharedPreferencesAsync();
    await prefs.setInt('accent_color', accentColor);

    final (lightTheme, darkTheme) = _buildThemes(accentColor);
    emit(
      state.copyWith(
        lightTheme: lightTheme,
        darkTheme: darkTheme,
        seedColor: accentColor,
      ),
    );
  }

  (ThemeData, ThemeData) _buildThemes(int accentColor) {
    final light = state.lightTheme.copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: Color(accentColor),
        surface: state.lightTheme.colorScheme.surface,
      ),
    );
    final dark = state.darkTheme.copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: Color(accentColor),
        brightness: Brightness.dark,
        surface: state.darkTheme.colorScheme.surface,
      ),
    );
    return (light, dark);
  }
}
