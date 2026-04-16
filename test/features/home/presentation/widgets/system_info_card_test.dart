// import 'package:flutter/material.dart';
// import 'package:flutter_test/flutter_test.dart';
// import 'package:rufcc/features/home/view/widgets/system_info_card.dart';
// import 'package:rufcc/src/bindings/signals/signals.dart' as rust;
// import 'package:rufcc/src/bindings/signals/signals.dart';

void main() {
  // group('SystemInfoCard Widget Tests', () {
  //   testWidgets('renders system information correctly', (
  //     WidgetTester tester,
  //   ) async {
  //     const osInfo = OsInfo(
  //       name: 'Fedora Linux',
  //       version: '43 (Workstation Edition)',
  //     );
  //     const vendor = Vendor(oem: OEM.asus, serie: 'TUF');
  //     const info = rust.SystemInfoSignal(
  //       boardName: 'FA617NT',
  //       biosVersion: 'FA617NT.422',
  //       productFamily: 'ASUS TUF Gaming A16',
  //       osInfo: osInfo,
  //       vendor: vendor,
  //       sessionType: 'wayland',
  //     );

  //     await tester.pumpWidget(
  //       const MaterialApp(
  //         home: Scaffold(body: SystemInfoCard(info: info)),
  //       ),
  //     );

  //     expect(find.text('ASUS TUF Gaming A16'), findsOneWidget);
  //     expect(find.text('FA617NT'), findsOneWidget);
  //     expect(find.text('FA617NT.422'), findsOneWidget);
  //     expect(find.text('Fedora Linux'), findsOneWidget);
  //     expect(find.text('43 (Workstation Edition)'), findsOneWidget);
  //     expect(find.text('wayland'), findsOneWidget);
  //   });

  //   testWidgets('renders generic info for null signal', (
  //     WidgetTester tester,
  //   ) async {
  //     await tester.pumpWidget(
  //       const MaterialApp(home: Scaffold(body: SystemInfoCard(info: null))),
  //     );

  //     expect(find.text('UNKNOWN FAMILY'), findsOneWidget);
  //     expect(find.text('Unknown'), findsAtLeastNWidgets(1));
  //   });
  // });
}
