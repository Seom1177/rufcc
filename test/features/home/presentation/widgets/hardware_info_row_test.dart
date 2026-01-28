import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rufcc/features/home/presentation/widgets/hardware_info_row.dart';

void main() {
  group('HardwareInfoRow Widget Tests', () {
    testWidgets('renders icon, label and value', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: HardwareInfoRow(
              icon: Icons.abc,
              label: 'Test Label',
              value: 'Test Value',
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.abc), findsOneWidget);
      expect(find.text('Test Label'), findsOneWidget);
      expect(find.text('Test Value'), findsOneWidget);
    });
  });
}
