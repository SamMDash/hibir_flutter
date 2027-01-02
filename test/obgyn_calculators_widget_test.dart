import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hibir/constants/theme.dart';
import 'package:hibir/screens/calculators/obgyn/gestational_age_calculator.dart';
import 'package:hibir/screens/calculators/obgyn/bishop_score_calculator.dart';
import 'package:hibir/screens/calculators/obgyn/mgso4_protocol_calculator.dart';
import 'package:hibir/screens/calculators/pediatrics/ga_delivery_calculator.dart';
import 'package:hibir/models/ethiopian_date.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';

Widget createTestApp(Widget child) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    darkTheme: AppTheme.darkTheme,
    home: child,
  );
}

void assertNoUnderlineText(WidgetTester tester) {
  final textWidgets = tester.widgetList<Text>(find.byType(Text));
  for (final text in textWidgets) {
    if (text.style != null && text.style!.decoration != null) {
      expect(
        text.style!.decoration,
        isNot(TextDecoration.underline),
        reason: 'Text "${text.data}" should not have underline decoration',
      );
    }
  }
}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  group('OB/GYN Calculators Modernization & Typography Tests', () {
    testWidgets('GestationalAgeCalculator renders with hero header and no double underline', (tester) async {
      tester.view.physicalSize = const Size(500, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(createTestApp(const GestationalAgeCalculator()));
      await tester.pumpAndSettle();

      // Verify Header
      expect(find.text('Gestational Age & EDD'), findsOneWidget);
      expect(find.text('Ethiopian calendar dates (ዓ.ም.) & early scan correlation'), findsOneWidget);

      // Verify patient input and dating methods
      expect(find.text('Patient Name / Card No. (optional)'), findsOneWidget);
      expect(find.text('Last Normal Menstrual Period (LNMP)'), findsOneWidget);
      expect(find.text('Early Ultrasound Dating (Scan)'), findsOneWidget);
      // Results are intentionally absent until a dating input is supplied.
      expect(find.text('Current Gestational Age'), findsNothing);
      expect(find.text('Calculate Gestational Age'), findsNothing);
      expect(find.text('Select LNMP (Ethiopian Date)'), findsOneWidget);

      // Selecting a date should calculate GA and EDD immediately.
      await tester.tap(find.text('Select LNMP (Ethiopian Date)'));
      await tester.pumpAndSettle();
      expect(find.text('Select Ethiopian date'), findsOneWidget);
      await tester.tap(find.text('Use date'));
      await tester.pumpAndSettle();

      expect(find.text('Current Gestational Age'), findsOneWidget);
      expect(find.text('Expected Delivery (EDD)'), findsOneWidget);
      expect(find.text('Usual menstrual cycle length'), findsOneWidget);

      // Changing a selected date opens the calendar itself, not a wrapper dialog.
      await tester.ensureVisible(find.text('Change'));
      await tester.tap(find.text('Change').first);
      await tester.pumpAndSettle();
      expect(find.text('Select Ethiopian date'), findsOneWidget);
      expect(find.text('Change LNMP Date'), findsNothing);
      await tester.tap(find.text('Cancel').last);
      await tester.pumpAndSettle();

      // Verify no yellow/red double underline decoration across any text
      assertNoUnderlineText(tester);
    });

    testWidgets('Ultrasound dating waits for scan gestational age and then calculates automatically', (tester) async {
      tester.view.physicalSize = const Size(500, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(createTestApp(const GestationalAgeCalculator()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Select Scan Date (Ethiopian Date)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Use date'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Change'));
      await tester.tap(find.text('Change').first);
      await tester.pumpAndSettle();
      expect(find.text('Select Ethiopian date'), findsOneWidget);
      expect(find.text('Change Scan Date'), findsNothing);
      await tester.tap(find.text('Cancel').last);
      await tester.pumpAndSettle();

      // A scan date alone must not silently assume the default of 12 weeks.
      expect(find.text('Current Gestational Age'), findsNothing);
      expect(find.text('Select the gestational age shown on the ultrasound report.'), findsOneWidget);

      await tester.tap(find.text('Select'));
      await tester.pumpAndSettle();
      final weeksList = find.byType(ListView).last;
      for (var i = 0; i < 3 && find.text('12 weeks').evaluate().isEmpty; i++) {
        await tester.drag(weeksList, const Offset(0, -420));
        await tester.pumpAndSettle();
      }
      expect(find.text('12 weeks'), findsOneWidget);
      await tester.tap(find.text('12 weeks'));
      await tester.pumpAndSettle();

      expect(find.text('Current Gestational Age'), findsOneWidget);
      expect(find.text('Expected Delivery (EDD)'), findsOneWidget);
    });


    testWidgets('Gregorian calendar mode opens a Gregorian date picker', (tester) async {
      tester.view.physicalSize = const Size(500, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(createTestApp(const GestationalAgeCalculator()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Gregorian'));
      await tester.pumpAndSettle();

      expect(find.text('Select LNMP (Gregorian Date)'), findsOneWidget);
      await tester.tap(find.text('Select LNMP (Gregorian Date)'));
      await tester.pumpAndSettle();
      expect(find.byType(DatePickerDialog), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Current Gestational Age'), findsNothing);
    });

    testWidgets('Pediatric GA at delivery supports both calendar systems', (tester) async {
      tester.view.physicalSize = const Size(500, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(createTestApp(const GADeliveryCalculator()));
      await tester.pumpAndSettle();

      expect(find.text('Ethiopian'), findsOneWidget);
      await tester.tap(find.text('Gregorian'));
      await tester.pumpAndSettle();
      expect(find.text('Enter dates using the Gregorian calendar.'), findsOneWidget);

      await tester.tap(find.text('Select LNMP'));
      await tester.pumpAndSettle();
      expect(find.byType(DatePickerDialog), findsOneWidget);
      await tester.tap(find.text('Cancel').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ethiopian'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Select LNMP'));
      await tester.pumpAndSettle();
      expect(find.text('Select Ethiopian date'), findsOneWidget);
    });

    test('Pediatric GA at delivery uses identical day arithmetic for both calendar inputs', () {
      final provider = GADeliveryProvider();
      final lnmp = EthiopianDate.fromGregorian(DateTime(2024, 1, 1));
      final delivery = EthiopianDate.fromGregorian(DateTime(2024, 10, 7));

      provider.setLnmp(lnmp);
      provider.setDod(delivery);
      expect(provider.results, isNotNull);
      expect(provider.results!.diffInDays, 280);
      expect(provider.results!.weeks, 40);
      expect(provider.results!.daysInWeek, 0);

      provider.setCalendarSystem(true);
      expect(provider.results!.diffInDays, 280);
      expect(provider.results!.weeks, 40);
      provider.setCalendarSystem(false);
      expect(provider.results!.diffInDays, 280);
    });

    testWidgets('BishopScoreCalculator calculates score and displays readiness without text underline', (tester) async {
      tester.view.physicalSize = const Size(500, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(createTestApp(const BishopScoreCalculator()));
      await tester.pumpAndSettle();

      // Verify Header
      expect(find.text('Bishop Score'), findsOneWidget);
      expect(find.text('ACOG / WHO'), findsOneWidget);
      expect(find.text('Cervical Ripening & Induction Readiness'), findsOneWidget);

      // Verify initial state: no result shown until all inputs are selected
      expect(find.textContaining('Bishop Score:'), findsNothing);
      expect(find.textContaining('Favorable Cervix'), findsNothing);

      // Select Dilatation: tap dropdown for dilatation and pick '≥ 5 cm (3 points)'
      final dropdowns = find.byType(DropdownButtonFormField<String>);
      expect(dropdowns, findsNWidgets(5));

      // Open dilatation dropdown (first one)
      await tester.tap(dropdowns.at(0));
      await tester.pumpAndSettle();
      await tester.tap(find.text('≥ 5 cm (3 points)').last);
      await tester.pumpAndSettle();

      // Still no result yet
      expect(find.textContaining('Bishop Score:'), findsNothing);

      // Open effacement dropdown (second one)
      await tester.tap(dropdowns.at(1));
      await tester.pumpAndSettle();
      await tester.tap(find.text('≥ 80% / length < 1 cm (3 points)').last);
      await tester.pumpAndSettle();

      // Still no result yet
      expect(find.textContaining('Bishop Score:'), findsNothing);

      // Open station dropdown (third one)
      await tester.tap(dropdowns.at(2));
      await tester.pumpAndSettle();
      await tester.tap(find.text('+1, +2 or below (3 points)').last);
      await tester.pumpAndSettle();

      // Still no result yet
      expect(find.textContaining('Bishop Score:'), findsNothing);

      // Open consistency dropdown (fourth one)
      await tester.tap(dropdowns.at(3));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Soft (like lips) (2 points)').last);
      await tester.pumpAndSettle();

      // Still no result yet
      expect(find.textContaining('Bishop Score:'), findsNothing);

      // Open position dropdown (fifth one)
      await tester.tap(dropdowns.at(4));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Anterior (2 points)').last);
      await tester.pumpAndSettle();

      // All 5 selected! Score should now be 13 / 13 -> Favorable Cervix
      expect(find.text('Bishop Score: 13 / 13'), findsOneWidget);
      expect(find.textContaining('Favorable Cervix'), findsWidgets);

      // Verify no underline on any text
      assertNoUnderlineText(tester);
    });

    testWidgets('MgSO4ProtocolCalculator supports regimen switching and safety check toggles', (tester) async {
      tester.view.physicalSize = const Size(500, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(createTestApp(const MgSO4ProtocolCalculator()));
      await tester.pumpAndSettle();

      // Verify Header and High Alert badge
      expect(find.text('MgSO₄ Protocol'), findsOneWidget);
      expect(find.text('High Alert'), findsOneWidget);
      expect(find.byType(HibirHeaderBackdrop), findsOneWidget);
      expect(find.byType(HibirGlassSurface), findsAtLeastNWidgets(1));

      // Initial state: all 3 safety checks present -> Safe to administer
      expect(find.textContaining('SAFE TO ADMINISTER DOSE'), findsOneWidget);
      expect(find.text('Pritchard Regimen'), findsOneWidget);
      expect(find.text('Ethiopian STG Standard'), findsOneWidget);

      // Toggle first switch off (reflex)
      final switches = find.byType(Switch);
      expect(switches, findsNWidgets(3));
      await tester.tap(switches.first);
      await tester.pumpAndSettle();

      // Banner should change to DO NOT ADMINISTER
      expect(find.textContaining('DO NOT ADMINISTER MGSO4'), findsOneWidget);

      // Switch regimen to Zuspan
      final zuspanSegment = find.text('Zuspan (IV Infusion)');
      expect(zuspanSegment, findsOneWidget);
      await tester.tap(zuspanSegment);
      await tester.pumpAndSettle();

      expect(find.text('Zuspan Regimen'), findsOneWidget);
      expect(find.text('Continuous IV Infusion'), findsOneWidget);

      // Verify Antidote section
      expect(find.text('Emergency Toxicity Antidote'), findsOneWidget);
      expect(find.textContaining('CALCIUM GLUCONATE 10% PROTOCOL'), findsOneWidget);
      expect(find.textContaining('Severe BP Control (BP ≥ 160/110 mmHg)'), findsOneWidget);

      // Verify no underline on any text
      assertNoUnderlineText(tester);
    });
  });
}
