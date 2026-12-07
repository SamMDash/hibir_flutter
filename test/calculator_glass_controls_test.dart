import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hibir/screens/calculators/medicine/egfr_crcl_calculator.dart';
import 'package:hibir/screens/calculators/medicine/vasopressor_calculator.dart';
import 'package:hibir/screens/calculators/pediatrics/sam_calculator.dart';
import 'package:hibir/screens/calculators/surgery/gcs_calculator.dart';
import 'package:hibir/screens/calculators/surgery/rabies_pep_calculator.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';

void main() {
  final selectorScreens = <String, Widget>{
    'eGFR / CrCl': const EgfrCrclCalculator(),
    'Vasopressor': const VasopressorCalculator(),
    'SAM': const SAMCalculator(),
    'GCS': const GcsCalculator(),
    'Rabies PEP': const RabiesPepCalculator(),
  };

  for (final entry in selectorScreens.entries) {
    testWidgets('${entry.key} wraps segmented selectors in glass surfaces',
        (tester) async {
      await tester.pumpWidget(MaterialApp(home: entry.value));
      await tester.pump();

      final segmented = find.byWidgetPredicate((widget) => widget is SegmentedButton);
      expect(segmented, findsAtLeastNWidgets(1));
      expect(
        find.ancestor(
          of: segmented.first,
          matching: find.byType(HibirGlassSurface),
        ),
        findsOneWidget,
      );
      if (entry.key == 'Vasopressor') {
        expect(find.byType(HibirGlassActionButton), findsOneWidget);
      }
    });
  }

  testWidgets('eGFR unit chip is hosted on a glass surface', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: EgfrCrclCalculator()),
    );
    await tester.pump();

    expect(
      find.ancestor(
        of: find.byType(ChoiceChip),
        matching: find.byType(HibirGlassSurface),
      ),
      findsOneWidget,
    );
  });

  testWidgets('SAM feeding schedule choices are hosted on glass surfaces',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: SAMCalculator()),
    );
    await tester.pumpAndSettle();

    final weightField = find.byWidgetPredicate(
      (widget) =>
          widget is TextField &&
          widget.decoration?.labelText == 'Weight (kg) *',
    );
    await tester.enterText(weightField, '7.5');
    await tester.tap(find.text('+++ (Severe)'));
    await tester.pumpAndSettle();

    final scheduleChoices =
        find.byWidgetPredicate((widget) => widget is ChoiceChip);
    expect(scheduleChoices, findsNWidgets(2));
    expect(
      find.ancestor(
        of: scheduleChoices,
        matching: find.byType(HibirGlassSurface),
      ),
      findsNWidgets(2),
    );
  });
}
