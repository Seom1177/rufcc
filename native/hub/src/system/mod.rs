mod signals;

// System tray support
mod systray;

use messages::prelude::Context;
use tokio::spawn;

use crate::system::{signals::SystemInfoSignal, systray::create_systray_actors};

use messages::prelude::{Actor, Address};
use rinf::RustSignal;

use crate::core::utils;

pub struct SystemInfoActor {}

impl Actor for SystemInfoActor {}

impl SystemInfoActor {
    pub fn new(_self_addr: Address<Self>) -> Self {
        // Initial state
        let board_name = utils::get_board_name().unwrap_or("Unknown".to_string());
        let product_family = utils::get_product_family().unwrap_or("Unknown".to_string());
        let bios_version = utils::get_bios_version().unwrap_or("Unknown".to_string());
        let vendor = utils::get_vendor();
        let os_info = utils::get_os_info();
        let session_type = utils::get_session_type();

        // Send initial state to Dart immediately
        // Note: This might be sent before Dart is ready to listen if not careful,
        // but Rinf usually handles the initial state well via latestRustSignal.
        SystemInfoSignal {
            board_name,
            product_family,
            bios_version,
            vendor,
            os_info,
            session_type,
        }
        .send_signal_to_dart();

        SystemInfoActor {}
    }
}

pub async fn create_system_actors() {
    // Actor system info
    let system_info_context = Context::new();
    let system_info_addr = system_info_context.address();
    spawn(system_info_context.run(SystemInfoActor::new(system_info_addr)));

    // Create systray actor
    spawn(create_systray_actors());
}
