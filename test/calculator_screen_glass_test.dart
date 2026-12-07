import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hibir/data/calculators/cha2ds2_vasc_calculator_def.dart';
import 'package:hibir/data/calculators/curb65_calculator_def.dart';
import 'package:hibir/data/calculators/dka_protocol_calculator_def.dart';
import 'package:hibir/screens/calculators/calculator_screen.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';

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
      await tester.pumpWidget(
        MaterialApp(home: CalculatorScreen(calculator: entry.value)),
      );
      await tester.pump();

      expect(find.byType(HibirGlassSurface), findsAtLeastNWidgets(1));
      expect(find.byType(HibirGlassActionButton), findsAtLeastNWidgets(2));
      expect(find.text(entry.value.name), findsOneWidget);
    });
  }
}
