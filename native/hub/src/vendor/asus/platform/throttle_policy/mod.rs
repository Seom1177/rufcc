mod signal;
mod utils;

use async_trait::async_trait;
use messages::actor::Actor;

use messages::prelude::{Address, Context, Notifiable};
use rinf::{DartSignal, RustSignal};
use tokio::spawn;
use tokio::task::JoinSet;

use crate::core::error::ReportError;
use crate::vendor::asus::platform::enums::RufPlatformProfile;
use crate::vendor::asus::platform::throttle_policy::signal::*;
use crate::vendor::asus::platform::throttle_policy::utils::*;

pub struct AsusPlatformThrottlePolicyActor {
    is_battery_enabled: Option<bool>,
    battery_profile: Option<RufPlatformProfile>,
    is_ac_enabled: Option<bool>,
    ac_profile: Option<RufPlatformProfile>,
    _owned_tasks: JoinSet<()>,
}

impl Actor for AsusPlatformThrottlePolicyActor {}

impl AsusPlatformThrottlePolicyActor {
    pub async fn new(_addr: Address<Self>) -> Self {
        let mut _owned_tasks = JoinSet::new();
        _owned_tasks.spawn(Self::listen_to_dart(_addr));
        Self {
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
            _owned_tasks,
        }
    }

    fn send_signal(&self) {
        AsusPlatformThrottlePolicySignal {
            is_battery_enabled: self.is_battery_enabled,
            battery_profile: self.battery_profile,
            is_ac_enabled: self.is_ac_enabled,
            ac_profile: self.ac_profile,
        }
        .send_signal_to_dart();
    }
    async fn listen_to_dart(mut self_addr: Address<Self>) {
        let get_resiver = GetAsusPlatformThrottlePolicy::get_dart_signal_receiver();
        let set_enable_battery_resiver =
            SetEnableBatteryAsusPlatformThrottlePolicy::get_dart_signal_receiver();
        let set_enable_ac_resiver =
            SetEnableACAsusPlatformThrottlePolicy::get_dart_signal_receiver();
        let set_battery_profile_resiver =
            SetBatteryProfileAsusPlatformThrottlePolicy::get_dart_signal_receiver();
        let set_ac_profile_resiver =
            SetACProfileAsusPlatformThrottlePolicy::get_dart_signal_receiver();
        loop {
            tokio::select! {
                Some(signal_pack) = get_resiver.recv() => {
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                Some(signal_pack) = set_enable_battery_resiver.recv() => {
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                Some(signal_pack) = set_enable_ac_resiver.recv() => {
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                Some(signal_pack) = set_battery_profile_resiver.recv() => {
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                Some(signal_pack) = set_ac_profile_resiver.recv() => {
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                else => break,
            }
        }
    }
}
#[async_trait]
impl Notifiable<GetAsusPlatformThrottlePolicy> for AsusPlatformThrottlePolicyActor {
    async fn notify(&mut self, _: GetAsusPlatformThrottlePolicy, _: &Context<Self>) {
        let is_battery_enabled = is_battery_throttle_policy_enabled()
            .await
            .report_with_context("is_battery_throttle_policy_enabled");
        let battery_profile = get_battery_throttle_policy()
            .await
            .report_with_context("get_battery_throttle_policy");
        let is_ac_enabled = is_ac_throttle_policy_enabled()
            .await
            .report_with_context("is_ac_throttle_policy_enabled");
        let ac_profile = get_ac_throttle_policy()
            .await
            .report_with_context("get_ac_throttle_policy");

        if self.is_battery_enabled == is_battery_enabled
            && self.battery_profile == battery_profile
            && self.is_ac_enabled == is_ac_enabled
            && self.ac_profile == ac_profile
        {
            return;
        }
        self.is_battery_enabled = is_battery_enabled;
        self.battery_profile = battery_profile;
        self.is_ac_enabled = is_ac_enabled;
        self.ac_profile = ac_profile;
        self.send_signal();
    }
}

#[async_trait]
impl Notifiable<SetEnableACAsusPlatformThrottlePolicy> for AsusPlatformThrottlePolicyActor {
    async fn notify(&mut self, msg: SetEnableACAsusPlatformThrottlePolicy, _: &Context<Self>) {
        let _ = set_ac_throttle_policy_enabled(msg.enable)
            .await
            .report_with_context("set_ac_throttle_policy_enabled");
        let is_ac_enabled = is_ac_throttle_policy_enabled()
            .await
            .report_with_context("is_ac_throttle_policy_enabled");

        if self.is_ac_enabled == is_ac_enabled {
            return;
        }
        self.is_ac_enabled = is_ac_enabled;
        self.send_signal();
    }
}

#[async_trait]
impl Notifiable<SetEnableBatteryAsusPlatformThrottlePolicy> for AsusPlatformThrottlePolicyActor {
    async fn notify(&mut self, msg: SetEnableBatteryAsusPlatformThrottlePolicy, _: &Context<Self>) {
        let _ = set_battery_throttle_policy_enabled(msg.enable)
            .await
            .report_with_context("set_battery_throttle_policy_enabled");
        let is_battery_enabled = is_battery_throttle_policy_enabled()
            .await
            .report_with_context("is_battery_throttle_policy_enabled");

        if self.is_battery_enabled == is_battery_enabled {
            return;
        }
        self.is_battery_enabled = is_battery_enabled;
        self.send_signal();
    }
}

#[async_trait]
impl Notifiable<SetACProfileAsusPlatformThrottlePolicy> for AsusPlatformThrottlePolicyActor {
    async fn notify(&mut self, msg: SetACProfileAsusPlatformThrottlePolicy, _: &Context<Self>) {
        let _ = set_ac_throttle_policy(msg.profile)
            .await
            .report_with_context("set_ac_throttle_policy");
        let ac_profile = get_ac_throttle_policy()
            .await
            .report_with_context("get_ac_throttle_policy");

        if self.ac_profile == ac_profile {
            return;
        }
        self.ac_profile = ac_profile;
        self.send_signal();
    }
}

#[async_trait]
impl Notifiable<SetBatteryProfileAsusPlatformThrottlePolicy> for AsusPlatformThrottlePolicyActor {
    async fn notify(
        &mut self,
        msg: SetBatteryProfileAsusPlatformThrottlePolicy,
        _: &Context<Self>,
    ) {
        let _ = set_battery_throttle_policy(msg.profile)
            .await
            .report_with_context("set_battery_throttle_policy");
        let battery_profile = get_battery_throttle_policy()
            .await
            .report_with_context("get_battery_throttle_policy");

        if self.battery_profile == battery_profile {
            return;
        }
        self.battery_profile = battery_profile;
        self.send_signal();
    }
}

pub async fn create_asus_platform_throttle_policy_actor() {
    let context = Context::<AsusPlatformThrottlePolicyActor>::new();
    let addr = context.address();
    let actor = AsusPlatformThrottlePolicyActor::new(addr).await;
    actor.send_signal();
    spawn(context.run(actor));
}
