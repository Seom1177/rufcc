use rinf::SignalPiece;
use serde::{Deserialize, Serialize};

#[derive(Serialize, Deserialize, SignalPiece, Clone, Debug)]
pub struct Vendor {
    pub oem: super::enums::OEM,
    pub serie: String,
    pub board_name: String,
    pub product_family: String,
    pub bios_version: String,
}

#[derive(Serialize, Deserialize, SignalPiece, Clone, Debug)]
pub struct OsInfo {
    pub name: String,
    pub version: String,
    pub session_type: String,
}
