use rinf::RustSignal;
use serde::Serialize;

use crate::vendor::asus::platform::enums::RufPlatformProfile;

#[derive(Serialize, RustSignal)]
pub struct AsusPlatformSignal {
    pub platform_profile: Option<RufPlatformProfile>,
}
