part of 'theme_cubit.dart';

class ThemeState extends Equatable {
  const ThemeState({
    required this.themeMode,
    required this.lightTheme,
    required this.darkTheme,
    required this.seedColor,
  });

  static (ThemeData, ThemeData) createThemes(int seedColor) {
    final light = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: Color(seedColor),
        surface: Colors.white,
      ),
      scaffoldBackgroundColor: Colors.white,
    );
    final dark = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: Color(seedColor),
        brightness: Brightness.dark,
        surface: Colors.black,
      ),
      scaffoldBackgroundColor: Colors.black,
    );
    return (light, dark);
  }

  factory ThemeState.initial() {
    const seedColor = 0xFF607D8B;
    final (light, dark) = createThemes(seedColor);
    return ThemeState(
      themeMode: ThemeMode.system,
      lightTheme: light,
      darkTheme: dark,
      seedColor: seedColor,
    );
  }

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
  List<Object> get props => [themeMode, lightTheme, darkTheme, seedColor];
}
