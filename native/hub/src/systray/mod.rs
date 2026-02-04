mod actors;
mod signals;

use actors::SystrayActor;
use messages::prelude::Context;
use tokio::spawn;

pub async fn create_systray_actors() {
    let systray_context = Context::new();
    let systray_addr = systray_context.address();
    spawn(systray_context.run(SystrayActor::new(systray_addr)));
}
