import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

/// Service that abstracts all platform-specific interactions.
/// This allows Cubits to remain pure Dart classes by moving
/// Flutter-specific dependencies here.
class WindowHeaderService {
  static const _windowChannel = MethodChannel('com.seom88.rufcc/window');
  static const _themeChannel = MethodChannel('com.seom88.rufcc/theme');

  // Window Control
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

  Future<void> setSystrayActive(bool active) async {
    try {
      await _windowChannel.invokeMethod('setSystrayActive', active);
    } on PlatformException catch (e) {
      debugPrint('Failed to set systray active: ${e.message}');
    }
  }

  // Theme Control
  Future<void> setNativeHeaderDark(bool isDark) async {
    try {
      await _themeChannel.invokeMethod('setDarkTheme', isDark);
    } on PlatformException catch (e) {
      debugPrint('Failed to set native theme: ${e.message}');
    }
  }
}
