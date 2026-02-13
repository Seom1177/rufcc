import 'package:flutter/services.dart';
import 'package:flutter/scheduler.dart';
import 'package:rufcc/features/settings/service/app_preferences.dart';
import 'package:rufcc/src/bindings/signals/signals.dart' as rust;
import 'dart:developer' as developer;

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
  final signal = rust.AppSettingsSignal.latestRustSignal!.message;

  if (mode != null) {
    updateNativeHeaderBar(mode);
  }

  rust.SetAppSettings(
    mode: mode ?? signal.mode,
    accentColor: accentColor ?? signal.accentColor,
    isSystemLanguage: isSystemLanguage ?? signal.isSystemLanguage,
    language: language ?? signal.language,
  ).sendSignalToRust();

  savePreferences(mode, accentColor, isSystemLanguage, language);
}
