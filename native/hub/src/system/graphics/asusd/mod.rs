use crate::{
    core::{enums::StatusOperationPiece, error::app_logger},
    system::graphics::{
        asusd::{signal::AsusdGraphicsSignal, utils::AsusGpuUtils},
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
    pub queued_gpu_value: bool,
    pub last_operation: GraphicsResult,
    _owned_tasks: JoinSet<()>,
}

impl Actor for AsusdGraphicsActor {}

impl AsusdGraphicsActor {
    pub async fn new(_addr: Address<Self>, utils: AsusGpuUtils) -> Self {
        let mut _owned_tasks = JoinSet::new();
        _owned_tasks.spawn(Self::listen_to_dart(_addr));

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
                    false
                }
            },
            utils,
            last_operation: GraphicsResult {
                operation: GraphicsOperation::Init,
                status: StatusOperationPiece::Success,
            },
            _owned_tasks,
        }
    }

    async fn update_gpus(&mut self, last_op: GraphicsResult) {
        match self.utils.get_mode().await {
            Ok(gpu_mode_bios) => {
                self.gpu_mode_bios = gpu_mode_bios;
                self.send_signal(last_op);
            }
            Err(e) => {
                app_logger(format!("[GraphicsActor] Error updating: {}", e));
                self.send_signal(GraphicsResult {
                    operation: GraphicsOperation::Update,
                    status: StatusOperationPiece::Error,
                });
            }
        }
    }

    fn send_signal(&self, last_op: GraphicsResult) {
        AsusdGraphicsSignal {
            gpu_mode_bios: self.gpu_mode_bios,
            queued_gpu_value: self.queued_gpu_value,
            last_operation: last_op,
        }
        .send_signal_to_dart();
    }

    async fn listen_to_dart(mut self_addr: Address<Self>) {}
}

pub async fn create_asusd_graphics_actor() {
    // find gpus
    let gpus: Vec<Gpu> = Vec::new();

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
