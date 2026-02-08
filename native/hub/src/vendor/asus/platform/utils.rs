use crate::core::error::RufError;
use rog_dbus::zbus_platform::PlatformProxy;
use zbus::Connection;

pub async fn get_platform_proxy() -> Result<PlatformProxy<'static>, RufError> {
    let connection = Connection::system()
        .await
        .map_err(RufError::DbusConnection)?;

    PlatformProxy::new(&connection)
        .await
        .map_err(RufError::ProxyCreation)
}

// TODO: get supported properties fn supported_properties(&self) -> zbus::Result<Vec<Properties>>;
