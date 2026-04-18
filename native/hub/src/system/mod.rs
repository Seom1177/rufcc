mod signals;

// System tray support
mod systray;

// Graphics
pub mod graphics;

use messages::prelude::Context;
use tokio::spawn;

use crate::{
    system::{signals::SystemInfoSignal, systray::create_systray_actors},
    vendor::asus::status::AsusStatus,
};

use messages::prelude::{Actor, Address};
use rinf::RustSignal;

use crate::core::utils;

pub struct SystemInfoActor {}

impl Actor for SystemInfoActor {}

impl SystemInfoActor {
    pub async fn new(_self_addr: Address<Self>) -> Self {
        let vendor = utils::get_vendor();
        let os_info = utils::get_os_info();
        let backend_status = signals::BackendStatus {
            is_cardwired_enabled: graphics::cardwire::utils::is_cardwired_enabled(),
            asus_status: AsusStatus::new().await,
        };

        // Send initial state to Dart immediately
        SystemInfoSignal {
            vendor,
            os_info,
            backend_status,
            gpus: Vec::new(), // TODO: find gpus
        }
        .send_signal_to_dart();

        SystemInfoActor {}
    }
}

pub async fn create_system_actors() {
    // Actor system info
    let system_info_context = Context::new();
    let system_info_addr = system_info_context.address();
    spawn(system_info_context.run(SystemInfoActor::new(system_info_addr).await));

    // Create systray actor
    spawn(create_systray_actors());

    // Create graphics actor
    spawn(graphics::create_graphics_actor());
}
