use std::{env, fs};

use crate::core::enums::OEM;
use crate::core::structs::{OsInfo, Vendor};

// Only Laptop info
pub fn get_board_name() -> Result<String, String> {
    fs::read_to_string("/sys/class/dmi/id/board_name")
        .map(|content| content.trim().to_string())
        .map_err(|e| format!("Error reading board_name: {}", e))
}

pub fn get_product_family() -> Result<String, String> {
    fs::read_to_string("/sys/class/dmi/id/product_family")
        .map(|content| content.trim().to_string())
        .map_err(|e| format!("Error reading product_family: {}", e))
}

pub fn get_bios_version() -> Result<String, String> {
    fs::read_to_string("/sys/class/dmi/id/bios_version")
        .map(|content| content.trim().to_string())
        .map_err(|e| format!("Error reading bios_version: {}", e))
}

pub fn get_vendor() -> Vendor {
    let vendor = get_product_family().unwrap_or_default().to_lowercase();
    let mut serie = "".to_string();

    if vendor.contains("asus") {
        if vendor.contains("tuf") {
            serie = "TUF".to_string();
        } else if vendor.contains("rog") {
            serie = "ROG".to_string();
        }
        return Vendor {
            oem: OEM::Asus,
            serie,
        };
    }

    Vendor {
        oem: OEM::Other,
        serie,
    }
}

// Os Info
pub fn get_os_info() -> OsInfo {
    let content = fs::read_to_string("/etc/os-release")
        .ok()
        .unwrap_or_default();

    let mut name = None;
    let mut version = None;

    for line in content.lines() {
        if line.starts_with("NAME=") {
            name = Some(
                line.trim_start_matches("NAME=")
                    .trim_matches('"')
                    .to_string(),
            );
        }
        if line.starts_with("VERSION=") {
            version = Some(
                line.trim_start_matches("VERSION=")
                    .trim_matches('"')
                    .to_string(),
            );
        }
    }

    OsInfo {
        name: name.unwrap_or("".to_string()),
        version: version.unwrap_or("".to_string()),
    }
}

pub fn get_session_type() -> String {
    env::var("XDG_SESSION_TYPE")
        .ok()
        .as_deref()
        .unwrap_or_default()
        .to_string()
}
