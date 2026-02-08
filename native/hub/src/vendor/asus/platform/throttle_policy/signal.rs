use rinf::RustSignal;
use serde::Serialize;

use crate::vendor::asus::platform::enums::RufPlatformProfile;

#[derive(Serialize, RustSignal)]
pub struct AsusPlatformThrottlePolicySignal {
    pub is_battery_enabled: Option<bool>,
    pub battery_profile: Option<RufPlatformProfile>,
    pub is_ac_enabled: Option<bool>,
    pub ac_profile: Option<RufPlatformProfile>,
}
