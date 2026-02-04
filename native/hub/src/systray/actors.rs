use std::cell::RefCell;
use std::panic;

use async_trait::async_trait;
use gtk::glib;
use messages::prelude::{Actor, Address, Context, Notifiable};
use rinf::{DartSignal, RustSignal};
use tokio::task::JoinSet;
use tray_icon::menu::{Menu, MenuEvent, MenuItem};
use tray_icon::{Icon, TrayIconBuilder};

use crate::systray::signals::{
    SetSystrayEnabled, SystrayAction, SystrayMenuActionSignal, SystrayStateSignal,
};
use rinf::debug_print;

// Global storage for the tray icon to keep it alive on the main thread
thread_local! {
    static GLOBAL_TRAY_ICON: RefCell<Option<tray_icon::TrayIcon>> = const { RefCell::new(None) };
}

pub struct SystrayActor {
    is_supported: bool,
    is_enabled: bool,
    _owned_tasks: JoinSet<()>,
}

impl Actor for SystrayActor {}

impl SystrayActor {
    pub fn new(self_addr: Address<Self>) -> Self {
        let mut _owned_tasks = JoinSet::new();

        // Listen for Dart signals to toggle enabled state
        _owned_tasks.spawn(Self::listen_to_dart(self_addr.clone()));

        // Spawn synchronous D-Bus check (will update state when done)
        _owned_tasks.spawn(Self::init_async());

        let is_supported = false;
        let is_enabled = true;

        SystrayActor {
            is_supported,
            is_enabled,
            _owned_tasks,
        }
    }

    async fn init_async() {
        // Check D-Bus support
        let is_supported = check_systray_support().await;

        // Send initial state to Dart
        SystrayStateSignal {
            is_supported,
            is_enabled: true,
        }
        .send_signal_to_dart();

        // If supported, create the tray icon on the main thread
        // (tray-icon requires running on the main thread or a thread with a GTK event loop)
        // Since Flutter already runs a GTK loop on the main thread, we must hook into it.
        if is_supported {
            glib::MainContext::default().invoke(move || {
                debug_print!("[systray] Creating tray icon on main thread");
                if let Err(e) = panic::catch_unwind(panic::AssertUnwindSafe(|| {
                    Self::create_tray_icon_on_main();
                })) {
                    debug_print!("[systray] CRITICAL: Panic during tray creation: {:?}", e);
                }
            });
        }

        // Keep the actor alive to handle signals
    }

    // Must be called on the main GTK thread
    fn create_tray_icon_on_main() {
        // Initialize GTK bits for Rust if not already initialized
        // We MUST call gtk::init() even if Flutter did it, so that gtk-rs marks itself as initialized.
        if !gtk::is_initialized() {
            debug_print!("[systray] gtk-rs not initialized, calling gtk::init()...");
            match gtk::init() {
                Ok(_) => debug_print!("[systray] GTK initialized successfully (rust binding)"),
                Err(e) => debug_print!("[systray] Failed to initialize GTK (bindings): {}", e),
            }
        } else {
            debug_print!("[systray] gtk-rs acknowledges GTK is initialized.");
        }

        let icon = match load_tray_icon() {
            Some(i) => i,
            None => {
                debug_print!("[systray] Failed to load tray icon, aborting tray creation");
                return;
            }
        };

        // Create menu items
        let menu = Menu::new();
        let show_item = MenuItem::new("Show Window", true, None);
        let quit_item = MenuItem::new("Quit", true, None);

        let show_id = show_item.id().clone();
        let quit_id = quit_item.id().clone();

        if let Err(e) = menu.append(&show_item) {
            debug_print!("[systray] Failed to add Show item to menu: {e}");
        }
        if let Err(e) = menu.append(&quit_item) {
            debug_print!("[systray] Failed to add Quit item to menu: {e}");
        }

        // Build the tray icon
        let tray_icon = match TrayIconBuilder::new()
            .with_menu(Box::new(menu))
            .with_tooltip("Ruf Control Center")
            .with_icon(icon)
            .build()
        {
            Ok(t) => t,
            Err(e) => {
                debug_print!("[systray] Failed to build tray icon: {e}");
                return;
            }
        };

        // Store global reference in thread_local to keep it alive
        GLOBAL_TRAY_ICON.with(|t| {
            *t.borrow_mut() = Some(tray_icon);
        });

        // Set up menu event handler
        MenuEvent::set_event_handler(Some(move |event: MenuEvent| {
            let action = if event.id == show_id {
                SystrayAction::ShowWindow
            } else if event.id == quit_id {
                SystrayAction::Quit
            } else {
                return;
            };

            // Send notification to Dart immediately
            SystrayMenuActionSignal { action }.send_signal_to_dart();
        }));
    }

    async fn listen_to_dart(mut self_addr: Address<Self>) {
        let receiver = SetSystrayEnabled::get_dart_signal_receiver();
        while let Some(signal_pack) = receiver.recv().await {
            let _ = self_addr.notify(signal_pack.message).await;
        }
    }

    fn send_state_to_dart(&self) {
        SystrayStateSignal {
            is_supported: self.is_supported,
            is_enabled: self.is_enabled,
        }
        .send_signal_to_dart();
    }
}

#[async_trait]
impl Notifiable<SetSystrayEnabled> for SystrayActor {
    async fn notify(&mut self, msg: SetSystrayEnabled, _: &Context<Self>) {
        self.is_enabled = msg.enabled;
        self.send_state_to_dart();

        // Update tray visibility based on enabled state
        // We need to access the global tray icon securely on the main thread
        let enabled = self.is_enabled;
        glib::MainContext::default().invoke(move || {
            GLOBAL_TRAY_ICON.with(|t| {
                if let Some(tray) = t.borrow().as_ref() {
                    let _ = tray.set_visible(enabled);
                }
            });
        });
    }
}

/// Check if a StatusNotifierHost is registered via D-Bus
/// This tells us if the desktop environment supports system tray icons
async fn check_systray_support() -> bool {
    // Try both org.kde and org.freedesktop variants
    // org.kde is more widely implemented (KDE, many GNOME extensions like AppIndicator)
    let kde_result = check_status_notifier_watcher("org.kde.StatusNotifierWatcher").await;
    if kde_result {
        return true;
    }

    let freedesktop_result =
        check_status_notifier_watcher("org.freedesktop.StatusNotifierWatcher").await;
    if freedesktop_result {
        return true;
    }

    debug_print!("[systray] No StatusNotifierWatcher found - systray NOT supported");
    false
}

async fn check_status_notifier_watcher(service_name: &str) -> bool {
    let connection = match zbus::Connection::session().await {
        Ok(conn) => conn,
        Err(_) => {
            return false;
        }
    };

    // First, check if the service exists at all using the D-Bus daemon's NameHasOwner method
    let dbus_proxy = match zbus::fdo::DBusProxy::new(&connection).await {
        Ok(p) => p,
        Err(_) => {
            return false;
        }
    };

    // Check if the StatusNotifierWatcher service is available
    let bus_name = match service_name.try_into() {
        Ok(name) => name,
        Err(_) => {
            return false;
        }
    };

    match dbus_proxy.name_has_owner(bus_name).await {
        Ok(true) => debug_print!("[systray] Service {service_name} found on D-Bus"),
        Ok(false) => {
            return false;
        }
        Err(_) => {
            return false;
        }
    }

    // The service exists, now check the IsStatusNotifierHostRegistered property
    let object_path = "/StatusNotifierWatcher";

    let proxy = match zbus::Proxy::new(
        &connection,
        service_name,
        object_path,
        service_name, // Use the service name as the interface too
    )
    .await
    {
        Ok(p) => p,
        Err(_) => {
            // Service exists but we couldn't get the proxy, assume it works
            return true;
        }
    };

    // Try to get the IsStatusNotifierHostRegistered property
    let result: Result<bool, _> = proxy.get_property("IsStatusNotifierHostRegistered").await;

    match result {
        Ok(is_registered) => is_registered,
        Err(_) => {
            // If the property doesn't exist but the service is running, assume it supports it
            // Some implementations might not have this property
            true
        }
    }
}

/// Load the app icon from embedded bytes
fn load_tray_icon() -> Option<Icon> {
    // Include the icon at compile time
    // TODO: Change color of the icon
    let icon_bytes = include_bytes!("assets/tray_icon.png");

    let img = match image::load_from_memory(icon_bytes) {
        Ok(img) => img.into_rgba8(),
        Err(e) => {
            debug_print!("[systray] Failed to load tray icon image: {e}");
            return None;
        }
    };

    let (width, height) = img.dimensions();
    let rgba = img.into_raw();

    match Icon::from_rgba(rgba, width, height) {
        Ok(icon) => Some(icon),
        Err(e) => {
            debug_print!("[systray] Failed to create tray icon: {e}");
            None
        }
    }
}
