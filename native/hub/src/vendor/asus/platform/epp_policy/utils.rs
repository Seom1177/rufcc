use crate::{
    core::error::RufError,
    vendor::asus::platform::{epp_policy::enums::RufCPUEPP, utils::get_platform_proxy},
};

pub async fn is_epp_policy_enabled() -> Result<bool, RufError> {
    let proxy = get_platform_proxy().await?;
    proxy
        .platform_profile_linked_epp()
        .await
        .map_err(RufError::PropertyAccess)
}

pub async fn set_epp_policy_enabled(is_enabled: bool) -> Result<(), RufError> {
    let proxy = get_platform_proxy().await?;
    proxy
        .set_platform_profile_linked_epp(is_enabled)
        .await
        .map_err(RufError::PropertyAccess)
}

pub async fn get_performance_epp_policy() -> Result<RufCPUEPP, RufError> {
    let proxy = get_platform_proxy().await?;
    proxy
        .profile_performance_epp()
        .await
        .map(RufCPUEPP::from)
        .map_err(RufError::PropertyAccess)
}

pub async fn set_performance_epp_policy(performance: RufCPUEPP) -> Result<(), RufError> {
    let proxy = get_platform_proxy().await?;
    proxy
        .set_profile_performance_epp(performance.into())
        .await
        .map_err(RufError::PropertyAccess)
}

pub async fn get_balanced_epp_policy() -> Result<RufCPUEPP, RufError> {
    let proxy = get_platform_proxy().await?;
    proxy
        .profile_balanced_epp()
        .await
        .map(RufCPUEPP::from)
        .map_err(RufError::PropertyAccess)
}

pub async fn set_balanced_epp_policy(balanced: RufCPUEPP) -> Result<(), RufError> {
    let proxy = get_platform_proxy().await?;
    proxy
        .set_profile_balanced_epp(balanced.into())
        .await
        .map_err(RufError::PropertyAccess)
}

pub async fn get_lower_epp_policy() -> Result<RufCPUEPP, RufError> {
    let proxy = get_platform_proxy().await?;
    proxy
        .profile_quiet_epp()
        .await
        .map(RufCPUEPP::from)
        .map_err(RufError::PropertyAccess)
}

pub async fn set_quiet_epp_policy(quiet: RufCPUEPP) -> Result<(), RufError> {
    let proxy = get_platform_proxy().await?;
    proxy
        .set_profile_quiet_epp(quiet.into())
        .await
        .map_err(RufError::PropertyAccess)
}
