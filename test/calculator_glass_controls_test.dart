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
    for (var i = 0; i < scheduleChoices.evaluate().length; i++) {
      expect(
        find.ancestor(
          of: scheduleChoices.at(i),
          matching: find.byType(HibirGlassSurface),
        ),
        findsAtLeastNWidgets(1),
      );
    }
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

  testWidgets('Pediatric Dosing supports direct medication search and correct per-dose calculation',
      (tester) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: PediatricDosingCalculator()),
    );
    await tester.pumpAndSettle();

    final patientFields = find.byType(TextFormField);
    await tester.enterText(patientFields.at(0), '10');
    await tester.enterText(patientFields.at(1), '36');

    final search = find.byWidgetPredicate(
      (widget) => widget is TextField &&
          widget.decoration?.hintText == 'Search medicine (e.g. amoxicillin)',
    );
    await tester.enterText(search, 'ibuprofen');
    await tester.pumpAndSettle();

    expect(find.text('Ibuprofen (Oral Suspension)'), findsOneWidget);
    await tester.tap(find.text('Ibuprofen (Oral Suspension)'));
    await tester.pumpAndSettle();

    // 10 mg/kg PER DOSE × 10 kg = 100 mg per dose (not 33.3 mg).
    expect(find.text('100.0 mg'), findsOneWidget);
    expect(find.textContaining('300.0 mg/day total'), findsOneWidget);

    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is HibirGlassActionButton &&
            widget.tooltip == 'Save to History',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Pediatric Dosing converts amoxicillin component to Augmentin liquid mL',
      (tester) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: PediatricDosingCalculator()),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, '10');
    await tester.enterText(find.byType(TextFormField).at(1), '36');
    await tester.enterText(
      find.byWidgetPredicate((widget) => widget is TextField &&
          widget.decoration?.hintText == 'Search medicine (e.g. amoxicillin)'),
      'augmentin',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Amoxicillin-Clavulanate (Augmentin)'));
    await tester.pumpAndSettle();

    expect(find.text('150.0 mg'), findsOneWidget);
    expect(find.text('6.0 mL per dose'), findsOneWidget);
    expect(find.text('3.0 mL per dose'), findsOneWidget);
  });

  testWidgets('Age-banded zinc requires age and shows only the matching band',
      (tester) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: PediatricDosingCalculator()),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(1), '4');
    await tester.enterText(
      find.byWidgetPredicate((widget) => widget is TextField &&
          widget.decoration?.hintText == 'Search medicine (e.g. amoxicillin)'),
      'zinc',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Zinc Sulfate (Dispersible Tablets)'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Infants < 6 months'), findsOneWidget);
    expect(find.textContaining('10 mg once daily'), findsOneWidget);
    expect(find.textContaining('Children 6 months to 5 years'), findsNothing);
  });


  testWidgets('Pediatric Dosing includes locally relevant UTI and vomiting medicines',
      (tester) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: PediatricDosingCalculator()),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, '10');
    await tester.enterText(find.byType(TextFormField).at(1), '24');
    final search = find.byWidgetPredicate(
      (widget) => widget is TextField &&
          widget.decoration?.hintText == 'Search medicine (e.g. amoxicillin)',
    );

    await tester.enterText(search, 'nitrofurantoin');
    await tester.pumpAndSettle();
    expect(find.text('Nitrofurantoin (Oral Suspension)'), findsOneWidget);
    await tester.tap(find.text('Nitrofurantoin (Oral Suspension)'));
    await tester.pumpAndSettle();
    expect(find.text('7.5 mg'), findsOneWidget);
    expect(find.text('1.5 mL per dose'), findsOneWidget);

    await tester.enterText(search, 'ondansetron');
    await tester.pumpAndSettle();
    expect(find.text('Ondansetron (Oral Liquid)'), findsOneWidget);
  });

  testWidgets('Pediatric Dosing shows the salbutamol age protocol and adrenaline volume',
      (tester) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: PediatricDosingCalculator()),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(1), '36');
    final search = find.byWidgetPredicate(
      (widget) => widget is TextField &&
          widget.decoration?.hintText == 'Search medicine (e.g. amoxicillin)',
    );
    await tester.enterText(search, 'ventolin');
    await tester.pumpAndSettle();
    expect(find.text('Salbutamol (Metered-Dose Inhaler)'), findsOneWidget);
    await tester.tap(find.text('Salbutamol (Metered-Dose Inhaler)'));
    await tester.pumpAndSettle();
    expect(find.textContaining('12 puffs'), findsOneWidget);

    await tester.enterText(search, 'adrenaline');
    await tester.pumpAndSettle();
    expect(find.text('Epinephrine / Adrenaline 1:1000 (IM)'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, '10');
    await tester.tap(find.text('Epinephrine / Adrenaline 1:1000 (IM)'));
    await tester.pumpAndSettle();
    expect(find.text('0.1 mg'), findsOneWidget);
    expect(find.textContaining('0.10 mL per dose'), findsOneWidget);
  });

  testWidgets('Pediatric Dosing blocks neonatal and under-age calculations',
      (tester) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: PediatricDosingCalculator()),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, '3');
    await tester.enterText(find.byType(TextFormField).at(1), '0');
    final search = find.byWidgetPredicate(
      (widget) => widget is TextField &&
          widget.decoration?.hintText == 'Search medicine (e.g. amoxicillin)',
    );

    await tester.enterText(search, 'gentamicin');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gentamicin (IV / IM)'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Neonatal and young-infant dosing requires exact postnatal age'), findsOneWidget);
    expect(
      find.byWidgetPredicate((widget) =>
          widget is HibirGlassActionButton &&
          widget.tooltip == 'Save to History'),
      findsNothing,
    );

    await tester.enterText(find.byType(TextFormField).at(1), '2');
    await tester.enterText(search, 'ibuprofen');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ibuprofen (Oral Suspension)'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Not recommended below 6 months'), findsOneWidget);
  });

  testWidgets('Pediatric Dosing calculates Ethiopian pneumonia amoxicillin and asthma prednisolone regimens',
      (tester) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: PediatricDosingCalculator()),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, '10');
    await tester.enterText(find.byType(TextFormField).at(1), '36');
    final search = find.byWidgetPredicate(
      (widget) => widget is TextField &&
          widget.decoration?.hintText == 'Search medicine (e.g. amoxicillin)',
    );

    await tester.enterText(search, 'amoxicillin');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Amoxicillin (Oral Suspension)'));
    await tester.pumpAndSettle();
    expect(find.text('300.0 mg'), findsOneWidget);
    expect(find.text('12.0 mL per dose'), findsOneWidget);
    expect(find.text('6.0 mL per dose'), findsOneWidget);

    await tester.enterText(search, 'prednisolone');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Prednisolone (Asthma course)'));
    await tester.pumpAndSettle();
    expect(find.text('10.0 mg'), findsOneWidget);
    expect(find.text('20.0 mL per dose'), findsOneWidget);
    expect(find.text('2.0 mL per dose'), findsOneWidget);
  });

}
