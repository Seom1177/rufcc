mod signal;
pub mod utils;

use async_trait::async_trait;
use messages::actor::Actor;
use messages::prelude::{Address, Context, Notifiable};
use rinf::{DartSignal, RustSignal};
use tokio::spawn;
use tokio::task::JoinSet;

use crate::core::enums::StatusOperationPiece;
use crate::core::error::app_logger;
use crate::vendor::asus::platform::enums::RufPlatformProfile;
use crate::vendor::asus::platform::platform_profile::signal::*;
use crate::vendor::asus::platform::platform_profile::utils::*;

pub struct AsusPlatformActor {
    utils: AsusPlatformProfileUtils,
    platform_profile: Option<RufPlatformProfile>,
    _owned_tasks: JoinSet<()>,
}

impl Actor for AsusPlatformActor {}

impl AsusPlatformActor {
    pub async fn new(_addr: Address<Self>, utils: AsusPlatformProfileUtils) -> Self {
        let mut _owned_tasks = JoinSet::new();
        _owned_tasks.spawn(Self::listen_to_dart(_addr));

        Self {
            utils: utils.clone(),
            platform_profile: match utils.get_platform_profile().await {
                Ok(profile) => Some(profile),
                Err(e) => {
                    app_logger(format!(
                        "[AsusPlatform] Failed to get platform profile: {}",
                        e
                    ));
                    None
                }
            },
            _owned_tasks,
        }
    }

    async fn listen_to_dart(mut self_addr: Address<Self>) {
        let set_receiver = AsusPlatformProfileSet::get_dart_signal_receiver();
        let get_receiver = AsusPlatformProfileGet::get_dart_signal_receiver();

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

    async fn update_platform_profile(&mut self, last_op: AsusPlatformResult) {
        match self.utils.get_platform_profile().await {
            Ok(platform_profile) => {
                self.platform_profile = Some(platform_profile);
                self.send_signal(last_op);
            }
            Err(e) => {
                app_logger(format!(
                    "[AsusPlatform] Failed to get platform profile: {}",
                    e
                ));
                self.send_signal(AsusPlatformResult {
                    operation: AsusPlatformOperation::Update,
                    status: StatusOperationPiece::Error,
                });
            }
        }
    }

    fn send_signal(&self, last_op: AsusPlatformResult) {
        AsusPlatformSignal {
            last_operation: last_op,
            platform_profile: self.platform_profile,
        }
        .send_signal_to_dart();
    }
}
#[async_trait]
impl Notifiable<AsusPlatformProfileGet> for AsusPlatformActor {
    async fn notify(&mut self, _: AsusPlatformProfileGet, _: &Context<Self>) {
        app_logger(format!("[Asusd::epp_policy] AsusPlatformProfileGet"));
        self.update_platform_profile(AsusPlatformResult {
            operation: AsusPlatformOperation::Get,
            status: StatusOperationPiece::Success,
        })
        .await;
    }
}
#[async_trait]
impl Notifiable<AsusPlatformProfileSet> for AsusPlatformActor {
    async fn notify(&mut self, msg: AsusPlatformProfileSet, _: &Context<Self>) {
        app_logger(format!(
            "[Asusd::epp_policy] AsusPlatformProfileSet: {:#?}",
            msg.platform_profile
        ));

        if self.platform_profile == Some(msg.platform_profile) {
            return;
        }

        if let Err(e) = self.utils.set_platform_profile(msg.platform_profile).await {
            app_logger(format!(
                "[AsusPlatform] Failed to set platform profile: {}",
                e
            ));
            self.send_signal(AsusPlatformResult {
                operation: AsusPlatformOperation::Set,
                status: StatusOperationPiece::Error,
            });
        }
        self.update_platform_profile(AsusPlatformResult {
            operation: AsusPlatformOperation::Set,
            status: StatusOperationPiece::Success,
        })
        .await;
    }
}

pub async fn create_asus_platform_profile_actor() {
    match AsusPlatformProfileUtils::new().await {
        Ok(utils) => {
            // Actor platform
            let platform_context = Context::<AsusPlatformActor>::new();
            let platform_addr = platform_context.address();
            let actor = AsusPlatformActor::new(platform_addr, utils).await;
            actor.send_signal(AsusPlatformResult {
                operation: AsusPlatformOperation::Init,
                status: StatusOperationPiece::Success,
            });
            app_logger(format!("[AsusPlatform] actor created"));
            spawn(platform_context.run(actor));
        }
        Err(e) => {
            app_logger(format!("[AsusPlatform] Failed to create actor: {}", e));
        }
    }
}
