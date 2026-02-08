use rinf::RustSignal;
use serde::Serialize;

#[derive(Serialize, RustSignal)]
pub struct AsusPlatformChargeLimitSignal {
    pub current_charge_limit: Option<u8>,
}
