use crate::{
    core::{enums::StatusOperationPiece, error::app_logger},
    system::graphics::{
        asusd::{signal::*, utils::AsusGpuUtils},
        types::*,
    },
};
use async_trait::async_trait;
use messages::{
    actor::Actor,
    prelude::{Address, Context, Notifiable},
};
use rinf::{DartSignal, RustSignal};
use tokio::{spawn, task::JoinSet};

pub mod signal;
pub mod utils;

struct AsusdGraphicsActor {
    pub utils: AsusGpuUtils,
    pub gpu_mode_bios: GpuMode,
    pub queued_gpu_value: GpuMode,
    _owned_tasks: JoinSet<()>,
}

impl Actor for AsusdGraphicsActor {}

impl AsusdGraphicsActor {
    pub async fn new(_addr: Address<Self>, utils: AsusGpuUtils) -> Self {
        let mut _owned_tasks = JoinSet::new();
        _owned_tasks.spawn(Self::listen_to_all(_addr, utils.clone()));

        Self {
            gpu_mode_bios: match utils.get_mode().await {
                Ok(gpu_mode_bios) => gpu_mode_bios,
                Err(e) => {
                    app_logger(format!("[GraphicsActor] Error getting mode: {}", e));
                    GpuMode::Error
                }
            },
            queued_gpu_value: match utils.queued_gpu_value().await {
                Ok(queued_gpu_value) => queued_gpu_value,
                Err(e) => {
                    app_logger(format!(
                        "[GraphicsActor] Error getting queued gpu value: {}",
                        e
                    ));
                    GpuMode::Error
                }
            },
            utils,
            _owned_tasks,
        }
    }

    async fn update_gpus(&mut self, last_op: GraphicsResult) {
        self.gpu_mode_bios = match self.utils.get_mode().await {
            Ok(gpu_mode_bios) => gpu_mode_bios,
            Err(e) => {
                app_logger(format!("[GraphicsActor] Error updating: {}", e));
                self.send_signal(GraphicsResult {
                    operation: GraphicsOperation::Update,
                    status: StatusOperationPiece::Error,
                });
                return;
            }
        };
        self.queued_gpu_value = match self.utils.queued_gpu_value().await {
            Ok(queued_gpu_value) => queued_gpu_value,
            Err(e) => {
                app_logger(format!(
                    "[GraphicsActor] Error getting queued gpu value: {}",
                    e
                ));
                self.send_signal(GraphicsResult {
                    operation: GraphicsOperation::Update,
                    status: StatusOperationPiece::Error,
                });
                return;
            }
        };
        self.send_signal(last_op);
    }

    fn send_signal(&self, last_op: GraphicsResult) {
        AsusdGraphicsSignal {
            gpu_mode_bios: self.gpu_mode_bios,
            queued_gpu_value: self.queued_gpu_value,
            last_operation: last_op,
        }
        .send_signal_to_dart();
    }

    async fn listen_to_all(mut self_addr: Address<Self>, utils: AsusGpuUtils) {
        use futures_util::StreamExt;
        
        let get_receiver = AsusdGraphicsGetMode::get_dart_signal_receiver();
        let set_receiver = AsusdGraphicsSetMode::get_dart_signal_receiver();
        
        let mux_proxy = utils.mux_proxy();
        let dgpu_proxy = utils.dgpu_proxy();

        let mut mux_stream = mux_proxy.receive_queued_gpu_value_changed().await;
        let mut dgpu_stream = dgpu_proxy.receive_queued_gpu_value_changed().await;
        let mut mux_curr_stream = mux_proxy.receive_current_value_changed().await;
        let mut dgpu_curr_stream = dgpu_proxy.receive_current_value_changed().await;

        loop {
            tokio::select! {
                Some(signal_pack) = get_receiver.recv() => {
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                Some(signal_pack) = set_receiver.recv() => {
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                Some(_) = mux_stream.next() => {
                    let _ = self_addr.notify(AsusdGraphicsGetMode {}).await;
                }
                Some(_) = dgpu_stream.next() => {
                    let _ = self_addr.notify(AsusdGraphicsGetMode {}).await;
                }
                Some(_) = mux_curr_stream.next() => {
                    let _ = self_addr.notify(AsusdGraphicsGetMode {}).await;
                }
                Some(_) = dgpu_curr_stream.next() => {
                    let _ = self_addr.notify(AsusdGraphicsGetMode {}).await;
                }
                else => break,
            }
        }
    }
}
#[async_trait]
impl Notifiable<AsusdGraphicsGetMode> for AsusdGraphicsActor {
    async fn notify(&mut self, _: AsusdGraphicsGetMode, _: &Context<Self>) {
        app_logger(format!("[GraphicsActor] AsusGraphicsGetMode"));
        self.update_gpus(GraphicsResult {
            operation: GraphicsOperation::Get,
            status: StatusOperationPiece::Success,
        })
        .await;
    }
}
#[async_trait]
impl Notifiable<AsusdGraphicsSetMode> for AsusdGraphicsActor {
    async fn notify(&mut self, msg: AsusdGraphicsSetMode, _: &Context<Self>) {
        app_logger(format!(
            "[GraphicsActor] AsusGraphicsSetMode: {:#?}",
            msg.gpu_mode_bios
        ));
        match self.utils.set_mode(msg.gpu_mode_bios).await {
            Ok(_) => {
                self.update_gpus(GraphicsResult {
                    operation: GraphicsOperation::Set,
                    status: StatusOperationPiece::Success,
                })
                .await;
            }
            Err(e) => {
                app_logger(format!(
                    "[GraphicsActor] Failed to set mode: {:#?}, Error: {:?}",
                    msg.gpu_mode_bios, e
                ));
                self.send_signal(GraphicsResult {
                    operation: GraphicsOperation::Set,
                    status: StatusOperationPiece::Error,
                });
            }
        }
    }
}

pub async fn create_asusd_graphics_actor() {
    // find gpus
    // let gpus: Vec<Gpu> = Vec::new();

    // utils
    match AsusGpuUtils::new().await {
        Ok(utils) => {
            let platform_context = Context::new();
            let platform_addr = platform_context.address();
            let actor = AsusdGraphicsActor::new(platform_addr, utils).await;
            actor.send_signal(GraphicsResult {
                operation: GraphicsOperation::Init,
                status: StatusOperationPiece::Success,
            });
            app_logger(format!("[GraphicsActor] actor created"));
            spawn(platform_context.run(actor));
        }
        Err(e) => {
            app_logger(format!("[GraphicsActor] Error creating asusd: {}", e));
            return;
        }
    };
}
