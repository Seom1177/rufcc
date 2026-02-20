mod signal;
pub mod utils;

use async_trait::async_trait;
use messages::actor::Actor;
use messages::prelude::{Address, Context, Notifiable};
use rinf::{DartSignal, RustSignal};
use tokio::spawn;
use tokio::task::JoinSet;

use crate::core::error::ReportError;
use crate::vendor::asus::platform::enums::RufPlatformProfile;
use crate::vendor::asus::platform::platform_profile::signal::{
    AsusPlatformSignal, GetAsusPlatformProfile, SetAsusPlatformProfile,
};
use crate::vendor::asus::platform::platform_profile::utils::*;

pub struct AsusPlatformActor {
    platform_profile: Option<RufPlatformProfile>,
    _owned_tasks: JoinSet<()>,
}

impl Actor for AsusPlatformActor {}

impl AsusPlatformActor {
    pub async fn new(_addr: Address<Self>) -> Self {
        let mut _owned_tasks = JoinSet::new();
        _owned_tasks.spawn(Self::listen_to_dart(_addr));

        let platform_profile = get_platform_profile()
            .await
            .report_with_context("[AsusPlatform] Failed to get platform profile");

        Self {
            platform_profile,
            _owned_tasks,
        }
    }

    async fn listen_to_dart(mut self_addr: Address<Self>) {
        let set_resiver = SetAsusPlatformProfile::get_dart_signal_receiver();
        let get_resiver = GetAsusPlatformProfile::get_dart_signal_receiver();

        loop {
            tokio::select! {
                Some(signal_pack) = set_resiver.recv() => {
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                Some(signal_pack) = get_resiver.recv() => {
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                else => break,
            }
        }
    }

    fn send_signal(&self) {
        AsusPlatformSignal {
            platform_profile: self.platform_profile,
        }
        .send_signal_to_dart();
    }
}

#[async_trait]
impl Notifiable<SetAsusPlatformProfile> for AsusPlatformActor {
    async fn notify(&mut self, msg: SetAsusPlatformProfile, _: &Context<Self>) {
        if self.platform_profile == Some(msg.platform_profile) {
            return;
        }
        let _ = set_platform_profile(msg.platform_profile)
            .await
            .report_with_context("[AsusPlatform] Failed to set platform profile");
        self.platform_profile = get_platform_profile()
            .await
            .report_with_context("[AsusPlatform] Failed to get platform profile");
        self.send_signal();
    }
}

#[async_trait]
impl Notifiable<GetAsusPlatformProfile> for AsusPlatformActor {
    async fn notify(&mut self, _: GetAsusPlatformProfile, _: &Context<Self>) {
        let platform_profile = get_platform_profile()
            .await
            .report_with_context("[AsusPlatform] Failed to get platform profile");
        if self.platform_profile == platform_profile {
            return;
        }
        self.platform_profile = platform_profile;
        self.send_signal();
    }
}

pub async fn create_asus_platform_profile_actor() {
    // Actor platform
    let platform_context = Context::<AsusPlatformActor>::new();
    let platform_addr = platform_context.address();
    let actor = AsusPlatformActor::new(platform_addr).await;
    actor.send_signal();
    spawn(platform_context.run(actor));
}
