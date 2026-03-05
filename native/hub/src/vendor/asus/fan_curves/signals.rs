use rinf::{DartSignal, RustSignal};
use serde::{Deserialize, Serialize};

use crate::vendor::asus::{
    fan_curves::pieces::CurveDataPiece, platform::enums::RufPlatformProfile,
};

#[derive(Serialize, RustSignal)]
pub struct AsusFanCurvesSignal {
    pub fans_curves: Option<Vec<CurveDataPiece>>,
    pub profile: RufPlatformProfile,
}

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
