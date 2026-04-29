use super::dbus::DaemonClient;
use crate::core::error::RufError;
use crate::system::graphics::cardwire::signal::CardwireGraphicsPiece;
use crate::system::graphics::types::GpuMode;
use std::process::Command;

pub fn is_cardwired_enabled() -> bool {
    if std::env::var("IS_DEV").is_ok() {
        return true;
    }
    // easy way to check asusctl and asusd installed
    Command::new("systemctl")
        .args(["is-active", "cardwired"])
        .output()
        .map(|o| String::from_utf8_lossy(&o.stdout).trim() == "active")
        .unwrap_or(false)
}

#[derive(Clone)]
pub struct CardwireUtils {
    client: DaemonClient,
}

impl CardwireUtils {
    pub async fn new() -> Result<Self, RufError> {
        let client = DaemonClient::connect()
            .await
            .map_err(RufError::DbusConnection)?;
        Ok(Self { client })
    }

    pub async fn get_mode(&self) -> Result<GpuMode, RufError> {
        let mode_str = self
            .client
            .get_mode()
            .await
            .map_err(RufError::PropertyAccess)?;
        match mode_str.as_str() {
            "Integrated" => Ok(GpuMode::Integrated),
            "Hybrid" => Ok(GpuMode::Hybrid),
            "Discrete" | "Ultimate" => Ok(GpuMode::Ultimate),
            _ => Ok(GpuMode::Unknown),
        }
    }

    pub async fn set_mode(&self, mode: GpuMode) -> Result<(), RufError> {
        let mode_str = match mode {
            GpuMode::Integrated => "integrated",
            GpuMode::Hybrid => "hybrid",
            GpuMode::Manual => "manual",
            _ => {
                return Err(RufError::Internal(
                    "Unsupported mode for Cardwire".to_string(),
                ));
            }
        };
        self.client
            .set_mode(mode_str)
            .await
            .map_err(RufError::DbusError)
    }

    pub async fn block_gpu(&self, id: u32, block: bool) -> Result<(), RufError> {
        self.client
            .set_gpu_block(id, block)
            .await
            .map_err(RufError::DbusError)
    }

    pub async fn list_gpus(&self) -> Result<Vec<CardwireGraphicsPiece>, RufError> {
        let gpus = self
            .client
            .list_gpus()
            .await
            .map_err(RufError::PropertyAccess)?;
        Ok(gpus
            .into_iter()
            .map(
                |(id, name, pci, render, default, blocked)| CardwireGraphicsPiece {
                    id,
                    name,
                    pci,
                    render,
                    default,
                    blocked,
                },
            )
            .collect())
    }
}
