import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hibir/screens/calculators/pediatrics/neonate_growth_calculator.dart';

void main() {
  testWidgets('Neonate Growth Calculator builds and shows header', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: NeonateGrowthCalculator()));
    await tester.pumpAndSettle();

    expect(find.text('Neonate Growth Calculator'), findsOneWidget);
    expect(find.byIcon(Icons.baby_changing_station), findsWidgets);
  });
}
