import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hibir/screens/calculators/pediatrics/hcfa_calculator.dart';
import 'package:hibir/screens/calculators/pediatrics/wfa_calculator.dart';
import 'package:hibir/screens/calculators/pediatrics/wfh_calculator.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';

void main() {
  final calculators = <String, Widget>{
    'Weight for Height': const WFHCalculator(),
    'Weight for Age': const WFACalculator(),
    'Head Circumference for Age': const HCFACalculator(),
  };

  for (final entry in calculators.entries) {
    testWidgets('${entry.key} shows validation errors in a glass dialog',
        (tester) async {
      await tester.pumpWidget(MaterialApp(home: entry.value));

      final calculate = find.byWidgetPredicate(
        (widget) =>
            widget is HibirGlassActionButton && widget.tooltip == 'Calculate',
      );
      await tester.ensureVisible(calculate.first);
      await tester.pumpAndSettle();
      await tester.tap(calculate.first);
      await tester.pumpAndSettle();

      expect(find.byType(HibirGlassDialog), findsOneWidget);
      expect(find.text('Error'), findsOneWidget);
      expect(find.text('Please select sex.'), findsOneWidget);
      expect(find.text('OK'), findsOneWidget);
    });
  }
}
