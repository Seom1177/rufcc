use crate::vendor::asus::enums::AsusdInterfacesNames;
use crate::vendor::asus::enums::AsusdInterfacesNames::*;
use std::collections::HashSet;
use std::process::Command;
use std::sync::OnceLock;

static SUPPORTED_FEATURES: OnceLock<HashSet<String>> = OnceLock::new();

/// This function is not used, but it is here for reference.
// pub fn is_feature_supported_sync(feature: &str) -> bool {
//     SUPPORTED_FEATURES
//         .get()
//         .map(|features| features.contains(feature))
//         .unwrap_or(false)
// }

pub fn is_asusd_enabled() -> bool {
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

pub async fn get_asus_features() -> Vec<AsusdInterfacesNames> {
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
    let features_set: HashSet<String> = interfaces.iter().map(|i| i.to_str().to_string()).collect();
    let _ = SUPPORTED_FEATURES.set(features_set);
    interfaces
}
