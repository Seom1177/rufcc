use rinf::{DartSignal, RustSignal, SignalPiece};
use serde::{Deserialize, Serialize};

#[derive(Serialize, Deserialize, SignalPiece, Clone, Copy, Debug)]
pub enum ThemeMode {
    System,
    Light,
    Dark,
}

/// To send data from Rust to Dart, use `RustSignal`.
#[derive(Serialize, RustSignal)]
pub struct AppSettingsSignal {
    pub mode: ThemeMode,
    // pub is_dark: bool, // If system does not detect dark mode, create logic to use portals
    pub accent_color: u32,
    pub is_system_language: bool,
    pub language: String,
}

/// To send data from Dart to Rust, use `DartSignal`.
#[derive(Deserialize, DartSignal)]
pub struct SetAppSettings {
    pub mode: ThemeMode,
    pub accent_color: u32,
    pub is_system_language: bool,
    pub language: String,
}
