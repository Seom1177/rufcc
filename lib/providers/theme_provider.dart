import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'theme_provider.g.dart';

enum AppThemeMode {
  system,
  light,
  dark,
}

@riverpod
class ThemeController extends _$ThemeController {
  @override
  ({
    AppThemeMode mode,
    Color seedColor,
  }) build() {
    // Save and restore from rust
    return (
      mode: AppThemeMode.system,
      seedColor: Colors.blue,
    );
  }

  void setMode(AppThemeMode mode) {
    state = (
      mode: mode,
      seedColor: state.seedColor,
    );
  }

  void setSeedColor(Color color) {
    state = (
      mode: state.mode,
      seedColor: color,
    );
  }
}
