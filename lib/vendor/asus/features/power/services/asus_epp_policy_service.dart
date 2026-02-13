import 'package:rufcc/src/bindings/signals/signals.dart';

void getAsusEppPolicy() {
  const GetAsusPlatformEppPolicySignal().sendSignalToRust();
}

void enableEppPolicy({required bool isEnabled}) {
  SetEnableAsusPlatformEppPolicySignal(isEnabled: isEnabled).sendSignalToRust();
}

void setEppPolicyPerformanceMode({required RufCPUEPP mode}) {
  SetPerformanceAsusPlatformEppPolicySignal(
    performance: mode,
  ).sendSignalToRust();
}

void setEppPolicyBalancedMode({required RufCPUEPP mode}) {
  SetBalancedAsusPlatformEppPolicySignal(balanced: mode).sendSignalToRust();
}

void setEppPolicyLowPowerMode({required RufCPUEPP mode}) {
  SetLowPowerAsusPlatformEppPolicySignal(lowPower: mode).sendSignalToRust();
}
