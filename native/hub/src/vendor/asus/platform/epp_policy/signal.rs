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
pub struct SetEnableAsusPlatformEppPolicySignal {
    pub is_enabled: bool,
}

#[derive(Deserialize, DartSignal)]
pub struct GetAsusPlatformEppPolicySignal {}

#[derive(Deserialize, DartSignal)]
pub struct SetPerformanceAsusPlatformEppPolicySignal {
    pub performance: RufCPUEPP,
}

#[derive(Deserialize, DartSignal)]
pub struct SetBalancedAsusPlatformEppPolicySignal {
    pub balanced: RufCPUEPP,
}

#[derive(Deserialize, DartSignal)]
pub struct SetLowPowerAsusPlatformEppPolicySignal {
    pub low_power: RufCPUEPP,
}
