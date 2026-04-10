use rinf::{DartSignal, RustSignal, SignalPiece};
use serde::{Deserialize, Serialize};

use crate::{
    core::enums::StatusOperationPiece,
    vendor::asus::{fan_curves::pieces::CurveDataPiece, platform::enums::RufPlatformProfile},
};

// Events
#[derive(Deserialize, DartSignal)]
pub struct AsusFanGetCurves {
    pub profile: RufPlatformProfile,
}

#[derive(Deserialize, DartSignal)]
pub struct AsusFanResetCurvesDefault {}

#[derive(Deserialize, DartSignal)]
pub struct AsusFanSetCurve {
    pub curve_data: CurveDataPiece,
}

#[derive(Deserialize, DartSignal)]
pub struct AsusFanSetCurveToAll {
    pub pwm: [u8; 8],
    pub temp: [u8; 8],
    pub enabled: bool,
}

// report status operation
#[derive(Serialize, Deserialize, SignalPiece, Clone)]
pub enum AsusFanCurvesOperation {
    Init, // ignore this on flutter
    Update,
    Get,
    Set,
    SetToAll,
    Reset,
}

#[derive(Serialize, Deserialize, SignalPiece, Clone)]
pub struct AsusFanCurvesResult {
    pub operation: AsusFanCurvesOperation,
    pub status: StatusOperationPiece, // Success, Warning, Error
}

// Signal
#[derive(Serialize, RustSignal)]
pub struct AsusFanCurvesSignal {
    pub last_operation: AsusFanCurvesResult,
    pub fans_curves: Option<Vec<CurveDataPiece>>,
    pub profile: RufPlatformProfile,
}
