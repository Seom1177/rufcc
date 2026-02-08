use messages::{
    actor::Actor,
    prelude::{Address, Context},
};
use rinf::RustSignal;
use tokio::spawn;

use crate::{
    core::error::ReportError,
    vendor::asus::platform::epp_policy::{signal::AsusPlatformEppPolicySignal, utils::*},
};

mod enums;
mod signal;
mod utils;

pub struct AsusPlatformEppPolicyActor {}

impl Actor for AsusPlatformEppPolicyActor {}

impl AsusPlatformEppPolicyActor {
    pub async fn new(_addr: Address<Self>) -> Self {
        // initial state
        AsusPlatformEppPolicySignal {
            is_enabled: is_epp_policy_enabled()
                .await
                .report_with_context("is_epp_policy_enabled"),
            performance: get_performance_epp_policy()
                .await
                .report_with_context("get_performance_epp_policy"),
            balanced: get_balanced_epp_policy()
                .await
                .report_with_context("get_balanced_epp_policy"),
            low_power: get_quiet_epp_policy()
                .await
                .report_with_context("get_quiet_epp_policy"),
        }
        .send_signal_to_dart();

        Self {}
    }
}

pub async fn create_asus_platform_epp_policy_actor() {
    let context = Context::<AsusPlatformEppPolicyActor>::new();
    let addr = context.address();
    spawn(context.run(AsusPlatformEppPolicyActor::new(addr).await));
}
