use rinf::RustSignal;
use serde::Serialize;

use crate::core::structs::{OsInfo, Vendor};

/// To send data from Rust to Dart, use `RustSignal`.
#[derive(Serialize, RustSignal)]
pub struct SystemInfoSignal {
    pub vendor: Vendor,
    pub os_info: OsInfo,
}
