use rinf::{DartSignal, RustSignal};
use serde::{Deserialize, Serialize};

#[derive(Serialize, RustSignal)]
pub struct SystrayStateSignal {
    pub is_supported: bool,
    pub is_enabled: bool,
}

#[derive(Deserialize, DartSignal)]
pub struct SetSystrayEnabled {
    pub enabled: bool,
}
