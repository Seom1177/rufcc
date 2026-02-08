use rinf::{DartSignal, RustSignal};
use serde::{Deserialize, Serialize};

#[derive(Serialize, RustSignal)]
pub struct AsusPlatformChargeLimitSignal {
    pub current_charge_limit: Option<u8>,
}

#[derive(Deserialize, DartSignal)]
pub struct SetAsusPlatformChargeLimit {
    pub charge_limit: u8,
}

#[derive(Deserialize, DartSignal)]
pub struct GetAsusPlatformChargeLimit {}
