//! This `hub` crate is the
//! entry point of the Rust logic.

pub mod core;
mod system;
mod theme;
mod vendor;

use rinf::{dart_shutdown, write_interface};
use tokio::spawn;

use crate::{
    core::{enums::OEM, helper::get_vendor},
    system::create_system_actors,
    theme::create_theme_actors,
    vendor::asus::create_asus_actors,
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
    spawn(async move {
        let oem = get_vendor().oem;
        if oem == OEM::Asus {
            create_asus_actors().await;
        }

        create_theme_actors().await;
        create_system_actors().await;
    });

    // Keep the main function running until Dart shutdown.
    dart_shutdown().await;
}
