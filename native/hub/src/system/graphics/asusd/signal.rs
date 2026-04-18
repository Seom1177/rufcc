use rinf::RustSignal;
use serde::Serialize;

use crate::system::graphics::types::*;

// Signal
#[derive(Serialize, RustSignal)]
pub struct AsusdGraphicsSignal {
    pub gpu_mode_bios: GpuMode,
    pub queued_gpu_value: bool,
    pub last_operation: GraphicsResult,
}
