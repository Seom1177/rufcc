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

impl From<RufPlatformProfile> for PlatformProfile {
    fn from(other: RufPlatformProfile) -> Self {
        match other {
            RufPlatformProfile::Balanced => Self::Balanced,
            RufPlatformProfile::Performance => Self::Performance,
            RufPlatformProfile::LowPower => Self::LowPower,
            RufPlatformProfile::Custom => Self::Custom,
        }
    }
}
