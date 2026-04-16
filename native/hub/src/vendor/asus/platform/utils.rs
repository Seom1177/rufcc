use crate::core::error::RufError;
use rog_dbus::zbus_platform::PlatformProxy;
use rog_platform::platform::{PlatformProfile, Properties};
use zbus::Connection;

pub async fn get_platform_proxy() -> Result<PlatformProxy<'static>, RufError> {
    let connection = Connection::system()
        .await
        .map_err(RufError::DbusConnection)?;

    PlatformProxy::new(&connection)
        .await
        .map_err(RufError::ProxyCreation)
}

pub async fn get_supported_properties() -> Result<Vec<Properties>, RufError> {
    let proxy = get_platform_proxy().await?;
    proxy
        .supported_properties()
        .await
        .map_err(RufError::DbusError)
}

pub async fn platform_profile_choices() -> Result<Vec<PlatformProfile>, RufError> {
    let proxy = get_platform_proxy().await?;
    proxy
        .platform_profile_choices()
        .await
        .map_err(RufError::DbusError)
}
