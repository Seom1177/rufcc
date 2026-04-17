use async_trait::async_trait;
use messages::{
    actor::Actor,
    prelude::{Address, Context, Notifiable},
};
use rinf::{DartSignal, RustSignal};
use tokio::{spawn, task::JoinSet};

use crate::{
    core::{enums::StatusOperationPiece, error::app_logger},
    vendor::asus::platform::epp_policy::{enums::RufCPUEPP, signal::*, utils::*},
};

mod enums;
mod signal;
mod utils;

pub struct AsusPlatformEppPolicyActor {
    utils: AsusPlatformEppPolicyUtils,
    is_enabled: Option<bool>,
    performance: Option<RufCPUEPP>,
    balanced: Option<RufCPUEPP>,
    low_power: Option<RufCPUEPP>,
    _owned_tasks: JoinSet<()>,
}

impl Actor for AsusPlatformEppPolicyActor {}

impl AsusPlatformEppPolicyActor {
    pub async fn new(_addr: Address<Self>, utils: AsusPlatformEppPolicyUtils) -> Self {
        // initial
        let mut _owned_tasks = JoinSet::new();
        _owned_tasks.spawn(Self::listen_to_dart(_addr));

        Self {
            utils: utils.clone(),
            is_enabled: match utils.is_epp_policy_enabled().await {
                Ok(v) => Some(v),
                Err(e) => {
                    app_logger(format!(
                        "[AsusPlatformEppPolicyActor] Failed to get epp policy enabled: {}",
                        e
                    ));
                    None
                }
            },
            performance: match utils.get_performance_epp_policy().await {
                Ok(v) => Some(v),
                Err(e) => {
                    app_logger(format!(
                        "[AsusPlatformEppPolicyActor] Failed to get performance epp policy: {}",
                        e
                    ));
                    None
                }
            },
            balanced: match utils.get_balanced_epp_policy().await {
                Ok(v) => Some(v),
                Err(e) => {
                    app_logger(format!(
                        "[AsusPlatformEppPolicyActor] Failed to get balanced epp policy: {}",
                        e
                    ));
                    None
                }
            },
            low_power: match utils.get_lower_epp_policy().await {
                Ok(v) => Some(v),
                Err(e) => {
                    app_logger(format!(
                        "[AsusPlatformEppPolicyActor] Failed to get lower epp policy: {}",
                        e
                    ));
                    None
                }
            },
            _owned_tasks,
        }
    }

    async fn listen_to_dart(mut self_addr: Address<Self>) {
        let get_receiver = AsusPlatformEppPolicyGet::get_dart_signal_receiver();
        let set_enable_receiver = AsusPlatformEppPolicySetEnable::get_dart_signal_receiver();
        let set_performance_receiver =
            AsusPlatformEppPolicySetPerformance::get_dart_signal_receiver();
        let set_balanced_receiver = AsusPlatformEppPolicySetBalanced::get_dart_signal_receiver();
        let set_low_power_receiver = AsusPlatformEppPolicySetLowPower::get_dart_signal_receiver();

        loop {
            tokio::select! {
                Some(signal_pack) = set_enable_receiver.recv() => {
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                Some(signal_pack) = get_receiver.recv() => {
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                Some(signal_pack) = set_performance_receiver.recv() => {
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                Some(signal_pack) = set_balanced_receiver.recv() => {
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                Some(signal_pack) = set_low_power_receiver.recv() => {
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                else => break,
            }
        }
    }
    fn send_signal(&self, last_op: AsusPlatformEppPolicyResult) {
        AsusPlatformEppPolicySignal {
            last_operation: last_op,
            is_enabled: self.is_enabled,
            performance: self.performance,
            balanced: self.balanced,
            low_power: self.low_power,
        }
        .send_signal_to_dart();
    }
    async fn update_epp_policy(&mut self, last_op: AsusPlatformEppPolicyResult) {
        let mut count_error = 0;
        self.is_enabled = match self.utils.is_epp_policy_enabled().await {
            Ok(v) => Some(v),
            Err(e) => {
                app_logger(format!(
                    "[AsusPlatformEppPolicyActor] Failed to get epp policy enabled: {}",
                    e
                ));
                count_error += 1;
                None
            }
        };
        self.performance = match self.utils.get_performance_epp_policy().await {
            Ok(v) => Some(v),
            Err(e) => {
                app_logger(format!(
                    "[AsusPlatformEppPolicyActor] Failed to get performance epp policy: {}",
                    e
                ));
                count_error += 1;
                None
            }
        };
        self.balanced = match self.utils.get_balanced_epp_policy().await {
            Ok(v) => Some(v),
            Err(e) => {
                app_logger(format!(
                    "[AsusPlatformEppPolicyActor] Failed to get balanced epp policy: {}",
                    e
                ));
                count_error += 1;
                None
            }
        };
        self.low_power = match self.utils.get_lower_epp_policy().await {
            Ok(v) => Some(v),
            Err(e) => {
                app_logger(format!(
                    "[AsusPlatformEppPolicyActor] Failed to get lower epp policy: {}",
                    e
                ));
                count_error += 1;
                None
            }
        };

        if count_error > 0 {
            let mut status = StatusOperationPiece::Warning;
            if count_error == 4 {
                status = StatusOperationPiece::Error;
            }
            self.send_signal(AsusPlatformEppPolicyResult {
                operation: AsusPlatformEppPolicyOperation::Update,
                status: status,
            });
            return;
        }
        self.send_signal(last_op);
    }
}
#[async_trait]
impl Notifiable<AsusPlatformEppPolicyGet> for AsusPlatformEppPolicyActor {
    async fn notify(&mut self, _: AsusPlatformEppPolicyGet, _: &Context<Self>) {
        app_logger("[Asusd::epp_policy] AsusPlatformEppPolicyGet".to_string());
        self.update_epp_policy(AsusPlatformEppPolicyResult {
            operation: AsusPlatformEppPolicyOperation::Get,
            status: StatusOperationPiece::Success,
        })
        .await;
    }
}
#[async_trait]
impl Notifiable<AsusPlatformEppPolicySetEnable> for AsusPlatformEppPolicyActor {
    async fn notify(&mut self, msg: AsusPlatformEppPolicySetEnable, _: &Context<Self>) {
        app_logger(format!(
            "[Asusd::epp_policy] AsusPlatformEppPolicySetEnable: {}",
            msg.is_enabled,
        ));

        if let Err(e) = self.utils.set_epp_policy_enabled(msg.is_enabled).await {
            app_logger(format!(
                "[AsusPlatformEppPolicyActor] Failed to set epp policy enabled: {}",
                e
            ));
            self.send_signal(AsusPlatformEppPolicyResult {
                operation: AsusPlatformEppPolicyOperation::SetEnable,
                status: StatusOperationPiece::Error,
            });
        };
        self.update_epp_policy(AsusPlatformEppPolicyResult {
            operation: AsusPlatformEppPolicyOperation::SetEnable,
            status: StatusOperationPiece::Success,
        })
        .await;
    }
}
#[async_trait]
impl Notifiable<AsusPlatformEppPolicySetPerformance> for AsusPlatformEppPolicyActor {
    async fn notify(&mut self, msg: AsusPlatformEppPolicySetPerformance, _: &Context<Self>) {
        app_logger(format!(
            "[Asusd::epp_policy] AsusPlatformEppPolicySetPerformance: {:#?}",
            msg.performance,
        ));
        if let Err(e) = self.utils.set_performance_epp_policy(msg.performance).await {
            app_logger(format!(
                "[AsusPlatformEppPolicyActor] Failed to set performance epp policy: {}",
                e
            ));
            self.send_signal(AsusPlatformEppPolicyResult {
                operation: AsusPlatformEppPolicyOperation::SetPerformance,
                status: StatusOperationPiece::Error,
            });
        };

        self.update_epp_policy(AsusPlatformEppPolicyResult {
            operation: AsusPlatformEppPolicyOperation::SetPerformance,
            status: StatusOperationPiece::Success,
        })
        .await;
    }
}
#[async_trait]
impl Notifiable<AsusPlatformEppPolicySetBalanced> for AsusPlatformEppPolicyActor {
    async fn notify(&mut self, msg: AsusPlatformEppPolicySetBalanced, _: &Context<Self>) {
        app_logger(format!(
            "[Asusd::epp_policy] AsusPlatformEppPolicySetBalanced: {:#?}",
            msg.balanced,
        ));

        if let Err(e) = self.utils.set_balanced_epp_policy(msg.balanced).await {
            app_logger(format!(
                "[AsusPlatformEppPolicyActor] Failed to set balanced epp policy: {}",
                e
            ));
            self.send_signal(AsusPlatformEppPolicyResult {
                operation: AsusPlatformEppPolicyOperation::SetBalanced,
                status: StatusOperationPiece::Error,
            });
        };

        self.update_epp_policy(AsusPlatformEppPolicyResult {
            operation: AsusPlatformEppPolicyOperation::SetBalanced,
            status: StatusOperationPiece::Success,
        })
        .await;
    }
}
#[async_trait]
impl Notifiable<AsusPlatformEppPolicySetLowPower> for AsusPlatformEppPolicyActor {
    async fn notify(&mut self, msg: AsusPlatformEppPolicySetLowPower, _: &Context<Self>) {
        app_logger(format!(
            "[Asusd::epp_policy] AsusPlatformEppPolicySetLowPower: {:#?}",
            msg.low_power,
        ));

        if let Err(e) = self.utils.set_quiet_epp_policy(msg.low_power).await {
            app_logger(format!(
                "[AsusPlatformEppPolicyActor] Failed to set quiet epp policy: {}",
                e
            ));
            self.send_signal(AsusPlatformEppPolicyResult {
                operation: AsusPlatformEppPolicyOperation::SetLowPower,
                status: StatusOperationPiece::Error,
            });
        };
        // .report_with_context("[AsusPlatformEppPolicyActor] Failed to set quiet epp policy");

        self.update_epp_policy(AsusPlatformEppPolicyResult {
            operation: AsusPlatformEppPolicyOperation::SetLowPower,
            status: StatusOperationPiece::Success,
        })
        .await;
    }
}
pub async fn create_asus_platform_epp_policy_actor() {
    match AsusPlatformEppPolicyUtils::new().await {
        Ok(utils) => {
            let context = Context::<AsusPlatformEppPolicyActor>::new();
            let addr = context.address();
            let actor = AsusPlatformEppPolicyActor::new(addr, utils).await;
            actor.send_signal(AsusPlatformEppPolicyResult {
                operation: AsusPlatformEppPolicyOperation::Init,
                status: StatusOperationPiece::Success,
            });
            app_logger(format!("[Asusd::epp_policy] actor created"));
            spawn(context.run(actor));
        }
        Err(e) => {
            app_logger(format!("[Asusd::epp_policy] Failed to create actor: {}", e));
        }
    }
}
