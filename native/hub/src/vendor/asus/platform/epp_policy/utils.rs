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

pub async fn get_performance_epp_policy() -> Result<RufCPUEPP, RufError> {
    let proxy = get_platform_proxy().await?;
    proxy
        .profile_performance_epp()
        .await
        .map(RufCPUEPP::from)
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

pub async fn get_quiet_epp_policy() -> Result<RufCPUEPP, RufError> {
    let proxy = get_platform_proxy().await?;
    proxy
        .profile_quiet_epp()
        .await
        .map(RufCPUEPP::from)
        .map_err(RufError::PropertyAccess)
}
