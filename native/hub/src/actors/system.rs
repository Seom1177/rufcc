use messages::prelude::{Actor, Address};
use rinf::RustSignal;

use crate::{core::system, signals::system::SystemInfoSignal};

pub struct SystemInfoActor {}

impl Actor for SystemInfoActor {}

impl SystemInfoActor {
    pub fn new(_self_addr: Address<Self>) -> Self {
        // Initial state
        let board_name = system::get_board_name().unwrap_or("Unknown".to_string());
        let product_family = system::get_product_family().unwrap_or("Unknown".to_string());
        let bios_version = system::get_bios_version().unwrap_or("Unknown".to_string());
        let vendor = system::get_vendor();
        let os_info = system::get_os_info();
        let session_type = system::get_session_type();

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
