part of 'theme_cubit.dart';

class ThemeState extends Equatable {
  const ThemeState({
    required this.themeMode,
    required this.lightTheme,
    required this.darkTheme,
    required this.seedColor,
  });
  factory ThemeState.initial() => ThemeState(
    themeMode: ThemeMode.system,
    lightTheme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF607D8B),
        surface: Colors.white,
      ),
      scaffoldBackgroundColor: Colors.white,
    ),
    darkTheme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF607D8B),
        brightness: Brightness.dark,
        surface: Colors.black,
      ),
      scaffoldBackgroundColor: Colors.black,
    ),
    seedColor: 0xFF607D8B,
  );

  final ThemeMode themeMode;
  final ThemeData lightTheme;
  final ThemeData darkTheme;
  final int seedColor;

  ThemeState copyWith({
    ThemeMode? themeMode,
    ThemeData? lightTheme,
    ThemeData? darkTheme,
    int? seedColor,
  }) {
    return ThemeState(
      themeMode: themeMode ?? this.themeMode,
      lightTheme: lightTheme ?? this.lightTheme,
      darkTheme: darkTheme ?? this.darkTheme,
      seedColor: seedColor ?? this.seedColor,
    );
  }

  @override
  List<Object> get props => [themeMode, lightTheme, darkTheme];
}
