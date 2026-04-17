use rinf::RustSignal;
use serde::Serialize;

use crate::system::graphics::types::*;

// Signal
#[derive(Serialize, RustSignal)]
pub struct GraphicsSignal {
    pub backend: GraphicsBackend,
    pub gpus: Vec<Gpu>,
    pub last_operation: GraphicsResult,
}
