mod actors;
mod enums;
mod signals;

use actors::AsusActor;
use messages::prelude::Context;
use tokio::spawn;

pub async fn create_asus_actors() {
    // Actor system info
    let system_info_context = Context::new();
    let system_info_addr = system_info_context.address();
    spawn(system_info_context.run(AsusActor::new(system_info_addr).await));
}
