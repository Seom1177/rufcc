use rinf::{DartSignal, RustSignal, SignalPiece};
use serde::{Deserialize, Serialize};

use crate::system::graphics::types::*;

// Signal
#[derive(Serialize, RustSignal)]
pub struct CardwireGraphicsSignal {
    pub gpu_mode: GpuMode,
    pub list_gpus: Vec<CardwireGraphicsPiece>,
    pub last_operation: GraphicsResult,
}

#[derive(Deserialize, DartSignal)]
pub struct CardwireGraphicsSetMode {
    pub gpu_mode: GpuMode,
}

#[derive(Deserialize, DartSignal)]
pub struct CardwireGraphicsSetGpuBlock {
    pub id_gpu: u32,
    pub block: bool,
}

#[derive(Deserialize, DartSignal)]
pub struct CardwireGraphicsGetMode {}

#[derive(Serialize, Deserialize, SignalPiece, Clone)]
pub struct CardwireGraphicsPiece {
    pub id: u32,
    pub name: String,
    pub pci: String,
    pub render: String,
    pub default: bool,
    pub blocked: bool,
}
