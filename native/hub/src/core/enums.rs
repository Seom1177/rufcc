use rinf::SignalPiece;
use serde::{Deserialize, Serialize};

// Well, maybe We never support other devices beyond asus, but I like the idea...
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

// This is a generic piece to give flutter context about the operation
#[derive(Serialize, Deserialize, SignalPiece, Clone, PartialEq)]
pub enum StatusOperationPiece {
    Success,
    Warning,
    Error
}