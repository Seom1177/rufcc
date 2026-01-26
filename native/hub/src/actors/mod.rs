//! This module contains actors.
//! To build a solid app, avoid communicating by sharing memory.
//! Focus on message passing instead.
mod theme;

use messages::prelude::Context;
use theme::ThemeActor;
use tokio::spawn;

// Uncomment below to target the web.
// use tokio_with_wasm::alias as tokio;

/// Creates and spawns the actors in the async system.
pub async fn create_actors() {
    // Actor theme
    let theme_context = Context::new();
    let theme_addr = theme_context.address();
    spawn(theme_context.run(ThemeActor::new(theme_addr)));
}
