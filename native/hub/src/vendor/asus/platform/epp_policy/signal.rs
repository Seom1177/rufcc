use rinf::RustSignal;
use serde::Serialize;

use crate::vendor::asus::platform::epp_policy::enums::RufCPUEPP;

#[derive(Serialize, RustSignal)]
pub struct AsusPlatformEppPolicySignal {
    pub is_enabled: Option<bool>,
    pub performance: Option<RufCPUEPP>,
    pub balanced: Option<RufCPUEPP>,
    pub low_power: Option<RufCPUEPP>,
}
