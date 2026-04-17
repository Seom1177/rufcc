use rinf::SignalPiece;
use serde::Serialize;

use crate::vendor::asus::enums::AsusdInterfacesNames;
use crate::vendor::asus::enums::AsusdInterfacesNames::*;
use std::process::Command;

#[derive(Serialize, SignalPiece)]
pub struct AsusStatus {
    pub is_asusd_enabled: bool,
    pub interfaces: Vec<AsusdInterfacesNames>,
}

impl AsusStatus {
    pub async fn new() -> Self {
        let is_asusd_enabled = Self::is_asusd_enabled();
        let interfaces = if is_asusd_enabled {
            Self::get_asus_features().await
        } else {
            vec![]
        };
        Self {
            is_asusd_enabled,
            interfaces,
        }
    }

    fn is_asusd_enabled() -> bool {
        if std::env::var("IS_DEV").is_ok() {
            return true;
        }
        // easy way to check asusctl and asusd installed
        Command::new("systemctl")
            .args(["is-active", "asusd"])
            .output()
            .map(|o| String::from_utf8_lossy(&o.stdout).trim() == "active")
            .unwrap_or(false)
    }

    async fn get_asus_features() -> Vec<AsusdInterfacesNames> {
        let mut interfaces = vec![];
        if rog_dbus::has_iface(AnimeMatrix.to_str())
            .await
            .unwrap_or(false)
        {
            interfaces.push(AnimeMatrix);
        }
        if rog_dbus::has_iface(AsusArmoury.to_str())
            .await
            .unwrap_or(false)
        {
            interfaces.push(AsusArmoury);
        }
        if rog_dbus::has_iface(ScsiAura.to_str())
            .await
            .unwrap_or(false)
        {
            interfaces.push(ScsiAura);
        }
        if rog_dbus::has_iface(Aura.to_str()).await.unwrap_or(false) {
            interfaces.push(Aura);
        }
        if rog_dbus::has_iface(Backlight.to_str())
            .await
            .unwrap_or(false)
        {
            interfaces.push(Backlight);
        }
        if rog_dbus::has_iface(FanCurves.to_str())
            .await
            .unwrap_or(false)
        {
            interfaces.push(FanCurves);
        }
        if rog_dbus::has_iface(Platform.to_str())
            .await
            .unwrap_or(false)
        {
            interfaces.push(Platform);
        }
        if rog_dbus::has_iface(Slash.to_str()).await.unwrap_or(false) {
            interfaces.push(Slash);
        }

        interfaces
    }
}
