import 'package:rufcc/features/settings/service/settings_service.dart';
import 'package:rufcc/src/bindings/signals/signals.dart' as rust;
import 'package:shared_preferences/shared_preferences.dart';

Future<void> initPreferences() async {
  final prefs = SharedPreferencesAsync();

  final int? modeInt = await prefs.getInt('mode');
  rust.ThemeMode? mode;

  if (modeInt != null) {
    mode = rust.ThemeMode.values[modeInt];
  }

  final int? accentColor = await prefs.getInt('accentColor');

  final bool? isSystemLanguage = await prefs.getBool('isSystemLanguage');

  final String? language = await prefs.getString('language');

  if (mode != null ||
      accentColor != null ||
      isSystemLanguage != null ||
      language != null) {
    changeAppsSettings(
      mode: mode,
      accentColor: accentColor,
      isSystemLanguage: isSystemLanguage,
      language: language,
    );
  }
}

void savePreferences(
  rust.ThemeMode? mode,
  int? accentColor,
  bool? isSystemLanguage,
  String? language,
) async {
  final prefs = SharedPreferencesAsync();

  if (mode != null) {
    await prefs.setInt('mode', mode.index);
  }
  if (accentColor != null) {
    await prefs.setInt('accentColor', accentColor);
  }
  if (isSystemLanguage != null) {
    await prefs.setBool('isSystemLanguage', isSystemLanguage);
  }
  if (language != null) {
    await prefs.setString('language', language);
  }
}
