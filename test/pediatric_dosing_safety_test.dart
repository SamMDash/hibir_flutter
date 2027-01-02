import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hibir/screens/calculators/pediatrics/pediatric_dosing_calculator.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';

void main() {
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

  testWidgets('Pediatric Dosing calculates salbutamol protocol and adrenaline injection volume',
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
    await tester.tap(find.text('Salbutamol (Metered-Dose Inhaler)'));
    await tester.pumpAndSettle();
    expect(find.textContaining('12 puffs'), findsOneWidget);

    await tester.enterText(search, 'adrenaline');
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '10');
    await tester.tap(find.text('Adrenaline 1:1000 (IM/SC) — Severe Wheeze Rescue'));
    await tester.pumpAndSettle();
    expect(find.text('0.1 mg'), findsOneWidget);
    expect(find.textContaining('0.10 mL per dose'), findsOneWidget);
  });
  testWidgets('Pediatric anaphylaxis adrenaline uses Ethiopian age-banded doses', (tester) async {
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
    await tester.enterText(search, 'anaphylaxis');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Adrenaline 1:1000 (IM) — Anaphylaxis'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Children 6 months–5 years'), findsOneWidget);
    expect(find.textContaining('150 micrograms (0.15 mL of 1 mg/mL)'), findsOneWidget);
    expect(find.textContaining('maximum 0.4 mL'), findsNothing);
  });

  testWidgets('Formulary launch preselects the linked pediatric medication', (tester) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: PediatricDosingCalculator(initialMedicationId: 'amoxicillin'),
      ),
    );
    await tester.pumpAndSettle();

    final search = tester.widget<TextField>(
      find.byWidgetPredicate(
        (widget) => widget is TextField &&
            widget.decoration?.hintText == 'Search medicine (e.g. amoxicillin)',
      ),
    );
    expect(search.controller?.text, 'Amoxicillin (Oral Suspension)');
    // The selected medicine is shown in the picker and in the selected-item summary.
    expect(find.text('Amoxicillin (Oral Suspension)'), findsWidgets);
  });

}
