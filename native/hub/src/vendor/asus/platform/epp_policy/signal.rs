use rinf::{DartSignal, RustSignal, SignalPiece};
use serde::{Deserialize, Serialize};

use crate::{
    core::enums::StatusOperationPiece, vendor::asus::platform::epp_policy::enums::RufCPUEPP,
};

// events
#[derive(Deserialize, DartSignal)]
pub struct AsusPlatformEppPolicySetEnable {
    pub is_enabled: bool,
}

#[derive(Deserialize, DartSignal)]
pub struct AsusPlatformEppPolicyGet {}

#[derive(Deserialize, DartSignal)]
pub struct AsusPlatformEppPolicySetPerformance {
    pub performance: RufCPUEPP,
}

#[derive(Deserialize, DartSignal)]
pub struct AsusPlatformEppPolicySetBalanced {
    pub balanced: RufCPUEPP,
}

#[derive(Deserialize, DartSignal)]
pub struct AsusPlatformEppPolicySetLowPower {
    pub low_power: RufCPUEPP,
}

// report status operation
#[derive(Serialize, Deserialize, SignalPiece, Clone)]
pub enum AsusPlatformEppPolicyOperation {
    Init, // ignore this on flutter
    Update,
    Get,
    SetEnable,
    SetBalanced,
    SetPerformance,
    SetLowPower
}

#[derive(Serialize, Deserialize, SignalPiece, Clone)]
pub struct AsusPlatformEppPolicyResult {
    pub operation: AsusPlatformEppPolicyOperation,
    pub status: StatusOperationPiece, // Success, Warning, Error
}

// Signal
#[derive(Serialize, Deserialize, RustSignal)]
pub struct AsusPlatformEppPolicySignal {
    pub last_operation: AsusPlatformEppPolicyResult,
    pub is_enabled: Option<bool>,
    pub performance: Option<RufCPUEPP>,
    pub balanced: Option<RufCPUEPP>,
    pub low_power: Option<RufCPUEPP>,
}
