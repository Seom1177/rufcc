use rog_dbus::asus_armoury::AsusArmouryProxy;
use rog_platform::asus_armoury::FirmwareAttribute;
use zbus::Connection;
use zbus::zvariant::ObjectPath;

use crate::core::error::RufError;

pub struct AsusArmouryUtils {
    proxy: AsusArmouryProxy<'static>,
    pub name: FirmwareAttribute,
    pub available_attrs: Vec<String>,
    // pub current_value: i32,
    pub default_value: i32,
    pub max_value: i32,
    pub min_value: i32,
    pub possible_values: Vec<i32>,
    pub scalar_increment: i32,
    /// only gpu
    pub queued_gpu_value: i32,
}

impl AsusArmouryUtils {
    pub async fn new(attr: &str) -> Result<Self, RufError> {
        let connection = Connection::system()
            .await
            .map_err(RufError::DbusConnection)?;

        let path = format!("/xyz/ljones/asus_armoury/{}", attr);
        let object_path = ObjectPath::try_from(path)
            .map_err(|e| RufError::ProxyCreation(zbus::Error::Variant(e.into())))?;

        let proxy = AsusArmouryProxy::builder(&connection)
            .path(object_path)
            .map_err(RufError::ProxyCreation)?
            .build()
            .await
            .map_err(RufError::ProxyCreation);

        match proxy {
            Ok(proxy) => {
                // just pray that this doesn't fail
                let available_attrs = proxy
                    .available_attrs()
                    .await
                    .map_err(RufError::PropertyAccess)?;

                let default_value = proxy
                    .default_value()
                    .await
                    .map_err(RufError::PropertyAccess)?;

                let max_value = proxy.max_value().await.map_err(RufError::PropertyAccess)?;

                let min_value = proxy.min_value().await.map_err(RufError::PropertyAccess)?;

                let possible_values = proxy
                    .possible_values()
                    .await
                    .map_err(RufError::PropertyAccess)?;

                let scalar_increment = proxy
                    .scalar_increment()
                    .await
                    .map_err(RufError::PropertyAccess)?;

                let queued_gpu_value = proxy
                    .queued_gpu_value()
                    .await
                    .map_err(RufError::PropertyAccess)?;

                let name = proxy.name().await.map_err(RufError::PropertyAccess)?;

                Ok(Self {
                    proxy: proxy.clone(),
                    available_attrs,
                    default_value,
                    max_value,
                    min_value,
                    possible_values,
                    scalar_increment,
                    queued_gpu_value,
                    name,
                })
            }
            Err(e) => Err(e),
        }
    }

    /// CurrentValue property
    pub async fn current_value(&self) -> Result<i32, RufError> {
        self.proxy
            .current_value()
            .await
            .map_err(RufError::PropertyAccess)
    }

    pub async fn set_current_value(&self, value: i32) -> Result<(), RufError> {
        self.proxy
            .set_current_value(value)
            .await
            .map_err(RufError::PropertyAccess)
    }

    pub async fn restore_default(&self) -> Result<(), RufError> {
        self.proxy
            .restore_default()
            .await
            .map_err(RufError::PropertyAccess)
    }

    // pub async fn available_attrs(&self) -> Result<Vec<String>, RufError> {
    //     self.proxy
    //         .available_attrs()
    //         .await
    //         .map_err(RufError::PropertyAccess)
    // }

    // DefaultValue property
    // pub async fn default_value(&self) -> Result<i32, RufError> {
    //     self.proxy
    //         .default_value()
    //         .await
    //         .map_err(RufError::PropertyAccess)
    // }

    // MaxValue property. Maximum allowed current_value. Returns `-1` if unused
    // or not set.
    // pub async fn max_value(&self) -> Result<i32, RufError> {
    //     self.proxy
    //         .max_value()
    //         .await
    //         .map_err(RufError::PropertyAccess)
    // }

    // MinValue property. Minimum allowed current_value. Returns `-1` if unused
    // or not set.
    // pub async fn min_value(&self) -> Result<i32, RufError> {
    //     self.proxy
    //         .min_value()
    //         .await
    //         .map_err(RufError::PropertyAccess)
    // }

    // PossibleValues property. Return the allowed values for `current_value`
    // if used or set, otherwise the array is empty.
    // pub async fn possible_values(&self) -> Result<Vec<i32>, RufError> {
    //     self.proxy
    //         .possible_values()
    //         .await
    //         .map_err(RufError::PropertyAccess)
    // }

    // Name property. Return the name of the attribute.
    // pub async fn name(&self) -> Result<FirmwareAttribute, RufError> {
    //     self.proxy.name().await.map_err(RufError::PropertyAccess)
    // }

    // ScalarIncrement property. The increment steps that `current_value` may
    // take. Returns `-1` if not used or set.
    // pub async fn scalar_increment(&self) -> Result<i32, RufError> {
    //     self.proxy
    //         .scalar_increment()
    //         .await
    //         .map_err(RufError::PropertyAccess)
    // }

    // QueuedGpuValue property. Returns queued deferred GPU value, or `-1` when no queued value exists.
    // pub async fn queued_gpu_value(&self) -> Result<i32, RufError> {
    //     self.proxy
    //         .queued_gpu_value()
    //         .await
    //         .map_err(RufError::PropertyAccess)
    // }

    // Applies queued deferred GPU value, if any, and returns whether a value
    // pub async fn apply_queued_gpu_value(&self) -> Result<bool, RufError> {
    //     self.proxy
    //         .apply_queued_gpu_value()
    //         .await
    //         .map_err(RufError::PropertyAccess)
    // }
}
