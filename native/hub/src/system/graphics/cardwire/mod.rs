use crate::{
    core::{enums::StatusOperationPiece, error::app_logger},
    system::graphics::{
        cardwire::{signal::*, utils::CardwireUtils},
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

pub mod dbus;
mod signal;
pub mod utils;

struct CardwireGraphicsActor {
    pub utils: CardwireUtils,
    pub gpu_mode: GpuMode,
    pub list_gpus: Vec<CardwireGraphicsPiece>,
    _owned_tasks: JoinSet<()>,
}

impl Actor for CardwireGraphicsActor {}

impl CardwireGraphicsActor {
    pub async fn new(_addr: Address<Self>, utils: CardwireUtils) -> Self {
        let mut _owned_tasks = JoinSet::new();
        _owned_tasks.spawn(Self::listen_to_dart(_addr));

        let gpu_mode = match utils.get_mode().await {
            Ok(mode) => mode,
            Err(e) => {
                app_logger(format!("[CardwireActor] Error getting mode: {}", e));
                GpuMode::Error
            }
        };

        let list_gpus = match utils.list_gpus().await {
            Ok(gpus) => gpus,
            Err(e) => {
                app_logger(format!("[CardwireActor] Error listing gpus: {}", e));
                Vec::new()
            }
        };

        Self {
            gpu_mode,
            list_gpus,
            utils,
            _owned_tasks,
        }
    }

    async fn update_gpus(&mut self, last_op: GraphicsResult) {
        self.gpu_mode = match self.utils.get_mode().await {
            Ok(mode) => mode,
            Err(e) => {
                app_logger(format!("[CardwireActor] Error updating mode: {}", e));
                GpuMode::Error
            }
        };

        self.list_gpus = match self.utils.list_gpus().await {
            Ok(gpus) => gpus,
            Err(e) => {
                app_logger(format!("[CardwireActor] Error listing gpus: {}", e));
                Vec::new()
            }
        };

        self.send_signal(last_op);
    }

    fn send_signal(&self, last_op: GraphicsResult) {
        CardwireGraphicsSignal {
            gpu_mode: self.gpu_mode,
            list_gpus: self.list_gpus.clone(),
            last_operation: last_op,
        }
        .send_signal_to_dart();
    }

    async fn listen_to_dart(mut self_addr: Address<Self>) {
        let set_mode_receiver = CardwireGraphicsSetMode::get_dart_signal_receiver();
        let get_mode_receiver = CardwireGraphicsGetMode::get_dart_signal_receiver();
        let set_gpu_block_receiver = CardwireGraphicsSetGpuBlock::get_dart_signal_receiver();

        loop {
            tokio::select! {
                Some(signal_pack) = set_mode_receiver.recv() => {
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                Some(signal_pack) = get_mode_receiver.recv() => {
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                Some(signal_pack) = set_gpu_block_receiver.recv() => {
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                else => break,
            }
        }
    }
}

#[async_trait]
impl Notifiable<CardwireGraphicsGetMode> for CardwireGraphicsActor {
    async fn notify(&mut self, _: CardwireGraphicsGetMode, _: &Context<Self>) {
        self.update_gpus(GraphicsResult {
            operation: GraphicsOperation::Get,
            status: StatusOperationPiece::Success,
        })
        .await;
    }
}

#[async_trait]
impl Notifiable<CardwireGraphicsSetMode> for CardwireGraphicsActor {
    async fn notify(&mut self, msg: CardwireGraphicsSetMode, _: &Context<Self>) {
        match self.utils.set_mode(msg.gpu_mode).await {
            Ok(_) => {
                self.update_gpus(GraphicsResult {
                    operation: GraphicsOperation::Set,
                    status: StatusOperationPiece::Success,
                })
                .await;
            }
            Err(e) => {
                app_logger(format!("[CardwireActor] Failed to set mode: {}", e));
                self.send_signal(GraphicsResult {
                    operation: GraphicsOperation::Set,
                    status: StatusOperationPiece::Error,
                });
            }
        }
    }
}

#[async_trait]
impl Notifiable<CardwireGraphicsSetGpuBlock> for CardwireGraphicsActor {
    async fn notify(&mut self, msg: CardwireGraphicsSetGpuBlock, _: &Context<Self>) {
        match self.utils.block_gpu(msg.id_gpu, msg.block).await {
            Ok(_) => {
                self.update_gpus(GraphicsResult {
                    operation: GraphicsOperation::Set,
                    status: StatusOperationPiece::Success,
                })
                .await;
            }
            Err(e) => {
                app_logger(format!("[CardwireActor] Failed to set mode: {}", e));
                self.send_signal(GraphicsResult {
                    operation: GraphicsOperation::Set,
                    status: StatusOperationPiece::Error,
                });
            }
        }
    }
}

pub async fn create_cardwire_graphics_actor() {
    match CardwireUtils::new().await {
        Ok(utils) => {
            let context = Context::new();
            let addr = context.address();
            let actor = CardwireGraphicsActor::new(addr, utils).await;
            actor.send_signal(GraphicsResult {
                operation: GraphicsOperation::Init,
                status: StatusOperationPiece::Success,
            });
            spawn(context.run(actor));
            app_logger("[CardwireActor] Actor created successfully".to_string());
        }
        Err(e) => {
            app_logger(format!("[CardwireActor] Failed to create actor: {}", e));
        }
    }
}
