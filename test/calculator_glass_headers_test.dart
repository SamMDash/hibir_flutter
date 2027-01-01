import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hibir/screens/calculators/obgyn/bishop_score_calculator.dart';
import 'package:hibir/screens/calculators/pediatrics/apgar_calculator.dart';
import 'package:hibir/screens/calculators/surgery/alvarado_score_calculator.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';

void main() {
  final calculators = <String, Widget>{
    'Bishop Score': const BishopScoreCalculator(),
    'APGAR Score': const ApgarCalculator(),
    'Alvarado Score': const AlvaradoScoreCalculator(),
  };

  for (final entry in calculators.entries) {
    testWidgets('${entry.key} uses a borderless liquid glass header',
        (tester) async {
      await tester.pumpWidget(MaterialApp(home: entry.value));
      await tester.pump();

      expect(find.byType(HibirHeaderBackdrop), findsOneWidget);
      expect(
        find.ancestor(
          of: find.byType(HibirHeaderBackdrop),
          matching: find.byType(HibirGlassSurface),
        ),
        findsNothing,
      );
    });
  }
}
