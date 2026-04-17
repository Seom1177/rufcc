use async_trait::async_trait;
use messages::{
    actor::Actor,
    prelude::{Address, Context, Notifiable},
};
use rinf::{DartSignal, RustSignal};
use tokio::{spawn, task::JoinSet};

use crate::{
    core::{enums::StatusOperationPiece, error::app_logger},
    vendor::asus::platform::charge_limit::{signal::*, utils::*},
};

mod signal;
mod utils;

pub struct AsusPlatformChargeLimitActor {
    utils: AsusChargeLimitUtils,
    current_charge_limit: Option<u8>,
    _owned_tasks: JoinSet<()>,
}

impl Actor for AsusPlatformChargeLimitActor {}

impl AsusPlatformChargeLimitActor {
    pub async fn new(_addr: Address<Self>, utils: AsusChargeLimitUtils) -> Self {
        let mut _owned_tasks = JoinSet::new();
        _owned_tasks.spawn(Self::listen_to_dart(_addr));

        Self {
            utils: utils.clone(),
            current_charge_limit: match utils.get_charge_limit().await {
                Ok(charge_limit) => Some(charge_limit),
                Err(e) => {
                    app_logger(format!(
                        "[AsusPlatformChargeLimit] Failed to get charge limit: {}",
                        e
                    ));
                    None
                }
            },
            _owned_tasks,
        }
    }

    async fn update_charge_limit(&mut self, last_op: AsusPlatformChargeLimitResult) {
        match self.utils.get_charge_limit().await {
            Ok(charge_limit) => {
                // send signal to dart
                self.current_charge_limit = Some(charge_limit);
                self.send_signal(last_op);
            }
            Err(e) => {
                app_logger(format!(
                    "[AsusPlatformChargeLimit] Failed to get charge limit: {}",
                    e
                ));
                self.send_signal(AsusPlatformChargeLimitResult {
                    operation: AsusPlatformChargeLimitOperation::Update,
                    status: StatusOperationPiece::Error,
                });
            }
        }
    }

    fn send_signal(&self, last_op: AsusPlatformChargeLimitResult) {
        AsusPlatformChargeLimitSignal {
            last_operation: last_op,
            current_charge_limit: self.current_charge_limit,
        }
        .send_signal_to_dart();
    }

    async fn listen_to_dart(mut self_addr: Address<Self>) {
        let set_receiver = AsusPlatformChargeLimitSet::get_dart_signal_receiver();
        let get_receiver = AsusPlatformChargeLimitGet::get_dart_signal_receiver();

        loop {
            tokio::select! {
                Some(signal_pack) = set_receiver.recv() => {
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                Some(signal_pack) = get_receiver.recv() => {
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                else => break,
            }
        }
    }
}
#[async_trait]
impl Notifiable<AsusPlatformChargeLimitSet> for AsusPlatformChargeLimitActor {
    async fn notify(&mut self, msg: AsusPlatformChargeLimitSet, _: &Context<Self>) {
        app_logger(format!(
            "[Asusd::charge_limit] AsusPlatformChargeLimitSet: {}",
            msg.charge_limit
        ));

        // set charge limit
        if let Err(e) = self.utils.set_charge_limit(msg.charge_limit).await {
            app_logger(format!(
                "[AsusPlatformChargeLimit] Failed to set charge limit: {}",
                e
            ));
            self.send_signal(AsusPlatformChargeLimitResult {
                operation: AsusPlatformChargeLimitOperation::Set,
                status: StatusOperationPiece::Error,
            });
        }
        self.update_charge_limit(AsusPlatformChargeLimitResult {
            operation: AsusPlatformChargeLimitOperation::Set,
            status: StatusOperationPiece::Success,
        })
        .await;
    }
}
#[async_trait]
impl Notifiable<AsusPlatformChargeLimitGet> for AsusPlatformChargeLimitActor {
    async fn notify(&mut self, _: AsusPlatformChargeLimitGet, _: &Context<Self>) {
        app_logger("[Asusd::charge_limit] AsusPlatformChargeLimitGet".to_string());
        self.update_charge_limit(AsusPlatformChargeLimitResult {
            operation: AsusPlatformChargeLimitOperation::Get,
            status: StatusOperationPiece::Success,
        })
        .await;
    }
}

pub async fn create_asus_platform_charge_limit_actor() {
    match AsusChargeLimitUtils::new().await {
        Ok(utils) => {
            let platform_context = Context::new();
            let platform_addr = platform_context.address();
            let actor = AsusPlatformChargeLimitActor::new(platform_addr, utils).await;
            actor.send_signal(AsusPlatformChargeLimitResult {
                operation: AsusPlatformChargeLimitOperation::Init,
                status: StatusOperationPiece::Success,
            });
            app_logger(format!("[AsusPlatformChargeLimit] actor created"));
            spawn(platform_context.run(actor));
        }
        Err(e) => {
            app_logger(format!(
                "[AsusPlatformChargeLimit] Failed to create actor: {}",
                e
            ));
        }
    }
}
