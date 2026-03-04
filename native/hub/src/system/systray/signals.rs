use rinf::{DartSignal, RustSignal, SignalPiece};
use serde::{Deserialize, Serialize};

/// Rust → Dart signal that reports the current system tray state.
///
/// Sent once at startup and again whenever the state changes (e.g. after
/// processing a [SetSystrayActive] signal from Dart).
#[derive(Serialize, RustSignal)]
pub struct SystraySignal {
    /// Whether the host system supports StatusNotifierItem (SNI) tray icons,
    /// determined by probing the D-Bus StatusNotifierWatcher service.
    pub is_supported: bool,

    /// Whether the tray icon is currently active (enabled AND supported).
    pub is_enabled: bool,
}

/// Enum representing user interactions with the system tray context menu.
#[derive(Serialize, Deserialize, SignalPiece, Debug, Clone, Copy, PartialEq, Eq)]
pub enum TrayAction {
    /// The user wants to bring the app window to the foreground.
    Show,
    /// The user wants to terminate the application.
    Exit,
}

/// Rust → Dart signal that notifies Flutter of a user interaction with
/// the system tray context menu.
#[derive(Serialize, RustSignal)]
pub struct TrayActionSignal {
    pub action: TrayAction,
}

/// Dart → Rust signal that tells the backend to activate or deactivate
/// the system tray icon.
///
/// When `enabled` is `true`, Rust will spawn the tray icon using the
/// provided localized menu labels. When `false`, the existing tray icon
/// is shut down and removed from the system tray.
#[derive(Deserialize, DartSignal)]
pub struct SetSystray {
    /// Whether the tray icon should be active.
    pub enabled: bool,

    /// Localized label for the "Show" menu item (e.g. "Mostrar", "Show").
    pub title_show: String,

    /// Localized label for the "Exit" menu item (e.g. "Salir", "Exit").
    pub title_exit: String,
}
