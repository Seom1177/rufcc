mod enums;
mod signals;
mod utils;

// Asus features
mod fan_curves;
pub mod platform;

use messages::prelude::Context;
use tokio::spawn;

use crate::{
    core::error::app_logger,
    vendor::asus::{
        enums::AsusdInterfacesNames,
        fan_curves::create_asus_fan_curves_actors,
        platform::create_asus_platform_actors,
        signals::AsusStatusSignal,
        utils::{get_asus_features, is_asusd_enabled},
    },
};

use messages::prelude::*;
use rinf::RustSignal;
pub struct AsusActor {}

impl Actor for AsusActor {}

impl AsusActor {
    pub async fn new(_addr: Address<Self>) -> Self {
        let is_asusd_enabled = utils::is_asusd_enabled();
        let interfaces = utils::get_asus_features().await;

        // Send initial state immediately, because this values won't change
        AsusStatusSignal {
            is_asusd_enabled,
            interfaces,
        }
        .send_signal_to_dart();

        AsusActor {}
    }
}

pub async fn create_asus_actors() {
    // Actor system info
    let system_info_context = Context::new();
    let system_info_addr = system_info_context.address();
    spawn(system_info_context.run(AsusActor::new(system_info_addr).await));

    // spawn asus features actors if its supported
    if !is_asusd_enabled() {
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
