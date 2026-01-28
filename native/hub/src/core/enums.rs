use rinf::SignalPiece;
use serde::{Deserialize, Serialize};

#[derive(Serialize, Deserialize, SignalPiece, Clone, Copy, Debug, PartialEq, Eq)]
pub enum OEM {
    Asus,
    // Lenovo,
    // Dell,
    // HP,
    // Acer,
    // MSI,
    Other,
}
