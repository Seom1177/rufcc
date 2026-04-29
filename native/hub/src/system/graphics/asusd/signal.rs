use rinf::{DartSignal, RustSignal};
use serde::{Deserialize, Serialize};

use crate::system::graphics::types::*;

// Signal
#[derive(Serialize, RustSignal)]
pub struct AsusdGraphicsSignal {
    pub gpu_mode_bios: GpuMode,
    pub queued_gpu_value: GpuMode,
    pub last_operation: GraphicsResult,
}

#[derive(Deserialize, DartSignal)]
pub struct AsusdGraphicsSetMode {
    pub gpu_mode_bios: GpuMode,
}

#[derive(Deserialize, DartSignal)]
pub struct AsusdGraphicsGetMode {}
