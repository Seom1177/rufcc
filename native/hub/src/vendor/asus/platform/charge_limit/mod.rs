use messages::{
    actor::Actor,
    prelude::{Address, Context},
};
use rinf::RustSignal;
use tokio::spawn;

use crate::{
    core::error::ReportError,
    vendor::asus::platform::charge_limit::{signal::AsusPlatformChargeLimitSignal, utils::*},
};

mod signal;
mod utils;

pub struct AsusPlatformChargeLimitActor {}

impl Actor for AsusPlatformChargeLimitActor {}

impl AsusPlatformChargeLimitActor {
    pub async fn new(_addr: Address<Self>) -> Self {
        let charge_limit = get_charge_limit()
            .await
            .report_with_context("Failed to get charge limit");

        AsusPlatformChargeLimitSignal {
            current_charge_limit: charge_limit,
        }
        .send_signal_to_dart();

        Self {}
    }
}

pub async fn create_asus_platform_charge_limit_actor() {
    let platform_context = Context::<AsusPlatformChargeLimitActor>::new();
    let platform_addr = platform_context.address();
    spawn(platform_context.run(AsusPlatformChargeLimitActor::new(platform_addr).await));
}
