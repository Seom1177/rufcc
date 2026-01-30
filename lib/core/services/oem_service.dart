import 'package:rufcc/src/bindings/signals/signals.dart';

String getImageRouteOem(Vendor? vendor) {
  if (vendor == null) return 'assets/images/Laptop_generic.png';

  if (vendor.oem == OEM.asus) {
    if (vendor.serie == 'TUF') {
      return 'assets/images/asus/Tuf.png';
    } else if (vendor.serie == 'ROG') {
      return 'assets/images/asus/Rog.png';
    }
  }
  return 'assets/images/Laptop_generic.png';
}
