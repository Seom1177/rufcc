import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:developer' as developer;
import 'package:rufcc/features/settings/presentation/cubit/settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit() : super(const SettingsState()) {
    _loadSettings();
  }
  static const _themeChannel = MethodChannel('com.seom88.rufcc/theme');

  Future<void> _loadSettings() async {
    final prefs = SharedPreferencesAsync();

    final int? modeInt = await prefs.getInt('mode');
    final ThemeMode mode = modeInt != null
        ? ThemeMode.values[modeInt]
        : ThemeMode.system;

    final int? accentColor = await prefs.getInt('accentColor');
    final String? language = await prefs.getString('language');

    final state = SettingsState(
      themeMode: mode,
      accentColor: accentColor ?? 0xFF3F51B5,
      language: language,
    );

    updateNativeHeaderBar(state.themeMode);
    emit(state);
  }

  Future<void> updateThemeMode(ThemeMode mode) async {
    final newState = state.copyWith(themeMode: mode);
    emit(newState);
    await _savePreferences(newState);
  }

  Future<void> updateAccentColor(int color) async {
    final newState = state.copyWith(accentColor: color);
    emit(newState);
    await _savePreferences(newState);
  }

  Future<void> updateLanguage(String? language) async {
    final newState = state.copyWith(
      language: language,
      clearLanguage: language == null,
    );
    emit(newState);
    await _savePreferences(newState);
  }

  /// Persist to local storage and update native parts that need it
  Future<void> _savePreferences(SettingsState state) async {
    final prefs = SharedPreferencesAsync();
    await prefs.setInt('mode', state.themeMode.index);
    await prefs.setInt('accentColor', state.accentColor);

    if (state.language == null) {
      await prefs.remove('language');
    } else {
      await prefs.setString('language', state.language!);
    }

    updateNativeHeaderBar(state.themeMode);
  }

  /// Updates the native system title bar/header to match the app theme.
  Future<void> updateNativeHeaderBar(ThemeMode mode) async {
    bool isDark;
    if (mode == ThemeMode.system) {
      isDark =
          SchedulerBinding.instance.platformDispatcher.platformBrightness ==
          Brightness.dark;
    } else {
      isDark = mode == ThemeMode.dark;
    }

    try {
      await _themeChannel.invokeMethod('setDarkTheme', isDark);
    } on PlatformException catch (e) {
      developer.log(
        'Failed to set native theme',
        error: e,
        name: 'rufcc.settings',
      );
    }
  }
}
