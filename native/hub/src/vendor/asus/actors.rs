use messages::prelude::*;
use rinf::RustSignal;

use super::signals::AsusStatusSignal;
use super::utils;
pub struct AsusActor {}

impl Actor for AsusActor {}

impl AsusActor {
    pub async fn new(_addr: Address<Self>) -> Self {
        let is_asusd_enabled = utils::is_asusd_enabled();

        let interfaces = utils::get_asus_features().await;

        AsusStatusSignal {
            is_asusd_enabled,
            interfaces,
        }
        .send_signal_to_dart();

        AsusActor {}
    }
}
