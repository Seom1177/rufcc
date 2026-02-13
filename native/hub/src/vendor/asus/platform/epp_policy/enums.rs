use rinf::SignalPiece;
use rog_platform::cpu::CPUEPP;
use serde::{Deserialize, Serialize};

#[derive(Deserialize, Serialize, SignalPiece, Debug, PartialEq, PartialOrd, Clone, Copy)]
pub enum RufCPUEPP {
    // Dart doesn't support default name for enums
    DefaultCpu = 0,
    Performance = 1,
    BalancePerformance = 2,
    BalancePower = 3,
    Power = 4,
}

impl From<CPUEPP> for RufCPUEPP {
    fn from(other: CPUEPP) -> Self {
        match other {
            CPUEPP::Default => Self::DefaultCpu,
            CPUEPP::Performance => Self::Performance,
            CPUEPP::BalancePerformance => Self::BalancePerformance,
            CPUEPP::BalancePower => Self::BalancePower,
            CPUEPP::Power => Self::Power,
        }
    }
}

impl From<RufCPUEPP> for CPUEPP {
    fn from(other: RufCPUEPP) -> Self {
        match other {
            RufCPUEPP::DefaultCpu => Self::Default,
            RufCPUEPP::Performance => Self::Performance,
            RufCPUEPP::BalancePerformance => Self::BalancePerformance,
            RufCPUEPP::BalancePower => Self::BalancePower,
            RufCPUEPP::Power => Self::Power,
        }
    }
}
