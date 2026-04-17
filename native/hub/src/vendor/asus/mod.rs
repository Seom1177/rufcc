mod enums;
pub mod status;

// Asus features
pub mod armoury;
mod fan_curves;
pub mod platform;

use tokio::spawn;

use crate::{
    core::error::app_logger,
    vendor::asus::{
        enums::AsusdInterfacesNames, fan_curves::create_asus_fan_curves_actors,
        platform::create_asus_platform_actors,
    },
};

// use rinf::RustSignal;

pub async fn create_asus_signal() {
    // Asus system info
    let asus_status = status::AsusStatus::new().await;

    // spawn asus features actors if its supported
    if !asus_status.is_asusd_enabled {
        app_logger("[Asusd] is not enabled :(".to_string());
        return;
    }
    app_logger("[Asusd] Is enabled".to_string());

    // platform feature
    if asus_status
        .interfaces
        .contains(&AsusdInterfacesNames::Platform)
    {
        app_logger("[Asusd] Interface platform detected".to_string());
        spawn(create_asus_platform_actors());
    } else {
        app_logger("[Asusd] Interface platform not detected".to_string());
    }

    // fan curves feature
    if asus_status
        .interfaces
        .contains(&AsusdInterfacesNames::FanCurves)
    {
        app_logger("[Asusd] Interface Fancurves detected".to_string());
        spawn(create_asus_fan_curves_actors());
    } else {
        app_logger("[Asusd] Interface Fancurves not detected".to_string());
    }
}
