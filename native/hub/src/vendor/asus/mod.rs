mod actors;
mod enums;
mod signals;
mod utils;

// Asus features
mod platform;

use actors::AsusActor;
use messages::prelude::Context;
use tokio::spawn;

use crate::vendor::asus::{
    enums::AsusdInterfacesNames,
    platform::create_asus_platform_actors,
    utils::{get_asus_features, is_asusd_enabled},
};

pub async fn create_asus_actors() {
    // Actor system info
    let system_info_context = Context::new();
    let system_info_addr = system_info_context.address();
    spawn(system_info_context.run(AsusActor::new(system_info_addr).await));

    // spawn asus features actors if its supported
    if !is_asusd_enabled() {
        return;
    }

    let asus_features = get_asus_features().await;

    // platform feature
    if asus_features.contains(&AsusdInterfacesNames::Platform) {
        spawn(create_asus_platform_actors());
    }
}
