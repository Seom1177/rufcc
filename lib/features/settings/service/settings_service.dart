import 'package:flutter/services.dart';
import 'package:flutter/scheduler.dart';
import 'package:rufcc/src/bindings/signals/signals.dart' as rust;
import 'dart:developer' as developer;

import 'package:shared_preferences/shared_preferences.dart';

const _themeChannel = MethodChannel('com.seom88.rufcc/theme');

Future<void> updateNativeHeaderBar(rust.ThemeMode mode) async {
  bool isDark;
  if (mode == rust.ThemeMode.system) {
    isDark =
        SchedulerBinding.instance.platformDispatcher.platformBrightness ==
        Brightness.dark;
  } else {
    isDark = mode == rust.ThemeMode.dark;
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

void changeAppsSettings({
  rust.ThemeMode? mode,
  int? accentColor,
  bool? isSystemLanguage,
  String? language,
}) {
  final signal = rust.AppSettingsSignal.latestRustSignal?.message;

  late rust.ThemeMode effectiveMode;
  late int effectiveAccentColor;
  late bool effectiveIsSystemLanguage;
  late String effectiveLanguage;

  if (signal == null) {
    // To initial the first time
    effectiveMode = mode ?? rust.ThemeMode.system;
    effectiveAccentColor = accentColor ?? 0xFF3F51B5;
    effectiveIsSystemLanguage = isSystemLanguage ?? true;
    effectiveLanguage = language ?? 'en';
  } else {
    effectiveMode = mode ?? signal.mode;
    effectiveAccentColor = accentColor ?? signal.accentColor;
    effectiveIsSystemLanguage = isSystemLanguage ?? signal.isSystemLanguage;
    effectiveLanguage = language ?? signal.language;
  }

  updateNativeHeaderBar(effectiveMode);

  rust.SetAppSettings(
    mode: effectiveMode,
    accentColor: effectiveAccentColor,
    isSystemLanguage: effectiveIsSystemLanguage,
    language: effectiveLanguage,
  ).sendSignalToRust();

  savePreferences(
    effectiveMode,
    effectiveAccentColor,
    effectiveIsSystemLanguage,
    effectiveLanguage,
  );
}

Future<void> initPreferences() async {
  final prefs = SharedPreferencesAsync();

  final int? modeInt = await prefs.getInt('mode');
  final rust.ThemeMode? mode = modeInt != null
      ? rust.ThemeMode.values[modeInt]
      : null;

  final int? accentColor = await prefs.getInt('accentColor');

  final bool? isSystemLanguage = await prefs.getBool('isSystemLanguage');

  final String? language = await prefs.getString('language');

  changeAppsSettings(
    mode: mode,
    accentColor: accentColor,
    isSystemLanguage: isSystemLanguage,
    language: language,
  );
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
