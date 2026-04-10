// If you are reading this, yes this is slop, blame me if it fails (skill issue with rust, sorry)

mod signals;
mod utils;

use std::sync::LazyLock;

use async_trait::async_trait;
use image::GenericImageView;
use ksni::{Tray, TrayMethods};
use messages::{
    actor::Actor,
    prelude::{Address, Context, Notifiable},
};
use rinf::{DartSignal, RustSignal};
use tokio::{spawn, task::JoinSet};

use crate::{core::error::app_logger, system::systray::{
    signals::*,
    utils::check_systray_support,
}};

/// Application tray icon loaded once at compile time from the Flutter assets
/// directory and converted from RGBA to the ARGB format required by the
/// StatusNotifierItem specification.
static TRAY_ICON: LazyLock<ksni::Icon> = LazyLock::new(|| {
    let img = image::load_from_memory_with_format(
        include_bytes!("../../../../../assets/images/tray_icon.png"),
        image::ImageFormat::Png,
    )
    .expect("valid tray icon");
    let (width, height) = img.dimensions();
    let mut data = img.into_rgba8().into_vec();
    assert_eq!(data.len() % 4, 0);
    // Convert each pixel from RGBA → ARGB (network byte order).
    for pixel in data.chunks_exact_mut(4) {
        pixel.rotate_right(1);
    }
    ksni::Icon {
        width: width as i32,
        height: height as i32,
        data,
    }
});

/// Concrete implementation of the [`ksni::Tray`] trait that defines the
/// appearance and behaviour of the Rufcc system tray icon.
///
/// Menu item labels are stored as fields so they can be updated at runtime
/// when the application language changes (see [`SystrayActor`]).
#[derive(Debug)]
struct RufccTray {
    /// Localized label for the "Show window" menu entry.
    title_show: String,
    /// Localized label for the "Exit application" menu entry.
    title_exit: String,
}

impl Tray for RufccTray {
    fn id(&self) -> String {
        "rufcc_tray".into()
    }

    /// Provides the custom application icon as an ARGB pixmap.
    fn icon_pixmap(&self) -> Vec<ksni::Icon> {
        vec![TRAY_ICON.clone()]
    }

    fn title(&self) -> String {
        "Rufcc".into()
    }

    /// Builds the right-click context menu with localized labels.
    ///
    /// Each item sends a [`TrayActionSignal`] back to Dart when activated.
    fn menu(&self) -> Vec<ksni::MenuItem<Self>> {
        use ksni::menu::*;
        vec![
            StandardItem {
                label: self.title_show.clone(),
                activate: Box::new(|_| {
                    TrayActionSignal {
                        action: TrayAction::Show,
                    }
                    .send_signal_to_dart();
                }),
                ..Default::default()
            }
            .into(),
            ksni::MenuItem::Separator,
            StandardItem {
                label: self.title_exit.clone(),
                activate: Box::new(|_| {
                    TrayActionSignal {
                        action: TrayAction::Exit,
                    }
                    .send_signal_to_dart();
                }),
                ..Default::default()
            }
            .into(),
        ]
    }
}

// ---------------------------------------------------------------------------
// Actor
// ---------------------------------------------------------------------------

/// Message-based actor that owns the ksni tray lifetime and reacts to
/// signals arriving from the Flutter (Dart) side.
///
/// On creation it checks D-Bus for StatusNotifierItem support and reports
/// the result to Dart via [`SystraySignal`]. It then waits for
/// [`SetSystray`] signals to spawn, update, or shut down the tray icon.
pub struct SystrayActor {
    /// Whether the host system supports SNI tray icons.
    is_supported: bool,
    /// Whether the tray is currently enabled (mirrors the Dart-side preference).
    is_enabled: bool,
    /// Handle to the running ksni service; `None` when the tray is inactive.
    tray_handle: Option<ksni::Handle<RufccTray>>,
    /// Background tasks owned by this actor (e.g. Dart signal listener).
    _owned_tasks: JoinSet<()>,
}

impl Actor for SystrayActor {}

impl SystrayActor {
    /// Creates and returns a new actor.
    ///
    /// Spawns the Dart signal listener and checks D-Bus for tray support.
    /// The tray is **not** spawned here; it waits for the first
    /// [`SetSystray`] signal from Dart.
    pub async fn new(self_addr: Address<Self>) -> Self {
        let mut _owned_tasks = JoinSet::new();
        _owned_tasks.spawn(Self::listen_to_dart(self_addr.clone()));

        let is_supported = check_systray_support().await;
        let is_enabled = false;

        Self {
            is_supported,
            is_enabled,
            tray_handle: None,
            _owned_tasks,
        }
    }

    /// Listens for [`SetSystray`] signals from Dart and forwards them
    /// as notifications to the actor.
    async fn listen_to_dart(mut self_addr: Address<Self>) {
        let set_enabled_receiver = SetSystray::get_dart_signal_receiver();

        loop {
            tokio::select! {
                Some(signal_pack) = set_enabled_receiver.recv() => {
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                else => break,
            }
        }
    }

    /// Sends the current tray state back to Dart.
    fn send_state_to_dart(&self) {
        SystraySignal {
            is_supported: self.is_supported,
            is_enabled: self.is_enabled,
        }
        .send_signal_to_dart();
    }
}

#[async_trait]
impl Notifiable<SetSystray> for SystrayActor {
    /// Handles a [SetSystray] message from Dart.
    ///
    /// - **Enable (first time)**: Spawns a new ksni tray with the provided
    ///   localized menu labels.
    /// - **Enable (already running)**: Updates the existing tray's menu labels
    ///   to reflect a language change.
    /// - **Disable**: Shuts down the ksni tray icon and removes it from the
    ///   system tray.
    async fn notify(&mut self, msg: SetSystray, _: &Context<Self>) {
        app_logger(format!("[systray] SetSystray: {}", msg.enabled));
        self.is_enabled = msg.enabled;

        if self.is_enabled {
            if self.tray_handle.is_none() && self.is_supported {
                let tray = RufccTray {
                    title_show: msg.title_show.clone(),
                    title_exit: msg.title_exit.clone(),
                };
                if let Ok(handle) = tray.spawn().await {
                    self.tray_handle = Some(handle);
                } else {
                    app_logger(format!("[systray] Failed to spawn ksni tray"));
                }
            } else if let Some(handle) = &self.tray_handle {
                // Language changed while the tray is active — update labels.
                handle
                    .update(|tray: &mut RufccTray| {
                        tray.title_show = msg.title_show.clone();
                        tray.title_exit = msg.title_exit.clone();
                    })
                    .await;
            }
        } else if let Some(handle) = self.tray_handle.take() {
            handle.shutdown().await;
        }

        self.send_state_to_dart();
    }
}

/// Entry point that creates and runs the [SystrayActor].
///
/// Called once during application startup. The actor lives for the entire
/// lifetime of the Rust runtime.
pub async fn create_systray_actors() {
    let systray_context = Context::new();
    let systray_addr = systray_context.address();
    let actor = SystrayActor::new(systray_addr).await;
    actor.send_state_to_dart();
    spawn(systray_context.run(actor));
}
