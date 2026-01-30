pub mod actors;
pub mod signals;

use actors::AppSettingsActor;
use messages::prelude::Context;
use tokio::spawn;

/// Creates and spawns the actors in the async system.
pub async fn create_app_settings_actors() {
    // Actor app settings
    let app_settings_context = Context::new();
    let app_settings_addr = app_settings_context.address();
    spawn(app_settings_context.run(AppSettingsActor::new(app_settings_addr)));
}
