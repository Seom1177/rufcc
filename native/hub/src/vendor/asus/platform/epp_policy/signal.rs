use rinf::{DartSignal, RustSignal};
use serde::{Deserialize, Serialize};

use crate::vendor::asus::platform::epp_policy::enums::RufCPUEPP;

#[derive(Serialize, Deserialize, RustSignal)]
pub struct AsusPlatformEppPolicySignal {
    pub is_enabled: Option<bool>,
    pub performance: Option<RufCPUEPP>,
    pub balanced: Option<RufCPUEPP>,
    pub low_power: Option<RufCPUEPP>,
}

#[derive(Deserialize, DartSignal)]
pub struct SetEnableAsusPlatformEppPolicy {
    pub is_enabled: bool,
}

#[derive(Deserialize, DartSignal)]
pub struct GetAsusPlatformEppPolicy {}

#[derive(Deserialize, DartSignal)]
pub struct SetPerformanceAsusPlatformEppPolicy {
    pub performance: RufCPUEPP,
}

#[derive(Deserialize, DartSignal)]
pub struct SetBalancedAsusPlatformEppPolicy {
    pub balanced: RufCPUEPP,
}

#[derive(Deserialize, DartSignal)]
pub struct SetLowPowerAsusPlatformEppPolicy {
    pub low_power: RufCPUEPP,
}
