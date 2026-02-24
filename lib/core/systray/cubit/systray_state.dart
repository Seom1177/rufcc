import 'package:equatable/equatable.dart';

/// Immutable state for [SystrayCubit].
///
/// Tracks whether the system tray feature is supported by the OS, whether
/// the user has enabled it, and whether the native tray icon is currently
/// initialized (displayed).
class SystrayState extends Equatable {
  const SystrayState({
    this.isSupported = false,
    this.isEnabled = false,
    this.isInitialized = false,
  });

  /// Whether the host system supports StatusNotifierItem (SNI) tray icons.
  /// Determined at startup by the Rust backend via D-Bus introspection.
  final bool isSupported;

  /// Whether the user has chosen to enable the system tray icon.
  /// Persisted in [SharedPreferences] and synchronized with Rust.
  final bool isEnabled;

  /// Whether the native ksni tray icon is currently spawned and visible.
  final bool isInitialized;

  /// Returns a copy of this state with the given fields replaced.
  SystrayState copyWith({
    bool? isSupported,
    bool? isEnabled,
    bool? isInitialized,
  }) {
    return SystrayState(
      isSupported: isSupported ?? this.isSupported,
      isEnabled: isEnabled ?? this.isEnabled,
      isInitialized: isInitialized ?? this.isInitialized,
    );
  }

  @override
  List<Object> get props => [isSupported, isEnabled, isInitialized];
}
