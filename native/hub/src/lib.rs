//! This `hub` crate is the
//! entry point of the Rust logic.

pub mod core;
mod system;
pub mod vendor;

use rinf::{dart_shutdown, write_interface};

use crate::{
    core::{enums::OEM, error::app_logger, utils::get_vendor},
    system::create_system_actors,
    vendor::asus::create_asus_signal,
};

// Uncomment below to target the web.
// use tokio_with_wasm::alias as tokio;

write_interface!();

// You can go with any async library, not just `tokio`.
#[tokio::main(flavor = "current_thread")]
async fn main() {
    // Spawn concurrent tasks.
    // Always use non-blocking async functions like `tokio::fs::File::open`.
    // If you must use blocking code, use `tokio::task::spawn_blocking`
    // or the equivalent provided by your async library.

    // create system actors first
    create_system_actors().await;

    // Load Actors for the current Vendor
    let oem = get_vendor().oem;
    if oem == OEM::Asus {
        app_logger("[Oem] Detect Asus".to_string());
        create_asus_signal().await;
    }

    // Keep the main function running until Dart shutdown.
    dart_shutdown().await;
}
