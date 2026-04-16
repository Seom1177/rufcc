use crate::{
    core::error::RufError,
    vendor::asus::{fan_curves::pieces::CurveDataPiece, platform::enums::RufPlatformProfile},
};
use rog_dbus::zbus_fan_curves::FanCurvesProxy;
use zbus::Connection;

pub async fn get_fan_curves_proxy() -> Result<FanCurvesProxy<'static>, RufError> {
    let connection = Connection::system()
        .await
        .map_err(RufError::DbusConnection)?;

    FanCurvesProxy::new(&connection)
        .await
        .map_err(RufError::ProxyCreation)
}

pub async fn get_fan_curve_data(
    profile: RufPlatformProfile,
) -> Result<Vec<CurveDataPiece>, RufError> {
    let proxy = get_fan_curves_proxy().await?;

    proxy
        .fan_curve_data(profile.to_platform_profile().await)
        .await
        .map(|curve_data| curve_data.into_iter().map(CurveDataPiece::from).collect())
        .map_err(RufError::PropertyAccess)
}

pub async fn set_curves_to_defaults(profile: RufPlatformProfile) -> Result<(), RufError> {
    let proxy = get_fan_curves_proxy().await?;

    proxy
        .set_curves_to_defaults(profile.to_platform_profile().await)
        .await
        .map_err(RufError::PropertyAccess)
}

pub async fn set_fan_curve(
    profile: RufPlatformProfile,
    curve_data: CurveDataPiece,
) -> Result<(), RufError> {
    let proxy = get_fan_curves_proxy().await?;

    proxy
        .set_fan_curve(profile.to_platform_profile().await, curve_data.into())
        .await
        .map_err(RufError::PropertyAccess)
}
