import 'package:rufcc/src/bindings/signals/signals.dart';

void getAsusThrottlePolicy() {
  const GetAsusPlatformThrottlePolicy().sendSignalToRust();
}

void setEnableACAsusPlatformThrottlePolicy({required bool enable}) {
  SetEnableACAsusPlatformThrottlePolicy(enable: enable).sendSignalToRust();
}

void setEnableBatteryAsusPlatformThrottlePolicy({required bool enable}) {
  SetEnableBatteryAsusPlatformThrottlePolicy(enable: enable).sendSignalToRust();
}

void setACProfileAsusPlatformThrottlePolicy({
  required RufPlatformProfile profile,
}) {
  SetACProfileAsusPlatformThrottlePolicy(profile: profile).sendSignalToRust();
}

void setBatteryProfileAsusPlatformThrottlePolicy({
  required RufPlatformProfile profile,
}) {
  SetBatteryProfileAsusPlatformThrottlePolicy(
    profile: profile,
  ).sendSignalToRust();
}
