import 'package:rufcc/src/bindings/signals/signals.dart';

void setAsusPlatformChargeLimit({required int chargeLimit}) {
  SetAsusPlatformChargeLimit(chargeLimit: chargeLimit).sendSignalToRust();
}

void getAsusPlatformChargeLimit() {
  const GetAsusPlatformChargeLimit().sendSignalToRust();
}
