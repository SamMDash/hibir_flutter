import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hibir/data/calculators/cha2ds2_vasc_calculator_def.dart';
import 'package:hibir/data/calculators/curb65_calculator_def.dart';
import 'package:hibir/data/calculators/dka_protocol_calculator_def.dart';
import 'package:hibir/screens/calculators/calculator_screen.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('shared calculator screen uses glass header and module banner',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: CalculatorScreen(calculator: cha2ds2vascCalculatorDef),
      ),
    );
    await tester.pump();

    expect(find.byType(HibirGlassSurface), findsAtLeastNWidgets(7));
    expect(find.byType(HibirGlassActionButton), findsAtLeastNWidgets(2));
    expect(find.text('CHA2DS2-VASc Score'), findsOneWidget);
  });

  final additionalCalculators = {
    'CURB-65': curb65CalculatorDef,
    'DKA Protocol': dkaProtocolCalculatorDef,
  };

  for (final entry in additionalCalculators.entries) {
    testWidgets('${entry.key} route uses the shared glass calculator shell',
        (tester) async {
      if (entry.key == 'DKA Protocol') {
        SharedPreferences.setMockInitialValues({});
      }
      await tester.pumpWidget(
        MaterialApp(home: CalculatorScreen(calculator: entry.value)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(HibirGlassSurface), findsAtLeastNWidgets(1));
      if (entry.key == 'DKA Protocol') {
        // DKA is high-risk: the review-before-use gate intentionally hides
        // calculator actions until the clinician acknowledges the warnings.
        expect(find.text('High-Risk Clinical Calculation'), findsOneWidget);
      } else {
        expect(find.byType(HibirGlassActionButton), findsAtLeastNWidgets(2));
      }
      expect(find.text(entry.value.name), findsOneWidget);
    });
  }
}
