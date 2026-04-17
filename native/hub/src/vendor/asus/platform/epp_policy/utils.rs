use rog_dbus::zbus_platform::PlatformProxy;

use crate::{
    core::error::RufError,
    vendor::asus::platform::{epp_policy::enums::RufCPUEPP, utils::get_platform_proxy},
};

#[derive(Clone)]
pub struct AsusPlatformEppPolicyUtils {
    proxy: PlatformProxy<'static>,
}

impl AsusPlatformEppPolicyUtils {
    pub async fn new() -> Result<Self, RufError> {
        match get_platform_proxy().await {
            Ok(proxy) => Ok(Self { proxy }),
            Err(e) => Err(e),
        }
    }

    pub async fn is_epp_policy_enabled(&self) -> Result<bool, RufError> {
        self.proxy
            .platform_profile_linked_epp()
            .await
            .map_err(RufError::PropertyAccess)
    }

    pub async fn set_epp_policy_enabled(&self, is_enabled: bool) -> Result<(), RufError> {
        self.proxy
            .set_platform_profile_linked_epp(is_enabled)
            .await
            .map_err(RufError::PropertyAccess)
    }

    pub async fn get_performance_epp_policy(&self) -> Result<RufCPUEPP, RufError> {
        self.proxy
            .profile_performance_epp()
            .await
            .map(RufCPUEPP::from)
            .map_err(RufError::PropertyAccess)
    }

    pub async fn set_performance_epp_policy(&self, performance: RufCPUEPP) -> Result<(), RufError> {
        self.proxy
            .set_profile_performance_epp(performance.into())
            .await
            .map_err(RufError::PropertyAccess)
    }

    pub async fn get_balanced_epp_policy(&self) -> Result<RufCPUEPP, RufError> {
        self.proxy
            .profile_balanced_epp()
            .await
            .map(RufCPUEPP::from)
            .map_err(RufError::PropertyAccess)
    }

    pub async fn set_balanced_epp_policy(&self, balanced: RufCPUEPP) -> Result<(), RufError> {
        self.proxy
            .set_profile_balanced_epp(balanced.into())
            .await
            .map_err(RufError::PropertyAccess)
    }

    pub async fn get_lower_epp_policy(&self) -> Result<RufCPUEPP, RufError> {
        self.proxy
            .profile_quiet_epp()
            .await
            .map(RufCPUEPP::from)
            .map_err(RufError::PropertyAccess)
    }

    pub async fn set_quiet_epp_policy(&self, quiet: RufCPUEPP) -> Result<(), RufError> {
        self.proxy
            .set_profile_quiet_epp(quiet.into())
            .await
            .map_err(RufError::PropertyAccess)
    }
}
