import 'package:rufcc/src/bindings/signals/signals.dart';

void getAsusEppPolicy() {
  const GetAsusPlatformEppPolicy().sendSignalToRust();
}

void enableEppPolicy({required bool isEnabled}) {
  SetEnableAsusPlatformEppPolicy(isEnabled: isEnabled).sendSignalToRust();
}

void setEppPolicyPerformanceMode({required RufCPUEPP mode}) {
  SetPerformanceAsusPlatformEppPolicy(performance: mode).sendSignalToRust();
}

void setEppPolicyBalancedMode({required RufCPUEPP mode}) {
  SetBalancedAsusPlatformEppPolicy(balanced: mode).sendSignalToRust();
}

void setEppPolicyLowPowerMode({required RufCPUEPP mode}) {
  SetLowPowerAsusPlatformEppPolicy(lowPower: mode).sendSignalToRust();
}
