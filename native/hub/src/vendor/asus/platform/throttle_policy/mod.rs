mod signal;
mod utils;

use messages::actor::Actor;

use messages::prelude::{Address, Context};
use rinf::RustSignal;
use tokio::spawn;

use crate::core::error::ReportError;
use crate::vendor::asus::platform::throttle_policy::signal::AsusPlatformThrottlePolicySignal;
use crate::vendor::asus::platform::throttle_policy::utils::*;

pub struct AsusPlatformThrottlePolicyActor {}

impl Actor for AsusPlatformThrottlePolicyActor {}

impl AsusPlatformThrottlePolicyActor {
    pub async fn new(_addr: Address<Self>) -> Self {
        // initial state
        AsusPlatformThrottlePolicySignal {
            is_battery_enabled: is_battery_throttle_policy_enabled()
                .await
                .report_with_context("is_battery_throttle_policy_enabled"),
            battery_profile: get_battery_throttle_policy()
                .await
                .report_with_context("get_battery_throttle_policy"),
            is_ac_enabled: is_ac_throttle_policy_enabled()
                .await
                .report_with_context("is_ac_throttle_policy_enabled"),
            ac_profile: get_ac_throttle_policy()
                .await
                .report_with_context("get_ac_throttle_policy"),
        }
        .send_signal_to_dart();

        Self {}
    }
}

pub async fn create_asus_platform_throttle_policy_actor() {
    let context = Context::<AsusPlatformThrottlePolicyActor>::new();
    let addr = context.address();
    spawn(context.run(AsusPlatformThrottlePolicyActor::new(addr).await));
}
