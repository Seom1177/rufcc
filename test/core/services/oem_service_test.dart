import 'package:flutter_test/flutter_test.dart';
import 'package:rufcc/vendor/utils/asset_utils.dart';
// import 'package:rufcc/src/bindings/signals/signals.dart';

void main() {
  group('OEMService Unit Tests', () {
    test('getImageRouteOem returns generic for null vendor', () {
      expect(getVendorImageRoute(null), 'assets/images/Laptop_generic.png');
    });

    // test('getImageRouteOem returns correct path for Asus TUF', () {
    //   const vendor = Vendor(oem: OEM.asus, serie: 'TUF');
    //   expect(getVendorImageRoute(vendor), 'assets/images/asus/Tuf.png');
    // });

    // test('getImageRouteOem returns correct path for Asus ROG', () {
    //   const vendor = Vendor(oem: OEM.asus, serie: 'ROG');
    //   expect(getVendorImageRoute(vendor), 'assets/images/asus/Rog.png');
    // });

    // test('getImageRouteOem returns generic for unknown OEM', () {
    //   const vendor = Vendor(oem: OEM.other, serie: 'Unknown');
    //   expect(getVendorImageRoute(vendor), 'assets/images/Laptop_generic.png');
    // });
  });
}
