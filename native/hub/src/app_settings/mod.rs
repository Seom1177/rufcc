mod signals;

use async_trait::async_trait;
use messages::prelude::{Actor, Address, Context, Notifiable};
use rinf::{DartSignal, RustSignal};
use tokio::spawn;
use tokio::task::JoinSet;

use crate::app_settings::signals::{AppSettingsSignal, SetAppSettings, ThemeMode};

pub struct AppSettingsActor {
    mode: ThemeMode,
    accent_color: u32,
    is_system_language: bool,
    language: String,
    _owned_tasks: JoinSet<()>,
}

impl Actor for AppSettingsActor {}

impl AppSettingsActor {
    pub fn new(self_addr: Address<Self>) -> Self {
        let mut _owned_tasks = JoinSet::new();
        _owned_tasks.spawn(Self::listen_to_dart(self_addr));

        // Initial state
        let mode = ThemeMode::System;
        let accent_color = 0xFF3F51B5;
        let is_system_language = true;
        let language = "en".to_string();

        Self {
            mode,
            accent_color,
            is_system_language,
            language: language.clone(),
            _owned_tasks,
        }
    }

    fn send_signal(&self) {
        AppSettingsSignal {
            mode: self.mode,
            accent_color: self.accent_color,
            is_system_language: self.is_system_language,
            language: self.language.clone(),
        }
        .send_signal_to_dart();
    }

    async fn listen_to_dart(mut self_addr: Address<Self>) {
        let receiver = SetAppSettings::get_dart_signal_receiver();
        while let Some(signal_pack) = receiver.recv().await {
            let _ = self_addr.notify(signal_pack.message).await;
        }
    }
}

#[async_trait]
impl Notifiable<SetAppSettings> for AppSettingsActor {
    async fn notify(&mut self, msg: SetAppSettings, _: &Context<Self>) {
        self.mode = msg.mode;
        self.accent_color = msg.accent_color;
        self.is_system_language = msg.is_system_language;
        self.language = msg.language;

        self.send_signal();
    }
}

/// Creates and spawns the actors in the async system.
pub async fn create_app_settings_actors() {
    // Actor app settings
    let app_settings_context = Context::new();
    let app_settings_addr = app_settings_context.address();
    spawn(app_settings_context.run(AppSettingsActor::new(app_settings_addr)));
}
