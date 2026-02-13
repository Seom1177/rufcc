use async_trait::async_trait;
use messages::{
    actor::Actor,
    prelude::{Address, Context, Notifiable},
};
use rinf::{DartSignal, RustSignal};
use tokio::{spawn, task::JoinSet};

use crate::{
    core::error::ReportError,
    vendor::asus::platform::epp_policy::{
        enums::RufCPUEPP,
        signal::{
            AsusPlatformEppPolicySignal, GetAsusPlatformEppPolicySignal,
            SetBalancedAsusPlatformEppPolicySignal, SetEnableAsusPlatformEppPolicySignal,
            SetLowPowerAsusPlatformEppPolicySignal, SetPerformanceAsusPlatformEppPolicySignal,
        },
        utils::*,
    },
};

mod enums;
mod signal;
mod utils;

pub struct AsusPlatformEppPolicyActor {
    is_enabled: Option<bool>,
    performance: Option<RufCPUEPP>,
    balanced: Option<RufCPUEPP>,
    low_power: Option<RufCPUEPP>,
    _owned_tasks: JoinSet<()>,
}

impl Actor for AsusPlatformEppPolicyActor {}

impl AsusPlatformEppPolicyActor {
    pub async fn new(_addr: Address<Self>) -> Self {
        // initial
        let mut _owned_tasks = JoinSet::new();
        _owned_tasks.spawn(Self::listen_to_dart(_addr));

        Self {
            is_enabled: is_epp_policy_enabled().await.report_with_context(
                "[AsusPlatformEppPolicyActor] Failed to get epp policy enabled",
            ),
            performance: get_performance_epp_policy().await.report_with_context(
                "[AsusPlatformEppPolicyActor] Failed to get performance epp policy",
            ),
            balanced: get_balanced_epp_policy().await.report_with_context(
                "[AsusPlatformEppPolicyActor] Failed to get balanced epp policy",
            ),
            low_power: get_lower_epp_policy()
                .await
                .report_with_context("[AsusPlatformEppPolicyActor] Failed to get lower epp policy"),
            _owned_tasks,
        }
    }

    async fn listen_to_dart(mut self_addr: Address<Self>) {
        let get_resiver = GetAsusPlatformEppPolicySignal::get_dart_signal_receiver();
        let set_enable_resiver = SetEnableAsusPlatformEppPolicySignal::get_dart_signal_receiver();
        let set_performance_resiver =
            SetPerformanceAsusPlatformEppPolicySignal::get_dart_signal_receiver();
        let set_balanced_resiver =
            SetBalancedAsusPlatformEppPolicySignal::get_dart_signal_receiver();
        let set_low_power_resiver =
            SetLowPowerAsusPlatformEppPolicySignal::get_dart_signal_receiver();

        loop {
            tokio::select! {
                Some(signal_pack) = set_enable_resiver.recv() => {
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                Some(signal_pack) = get_resiver.recv() => {
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                Some(signal_pack) = set_performance_resiver.recv() => {
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                Some(signal_pack) = set_balanced_resiver.recv() => {
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                Some(signal_pack) = set_low_power_resiver.recv() => {
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                else => break,
            }
        }
    }
    fn send_signal(&self) {
        AsusPlatformEppPolicySignal {
            is_enabled: self.is_enabled,
            performance: self.performance,
            balanced: self.balanced,
            low_power: self.low_power,
        }
        .send_signal_to_dart();
    }
}
#[async_trait]
impl Notifiable<SetEnableAsusPlatformEppPolicySignal> for AsusPlatformEppPolicyActor {
    async fn notify(&mut self, msg: SetEnableAsusPlatformEppPolicySignal, _: &Context<Self>) {
        let _ = set_epp_policy_enabled(msg.is_enabled)
            .await
            .report_with_context("[AsusPlatformEppPolicyActor] Failed to set epp policy enabled");
        let is_enabled = is_epp_policy_enabled()
            .await
            .report_with_context("[AsusPlatformEppPolicyActor] Failed to get epp policy enabled");
        if self.is_enabled == is_enabled {
            return;
        }
        self.is_enabled = is_enabled;
        self.send_signal();
    }
}
#[async_trait]
impl Notifiable<GetAsusPlatformEppPolicySignal> for AsusPlatformEppPolicyActor {
    async fn notify(&mut self, _: GetAsusPlatformEppPolicySignal, _: &Context<Self>) {
        let is_enabled = is_epp_policy_enabled()
            .await
            .report_with_context("[AsusPlatformEppPolicyActor] Failed to get epp policy enabled");
        let performance = get_performance_epp_policy().await.report_with_context(
            "[AsusPlatformEppPolicyActor] Failed to get performance epp policy",
        );
        let balanced = get_balanced_epp_policy()
            .await
            .report_with_context("[AsusPlatformEppPolicyActor] Failed to get balanced epp policy");
        let low_power = get_lower_epp_policy()
            .await
            .report_with_context("[AsusPlatformEppPolicyActor] Failed to get lower epp policy");

        if self.is_enabled == is_enabled
            && self.performance == performance
            && self.balanced == balanced
            && self.low_power == low_power
        {
            return;
        }

        self.is_enabled = is_enabled;
        self.performance = performance;
        self.balanced = balanced;
        self.low_power = low_power;
        self.send_signal();
    }
}
#[async_trait]
impl Notifiable<SetPerformanceAsusPlatformEppPolicySignal> for AsusPlatformEppPolicyActor {
    async fn notify(&mut self, msg: SetPerformanceAsusPlatformEppPolicySignal, _: &Context<Self>) {
        let _ = set_performance_epp_policy(msg.performance)
            .await
            .report_with_context(
                "[AsusPlatformEppPolicyActor] Failed to set performance epp policy",
            );
        let performance = get_performance_epp_policy().await.report_with_context(
            "[AsusPlatformEppPolicyActor] Failed to get performance epp policy",
        );
        if self.performance == performance {
            return;
        }
        self.performance = performance;
        self.send_signal();
    }
}
#[async_trait]
impl Notifiable<SetBalancedAsusPlatformEppPolicySignal> for AsusPlatformEppPolicyActor {
    async fn notify(&mut self, msg: SetBalancedAsusPlatformEppPolicySignal, _: &Context<Self>) {
        let _ = set_balanced_epp_policy(msg.balanced)
            .await
            .report_with_context("[AsusPlatformEppPolicyActor] Failed to set balanced epp policy");
        let balanced = get_balanced_epp_policy()
            .await
            .report_with_context("[AsusPlatformEppPolicyActor] Failed to get balanced epp policy");
        if self.balanced == balanced {
            return;
        }
        self.balanced = balanced;
        self.send_signal();
    }
}
#[async_trait]
impl Notifiable<SetLowPowerAsusPlatformEppPolicySignal> for AsusPlatformEppPolicyActor {
    async fn notify(&mut self, msg: SetLowPowerAsusPlatformEppPolicySignal, _: &Context<Self>) {
        let _ = set_quiet_epp_policy(msg.low_power)
            .await
            .report_with_context("[AsusPlatformEppPolicyActor] Failed to set quiet epp policy");
        let low_power = get_lower_epp_policy()
            .await
            .report_with_context("[AsusPlatformEppPolicyActor] Failed to get quiet epp policy");
        if self.low_power == low_power {
            return;
        }
        self.low_power = low_power;
        self.send_signal();
    }
}
pub async fn create_asus_platform_epp_policy_actor() {
    let context = Context::<AsusPlatformEppPolicyActor>::new();
    let addr = context.address();
    let actor = AsusPlatformEppPolicyActor::new(addr).await;
    actor.send_signal();
    spawn(context.run(actor));
}
