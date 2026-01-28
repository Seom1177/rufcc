use messages::prelude::{Actor, Address};
use rinf::RustSignal;

use crate::core::helper;

use super::signals::SystemInfoSignal;

pub struct SystemInfoActor {}

impl Actor for SystemInfoActor {}

impl SystemInfoActor {
    pub fn new(_self_addr: Address<Self>) -> Self {
        // Initial state
        let board_name = helper::get_board_name().unwrap_or("Unknown".to_string());
        let product_family = helper::get_product_family().unwrap_or("Unknown".to_string());
        let bios_version = helper::get_bios_version().unwrap_or("Unknown".to_string());
        let vendor = helper::get_vendor();
        let os_info = helper::get_os_info();
        let session_type = helper::get_session_type();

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
