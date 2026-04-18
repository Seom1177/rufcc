pub fn app_logger(log: String) {
    rinf::debug_print!("{}", log);
    // TODO: Not sure where but need save the logs if user need to debug app later...
}

#[derive(Debug)]
pub enum RufError {
    DbusConnection(zbus::Error),
    ProxyCreation(zbus::Error),
    PropertyAccess(zbus::Error),
    DbusError(zbus::Error),
    Internal(String),
}

impl std::fmt::Display for RufError {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        match self {
            // Dbus errors
            RufError::DbusConnection(e) => write!(f, "D-Bus connection error: {}", e),
            RufError::ProxyCreation(e) => write!(f, "Failed to create proxy: {}", e),
            RufError::PropertyAccess(e) => write!(f, "Failed to access property: {}", e),
            RufError::DbusError(e) => write!(f, "D-Bus error {}", e),
            // Internal errors
            RufError::Internal(s) => write!(f, "Internal error: {}", s),
        }
    }
}

impl std::error::Error for RufError {}
