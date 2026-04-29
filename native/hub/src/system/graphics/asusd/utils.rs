use rog_platform::asus_armoury::FirmwareAttribute;

use crate::{
    app_logger,
    core::error::RufError,
    system::graphics::types::GpuMode,
    vendor::asus::armoury::utils::AsusArmouryUtils,
};

#[derive(Clone)]
pub struct AsusGpuUtils {
    mux: AsusArmouryUtils,
    dgpu: AsusArmouryUtils,
}

impl AsusGpuUtils {
    pub async fn new() -> Result<Self, RufError> {
        let mux = AsusArmouryUtils::new(FirmwareAttribute::GpuMuxMode.into()).await?;
        let dgpu = AsusArmouryUtils::new(FirmwareAttribute::DgpuDisable.into()).await?;

        Ok(Self { mux, dgpu })
    }

    pub fn mux_proxy(&self) -> &rog_dbus::asus_armoury::AsusArmouryProxy<'static> {
        self.mux.proxy()
    }

    pub fn dgpu_proxy(&self) -> &rog_dbus::asus_armoury::AsusArmouryProxy<'static> {
        self.dgpu.proxy()
    }

    pub async fn set_mode(&self, mode: GpuMode) -> Result<(), RufError> {
        app_logger(format!(
            "[AsusGpuUtils] Requesting mode change to: {:?}",
            mode
        ));
        match mode {
            GpuMode::Integrated => {
                self.dgpu.set_current_value(1).await?;
                tokio::time::sleep(std::time::Duration::from_millis(100)).await;
                self.mux.set_current_value(1).await?;
            }
            GpuMode::Ultimate => {
                self.dgpu.set_current_value(0).await?;
                tokio::time::sleep(std::time::Duration::from_millis(100)).await;
                self.mux.set_current_value(0).await?;
            }
            GpuMode::Hybrid => {
                self.dgpu.set_current_value(0).await?;
                tokio::time::sleep(std::time::Duration::from_millis(100)).await;
                self.mux.set_current_value(1).await?;
            }
            _ => return Err(RufError::Internal("Invalid GPU mode".to_string())),
        }
        app_logger("[AsusGpuUtils] Mode change request sent successfully".to_string());
        Ok(())
    }

    pub async fn get_mode(&self) -> Result<GpuMode, RufError> {
        let mux = self.mux.current_value().await?;
        let dgpu = self.dgpu.current_value().await?;
        app_logger(format!(
            "[AsusGpuUtils] Current Asusd GPU values: mux = {}, dgpu = {}",
            mux, dgpu
        ));
        match (mux, dgpu) {
            (0, 0) => Ok(GpuMode::Ultimate),
            (1, 1) => Ok(GpuMode::Integrated),
            (1, 0) => Ok(GpuMode::Hybrid),
            _ => Err(RufError::Internal(format!(
                "Invalid GPU mode values: mux = {}, dgpu = {}",
                mux, dgpu
            ))),
        }
    }

    pub async fn queued_gpu_value(&self) -> Result<GpuMode, RufError> {
        let mux = self.mux.queued_gpu_value().await?;
        let dgpu = self.dgpu.queued_gpu_value().await?;
        app_logger(format!(
            "[AsusGpuUtils] Queued GPU values: mux = {}, dgpu = {}",
            mux, dgpu
        ));
        match (mux, dgpu) {
            (0, 0) => Ok(GpuMode::Ultimate),
            (1, 1) => Ok(GpuMode::Integrated),
            (1, 0) => Ok(GpuMode::Hybrid),
            (-1, -1) => Ok(GpuMode::Unknown), // no pending changes
            _ => Err(RufError::Internal(format!(
                "Invalid GPU mode values: mux = {}, dgpu = {}",
                mux, dgpu
            ))),
        }
    }
}
