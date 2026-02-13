mod signals;
mod utils;

use async_trait::async_trait;
use messages::{
    actor::Actor,
    prelude::{Address, Context, Notifiable},
};
use rinf::{DartSignal, RustSignal};
use tokio::{spawn, task::JoinSet};

use crate::system::systray::{
    signals::{SetSystrayEnabled, SystrayStateSignal},
    utils::check_systray_support,
};

pub struct SystrayActor {
    is_supported: bool,
    is_enabled: bool,
    _owned_tasks: JoinSet<()>,
}

impl Actor for SystrayActor {}

impl SystrayActor {
    pub async fn new(self_addr: Address<Self>) -> Self {
        let mut _owned_tasks = JoinSet::new();
        _owned_tasks.spawn(Self::listen_to_dart(self_addr.clone()));

        let is_supported = check_systray_support().await;
        let is_enabled = true;

        Self {
            is_supported,
            is_enabled,
            _owned_tasks,
        }
    }

    async fn listen_to_dart(mut self_addr: Address<Self>) {
        let set_enabled_receiver = SetSystrayEnabled::get_dart_signal_receiver();

        loop {
            rinf::debug_print!("[systray] listen_to_dart");

            tokio::select! {
                Some(signal_pack) = set_enabled_receiver.recv() => {
                    rinf::debug_print!("[systray] listen_to_dart: {}", signal_pack.message.enabled);
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                else => break,
            }
        }
    }

    fn send_state_to_dart(&self) {
        SystrayStateSignal {
            is_supported: self.is_supported,
            is_enabled: self.is_enabled,
        }
        .send_signal_to_dart();
    }
}

#[async_trait]
impl Notifiable<SetSystrayEnabled> for SystrayActor {
    async fn notify(&mut self, msg: SetSystrayEnabled, _: &Context<Self>) {
        rinf::debug_print!("[systray] SetSystrayEnabled: {}", msg.enabled);
        self.is_enabled = msg.enabled;
        self.send_state_to_dart();
    }
}

pub async fn create_systray_actors() {
    let systray_context = Context::new();
    let systray_addr = systray_context.address();
    let actor = SystrayActor::new(systray_addr).await;
    actor.send_state_to_dart();
    spawn(systray_context.run(actor));
}
