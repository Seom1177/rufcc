use rinf::{RustSignal, SignalPiece};
use serde::Serialize;

use crate::{
    core::structs::{OsInfo, Vendor},
    vendor::asus::status::AsusStatus,
};

/// To send data from Rust to Dart, use `RustSignal`.
#[derive(Serialize, RustSignal)]
pub struct SystemInfoSignal {
    pub vendor: Vendor,
    pub os_info: OsInfo,
    // backends
    pub backend_status: BackendStatus,
}

#[derive(Serialize, SignalPiece)]
pub struct BackendStatus {
    pub is_cardwired_enabled: bool,
    pub asus_status: AsusStatus,
}
