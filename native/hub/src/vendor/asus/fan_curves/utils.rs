use crate::{
    core::error::RufError,
    vendor::asus::{fan_curves::pieces::CurveDataPiece, platform::enums::RufPlatformProfile},
};
use rog_dbus::zbus_fan_curves::FanCurvesProxy;
use zbus::Connection;

#[derive(Clone)]
pub struct AsusFanCurvesUtils {
    proxy: FanCurvesProxy<'static>,
}

impl AsusFanCurvesUtils {
    pub async fn new() -> Result<Self, RufError> {
        let connection = Connection::system()
            .await
            .map_err(RufError::DbusConnection)?;

        let proxy = FanCurvesProxy::new(&connection)
            .await
            .map_err(RufError::ProxyCreation);

        match proxy {
            Ok(proxy) => Ok(Self { proxy }),
            Err(e) => Err(e),
        }
    }

    pub async fn get_fan_curve_data(
        &self,
        profile: RufPlatformProfile,
    ) -> Result<Vec<CurveDataPiece>, RufError> {
        self.proxy
            .fan_curve_data(profile.to_platform_profile().await)
            .await
            .map(|curve_data| curve_data.into_iter().map(CurveDataPiece::from).collect())
            .map_err(RufError::PropertyAccess)
    }

    pub async fn set_curves_to_defaults(
        &self,
        profile: RufPlatformProfile,
    ) -> Result<(), RufError> {
        self.proxy
            .set_curves_to_defaults(profile.to_platform_profile().await)
            .await
            .map_err(RufError::PropertyAccess)
    }

    pub async fn set_fan_curve(
        &self,
        profile: RufPlatformProfile,
        curve_data: CurveDataPiece,
    ) -> Result<(), RufError> {
        self.proxy
            .set_fan_curve(profile.to_platform_profile().await, curve_data.into())
            .await
            .map_err(RufError::PropertyAccess)
    }
}
