/// Check if a StatusNotifierHost is registered via D-Bus
/// This tells us if the desktop environment supports system tray icons
pub async fn check_systray_support() -> bool {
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
