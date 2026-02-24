import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit() : super(const SettingsState()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = SharedPreferencesAsync();
    final themeIndex = await prefs.getInt('theme_mode') ?? 0;
    final accentColor = await prefs.getInt('accent_color') ?? 0xFF2196F3;
    final language = await prefs.getString('language');

    emit(
      state.copyWith(
        themeMode: AppThemeMode.values[themeIndex],
        accentColor: accentColor,
        language: language,
      ),
    );
  }

  Future<void> updateThemeMode(AppThemeMode mode) async {
    final prefs = SharedPreferencesAsync();
    await prefs.setInt('theme_mode', mode.index);
    emit(state.copyWith(themeMode: mode));
  }

  Future<void> updateAccentColor(int color) async {
    final prefs = SharedPreferencesAsync();
    await prefs.setInt('accent_color', color);
    emit(state.copyWith(accentColor: color));
  }

  Future<void> updateLanguage(String? language) async {
    final prefs = SharedPreferencesAsync();
    if (language == null) {
      await prefs.remove('language');
    } else {
      await prefs.setString('language', language);
    }
    emit(state.copyWith(language: language));
  }
}
