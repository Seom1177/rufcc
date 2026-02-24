use rinf::{DartSignal, RustSignal};
use serde::{Deserialize, Serialize};

/// Rust → Dart signal that reports the current system tray state.
///
/// Sent once at startup and again whenever the state changes (e.g. after
/// processing a [SetKnsiActive] signal from Dart).
#[derive(Serialize, RustSignal)]
pub struct SystrayStateSignal {
    /// Whether the host system supports StatusNotifierItem (SNI) tray icons,
    /// determined by probing the D-Bus StatusNotifierWatcher service.
    pub is_supported: bool,

    /// Whether the tray icon is currently active (enabled AND supported).
    pub is_enabled: bool,
}

/// Rust → Dart signal that notifies Flutter of a user interaction with
/// the system tray context menu.
///
/// The `action` field is a string identifier for the menu item that was
/// clicked. Currently supported values:
/// - `"show"` – the user wants to bring the app window to the foreground.
/// - `"exit"` – the user wants to terminate the application.
#[derive(Serialize, RustSignal)]
pub struct TrayActionSignal {
    pub action: String,
}

/// Dart → Rust signal that tells the backend to activate or deactivate
/// the ksni system tray icon.
///
/// When `enabled` is `true`, Rust will spawn the tray icon using the
/// provided localized menu labels. When `false`, the existing tray icon
/// is shut down and removed from the system tray.
#[derive(Deserialize, DartSignal)]
pub struct SetKnsiActive {
    /// Whether the tray icon should be active.
    pub enabled: bool,

    /// Localized label for the "Show" menu item (e.g. "Mostrar", "Show").
    pub title_show: String,

    /// Localized label for the "Exit" menu item (e.g. "Salir", "Exit").
    pub title_exit: String,
}
