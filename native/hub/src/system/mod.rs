mod actors;
mod signals;

use actors::SystemInfoActor;
use messages::prelude::Context;
use tokio::spawn;

pub async fn create_system_actors() {
    // Actor system info
    let system_info_context = Context::new();
    let system_info_addr = system_info_context.address();
    spawn(system_info_context.run(SystemInfoActor::new(system_info_addr)));
}
