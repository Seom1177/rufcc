use async_trait::async_trait;
use messages::{
    actor::Actor,
    prelude::{Address, Context, Notifiable},
};
use rinf::{DartSignal, RustSignal};
use tokio::{spawn, task::JoinSet};

use crate::{
    core::{enums::StatusOperationPiece, error::app_logger},
    vendor::asus::{
        fan_curves::{pieces::CurveDataPiece, signals::*, utils::*},
        platform::enums::RufPlatformProfile,
    },
};

mod pieces;
mod signals;
mod utils;

struct AsusFanCurvesActor {
    pub utils: AsusFanCurvesUtils,
    pub fans_curves: Option<Vec<CurveDataPiece>>,
    pub profile: RufPlatformProfile,
    _owned_tasks: JoinSet<()>,
}

impl Actor for AsusFanCurvesActor {}

impl AsusFanCurvesActor {
    pub async fn new(_addr: Address<Self>, utils: AsusFanCurvesUtils) -> Self {
        let mut _owned_tasks = JoinSet::new();
        _owned_tasks.spawn(Self::listen_to_dart(_addr));
        let profile = RufPlatformProfile::Balanced;

        Self {
            utils: utils.clone(),
            fans_curves: match utils.get_fan_curve_data(profile).await {
                Ok(v) => Some(v),
                Err(e) => {
                    app_logger(format!(
                        "[FanCurvesAsus] Failed to get fan curve data for profile {:?} with error {}",
                        profile, e,
                    ));
                    None
                }
            },
            profile,
            _owned_tasks,
        }
    }

    async fn update_curve(&mut self, last_op: AsusFanCurvesResult) {
        match self.utils.get_fan_curve_data(self.profile).await {
            Ok(curve_data) => {
                self.fans_curves = Some(curve_data);
                self.send_signal(last_op);
            }
            Err(e) => {
                app_logger(format!("[FanCurvesAsus] Error updating: {}", e));
                self.send_signal(AsusFanCurvesResult {
                    operation: AsusFanCurvesOperation::Update,
                    status: StatusOperationPiece::Error,
                });
            }
        }
    }

    fn send_signal(&self, last_op: AsusFanCurvesResult) {
        AsusFanCurvesSignal {
            last_operation: last_op,
            fans_curves: self.fans_curves.clone(),
            profile: self.profile,
        }
        .send_signal_to_dart();
    }

    async fn listen_to_dart(mut self_addr: Address<Self>) {
        let get_receiver = AsusFanGetCurves::get_dart_signal_receiver();
        let reset_receiver = AsusFanResetCurvesDefault::get_dart_signal_receiver();
        let set_receiver = AsusFanSetCurve::get_dart_signal_receiver();
        let set_to_all_receiver = AsusFanSetCurveToAll::get_dart_signal_receiver();

        loop {
            tokio::select! {
                Some(signal_pack) = get_receiver.recv() => {
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                Some(signal_pack) = reset_receiver.recv() => {
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                Some(signal_pack) = set_receiver.recv() => {
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                Some(signal_pack) = set_to_all_receiver.recv() => {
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
        app_logger(format!(
            "[FanCurvesAsus] AsusFanGetCurves, profile: {:#?}",
            msg.profile
        ));
        // change profile
        self.profile = msg.profile;
        self.update_curve(AsusFanCurvesResult {
            operation: AsusFanCurvesOperation::Get,
            status: StatusOperationPiece::Success,
        })
        .await;
    }
}

#[async_trait]
impl Notifiable<AsusFanResetCurvesDefault> for AsusFanCurvesActor {
    async fn notify(&mut self, _: AsusFanResetCurvesDefault, _: &Context<Self>) {
        app_logger(format!("[FanCurvesAsus] AsusFanResetCurvesDefault"));
        if let Err(e) = self.utils.set_curves_to_defaults(self.profile).await {
            app_logger(format!(
                "[FanCurvesAsus] Failed to set curves to defaults: {:?}",
                e
            ));
            self.send_signal(AsusFanCurvesResult {
                operation: AsusFanCurvesOperation::Reset,
                status: StatusOperationPiece::Error,
            });
        }
        self.update_curve(AsusFanCurvesResult {
            operation: AsusFanCurvesOperation::Reset,
            status: StatusOperationPiece::Success,
        })
        .await;
    }
}

#[async_trait]
impl Notifiable<AsusFanSetCurve> for AsusFanCurvesActor {
    async fn notify(&mut self, msg: AsusFanSetCurve, _: &Context<Self>) {
        // I dont think any user can set a value if the fan doesnt exist, but leave this as reference
        // let is_present = self.fans_curves.as_ref().map_or(false, |curves| {
        //     curves.iter().any(|c| c.fan == msg.curve_data.fan)
        // });
        // if is_present {
        //     let result = set_fan_curve(self.profile, msg.curve_data).await;
        // }
        app_logger(format!(
            "[FanCurvesAsus] AsusFanSetCurve: {:#?}",
            msg.curve_data
        ));

        match self
            .utils
            .set_fan_curve(self.profile, msg.curve_data.clone())
            .await
        {
            Ok(_) => {
                self.update_curve(AsusFanCurvesResult {
                    operation: AsusFanCurvesOperation::Set,
                    status: StatusOperationPiece::Success,
                })
                .await;
            }
            Err(e) => {
                app_logger(format!(
                    "[FanCurvesAsus] Failed to set curve: {:#?}, Error: {:?}",
                    msg.curve_data, e
                ));
                self.send_signal(AsusFanCurvesResult {
                    operation: AsusFanCurvesOperation::Set,
                    status: StatusOperationPiece::Error,
                });
            }
        }
    }
}

#[async_trait]
impl Notifiable<AsusFanSetCurveToAll> for AsusFanCurvesActor {
    async fn notify(&mut self, msg: AsusFanSetCurveToAll, _: &Context<Self>) {
        app_logger(format!(
            "[FanCurvesAsus] AsusFanSetCurveToAll: enabled: {}, pwd: {:#?}, temp: {:#?}",
            msg.enabled, msg.pwm, msg.temp
        ));
        let mut error_count = 0;
        if let Some(ref current_curves) = self.fans_curves {
            for curve_info in current_curves {
                let new_curve = CurveDataPiece {
                    fan: curve_info.fan.clone(),
                    pwm: msg.pwm,
                    temp: msg.temp,
                    enabled: msg.enabled,
                };
                match self
                    .utils
                    .set_fan_curve(self.profile, new_curve.clone())
                    .await
                {
                    Ok(_) => {}
                    Err(e) => {
                        app_logger(format!(
                            "[FanCurvesAsus] Failed to set curve: {:#?}, Error: {:?}",
                            new_curve, e
                        ));
                        error_count += 1;
                    }
                }
            }
        }

        if error_count > 0 {
            self.update_curve(AsusFanCurvesResult {
                operation: AsusFanCurvesOperation::SetToAll,
                status: StatusOperationPiece::Error,
            })
            .await;
            return;
        }
        self.update_curve(AsusFanCurvesResult {
            operation: AsusFanCurvesOperation::SetToAll,
            status: StatusOperationPiece::Success,
        })
        .await;
    }
}

pub async fn create_asus_fan_curves_actors() {
    match AsusFanCurvesUtils::new().await {
        Ok(utils) => {
            let platform_context = Context::new();
            let platform_addr = platform_context.address();
            let actor = AsusFanCurvesActor::new(platform_addr, utils).await;
            actor.send_signal(AsusFanCurvesResult {
                operation: AsusFanCurvesOperation::Init,
                status: StatusOperationPiece::Success,
            });
            app_logger(format!("[FanCurvesAsus] actor created"));
            spawn(platform_context.run(actor));
        }
        Err(e) => {
            app_logger(format!("[FanCurvesAsus] Failed to create utils: {}", e));
        }
    }
}
