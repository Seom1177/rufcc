use crate::{
    core::error::RufError,
    vendor::asus::platform::{enums::RufPlatformProfile, utils::get_platform_proxy},
};

pub async fn get_platform_profile() -> Result<RufPlatformProfile, RufError> {
    let proxy = get_platform_proxy().await?;

    proxy
        .platform_profile()
        .await
        .map(RufPlatformProfile::from)
        .map_err(RufError::PropertyAccess)
}

pub async fn set_platform_profile(platform_profile: RufPlatformProfile) -> Result<(), RufError> {
    let proxy = get_platform_proxy().await?;

    proxy
        .set_platform_profile(platform_profile.to_platform_profile().await)
        .await
        .map_err(RufError::PropertyAccess)
}
