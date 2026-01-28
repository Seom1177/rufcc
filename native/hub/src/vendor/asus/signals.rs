use rinf::RustSignal;
use serde::Serialize;

#[derive(Serialize, RustSignal)]
pub struct AsusStatusSignal {
    pub is_installed: bool,
    pub has_armoury_driver: bool,
}

#[derive(Serialize, RustSignal)]
pub struct AsusFeaturesSignal {
    pub anime_matrix: bool,
    pub armoury: bool,
}
