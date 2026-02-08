// native/hub/src/vendor/asus/platform/enums.rs
use rinf::SignalPiece;
use rog_platform::platform::PlatformProfile;
use serde::{Deserialize, Serialize};

#[derive(Serialize, Deserialize, SignalPiece, Debug, Clone, Copy, PartialEq, Eq)]
pub enum RufPlatformProfile {
    Balanced,
    Performance,
    LowPower,
    Custom,
}

impl From<PlatformProfile> for RufPlatformProfile {
    fn from(other: PlatformProfile) -> Self {
        match other {
            PlatformProfile::Balanced => Self::Balanced,
            PlatformProfile::Performance => Self::Performance,
            PlatformProfile::Quiet => Self::LowPower,
            PlatformProfile::LowPower => Self::LowPower,
            PlatformProfile::Custom => Self::Custom,
        }
    }
}

impl RufPlatformProfile {
    pub fn to_string(&self) -> String {
        match self {
            RufPlatformProfile::Balanced => "Balanced".to_string(),
            RufPlatformProfile::Performance => "Performance".to_string(),
            RufPlatformProfile::LowPower => "Low Power".to_string(),
            RufPlatformProfile::Custom => "Custom".to_string(),
        }
    }
}
