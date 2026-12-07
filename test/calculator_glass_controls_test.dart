import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hibir/screens/calculators/medicine/egfr_crcl_calculator.dart';
import 'package:hibir/screens/calculators/medicine/vasopressor_calculator.dart';
import 'package:hibir/screens/calculators/obgyn/mgso4_protocol_calculator.dart';
import 'package:hibir/screens/calculators/surgery/braden_calculator.dart';
import 'package:hibir/screens/calculators/pediatrics/pediatric_dosing_calculator.dart';
import 'package:hibir/screens/calculators/pediatrics/sam_calculator.dart';
import 'package:hibir/screens/calculators/surgery/gcs_calculator.dart';
import 'package:hibir/screens/calculators/surgery/rabies_pep_calculator.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';

void main() {
  final selectorScreens = <String, Widget>{
    'eGFR / CrCl': const EgfrCrclCalculator(),
    'Vasopressor': const VasopressorCalculator(),
    'MgSO4': const MgSO4ProtocolCalculator(),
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

  testWidgets('Braden Clear All is a glass action and resets every assessment field',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MaterialApp(home: BradenScoreCalculator()),
    );
    await tester.pumpAndSettle();

    const selections = [
      'Completely limited (1 point)',
      'Constantly moist (1 point)',
      'Bedfast (1 point)',
      'Immobile (1 point)',
      'Very poor (1 point)',
      'Significant problem (1 point)',
    ];

    for (var i = 0; i < selections.length; i++) {
      final dropdowns = find.byWidgetPredicate(
        (widget) => widget is DropdownButtonFormField<String>,
      );
      await tester.ensureVisible(dropdowns.at(i));
      await tester.pumpAndSettle();
      await tester.tap(dropdowns.at(i));
      await tester.pumpAndSettle();
      await tester.tap(find.text(selections[i]).last);
      await tester.pumpAndSettle();
    }

    final clearAction = find.byWidgetPredicate(
      (widget) =>
          widget is HibirGlassActionButton && widget.tooltip == 'Clear All',
    );
    expect(clearAction, findsOneWidget);
    await tester.ensureVisible(clearAction);
    await tester.pumpAndSettle();
    await tester.tap(clearAction);
    await tester.pumpAndSettle();

    expect(clearAction, findsNothing);
    expect(find.text('Select Sensory Perception'), findsOneWidget);
  });

  testWidgets('Pediatric Dosing exposes its glass save action after a dose is selected',
      (tester) async {
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MaterialApp(home: PediatricDosingCalculator()),
    );
    await tester.pumpAndSettle();

    final weightField = find.byWidgetPredicate(
      (widget) =>
          widget is TextFormField &&
          widget.decoration?.labelText == 'Weight (kg) *',
    );
    await tester.enterText(weightField, '10');

    final medicationField = find.byWidgetPredicate(
      (widget) =>
          widget is DropdownButtonFormField<String> &&
          widget.decoration.labelText == 'Medication',
    );
    await tester.ensureVisible(medicationField);
    await tester.pumpAndSettle();
    await tester.tap(medicationField);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Amoxicillin (Oral Suspension)').last);
    await tester.pumpAndSettle();

    final saveAction = find.byWidgetPredicate(
      (widget) =>
          widget is HibirGlassActionButton &&
          widget.tooltip == 'Save to History',
    );
    expect(saveAction, findsAtLeastNWidgets(1));
  });

}
