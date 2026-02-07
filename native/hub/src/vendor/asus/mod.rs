mod actors;
mod enums;
mod signals;
mod utils;

// Asus features
// mod platform;

use actors::AsusActor;
use messages::prelude::Context;
use tokio::spawn;

pub async fn create_asus_actors() {
    // Actor system info
    let system_info_context = Context::new();
    let system_info_addr = system_info_context.address();
    spawn(system_info_context.run(AsusActor::new(system_info_addr).await));

    // spawn asus features actors if its supported
    // TODO: implement this
}
