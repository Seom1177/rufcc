use messages::prelude::*;
use rinf::RustSignal;
// use rinf::debug_print;
use rog_dbus;
use std::process::Command;

use crate::vendor::asus::enums::AsusdInterfacesNames;

use super::enums::AsusdInterfacesNames::*;
use super::signals::AsusStatusSignal;
pub struct AsusActor {}

impl Actor for AsusActor {}

impl AsusActor {
    pub async fn new(_addr: Address<Self>) -> Self {
        let is_asusd_enabled = is_asusd_enabled();

        let interfaces = get_asus_features().await;

        AsusStatusSignal {
            is_asusd_enabled,
            interfaces,
        }
        .send_signal_to_dart();

        AsusActor {}
    }
}

fn is_asusd_enabled() -> bool {
    // easy way to check asusctl and asusd installed
    Command::new("systemctl")
        .args(["is-active", "asusd"])
        .output()
        .map(|o| String::from_utf8_lossy(&o.stdout).trim() == "active")
        .unwrap_or(false)
}
async fn get_asus_features() -> Vec<AsusdInterfacesNames> {
    let mut interfaces = vec![];
    if is_asusd_enabled() {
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
    }
    interfaces
}
