import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hibir/constants/theme.dart';
import 'package:hibir/screens/calculators/obgyn/gestational_age_calculator.dart';
import 'package:hibir/screens/calculators/obgyn/bishop_score_calculator.dart';
import 'package:hibir/screens/calculators/obgyn/mgso4_protocol_calculator.dart';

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
      expect(find.text('Ethiopian Calendar (ዓ.ም.) & early scan correlation'), findsOneWidget);

      // Verify patient input and dating methods
      expect(find.text('Patient Name / Card No. (optional)'), findsOneWidget);
      expect(find.text('Last Normal Menstrual Period (LNMP)'), findsOneWidget);
      expect(find.text('Early Ultrasound Dating (Scan)'), findsOneWidget);

      // Verify no yellow/red double underline decoration across any text
      assertNoUnderlineText(tester);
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

      // Verify initial score is 0
      expect(find.text('Bishop Score: 0 / 13'), findsOneWidget);
      expect(find.textContaining('Unfavorable Cervix'), findsWidgets);

      // Select Dilatation: tap dropdown for dilatation and pick '≥ 5 cm (3 points)'
      final dropdowns = find.byType(DropdownButtonFormField<String>);
      expect(dropdowns, findsNWidgets(5));

      // Open dilatation dropdown (first one)
      await tester.tap(dropdowns.at(0));
      await tester.pumpAndSettle();

      // Select '≥ 5 cm (3 points)'
      await tester.tap(find.text('≥ 5 cm (3 points)').last);
      await tester.pumpAndSettle();

      // Score should now be 3
      expect(find.text('Bishop Score: 3 / 13'), findsOneWidget);

      // Open effacement dropdown (second one)
      await tester.tap(dropdowns.at(1));
      await tester.pumpAndSettle();

      // Select '≥ 80% / length < 1 cm (3 points)'
      await tester.tap(find.text('≥ 80% / length < 1 cm (3 points)').last);
      await tester.pumpAndSettle();

      // Score should now be 6 -> Moderately Favorable
      expect(find.text('Bishop Score: 6 / 13'), findsOneWidget);
      expect(find.textContaining('Moderately Favorable Cervix'), findsWidgets);

      // Open station dropdown (third one)
      await tester.tap(dropdowns.at(2));
      await tester.pumpAndSettle();

      // Select '+1, +2 or below (3 points)'
      await tester.tap(find.text('+1, +2 or below (3 points)').last);
      await tester.pumpAndSettle();

      // Score should now be 9 -> Favorable Cervix
      expect(find.text('Bishop Score: 9 / 13'), findsOneWidget);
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
