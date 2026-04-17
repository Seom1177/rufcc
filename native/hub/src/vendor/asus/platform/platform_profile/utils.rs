use rog_dbus::zbus_platform::PlatformProxy;

use crate::{
    core::error::RufError,
    vendor::asus::platform::{enums::RufPlatformProfile, utils::get_platform_proxy},
};

#[derive(Clone)]
pub struct AsusPlatformProfileUtils {
    proxy: PlatformProxy<'static>,
}

impl AsusPlatformProfileUtils {
    pub async fn new() -> Result<Self, RufError> {
        match get_platform_proxy().await {
            Ok(proxy) => Ok(Self { proxy }),
            Err(e) => Err(e),
        }
    }

    pub async fn get_platform_profile(&self) -> Result<RufPlatformProfile, RufError> {
        self.proxy
            .platform_profile()
            .await
            .map(RufPlatformProfile::from)
            .map_err(RufError::PropertyAccess)
    }

    pub async fn set_platform_profile(
        &self,
        platform_profile: RufPlatformProfile,
    ) -> Result<(), RufError> {
        self.proxy
            .set_platform_profile(platform_profile.to_platform_profile().await)
            .await
            .map_err(RufError::PropertyAccess)
    }
}
