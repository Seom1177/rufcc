use rinf::{RustSignal, SignalPiece};
use serde::{Deserialize, Serialize};

/// To send data from Rust to Dart, use `RustSignal`.
#[derive(Serialize, RustSignal)]
pub struct SystemInfoSignal {
    pub board_name: String,
    pub product_family: String,
    pub bios_version: String,
    pub session_type: String,
    pub vendor: Vendor,
    pub os_info: OsInfo,
}
#[derive(Serialize, Deserialize, SignalPiece, Clone, Debug)]
pub struct Vendor {
    pub oem: OEM,
    pub serie: String,
}

#[derive(Serialize, Deserialize, SignalPiece, Clone, Copy, Debug)]
pub enum OEM {
    Asus,
    // Lenovo,
    // Dell,
    // HP,
    // Acer,
    // MSI,
    Other,
}

#[derive(Serialize, Deserialize, SignalPiece, Clone, Debug)]
pub struct OsInfo {
    pub name: String,
    pub version: String,
}
