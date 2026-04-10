use rinf::{DartSignal, RustSignal, SignalPiece};
use serde::{Deserialize, Serialize};

use crate::{core::enums::StatusOperationPiece, vendor::asus::platform::enums::RufPlatformProfile};

// Events
#[derive(Deserialize, DartSignal)]
pub struct AsusPlatformThrottlePolicyGet {}

#[derive(Deserialize, DartSignal)]
pub struct AsusPlatformThrottlePolicySetEnableAC {
    pub enable: bool,
}

#[derive(Deserialize, DartSignal)]
pub struct AsusPlatformThrottlePolicySetEnableBattery {
    pub enable: bool,
}

#[derive(Deserialize, DartSignal)]
pub struct AsusPlatformThrottlePolicySetACProfile {
    pub profile: RufPlatformProfile,
}

#[derive(Deserialize, DartSignal)]
pub struct AsusPlatformThrottlePolicySetBatteryProfile {
    pub profile: RufPlatformProfile,
}

// report status operation
#[derive(Serialize, Deserialize, SignalPiece, Clone)]
pub enum AsusPlatformThrottlePolicyOperation {
    Init, // ignore this on flutter
    Update,
    Get,
    SetEnableAC,
    SetEnableBattery,
    SetACProfile,
    SetBatteryProfile
}

#[derive(Serialize, Deserialize, SignalPiece, Clone)]
pub struct AsusPlatformThrottlePolicyResult {
    pub operation: AsusPlatformThrottlePolicyOperation,
    pub status: StatusOperationPiece, // Success, Warning, Error
}

// signal
#[derive(Serialize, RustSignal)]
pub struct AsusPlatformThrottlePolicySignal {
    pub last_operation: AsusPlatformThrottlePolicyResult,
    pub is_battery_enabled: Option<bool>,
    pub battery_profile: Option<RufPlatformProfile>,
    pub is_ac_enabled: Option<bool>,
    pub ac_profile: Option<RufPlatformProfile>,
}
