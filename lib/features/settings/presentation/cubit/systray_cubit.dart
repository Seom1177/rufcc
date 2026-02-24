import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rufcc/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:rufcc/features/settings/presentation/cubit/systray_state.dart';
import 'package:rufcc/l10n/app_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';

/// Manages the system tray lifecycle and bridges Flutter with the native
/// Rust `ksni` implementation via Rinf signals.
///
/// Responsibilities:
/// - Persists the user's tray preference in [SharedPreferences].
/// - Reacts to language changes from [SettingsCubit] and forwards updated
///   localized menu strings to Rust via [SetKnsiActive].
/// - Listens for [SystrayStateSignal] (support / enabled state from Rust)
///   and [TrayActionSignal] (menu click events from Rust).
/// - Controls the native window (show / hide / close) through a
///   platform [MethodChannel].
class SystrayCubit extends Cubit<SystrayState> {
  SystrayCubit({required this.settingsCubit}) : super(const SystrayState()) {
    _init();
  }

  /// Reference to [SettingsCubit] used to track language changes.
  final SettingsCubit settingsCubit;

  StreamSubscription? _settingsSub;
  StreamSubscription? _rustSub;
  StreamSubscription? _rustActionSub;
  AppLocalizations? _l10n;

  /// Platform channel for native window control (show, hide, systray active).
  static const _windowChannel = MethodChannel('com.seom88.rufcc/window');

  /// Initializes all signal listeners and loads the persisted tray preference.
  void _init() {
    // React to language changes and push new translations to Rust.
    _settingsSub = settingsCubit.stream.listen((settings) {
      _updateTranslations(settings.language);
    });

    // Receive tray support / enabled state from Rust.
    _rustSub = SystrayStateSignal.rustSignalStream.listen((signal) {
      final msg = signal.message;

      emit(
        state.copyWith(isSupported: msg.isSupported, isEnabled: msg.isEnabled),
      );

      final active = msg.isSupported && msg.isEnabled;
      _setSystrayActive(active);
    });

    // Receive menu click actions from the Rust tray (ksni).
    _rustActionSub = TrayActionSignal.rustSignalStream.listen((signal) {
      final action = signal.message.action;
      if (action == 'show') {
        showWindow();
      } else if (action == 'exit') {
        exit(0);
      }
    });

    // Load translations for the current locale immediately.
    _updateTranslations(settingsCubit.state.language);

    // If Rust already sent a state before this cubit was created, apply it.
    final latest = SystrayStateSignal.latestRustSignal;
    if (latest != null) {
      final msg = latest.message;
      emit(
        state.copyWith(isSupported: msg.isSupported, isEnabled: msg.isEnabled),
      );

      final active = msg.isSupported && msg.isEnabled;
      _setSystrayActive(active);
    }

    // Read persisted preference and synchronize with Rust.
    getSystrayEnabled().then((enabled) {
      setSystrayEnabled(enabled);
    });
  }

  /// Resolves the current locale and loads the matching [AppLocalizations].
  ///
  /// If the tray is currently enabled, immediately sends the updated
  /// translated strings to Rust so the context menu reflects the new language.
  void _updateTranslations(String? languageCode) {
    final locale = languageCode != null
        ? Locale(languageCode)
        : ui.PlatformDispatcher.instance.locale;

    _l10n = lookupAppLocalizations(locale);

    if (state.isEnabled) {
      _sendStateToRust(true);
    }
  }

  /// Sends a [SetKnsiActive] signal to Rust with the current enabled state
  /// and the localized menu item labels.
  void _sendStateToRust(bool enabled) {
    SetKnsiActive(
      enabled: enabled,
      titleShow: _l10n?.tray_show ?? 'Show',
      titleExit: _l10n?.tray_exit ?? 'Exit',
    ).sendSignalToRust();
  }

  // ---------------------------------------------------------------------------
  // Public Actions & Native Window Control
  // ---------------------------------------------------------------------------

  /// Convenience wrapper around [setSystrayEnabled].
  Future<void> setEnabled(bool enabled) async {
    await setSystrayEnabled(enabled);
  }

  /// Persists the user preference, updates the cubit state, and informs Rust.
  Future<void> setSystrayEnabled(bool enabled) async {
    final prefs = SharedPreferencesAsync();

    emit(state.copyWith(isEnabled: enabled));
    await prefs.setBool('systray_enabled', enabled);

    _sendStateToRust(enabled);
  }

  /// Reads the persisted tray preference from [SharedPreferences].
  ///
  /// Falls back to the latest Rust signal value, then to `false`.
  Future<bool> getSystrayEnabled() async {
    final prefs = SharedPreferencesAsync();
    final sys = await prefs.getBool('systray_enabled');
    return sys ??
        SystrayStateSignal.latestRustSignal?.message.isEnabled ??
        false;
  }

  /// Tells the native window controller whether closing the window should
  /// hide it (systray active) or terminate the app (systray inactive).
  Future<void> _setSystrayActive(bool active) async {
    try {
      await _windowChannel.invokeMethod('setSystrayActive', active);
    } on PlatformException catch (e) {
      debugPrint('Failed to set systray active: ${e.message}');
    }
  }

  /// Brings the application window to the foreground.
  Future<void> showWindow() async {
    try {
      await _windowChannel.invokeMethod('showWindow');
    } on PlatformException catch (e) {
      debugPrint('Failed to show window: ${e.message}');
    }
  }

  /// Hides the application window without closing the process.
  Future<void> hideWindow() async {
    try {
      await _windowChannel.invokeMethod('hideWindow');
    } on PlatformException catch (e) {
      debugPrint('Failed to hide window: ${e.message}');
    }
  }

  @override
  Future<void> close() {
    _settingsSub?.cancel();
    _rustSub?.cancel();
    _rustActionSub?.cancel();
    return super.close();
  }
}
