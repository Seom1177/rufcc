use rinf::{DartSignal, RustSignal, SignalPiece};
use serde::{Deserialize, Serialize};

/// Action types for systray menu items
#[derive(Serialize, Deserialize, SignalPiece, Clone, Copy, Debug, PartialEq, Eq)]
pub enum SystrayAction {
    ShowWindow,
    Quit,
}

/// Rust → Dart: Current systray state
#[derive(Serialize, RustSignal)]
pub struct SystrayStateSignal {
    pub is_supported: bool,
    pub is_enabled: bool,
}

/// Dart → Rust: Toggle systray enabled
#[derive(Deserialize, DartSignal)]
pub struct SetSystrayEnabled {
    pub enabled: bool,
}

/// Rust → Dart: Menu action triggered from tray
#[derive(Serialize, RustSignal)]
pub struct SystrayMenuActionSignal {
    pub action: SystrayAction,
}
