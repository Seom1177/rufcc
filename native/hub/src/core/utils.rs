use std::{env, fs};

use crate::core::enums::OEM;
use crate::core::error::app_logger;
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
    let board_name = match get_board_name() {
        Ok(name) => name,
        Err(e) => {
            app_logger(format!(
                "[Vendor] Failed to get board name with error {}",
                e,
            ));
            "Unknown".to_string()
        }
    };
    let product_family = match get_product_family() {
        Ok(name) => name,
        Err(e) => {
            app_logger(format!(
                "[Vendor] Failed to get product family with error {}",
                e,
            ));
            "Unknown".to_string()
        }
    };
    let bios_version = match get_bios_version() {
        Ok(name) => name,
        Err(e) => {
            app_logger(format!(
                "[Vendor] Failed to get bios version with error {}",
                e,
            ));
            "Unknown".to_string()
        }
    };

    let mut oem = OEM::Other;
    let mut serie = "".to_string();

    // TODO: need more references
    if product_family.to_lowercase().contains("asus") {
        oem = OEM::Asus;
        if product_family.to_lowercase().contains("tuf") {
            serie = "TUF".to_string();
        } else if product_family.to_lowercase().contains("rog") {
            serie = "ROG".to_string();
        }
    }

    return Vendor {
        oem,
        serie,
        board_name,
        product_family,
        bios_version,
    };
}

// Os Info
pub fn get_session_type() -> Result<String, String> {
    env::var("XDG_SESSION_TYPE")
        .ok()
        .as_deref()
        .map(|s| s.to_string())
        .ok_or_else(|| "Unknown".to_string())
}

pub fn get_os_info() -> OsInfo {
    let mut name = String::new();
    let mut version = String::new();
    match fs::read_to_string("/etc/os-release") {
        Ok(content) => {
            for line in content.lines() {
                if line.starts_with("NAME=") {
                    name = line
                        .trim_start_matches("NAME=")
                        .trim_matches('"')
                        .to_string();
                }
                if line.starts_with("VERSION=") {
                    version = line
                        .trim_start_matches("VERSION=")
                        .trim_matches('"')
                        .to_string();
                }
            }
            if name.is_empty() {
                app_logger("[OsInfo] Failed to get os name".to_string());
            }
            if version.is_empty() {
                app_logger("[OsInfo] Failed to get os version".to_string());
            }
        }
        Err(e) => {
            app_logger(format!("[OsInfo] Failed to get os info with error {}", e,));
        }
    };

    let session_type = match get_session_type() {
        Ok(name) => name,
        Err(e) => {
            app_logger(format!(
                "[OsInfo] Failed to get session type with error {}",
                e,
            ));
            "N/A".to_string()
        }
    };

    OsInfo {
        session_type,
        name,
        version,
    }
}
