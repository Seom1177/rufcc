use crate::signals::theme::{AppThemeSignal, SetAppTheme, ThemeMode};
use async_trait::async_trait;
use messages::prelude::{Actor, Address, Context, Notifiable};
use rinf::{DartSignal, RustSignal};
use tokio::task::JoinSet;

pub struct ThemeActor {
    mode: ThemeMode,
    accent_color: u32,
    _owned_tasks: JoinSet<()>,
}

impl Actor for ThemeActor {}

impl ThemeActor {
    pub fn new(self_addr: Address<Self>) -> Self {
        let mut _owned_tasks = JoinSet::new();
        _owned_tasks.spawn(Self::listen_to_dart(self_addr));

        // Initial state
        let mode = ThemeMode::System;
        let accent_color = 0xFF2196F3; // Default blue (Colors.blue in Flutter is 0xFF2196F3)

        // Send initial state to Dart immediately
        // Note: This might be sent before Dart is ready to listen if not careful,
        // but Rinf usually handles the initial state well via latestRustSignal.
        AppThemeSignal {
            mode,
            is_dark: false,
            accent_color,
        }
        .send_signal_to_dart();

        ThemeActor {
            mode,
            accent_color,
            _owned_tasks,
        }
    }

    async fn listen_to_dart(mut self_addr: Address<Self>) {
        let receiver = SetAppTheme::get_dart_signal_receiver();
        while let Some(signal_pack) = receiver.recv().await {
            let _ = self_addr.notify(signal_pack.message).await;
        }
    }
}

#[async_trait]
impl Notifiable<SetAppTheme> for ThemeActor {
    async fn notify(&mut self, msg: SetAppTheme, _: &Context<Self>) {
        self.mode = msg.mode;
        self.accent_color = msg.accent_color;

        AppThemeSignal {
            mode: self.mode,
            is_dark: match self.mode {
                ThemeMode::Dark => true,
                _ => false,
            },
            accent_color: self.accent_color,
        }
        .send_signal_to_dart();
    }
}
