use crate::vendor::asus::enums::AsusdInterfacesNames;
use crate::vendor::asus::utils::is_feature_supported_sync;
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
            RufPlatformProfile::LowPower => {
                if is_feature_supported_sync(AsusdInterfacesNames::AsusArmoury.to_str()) {
                    Self::LowPower
                } else {
                    Self::Quiet
                }
            }
            RufPlatformProfile::Custom => Self::Custom,
        }
    }
}
