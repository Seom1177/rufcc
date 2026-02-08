use rinf::SignalPiece;
use serde::{Deserialize, Serialize};

#[derive(Serialize, Deserialize, SignalPiece, PartialEq)]
pub enum AsusdInterfacesNames {
    AsusArmoury,
    AnimeMatrix,
    ScsiAura,
    Aura,
    Backlight,
    FanCurves,
    Platform,
    Slash,
}

impl AsusdInterfacesNames {
    pub fn to_str(&self) -> &str {
        match self {
            AsusdInterfacesNames::AsusArmoury => "xyz.ljones.AsusArmoury",
            AsusdInterfacesNames::AnimeMatrix => "xyz.ljones.Anime",
            AsusdInterfacesNames::ScsiAura => "xyz.ljones.ScsiAura",
            AsusdInterfacesNames::Aura => "xyz.ljones.Aura",
            AsusdInterfacesNames::Backlight => "xyz.ljones.Backlight",
            AsusdInterfacesNames::FanCurves => "xyz.ljones.FanCurves",
            AsusdInterfacesNames::Platform => "xyz.ljones.Platform",
            AsusdInterfacesNames::Slash => "xyz.ljones.Slash",
        }
    }
}
