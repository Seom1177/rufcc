use messages::prelude::*;
use rinf::RustSignal;
use std::{path::Path, process::Command};

use super::signals::{AsusFeaturesSignal, AsusStatusSignal};

pub struct AsusActor {}

impl Actor for AsusActor {}

impl AsusActor {
    pub fn new(_addr: Address<Self>) -> Self {
        let is_installed = is_asusd_enabled();
        let has_armoury_driver = has_armoury_driver();

        AsusStatusSignal {
            is_installed,
            has_armoury_driver,
        }
        .send_signal_to_dart();

        let anime_matrix = support_anime_matrix();

        AsusFeaturesSignal {
            anime_matrix,
            armoury: has_armoury_driver,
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

fn support_anime_matrix() -> bool {
    // TODO: check if anime matrix is supported with rog_dbus
    true
}

fn has_armoury_driver() -> bool {
    // this route should exist on linux 6.19 and later or cachyos kernel
    Path::new("/sys/class/firmware-attributes/asus-armoury").exists()
}
