mod enums;
mod signals;
mod utils;

// Asus features
pub mod armoury;
mod fan_curves;
pub mod platform;

use tokio::spawn;

use crate::{
    core::error::app_logger,
    vendor::asus::{
        enums::AsusdInterfacesNames, fan_curves::create_asus_fan_curves_actors,
        platform::create_asus_platform_actors, signals::AsusStatusSignal, utils::get_asus_features,
    },
};

use rinf::RustSignal;

pub async fn create_asus_signal() {
    // Asus system info
    let is_asusd_enabled = utils::is_asusd_enabled();
    let interfaces = utils::get_asus_features().await;

    // Send initial state immediately, because this values won't change
    AsusStatusSignal {
        is_asusd_enabled: is_asusd_enabled.clone(),
        interfaces,
    }
    .send_signal_to_dart();

    // spawn asus features actors if its supported
    if !is_asusd_enabled {
        app_logger("[Asusd] is not enabled :(".to_string());
        return;
    }
    app_logger("[Asusd] Is enabled".to_string());

    let asus_features = get_asus_features().await;

    // platform feature
    if asus_features.contains(&AsusdInterfacesNames::Platform) {
        app_logger("[Asusd] Interface platform detected".to_string());
        spawn(create_asus_platform_actors());
    } else {
        app_logger("[Asusd] Interface platform not detected".to_string());
    }

    // fan curves feature
    if asus_features.contains(&AsusdInterfacesNames::FanCurves) {
        app_logger("[Asusd] Interface Fancurves detected".to_string());
        spawn(create_asus_fan_curves_actors());
    } else {
        app_logger("[Asusd] Interface Fancurves not detected".to_string());
    }
}
