use rog_dbus::zbus_platform::PlatformProxy;

use crate::{
    core::error::RufError,
    vendor::asus::platform::{enums::RufPlatformProfile, utils::get_platform_proxy},
};

#[derive(Clone)]
pub struct AsusPlatformThrottlePolicyUtils {
    proxy: PlatformProxy<'static>,
}

impl AsusPlatformThrottlePolicyUtils {
    pub async fn new() -> Result<Self, RufError> {
        match get_platform_proxy().await {
            Ok(proxy) => Ok(Self { proxy }),
            Err(e) => Err(e),
        }
    }

    pub async fn is_battery_throttle_policy_enabled(&self) -> Result<bool, RufError> {
        self.proxy
            .change_platform_profile_on_battery()
            .await
            .map_err(RufError::PropertyAccess)
    }

    pub async fn set_battery_throttle_policy_enabled(&self, enabled: bool) -> Result<(), RufError> {
        self.proxy
            .set_change_platform_profile_on_battery(enabled)
            .await
            .map_err(RufError::PropertyAccess)
    }

    pub async fn is_ac_throttle_policy_enabled(&self) -> Result<bool, RufError> {
        self.proxy
            .change_platform_profile_on_ac()
            .await
            .map_err(RufError::PropertyAccess)
    }

    pub async fn set_ac_throttle_policy_enabled(&self, enabled: bool) -> Result<(), RufError> {
        self.proxy
            .set_change_platform_profile_on_ac(enabled)
            .await
            .map_err(RufError::PropertyAccess)
    }

    pub async fn get_battery_throttle_policy(&self) -> Result<RufPlatformProfile, RufError> {
        self.proxy
            .platform_profile_on_battery()
            .await
            .map(RufPlatformProfile::from)
            .map_err(RufError::PropertyAccess)
    }

    pub async fn set_battery_throttle_policy(
        &self,
        profile: RufPlatformProfile,
    ) -> Result<(), RufError> {
        self.proxy
            .set_platform_profile_on_battery(profile.to_platform_profile().await)
            .await
            .map_err(RufError::PropertyAccess)
    }
    pub async fn get_ac_throttle_policy(&self) -> Result<RufPlatformProfile, RufError> {
        self.proxy
            .platform_profile_on_ac()
            .await
            .map(RufPlatformProfile::from)
            .map_err(RufError::PropertyAccess)
    }

    pub async fn set_ac_throttle_policy(
        &self,
        profile: RufPlatformProfile,
    ) -> Result<(), RufError> {
        self.proxy
            .set_platform_profile_on_ac(profile.to_platform_profile().await)
            .await
            .map_err(RufError::PropertyAccess)
    }
}
