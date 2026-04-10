use rinf::SignalPiece;
use rog_profiles::{FanCurvePU, fan_curve_set::CurveData};
use serde::{Deserialize, Serialize};
use std::default::Default;

#[derive(Serialize, Deserialize, SignalPiece, Clone, Debug)]
pub struct CurveDataPiece {
    pub fan: FanCurvePUEnumPiece,
    pub pwm: [u8; 8],
    pub temp: [u8; 8],
    pub enabled: bool,
}

impl From<CurveData> for CurveDataPiece {
    fn from(value: CurveData) -> Self {
        Self {
            fan: value.fan.into(),
            pwm: value.pwm,
            temp: value.temp,
            enabled: value.enabled,
        }
    }
}

impl From<CurveDataPiece> for CurveData {
    fn from(value: CurveDataPiece) -> Self {
        Self {
            fan: value.fan.into(),
            pwm: value.pwm,
            temp: value.temp,
            enabled: value.enabled,
        }
    }
}

#[derive(Default, Serialize, Deserialize, SignalPiece, Clone, PartialEq, Debug)]
pub enum FanCurvePUEnumPiece {
    #[default]
    CPU = 0,
    GPU = 1,
    MID = 2,
}

impl From<FanCurvePU> for FanCurvePUEnumPiece {
    fn from(value: FanCurvePU) -> Self {
        match value {
            FanCurvePU::CPU => Self::CPU,
            FanCurvePU::GPU => Self::GPU,
            FanCurvePU::MID => Self::MID,
        }
    }
}

impl From<FanCurvePUEnumPiece> for FanCurvePU {
    fn from(value: FanCurvePUEnumPiece) -> Self {
        match value {
            FanCurvePUEnumPiece::CPU => Self::CPU,
            FanCurvePUEnumPiece::GPU => Self::GPU,
            FanCurvePUEnumPiece::MID => Self::MID,
        }
    }
}
