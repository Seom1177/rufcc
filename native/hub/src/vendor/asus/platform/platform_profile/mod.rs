mod signal;
mod utils;

use messages::actor::Actor;
use messages::prelude::{Address, Context};
use rinf::RustSignal;
use tokio::spawn;

use crate::core::error::ReportError;
use crate::vendor::asus::platform::platform_profile::signal::AsusPlatformSignal;
use crate::vendor::asus::platform::platform_profile::utils::*;

pub struct AsusPlatformActor {}

impl Actor for AsusPlatformActor {}

impl AsusPlatformActor {
    pub async fn new(_addr: Address<Self>) -> Self {
        // initial state
        AsusPlatformSignal {
            platform_profile: get_platform_profile()
                .await
                .report_with_context("Failed to get platform profile"),
        }
        .send_signal_to_dart();

        Self {}
    }
}

pub async fn create_asus_platform_profile_actor() {
    // Actor platform
    let platform_context = Context::<AsusPlatformActor>::new();
    let platform_addr = platform_context.address();
    spawn(platform_context.run(AsusPlatformActor::new(platform_addr).await));
}
