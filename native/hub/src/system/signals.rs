use rinf::RustSignal;
use serde::Serialize;

use crate::core::structs::{OsInfo, Vendor};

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
