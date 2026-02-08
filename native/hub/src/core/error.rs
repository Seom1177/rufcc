pub trait ReportError<T> {
    fn report(self) -> Option<T>;
    fn report_with_context(self, context: &str) -> Option<T>;
}

impl<T, E: std::fmt::Debug> ReportError<T> for Result<T, E> {
    fn report(self) -> Option<T> {
        match self {
            Ok(v) => Some(v),
            Err(e) => {
                rinf::debug_print!("[error] {:?}", e);
                None
            }
        }
    }

    fn report_with_context(self, context: &str) -> Option<T> {
        match self {
            Ok(v) => Some(v),
            Err(e) => {
                // TODO: maybe with a signal send error to frontend
                rinf::debug_print!("[error] {}: {:?}", context, e);
                None
            }
        }
    }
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
            RufError::DbusConnection(e) => write!(f, "D-Bus connection error: {}", e),
            RufError::ProxyCreation(e) => write!(f, "Failed to create proxy: {}", e),
            RufError::PropertyAccess(e) => write!(f, "Failed to access property: {}", e),
            RufError::DbusError(e) => write!(f, "D-Bus error {}", e),
            RufError::Internal(s) => write!(f, "Internal error: {}", s),
        }
    }
}

impl std::error::Error for RufError {}
