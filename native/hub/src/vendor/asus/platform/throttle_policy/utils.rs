use crate::{
    core::error::RufError,
    vendor::asus::platform::{enums::RufPlatformProfile, utils::get_platform_proxy},
};

pub async fn is_battery_throttle_policy_enabled() -> Result<bool, RufError> {
    let proxy = get_platform_proxy().await?;
    proxy
        .change_platform_profile_on_battery()
        .await
        .map_err(RufError::PropertyAccess)
}

pub async fn set_battery_throttle_policy_enabled(enabled: bool) -> Result<(), RufError> {
    let proxy = get_platform_proxy().await?;
    proxy
        .set_change_platform_profile_on_battery(enabled)
        .await
        .map_err(RufError::PropertyAccess)
}

pub async fn is_ac_throttle_policy_enabled() -> Result<bool, RufError> {
    let proxy = get_platform_proxy().await?;
    proxy
        .change_platform_profile_on_ac()
        .await
        .map_err(RufError::PropertyAccess)
}

pub async fn set_ac_throttle_policy_enabled(enabled: bool) -> Result<(), RufError> {
    let proxy = get_platform_proxy().await?;
    proxy
        .set_change_platform_profile_on_ac(enabled)
        .await
        .map_err(RufError::PropertyAccess)
}

pub async fn get_battery_throttle_policy() -> Result<RufPlatformProfile, RufError> {
    let proxy = get_platform_proxy().await?;
    proxy
        .platform_profile_on_battery()
        .await
        .map(RufPlatformProfile::from)
        .map_err(RufError::PropertyAccess)
}

pub async fn set_battery_throttle_policy(profile: RufPlatformProfile) -> Result<(), RufError> {
    let proxy = get_platform_proxy().await?;
    proxy
        .set_platform_profile_on_battery(profile.to_platform_profile().await)
        .await
        .map_err(RufError::PropertyAccess)
}
pub async fn get_ac_throttle_policy() -> Result<RufPlatformProfile, RufError> {
    let proxy = get_platform_proxy().await?;
    proxy
        .platform_profile_on_ac()
        .await
        .map(RufPlatformProfile::from)
        .map_err(RufError::PropertyAccess)
}

pub async fn set_ac_throttle_policy(profile: RufPlatformProfile) -> Result<(), RufError> {
    let proxy = get_platform_proxy().await?;
    proxy
        .set_platform_profile_on_ac(profile.to_platform_profile().await)
        .await
        .map_err(RufError::PropertyAccess)
}
