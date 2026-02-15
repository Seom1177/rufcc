use rinf::{DartSignal, RustSignal};
use serde::{Deserialize, Serialize};

use crate::vendor::asus::platform::enums::RufPlatformProfile;

#[derive(Serialize, RustSignal)]
pub struct AsusPlatformThrottlePolicySignal {
    pub is_battery_enabled: Option<bool>,
    pub battery_profile: Option<RufPlatformProfile>,
    pub is_ac_enabled: Option<bool>,
    pub ac_profile: Option<RufPlatformProfile>,
}

#[derive(Deserialize, DartSignal)]
pub struct GetAsusPlatformThrottlePolicy {}

#[derive(Deserialize, DartSignal)]
pub struct SetEnableACAsusPlatformThrottlePolicy {
    pub enable: bool,
}

#[derive(Deserialize, DartSignal)]
pub struct SetEnableBatteryAsusPlatformThrottlePolicy {
    pub enable: bool,
}

#[derive(Deserialize, DartSignal)]
pub struct SetACProfileAsusPlatformThrottlePolicy {
    pub profile: RufPlatformProfile,
}

#[derive(Deserialize, DartSignal)]
pub struct SetBatteryProfileAsusPlatformThrottlePolicy {
    pub profile: RufPlatformProfile,
}
