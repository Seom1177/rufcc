use crate::vendor::asus::platform::utils::platform_profile_choices;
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
    pub async fn to_platform_profile(&self) -> PlatformProfile {
        match self {
            Self::Balanced => PlatformProfile::Balanced,
            Self::Performance => PlatformProfile::Performance,
            Self::LowPower => {
                let choices = platform_profile_choices().await.unwrap_or_default();
                if choices.contains(&PlatformProfile::LowPower) {
                    PlatformProfile::LowPower
                } else {
                    PlatformProfile::Quiet
                }
            }
            Self::Custom => PlatformProfile::Custom,
        }
    }
}
