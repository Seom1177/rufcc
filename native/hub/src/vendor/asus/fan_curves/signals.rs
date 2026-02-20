use rinf::{DartSignal, RustSignal};
use serde::{Deserialize, Serialize};

use crate::vendor::asus::{fan_curves::pieces::CurveDataPiece, platform::enums::RufPlatformProfile};

#[derive(Serialize, RustSignal)]
pub struct FanCurvesAsusSignal {
    pub fans_curves: Option<Vec<CurveDataPiece>>,
    pub profile: RufPlatformProfile,
}

#[derive(Deserialize, DartSignal)]
pub struct GetFanCurvesAsus {
    pub profile: RufPlatformProfile,
}

#[derive(Deserialize, DartSignal)]
pub struct ResetFanCurvesDefaultAsus {
    pub profile: RufPlatformProfile
}

#[derive(Deserialize, DartSignal)]
pub struct SetFanCurveAsus {
    pub profile: RufPlatformProfile,
    pub curve_data: CurveDataPiece,
}