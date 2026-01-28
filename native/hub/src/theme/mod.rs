pub mod actors;
pub mod signals;

use actors::ThemeActor;
use messages::prelude::Context;
use tokio::spawn;

/// Creates and spawns the actors in the async system.
pub async fn create_theme_actors() {
    // Actor theme
    let theme_context = Context::new();
    let theme_addr = theme_context.address();
    spawn(theme_context.run(ThemeActor::new(theme_addr)));
}
