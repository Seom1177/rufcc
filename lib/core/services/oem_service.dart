import 'package:rufcc/src/bindings/signals/signals.dart';

String getVendorImageRoute(Vendor? vendor) {
  if (vendor == null) return 'assets/images/app_logo.png';

  if (vendor.oem == OEM.asus) {
    return 'assets/images/asus/rog_logo.png';
  }
  return 'assets/images/app_logo.png';
}

String getLaptopModelImageRoute(Vendor? vendor) {
  if (vendor == null) return 'assets/images/app_logo.png';

  if (vendor.oem == OEM.asus) {
    if (vendor.serie == 'TUF') {
      return 'assets/images/asus/Tuf.png';
    } else if (vendor.serie == 'ROG') {
      return 'assets/images/asus/Rog.png';
    }
  }
  return 'assets/images/app_logo.png';
}
