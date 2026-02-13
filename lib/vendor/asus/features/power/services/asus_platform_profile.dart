import 'package:rufcc/src/bindings/signals/signals.dart';

void getAsusPlatformProfile() {
  const GetAsusPlatformProfile().sendSignalToRust();
}

void setAsusPlatformProfile({required RufPlatformProfile platformProfile}) {
  SetAsusPlatformProfile(platformProfile: platformProfile).sendSignalToRust();
}
