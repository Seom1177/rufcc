use rinf::{DartSignal, RustSignal, SignalPiece};
use serde::{Deserialize, Serialize};

use crate::{core::enums::StatusOperationPiece, vendor::asus::platform::enums::RufPlatformProfile};

// Events
#[derive(Deserialize, DartSignal)]
pub struct AsusPlatformProfileSet {
    pub platform_profile: RufPlatformProfile,
}

#[derive(Deserialize, DartSignal)]
pub struct AsusPlatformProfileGet {}

// report status operation
#[derive(Serialize, Deserialize, SignalPiece, Clone)]
pub enum AsusPlatformOperation {
    Init, // ignore this on flutter
    Update,
    Get,
    Set,
}

#[derive(Serialize, Deserialize, SignalPiece, Clone)]
pub struct AsusPlatformResult {
    pub operation: AsusPlatformOperation,
    pub status: StatusOperationPiece, // Success, Warning, Error
}

// signal
#[derive(Serialize, RustSignal)]
pub struct AsusPlatformSignal {
    pub last_operation: AsusPlatformResult,
    pub platform_profile: Option<RufPlatformProfile>,
}