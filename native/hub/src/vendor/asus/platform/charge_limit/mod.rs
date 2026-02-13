use async_trait::async_trait;
use messages::{
    actor::Actor,
    prelude::{Address, Context, Notifiable},
};
use rinf::{DartSignal, RustSignal};
use tokio::{spawn, task::JoinSet};

use crate::{
    core::error::ReportError,
    vendor::asus::platform::charge_limit::{
        signal::{
            AsusPlatformChargeLimitSignal, GetAsusPlatformChargeLimit, SetAsusPlatformChargeLimit,
        },
        utils::*,
    },
};

mod signal;
mod utils;

pub struct AsusPlatformChargeLimitActor {
    current_charge_limit: Option<u8>,
    _owned_tasks: JoinSet<()>,
}

impl Actor for AsusPlatformChargeLimitActor {}

impl AsusPlatformChargeLimitActor {
    pub async fn new(_addr: Address<Self>) -> Self {
        let mut _owned_tasks = JoinSet::new();
        _owned_tasks.spawn(Self::listen_to_dart(_addr));

        let current_charge_limit = get_charge_limit()
            .await
            .report_with_context("[AsusPlatformChargeLimit] Failed to get charge limit");

        Self {
            current_charge_limit,
            _owned_tasks,
        }
    }

    fn send_signal(&self) {
        AsusPlatformChargeLimitSignal {
            current_charge_limit: self.current_charge_limit,
        }
        .send_signal_to_dart();
    }

    async fn listen_to_dart(mut self_addr: Address<Self>) {
        let set_receiver = SetAsusPlatformChargeLimit::get_dart_signal_receiver();
        let get_receiver = GetAsusPlatformChargeLimit::get_dart_signal_receiver();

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
impl Notifiable<SetAsusPlatformChargeLimit> for AsusPlatformChargeLimitActor {
    async fn notify(&mut self, msg: SetAsusPlatformChargeLimit, _: &Context<Self>) {
        // set charge limit
        let _ = set_charge_limit(msg.charge_limit)
            .await
            .report_with_context("[AsusPlatformChargeLimit] Failed to set charge limit");
        // get charge limit
        let current_charge_limit = get_charge_limit()
            .await
            .report_with_context("[AsusPlatformChargeLimit] Failed to get charge limit");
        self.current_charge_limit = current_charge_limit;
        // send signal to dart
        self.send_signal();
    }
}
#[async_trait]
impl Notifiable<GetAsusPlatformChargeLimit> for AsusPlatformChargeLimitActor {
    async fn notify(&mut self, _: GetAsusPlatformChargeLimit, _: &Context<Self>) {
        let current_charge_limit = get_charge_limit()
            .await
            .report_with_context("[AsusPlatformChargeLimit] Failed to get charge limit");

        // if charge limit is the same as the current charge limit, do not send signal
        if current_charge_limit == self.current_charge_limit {
            return;
        }

        self.current_charge_limit = current_charge_limit;
        self.send_signal();
    }
}

pub async fn create_asus_platform_charge_limit_actor() {
    let platform_context = Context::new();
    let platform_addr = platform_context.address();
    let actor = AsusPlatformChargeLimitActor::new(platform_addr).await;
    actor.send_signal();
    spawn(platform_context.run(actor));
}
