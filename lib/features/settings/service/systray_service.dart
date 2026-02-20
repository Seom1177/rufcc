import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:rufcc/l10n/app_localizations.dart';

/// Service responsible for managing the system tray icon and menu.
///
/// It encapsulates tray_manager logic and handles window status changes.
/// This service is a singleton and implements [TrayListener] to handle tray events.
class AsusSystrayService with TrayListener {
  factory AsusSystrayService() => _instance;

  AsusSystrayService._internal() {
    trayManager.addListener(this);
    _initRustListeners();
  }
  static final AsusSystrayService _instance = AsusSystrayService._internal();

  bool _isTrayInitialized = false;
  bool get isTrayInitialized => _isTrayInitialized;

  AppLocalizations? _l10n;

  /// MethodChannel for window control (show/hide/close)
  static const _windowChannel = MethodChannel('com.seom88.rufcc/window');

  // ---------------------------------------------------------------------------
  // Lifecycle & Initialization
  // ---------------------------------------------------------------------------

  /// Initializes the service with localizations and starts initial logic.
  void init(AppLocalizations l10n) {
    _l10n = l10n;

    // Initial state request based on user preference
    getSystrayEnabled().then((enabled) {
      setSystrayEnabled(enabled);
    });
  }

  /// Updates the localizations instance and refreshes the tray menu if needed.
  void updateL10n(AppLocalizations l10n) {
    _l10n = l10n;
    if (_isTrayInitialized) {
      updateTrayMenu();
    }
  }

  void _initRustListeners() {
    // Listen for systray state changes from Rust
    SystrayStateSignal.rustSignalStream.listen((signal) {
      final state = signal.message;
      final active = state.isSupported && state.isEnabled;

      setSystrayActive(active);
      handleTrayStateChange(active);
    });
  }

  // ---------------------------------------------------------------------------
  // Tray Listener Implementation
  // ---------------------------------------------------------------------------

  @override
  void onTrayIconMouseDown() {
    showWindow();
  }

  @override
  void onTrayIconRightMouseDown() {
    trayManager.popUpContextMenu();
  }

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    if (menuItem.key == 'show_window') {
      showWindow();
    } else if (menuItem.key == 'exit_app') {
      trayManager.destroy().then((_) => exit(0));
    }
  }

  // ---------------------------------------------------------------------------
  // Tray Management
  // ---------------------------------------------------------------------------

  Future<void> handleTrayStateChange(bool shouldShow) async {
    if (shouldShow && !_isTrayInitialized) {
      await createTray();
    } else if (!shouldShow && _isTrayInitialized) {
      await trayManager.destroy();
      _isTrayInitialized = false;
    }
  }

  Future<void> createTray() async {
    if (_isTrayInitialized) return;

    try {
      const String iconPath = 'assets/images/tray_icon.png';
      await trayManager.setIcon(iconPath);
      _isTrayInitialized = true;

      await updateTrayMenu();
    } catch (e) {
      debugPrint('Error creating tray: $e');
    }
  }

  Future<void> updateTrayMenu() async {
    if (!_isTrayInitialized || _l10n == null) return;

    final List<MenuItem> items = [
      MenuItem(key: 'show_window', label: _l10n!.tray_show),
      MenuItem.separator(),
      MenuItem(key: 'exit_app', label: _l10n!.tray_exit),
    ];
    await trayManager.setContextMenu(Menu(items: items));
  }

  // ---------------------------------------------------------------------------
  // Settings & Window Control
  // ---------------------------------------------------------------------------

  Future<void> setSystrayEnabled(bool enabled) async {
    final prefs = SharedPreferencesAsync();
    final tray = SystrayStateSignal.latestRustSignal?.message;

    // Save to preferences
    await prefs.setBool('systray_enabled', enabled);

    if (tray != null && tray.isEnabled != enabled) {
      SetSystrayEnabled(enabled: enabled).sendSignalToRust();
    }
  }

  Future<bool> getSystrayEnabled() async {
    final prefs = SharedPreferencesAsync();
    final sys = await prefs.getBool('systray_enabled');
    return sys ??
        SystrayStateSignal.latestRustSignal?.message.isEnabled ??
        false;
  }

  /// Sets whether the systray is active in the native window controller.
  /// When active, closing the window will hide it instead of exiting the app.
  Future<void> setSystrayActive(bool active) async {
    try {
      await _windowChannel.invokeMethod('setSystrayActive', active);
    } on PlatformException catch (e) {
      debugPrint('Failed to set systray active: ${e.message}');
    }
  }

  Future<void> showWindow() async {
    try {
      await _windowChannel.invokeMethod('showWindow');
    } on PlatformException catch (e) {
      debugPrint('Failed to show window: ${e.message}');
    }
  }

  Future<void> hideWindow() async {
    try {
      await _windowChannel.invokeMethod('hideWindow');
    } on PlatformException catch (e) {
      debugPrint('Failed to hide window: ${e.message}');
    }
  }
}
