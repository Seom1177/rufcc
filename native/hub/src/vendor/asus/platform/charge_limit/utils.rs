use rog_dbus::zbus_platform::PlatformProxy;

use crate::core::error::RufError;
use crate::vendor::asus::platform::utils::get_platform_proxy;

#[derive(Clone)]
pub struct AsusChargeLimitUtils {
    proxy: PlatformProxy<'static>,
}

impl AsusChargeLimitUtils {
    pub async fn new() -> Result<Self, RufError> {
        match get_platform_proxy().await {
            Ok(proxy) => Ok(Self { proxy }),
            Err(e) => Err(e),
        }
    }

    pub async fn get_charge_limit(&self) -> Result<u8, RufError> {
        self.proxy
            .charge_control_end_threshold()
            .await
            .map_err(RufError::PropertyAccess)
    }

    pub async fn set_charge_limit(&self, limit: u8) -> Result<(), RufError> {
        self.proxy
            .set_charge_control_end_threshold(limit)
            .await
            .map_err(RufError::PropertyAccess)
    }
}
