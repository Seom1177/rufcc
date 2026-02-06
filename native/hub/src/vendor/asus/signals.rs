use rinf::RustSignal;
use serde::Serialize;

use crate::vendor::asus::enums::AsusdInterfacesNames;

#[derive(Serialize, RustSignal)]
pub struct AsusStatusSignal {
    pub is_asusd_enabled: bool,
    pub interfaces: Vec<AsusdInterfacesNames>,
}
