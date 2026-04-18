use rog_platform::asus_armoury::FirmwareAttribute;

use crate::{
    core::error::{RufError, app_logger},
    system::graphics::types::GpuMode,
    vendor::asus::armoury::utils::AsusArmouryUtils,
};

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

    pub async fn set_mode(&self, mode: GpuMode) -> Result<(), RufError> {
        match mode {
            GpuMode::Integrated => {
                self.mux.set_current_value(1).await?;
                self.dgpu.set_current_value(0).await?;
            }
            GpuMode::Ultimate => {
                self.mux.set_current_value(0).await?;
                self.dgpu.set_current_value(1).await?;
            }
            GpuMode::Hybrid => {
                self.mux.set_current_value(0).await?;
                self.dgpu.set_current_value(0).await?;
            }
            _ => return Err(RufError::Internal("Invalid GPU mode".to_string())),
        }
        Ok(())
    }

    pub async fn get_mode(&self) -> Result<GpuMode, RufError> {
        let mux = self.mux.current_value().await?;
        let dgpu = self.dgpu.current_value().await?;
        match (mux, dgpu) {
            (1, 0) => Ok(GpuMode::Integrated),
            (0, 1) => Ok(GpuMode::Ultimate),
            (0, 0) => Ok(GpuMode::Hybrid),
            _ => Err(RufError::Internal(format!(
                "Invalid GPU mode values {}, {}",
                mux, dgpu
            ))),
        }
    }

    pub async fn queued_gpu_value(&self) -> Result<bool, RufError> {
        let mux = self.mux.queued_gpu_value;
        let dgpu = self.dgpu.queued_gpu_value;
        app_logger(format!(
            "[AsusGpuUtils] Queued GPU values: {}, {}",
            mux, dgpu
        ));
        Ok(true)
    }
}
