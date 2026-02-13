import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:rufcc/l10n/app_localizations.dart';

bool _isTrayInitialized = false;
bool get isTrayInitialized => _isTrayInitialized;

void setSystrayEnabled(bool enabled) async {
  final prefs = SharedPreferencesAsync();
  final tray = SystrayStateSignal.latestRustSignal!.message;
  final sys = await prefs.getBool('systray_enabled');

  if (sys == null) {
    prefs.setBool('systray_enabled', enabled);
  }

  if (tray.isEnabled != enabled) {
    SetSystrayEnabled(enabled: enabled).sendSignalToRust();
  }
}

Future<bool> getSystrayEnabled() async {
  final prefs = SharedPreferencesAsync();
  final sys = await prefs.getBool('systray_enabled');
  return sys ?? SystrayStateSignal.latestRustSignal!.message.isEnabled;
}

/// Set whether systray is active (controls window close behavior)
/// MethodChannel for window control (show/hide/close)
const _windowChannel = MethodChannel('com.seom88.rufcc/window');
Future<void> setSystrayActive(bool active) async {
  try {
    await _windowChannel.invokeMethod('setSystrayActive', active);
  } on PlatformException catch (e) {
    debugPrint('Failed to set systray active: ${e.message}');
  }
}

/// Show the main window
Future<void> showWindow() async {
  try {
    await _windowChannel.invokeMethod('showWindow');
  } on PlatformException catch (e) {
    debugPrint('Failed to show window: ${e.message}');
  }
}

/// Hide the main window (minimize to tray)
Future<void> hideWindow() async {
  try {
    await _windowChannel.invokeMethod('hideWindow');
  } on PlatformException catch (e) {
    debugPrint('Failed to hide window: ${e.message}');
  }
}

Future<void> handleTrayStateChange(
  bool shouldShow, {
  AppLocalizations? l10n,
}) async {
  if (shouldShow && !_isTrayInitialized) {
    await createTray(l10n: l10n);
  } else if (!shouldShow && _isTrayInitialized) {
    await trayManager.destroy();
    _isTrayInitialized = false;
  }
}

Future<void> createTray({AppLocalizations? l10n}) async {
  if (_isTrayInitialized) return;

  try {
    const String iconPath = 'assets/images/tray_icon.png';
    await trayManager.setIcon(iconPath);
    _isTrayInitialized = true;

    if (l10n != null) {
      await updateTrayMenu(l10n);
    }
  } catch (e) {
    debugPrint('Error creating tray: $e');
  }
}

Future<void> updateTrayMenu(AppLocalizations l10n) async {
  if (!_isTrayInitialized) return;

  final List<MenuItem> items = [
    MenuItem(key: 'show_window', label: l10n.tray_show),
    MenuItem.separator(),
    MenuItem(key: 'exit_app', label: l10n.tray_exit),
  ];
  await trayManager.setContextMenu(Menu(items: items));
}
