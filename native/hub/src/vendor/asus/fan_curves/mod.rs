use async_trait::async_trait;
use messages::{
    actor::Actor,
    prelude::{Address, Context, Notifiable},
};
use rinf::{DartSignal, RustSignal};
use tokio::{spawn, task::JoinSet};

use crate::{
    core::error::ReportError,
    vendor::asus::{
        fan_curves::{pieces::CurveDataPiece, signals::*, utils::*},
        platform::enums::RufPlatformProfile,
    },
};

mod pieces;
mod signals;
mod utils;

struct AsusFanCurvesActor {
    pub fans_curves: Option<Vec<CurveDataPiece>>,
    pub profile: RufPlatformProfile,
    _owned_tasks: JoinSet<()>,
}

impl Actor for AsusFanCurvesActor {}

impl AsusFanCurvesActor {
    pub async fn new(_addr: Address<Self>) -> Self {
        let mut _owned_tasks = JoinSet::new();
        _owned_tasks.spawn(Self::listen_to_dart(_addr));
        let profile = RufPlatformProfile::Balanced;

        Self {
            fans_curves: get_fan_curve_data(profile)
                .await
                .report_with_context(&format!(
                    "[FanCurvesAsus] Failed to get fan curve data for profile {:?}",
                    profile
                )),
            profile,
            _owned_tasks,
        }
    }

    async fn update_curve(&mut self, profile: RufPlatformProfile) {
        let curve_data = get_fan_curve_data(profile)
            .await
            .report_with_context(&format!(
                "[FanCurvesAsus] Failed to get fan curve data for profile {:?}",
                profile
            ));
        self.fans_curves = curve_data;
        self.profile = profile;
        self.send_signal();
    }

    fn send_signal(&self) {
        AsusFanCurvesSignal {
            fans_curves: self.fans_curves.clone(),
            profile: self.profile,
        }
        .send_signal_to_dart();
    }

    async fn listen_to_dart(mut self_addr: Address<Self>) {
        let get_resiver = AsusFanGetCurves::get_dart_signal_receiver();
        let reset_resiver = AsusFanResetCurvesDefault::get_dart_signal_receiver();
        let set_resiver = AsusFanSetCurve::get_dart_signal_receiver();
        let set_to_all_resiver = AsusFanSetCurveToAll::get_dart_signal_receiver();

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
                Some(signal_pack) = set_to_all_resiver.recv() => {
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                else => break,
            }
        }
    }
}
#[async_trait]
impl Notifiable<AsusFanGetCurves> for AsusFanCurvesActor {
    async fn notify(&mut self, msg: AsusFanGetCurves, _: &Context<Self>) {
        self.update_curve(msg.profile).await;
    }
}

#[async_trait]
impl Notifiable<AsusFanResetCurvesDefault> for AsusFanCurvesActor {
    async fn notify(&mut self, _: AsusFanResetCurvesDefault, _: &Context<Self>) {
        let _ = set_curves_to_defaults(self.profile)
            .await
            .report_with_context("[FanCurvesAsus] Failed to set curves to defaults");

        self.update_curve(self.profile).await;
    }
}

#[async_trait]
impl Notifiable<AsusFanSetCurve> for AsusFanCurvesActor {
    async fn notify(&mut self, msg: AsusFanSetCurve, _: &Context<Self>) {
        if self.profile != self.profile || self.fans_curves.is_none() {
            self.update_curve(self.profile).await;
        }

        let is_present = self.fans_curves.as_ref().map_or(false, |curves| {
            curves.iter().any(|c| c.fan == msg.curve_data.fan)
        });

        if is_present {
            let _ = set_fan_curve(self.profile, msg.curve_data)
                .await
                .report_with_context("[FanCurvesAsus] Failed to set fan curve");
        }

        self.update_curve(self.profile).await;
    }
}

#[async_trait]
impl Notifiable<AsusFanSetCurveToAll> for AsusFanCurvesActor {
    async fn notify(&mut self, msg: AsusFanSetCurveToAll, _: &Context<Self>) {
        if self.profile != self.profile || self.fans_curves.is_none() {
            self.update_curve(self.profile).await;
        }

        if let Some(ref current_curves) = self.fans_curves {
            for curve_info in current_curves {
                let new_curve = CurveDataPiece {
                    fan: curve_info.fan.clone(),
                    pwm: msg.pwm,
                    temp: msg.temp,
                    enabled: msg.enabled,
                };
                let _ = set_fan_curve(self.profile, new_curve)
                    .await
                    .report_with_context(&format!(
                        "[FanCurvesAsus] Failed to set fan curve for {:?}",
                        curve_info.fan
                    ));
            }
        }

        self.update_curve(self.profile).await;
    }
}

pub async fn create_asus_fan_curves_actors() {
    let platform_context = Context::new();
    let platform_addr = platform_context.address();
    let actor = AsusFanCurvesActor::new(platform_addr).await;
    actor.send_signal();
    spawn(platform_context.run(actor));
}
