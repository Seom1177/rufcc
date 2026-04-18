pub mod asusd;
pub mod cardwire;
pub mod types;
pub mod utils;

pub async fn create_graphics_actor() {
    // load asusd
    asusd::create_asusd_graphics_actor().await;
    // load cardwire
    // cardwire::create_cardwire_graphics_actor().await;
}
