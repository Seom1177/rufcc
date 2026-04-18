use rinf::SignalPiece;
use serde::{Deserialize, Serialize};

use crate::core::enums::StatusOperationPiece;

#[derive(Serialize, Deserialize, SignalPiece, Debug, Clone, Copy, PartialEq, Eq)]
pub enum GpuType {
    Integrated,
    Dedicated,
    External,
}

#[derive(Serialize, Deserialize, SignalPiece, Debug, Clone, Copy, PartialEq, Eq)]
pub enum GpuMode {
    Integrated,
    Ultimate,
    Hybrid,
    Error,
}

#[derive(Serialize, Deserialize, SignalPiece, Debug, Clone, Copy, PartialEq, Eq)]
pub enum GpuStatus {
    On,
    Off,
    Suspended,
}

#[derive(Serialize, Deserialize, SignalPiece, Debug, Clone, Copy, PartialEq, Eq)]
pub enum GraphicsBackend {
    Cardwire,
    Asusd,
}

#[derive(Serialize, Deserialize, SignalPiece, Debug, Clone, PartialEq, Eq)]
pub struct Gpu {
    pub gpu_type: GpuType,
    pub is_default: bool,
    pub status: GpuStatus,
    pub name: String,
    pub pci: String,
    pub render: String,
}

// report status operation
#[derive(Serialize, Deserialize, SignalPiece, Clone)]
pub enum GraphicsOperation {
    Init, // ignore this on flutter
    Update,
    Get,
    Set,
}

#[derive(Serialize, Deserialize, SignalPiece, Clone)]
pub struct GraphicsResult {
    pub operation: GraphicsOperation,
    pub status: StatusOperationPiece, // Success, Warning, Error
}
