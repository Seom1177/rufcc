import 'package:flutter/services.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/material.dart';
import 'package:rufcc/src/bindings/signals/signals.dart' as rust;
import 'dart:developer' as developer;
import 'package:shared_preferences/shared_preferences.dart';

/// Service responsible for managing application-wide settings:
/// - Theme Mode (Light, Dark, System)
/// - Accent Color
/// - Language and Locale
///
/// This service handles persistence via SharedPreferences and syncs settings
/// with the Rust backend and native header bar.
class AppSettingsService {
  AppSettingsService._internal();
  factory AppSettingsService() => _instance;
  static final AppSettingsService _instance = AppSettingsService._internal();

  static const _themeChannel = MethodChannel('com.seom88.rufcc/theme');

  // ---------------------------------------------------------------------------
  // Getters & Streams
  // ---------------------------------------------------------------------------

  Stream<rust.AppSettingsSignal> get settingsStream =>
      rust.AppSettingsSignal.rustSignalStream.map((s) => s.message);

  rust.AppSettingsSignal? get latestSettings =>
      rust.AppSettingsSignal.latestRustSignal?.message;

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  /// Initializes preferences. Should be called at app startup.
  Future<void> init() async {
    final prefs = SharedPreferencesAsync();

    final int? modeInt = await prefs.getInt('mode');
    final rust.ThemeMode? mode = modeInt != null
        ? rust.ThemeMode.values[modeInt]
        : null;

    final int? accentColor = await prefs.getInt('accentColor');
    final bool? isSystemLanguage = await prefs.getBool('isSystemLanguage');
    final String? language = await prefs.getString('language');

    updateSettings(
      mode: mode,
      accentColor: accentColor,
      isSystemLanguage: isSystemLanguage,
      language: language,
    );
  }

  /// Updates settings across all layers: Rust, Native UI, and Preferences.
  void updateSettings({
    rust.ThemeMode? mode,
    int? accentColor,
    bool? isSystemLanguage,
    String? language,
  }) {
    final current = latestSettings;

    final effectiveMode = mode ?? current?.mode ?? rust.ThemeMode.system;
    final effectiveAccentColor =
        accentColor ?? current?.accentColor ?? 0xFF3F51B5;
    final effectiveIsSystemLanguage =
        isSystemLanguage ?? current?.isSystemLanguage ?? true;
    final effectiveLanguage = language ?? current?.language ?? 'en';

    // 1. Update native header bar
    updateNativeHeaderBar(effectiveMode);

    // 2. Sync with Rust backend
    rust.SetAppSettings(
      mode: effectiveMode,
      accentColor: effectiveAccentColor,
      isSystemLanguage: effectiveIsSystemLanguage,
      language: effectiveLanguage,
    ).sendSignalToRust();

    // 3. Persist to local storage
    _savePreferences(
      effectiveMode,
      effectiveAccentColor,
      effectiveIsSystemLanguage,
      effectiveLanguage,
    );
  }

  void _savePreferences(
    rust.ThemeMode mode,
    int accentColor,
    bool isSystemLanguage,
    String language,
  ) async {
    final prefs = SharedPreferencesAsync();
    await prefs.setInt('mode', mode.index);
    await prefs.setInt('accentColor', accentColor);
    await prefs.setBool('isSystemLanguage', isSystemLanguage);
    await prefs.setString('language', language);
  }

  /// Updates the native system title bar/header to match the app theme.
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

  // ---------------------------------------------------------------------------
  // Theme Helpers
  // ---------------------------------------------------------------------------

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
    );
  }

  ThemeMode resolveThemeMode(rust.ThemeMode? mode) {
    return switch (mode) {
      rust.ThemeMode.system => ThemeMode.system,
      rust.ThemeMode.light => ThemeMode.light,
      rust.ThemeMode.dark => ThemeMode.dark,
      null => ThemeMode.system,
    };
  }
}
