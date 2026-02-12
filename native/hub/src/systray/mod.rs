mod signals;

use async_trait::async_trait;
use messages::{
    actor::Actor,
    prelude::{Address, Context, Notifiable},
};
use rinf::{DartSignal, RustSignal};
use tokio::{spawn, task::JoinSet};

use crate::systray::signals::{SetSystrayEnabled, SystrayStateSignal};

pub struct SystrayActor {
    is_supported: bool,
    is_enabled: bool,
    _owned_tasks: JoinSet<()>,
}

impl Actor for SystrayActor {}

impl SystrayActor {
    pub async fn new(self_addr: Address<Self>) -> Self {
        let mut _owned_tasks = JoinSet::new();
        _owned_tasks.spawn(Self::listen_to_dart(self_addr.clone()));

        let is_supported = check_systray_support().await;
        let is_enabled = true;

        Self {
            is_supported,
            is_enabled,
            _owned_tasks,
        }
    }

    async fn listen_to_dart(mut self_addr: Address<Self>) {
        let set_enabled_receiver = SetSystrayEnabled::get_dart_signal_receiver();

        loop {
            rinf::debug_print!("[systray] listen_to_dart");

            tokio::select! {
                Some(signal_pack) = set_enabled_receiver.recv() => {
                    rinf::debug_print!("[systray] listen_to_dart: {}", signal_pack.message.enabled);
                    let _ = self_addr.notify(signal_pack.message).await;
                }
                else => break,
            }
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
        rinf::debug_print!("[systray] SetSystrayEnabled: {}", msg.enabled);
        self.is_enabled = msg.enabled;
        self.send_state_to_dart();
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

    rinf::debug_print!("[systray] No StatusNotifierWatcher found - systray NOT supported");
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
        Ok(true) => rinf::debug_print!("[systray] Service {service_name} found on D-Bus"),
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

pub async fn create_systray_actors() {
    let systray_context = Context::new();
    let systray_addr = systray_context.address();
    let actor = SystrayActor::new(systray_addr).await;
    actor.send_state_to_dart();
    spawn(systray_context.run(actor));
}
