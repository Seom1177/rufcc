// ignore: avoid_flutter_imports
import 'package:flutter/material.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:equatable/equatable.dart';

part 'theme_state.dart';

class ThemeCubit extends HydratedCubit<ThemeState> {
  ThemeCubit() : super(ThemeState.initial());

  void updateThemeMode(ThemeMode mode) {
    emit(state.copyWith(themeMode: mode));
  }

  void updateAccentColor(int accentColor) {
    final (lightTheme, darkTheme) = ThemeState.createThemes(accentColor);
    emit(
      state.copyWith(
        lightTheme: lightTheme,
        darkTheme: darkTheme,
        seedColor: accentColor,
      ),
    );
  }

  @override
  ThemeState? fromJson(Map<String, dynamic> json) {
    final int? themeModeIndex = json['theme_mode'];
    final int? seedColor = json['theme_seedColor'];

    if (themeModeIndex == null || seedColor == null) return null;

    final (light, dark) = ThemeState.createThemes(seedColor);

    return ThemeState(
      themeMode: ThemeMode.values[themeModeIndex],
      lightTheme: light,
      darkTheme: dark,
      seedColor: seedColor,
    );
  }

  @override
  Map<String, dynamic>? toJson(ThemeState state) {
    return {
      'theme_mode': state.themeMode.index,
      'theme_seedColor': state.seedColor,
    };
  }
}
