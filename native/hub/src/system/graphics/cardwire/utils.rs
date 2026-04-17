use std::process::Command;

pub fn is_cardwired_enabled() -> bool {
    if std::env::var("IS_DEV").is_ok() {
        return true;
    }
    // easy way to check asusctl and asusd installed
    Command::new("systemctl")
        .args(["is-active", "cardwired"])
        .output()
        .map(|o| String::from_utf8_lossy(&o.stdout).trim() == "active")
        .unwrap_or(false)
}
