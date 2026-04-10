use rinf::{DartSignal, RustSignal, SignalPiece};
use serde::{Deserialize, Serialize};

use crate::core::enums::StatusOperationPiece;

// events
#[derive(Deserialize, DartSignal)]
pub struct AsusPlatformChargeLimitSet {
    pub charge_limit: u8,
}

#[derive(Deserialize, DartSignal)]
pub struct AsusPlatformChargeLimitGet {}

// report status operation
#[derive(Serialize, Deserialize, SignalPiece, Clone)]
pub enum AsusPlatformChargeLimitOperation {
    Init, // ignore this on flutter
    Update,
    Get,
    Set,
}

#[derive(Serialize, Deserialize, SignalPiece, Clone)]
pub struct AsusPlatformChargeLimitResult {
    pub operation: AsusPlatformChargeLimitOperation,
    pub status: StatusOperationPiece, // Success, Warning, Error
}

// signal
#[derive(Serialize, RustSignal)]
pub struct AsusPlatformChargeLimitSignal {
    pub last_operation: AsusPlatformChargeLimitResult,
    pub current_charge_limit: Option<u8>,
}
