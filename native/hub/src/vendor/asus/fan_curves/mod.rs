use async_trait::async_trait;
use messages::{actor::Actor, prelude::{Address, Context, Notifiable}};
use rinf::{DartSignal, RustSignal};
use tokio::{spawn, task::JoinSet};

use crate::{core::error::ReportError, vendor::asus::{fan_curves::{pieces::CurveDataPiece, signals::*, utils::*}, platform::{enums::RufPlatformProfile, platform_profile::utils::get_platform_profile}}};

mod utils;
mod signals;
mod pieces;

struct FanCurvesAsusActor {
    pub fans_curves: Option<Vec<CurveDataPiece>>,
    pub profile: RufPlatformProfile,
    _owned_tasks: JoinSet<()>,
}

impl Actor for FanCurvesAsusActor {}

impl FanCurvesAsusActor {
    pub async fn new(_addr: Address<Self>) -> Self {
        let mut _owned_tasks = JoinSet::new();
        _owned_tasks.spawn(Self::listen_to_dart(_addr));

        // get current profile
        let profile = get_platform_profile().await.unwrap_or(RufPlatformProfile::Balanced);

        Self {
            fans_curves: get_fan_curve_data(profile).await.report_with_context("[FanCurvesAsus] Failed to get fan curve data for profile performance"),
            profile,
            _owned_tasks,
        }
    }

    async fn update_curve(&mut self, profile: RufPlatformProfile) {
        let curve_data = get_fan_curve_data(profile).await.report_with_context(&format!("[FanCurvesAsus] Failed to get fan curve data for profile {:?}", profile));
        self.fans_curves = curve_data;
        self.send_signal();
    }

    fn send_signal(&self) {
        FanCurvesAsusSignal {
            fans_curves: self.fans_curves.clone(),
            profile: self.profile,
        }
        .send_signal_to_dart();
    }

    async fn listen_to_dart(mut self_addr: Address<Self>) {
        let get_resiver = GetFanCurvesAsus::get_dart_signal_receiver();
        let reset_resiver = ResetFanCurvesDefaultAsus::get_dart_signal_receiver();
        let set_resiver = SetFanCurveAsus::get_dart_signal_receiver();

        loop {
            tokio::select! {
                Some(signal_pack) = get_resiver.recv() => {
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                Some(signal_pack) = reset_resiver.recv() => {
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                Some(signal_pack) = set_resiver.recv() => {
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                else => break,
            }
        }
    }
}
#[async_trait]
impl Notifiable<GetFanCurvesAsus> for FanCurvesAsusActor {
    async fn notify(&mut self, msg: GetFanCurvesAsus, _: &Context<Self>) {
        self.update_curve(msg.profile).await;
    }
}

#[async_trait]
impl Notifiable<ResetFanCurvesDefaultAsus> for FanCurvesAsusActor {
    async fn notify(&mut self, msg: ResetFanCurvesDefaultAsus, _: &Context<Self>) {
        let _ = set_curves_to_defaults(msg.profile)
            .await
            .report_with_context("[FanCurvesAsus] Failed to set curves to defaults");

        self.update_curve(msg.profile).await;
    }
}

#[async_trait]
impl Notifiable<SetFanCurveAsus> for FanCurvesAsusActor {
    async fn notify(&mut self, msg: SetFanCurveAsus, _: &Context<Self>) {
        let _ = set_fan_curve(msg.profile, msg.curve_data)
            .await
            .report_with_context("[FanCurvesAsus] Failed to set fan curve");

        self.update_curve(msg.profile).await;
    }
}

pub async fn create_asus_fan_curves_actors() {
    let platform_context = Context::new();
    let platform_addr = platform_context.address();
    let actor = FanCurvesAsusActor::new(platform_addr).await;
    actor.send_signal();
    spawn(platform_context.run(actor));
}