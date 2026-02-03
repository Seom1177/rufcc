import 'package:rufcc/src/bindings/signals/signals.dart' as rust;

void changeAppsSettings({
  rust.ThemeMode? mode,
  int? accentColor,
  bool? isSystemLanguage,
  String? language,
}) {
  final signal = rust.AppSettingsSignal.latestRustSignal!.message;
  rust.SetAppSettings(
    mode: mode ?? signal.mode,
    accentColor: accentColor ?? signal.accentColor,
    isSystemLanguage: isSystemLanguage ?? signal.isSystemLanguage,
    language: language ?? signal.language,
  ).sendSignalToRust();
}
