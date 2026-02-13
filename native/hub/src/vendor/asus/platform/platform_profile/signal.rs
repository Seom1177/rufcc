use rinf::{DartSignal, RustSignal};
use serde::{Deserialize, Serialize};

use crate::vendor::asus::platform::enums::RufPlatformProfile;

#[derive(Serialize, RustSignal)]
pub struct AsusPlatformSignal {
    pub platform_profile: Option<RufPlatformProfile>,
}

#[derive(Deserialize, DartSignal)]
pub struct SetAsusPlatformProfile {
    pub platform_profile: RufPlatformProfile,
}

#[derive(Deserialize, DartSignal)]
pub struct GetAsusPlatformProfile {}
