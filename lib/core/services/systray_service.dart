import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
/// /// MethodChannel for window control (show/hide/close)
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
