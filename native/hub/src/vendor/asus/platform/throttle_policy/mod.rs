mod signal;
mod utils;

use async_trait::async_trait;
use messages::actor::Actor;

use messages::prelude::{Address, Context, Notifiable};
use rinf::{DartSignal, RustSignal};
use tokio::spawn;
use tokio::task::JoinSet;

use crate::core::error::app_logger;
use crate::vendor::asus::platform::enums::RufPlatformProfile;
use crate::vendor::asus::platform::throttle_policy::signal::*;
use crate::vendor::asus::platform::throttle_policy::utils::*;

pub struct AsusPlatformThrottlePolicyActor {
    utils: AsusPlatformThrottlePolicyUtils,
    is_battery_enabled: Option<bool>,
    battery_profile: Option<RufPlatformProfile>,
    is_ac_enabled: Option<bool>,
    ac_profile: Option<RufPlatformProfile>,
    _owned_tasks: JoinSet<()>,
}

impl Actor for AsusPlatformThrottlePolicyActor {}

impl AsusPlatformThrottlePolicyActor {
    pub async fn new(_addr: Address<Self>, utils: AsusPlatformThrottlePolicyUtils) -> Self {
        let mut _owned_tasks = JoinSet::new();
        _owned_tasks.spawn(Self::listen_to_dart(_addr));
        Self {
            utils: utils.clone(),
            is_battery_enabled: match utils.is_battery_throttle_policy_enabled().await {
                Ok(v) => Some(v),
                Err(e) => {
                    app_logger(format!(
                        "[AsusPlatformThrottlePolicy] is_battery_throttle_policy_enabled: {}",
                        e
                    ));
                    None
                }
            },
            battery_profile: match utils.get_battery_throttle_policy().await {
                Ok(v) => Some(v),
                Err(e) => {
                    app_logger(format!(
                        "[AsusPlatformThrottlePolicy] is_battery_throttle_policy_enabled: {}",
                        e
                    ));
                    None
                }
            },
            is_ac_enabled: match utils.is_ac_throttle_policy_enabled().await {
                Ok(v) => Some(v),
                Err(e) => {
                    app_logger(format!(
                        "[AsusPlatformThrottlePolicy] is_ac_throttle_policy_enabled: {}",
                        e
                    ));
                    None
                }
            },
            ac_profile: match utils.get_ac_throttle_policy().await {
                Ok(v) => Some(v),
                Err(e) => {
                    app_logger(format!(
                        "[AsusPlatformThrottlePolicy] get_ac_throttle_policy: {}",
                        e
                    ));
                    None
                }
            },
            _owned_tasks,
        }
    }

    async fn update_throttle_policy(&mut self, last_op: AsusPlatformThrottlePolicyResult) {
        let mut error_count = 0;
        self.is_battery_enabled = match self.utils.is_battery_throttle_policy_enabled().await {
            Ok(v) => Some(v),
            Err(e) => {
                app_logger(format!(
                    "[AsusPlatformThrottlePolicy] is_battery_throttle_policy_enabled: {}",
                    e
                ));
                error_count += 1;
                None
            }
        };
        self.battery_profile = match self.utils.get_battery_throttle_policy().await {
            Ok(v) => Some(v),
            Err(e) => {
                app_logger(format!(
                    "[AsusPlatformThrottlePolicy] get_battery_throttle_policy: {}",
                    e
                ));
                error_count += 1;
                None
            }
        };
        self.is_ac_enabled = match self.utils.is_ac_throttle_policy_enabled().await {
            Ok(v) => Some(v),
            Err(e) => {
                app_logger(format!(
                    "[AsusPlatformThrottlePolicy] is_ac_throttle_policy_enabled: {}",
                    e
                ));
                error_count += 1;
                None
            }
        };
        self.ac_profile = match self.utils.get_ac_throttle_policy().await {
            Ok(v) => Some(v),
            Err(e) => {
                app_logger(format!(
                    "[AsusPlatformThrottlePolicy] get_ac_throttle_policy: {}",
                    e
                ));
                error_count += 1;
                None
            }
        };
        if error_count > 0 {
            let mut status = crate::core::enums::StatusOperationPiece::Warning;
            if error_count == 4 {
                status = crate::core::enums::StatusOperationPiece::Error;
            }
            self.send_signal(AsusPlatformThrottlePolicyResult {
                operation: AsusPlatformThrottlePolicyOperation::Update,
                status: status,
            });
            return;
        }
        self.send_signal(last_op);
    }

    fn send_signal(&self, last_op: AsusPlatformThrottlePolicyResult) {
        AsusPlatformThrottlePolicySignal {
            last_operation: last_op,
            is_battery_enabled: self.is_battery_enabled,
            battery_profile: self.battery_profile,
            is_ac_enabled: self.is_ac_enabled,
            ac_profile: self.ac_profile,
        }
        .send_signal_to_dart();
    }

    async fn listen_to_dart(mut self_addr: Address<Self>) {
        let get_receiver = AsusPlatformThrottlePolicyGet::get_dart_signal_receiver();
        let set_enable_battery_receiver =
            AsusPlatformThrottlePolicySetEnableBattery::get_dart_signal_receiver();
        let set_enable_ac_receiver =
            AsusPlatformThrottlePolicySetEnableAC::get_dart_signal_receiver();
        let set_battery_profile_receiver =
            AsusPlatformThrottlePolicySetBatteryProfile::get_dart_signal_receiver();
        let set_ac_profile_receiver =
            AsusPlatformThrottlePolicySetACProfile::get_dart_signal_receiver();
        loop {
            tokio::select! {
                Some(signal_pack) = get_receiver.recv() => {
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                Some(signal_pack) = set_enable_battery_receiver.recv() => {
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                Some(signal_pack) = set_enable_ac_receiver.recv() => {
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                Some(signal_pack) = set_battery_profile_receiver.recv() => {
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                Some(signal_pack) = set_ac_profile_receiver.recv() => {
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                else => break,
            }
        }
    }
}
#[async_trait]
impl Notifiable<AsusPlatformThrottlePolicyGet> for AsusPlatformThrottlePolicyActor {
    async fn notify(&mut self, _: AsusPlatformThrottlePolicyGet, _: &Context<Self>) {
        app_logger(format!(
            "[AsusPlatformThrottlePolicy] AsusPlatformThrottlePolicyGet"
        ));

        self.update_throttle_policy(AsusPlatformThrottlePolicyResult {
            operation: AsusPlatformThrottlePolicyOperation::Get,
            status: crate::core::enums::StatusOperationPiece::Success,
        })
        .await;
    }
}

#[async_trait]
impl Notifiable<AsusPlatformThrottlePolicySetEnableAC> for AsusPlatformThrottlePolicyActor {
    async fn notify(&mut self, msg: AsusPlatformThrottlePolicySetEnableAC, _: &Context<Self>) {
        app_logger(format!(
            "[AsusPlatformThrottlePolicy] AsusPlatformThrottlePolicySetEnableAC: {}",
            msg.enable
        ));

        if let Err(e) = self.utils.set_ac_throttle_policy_enabled(msg.enable).await {
            app_logger(format!(
                "[AsusPlatformThrottlePolicy] set_ac_throttle_policy_enabled: {}",
                e
            ));
            self.send_signal(AsusPlatformThrottlePolicyResult {
                operation: AsusPlatformThrottlePolicyOperation::SetEnableAC,
                status: crate::core::enums::StatusOperationPiece::Error,
            });
            return;
        }

        self.update_throttle_policy(AsusPlatformThrottlePolicyResult {
            operation: AsusPlatformThrottlePolicyOperation::SetEnableAC,
            status: crate::core::enums::StatusOperationPiece::Success,
        })
        .await;
    }
}

#[async_trait]
impl Notifiable<AsusPlatformThrottlePolicySetEnableBattery> for AsusPlatformThrottlePolicyActor {
    async fn notify(&mut self, msg: AsusPlatformThrottlePolicySetEnableBattery, _: &Context<Self>) {
        app_logger(format!(
            "[AsusPlatformThrottlePolicy] AsusPlatformThrottlePolicySetEnableBattery: {}",
            msg.enable
        ));

        if let Err(e) = self
            .utils
            .set_battery_throttle_policy_enabled(msg.enable)
            .await
        {
            app_logger(format!(
                "[AsusPlatformThrottlePolicy] set_battery_throttle_policy_enabled: {}",
                e
            ));
            self.send_signal(AsusPlatformThrottlePolicyResult {
                operation: AsusPlatformThrottlePolicyOperation::SetEnableBattery,
                status: crate::core::enums::StatusOperationPiece::Error,
            });
            return;
        }

        self.update_throttle_policy(AsusPlatformThrottlePolicyResult {
            operation: AsusPlatformThrottlePolicyOperation::SetEnableBattery,
            status: crate::core::enums::StatusOperationPiece::Success,
        })
        .await;
    }
}

#[async_trait]
impl Notifiable<AsusPlatformThrottlePolicySetACProfile> for AsusPlatformThrottlePolicyActor {
    async fn notify(&mut self, msg: AsusPlatformThrottlePolicySetACProfile, _: &Context<Self>) {
        app_logger(format!(
            "[AsusPlatformThrottlePolicy] AsusPlatformThrottlePolicySetACProfile: {:#?}",
            msg.profile
        ));

        if let Err(e) = self.utils.set_ac_throttle_policy(msg.profile).await {
            app_logger(format!(
                "[AsusPlatformThrottlePolicy] set_ac_throttle_policy: {}",
                e
            ));
            self.send_signal(AsusPlatformThrottlePolicyResult {
                operation: AsusPlatformThrottlePolicyOperation::SetACProfile,
                status: crate::core::enums::StatusOperationPiece::Error,
            });
            return;
        }

        self.update_throttle_policy(AsusPlatformThrottlePolicyResult {
            operation: AsusPlatformThrottlePolicyOperation::SetACProfile,
            status: crate::core::enums::StatusOperationPiece::Success,
        })
        .await;
    }
}

#[async_trait]
impl Notifiable<AsusPlatformThrottlePolicySetBatteryProfile> for AsusPlatformThrottlePolicyActor {
    async fn notify(
        &mut self,
        msg: AsusPlatformThrottlePolicySetBatteryProfile,
        _: &Context<Self>,
    ) {
        app_logger(format!(
            "[AsusPlatformThrottlePolicy] AsusPlatformThrottlePolicySetBatteryProfile: {:#?}",
            msg.profile
        ));

        if let Err(e) = self.utils.set_battery_throttle_policy(msg.profile).await {
            app_logger(format!(
                "[AsusPlatformThrottlePolicy] set_battery_throttle_policy: {}",
                e
            ));
            self.send_signal(AsusPlatformThrottlePolicyResult {
                operation: AsusPlatformThrottlePolicyOperation::SetBatteryProfile,
                status: crate::core::enums::StatusOperationPiece::Error,
            });
            return;
        }

        self.update_throttle_policy(AsusPlatformThrottlePolicyResult {
            operation: AsusPlatformThrottlePolicyOperation::SetBatteryProfile,
            status: crate::core::enums::StatusOperationPiece::Success,
        })
        .await;
    }
}

pub async fn create_asus_platform_throttle_policy_actor() {
    match AsusPlatformThrottlePolicyUtils::new().await {
        Ok(utils) => {
            let context = Context::<AsusPlatformThrottlePolicyActor>::new();
            let addr = context.address();
            let actor = AsusPlatformThrottlePolicyActor::new(addr, utils).await;
            actor.send_signal(AsusPlatformThrottlePolicyResult {
                operation: AsusPlatformThrottlePolicyOperation::Init,
                status: crate::core::enums::StatusOperationPiece::Success,
            });
            app_logger(format!("[AsusPlatformThrottlePolicy] actor created"));
            spawn(context.run(actor));
        }
        Err(e) => {
            app_logger(format!(
                "[AsusPlatformThrottlePolicy] Failed to create actor: {}",
                e
            ));
        }
    }
}
