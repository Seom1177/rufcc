use crate::core::error::RufError;
use crate::vendor::asus::platform::utils::get_platform_proxy;

pub async fn get_charge_limit() -> Result<u8, RufError> {
    let proxy = get_platform_proxy().await?;

    proxy
        .charge_control_end_threshold()
        .await
        .map_err(RufError::PropertyAccess)
}

pub async fn set_charge_limit(limit: u8) -> Result<(), RufError> {
    let proxy = get_platform_proxy().await?;

    proxy
        .set_charge_control_end_threshold(limit)
        .await
        .map_err(RufError::PropertyAccess)
}
