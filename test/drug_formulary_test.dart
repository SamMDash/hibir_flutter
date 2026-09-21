/*
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hibir/data/drug_data.dart';
import 'package:hibir/models/drug_model.dart';
import 'package:hibir/screens/formulary/drug_formulary_screen.dart';
import 'package:hibir/screens/formulary/drug_detail_screen.dart';

void main() {
  group('Ethiopian Drug Formulary Data & Model Tests', () {
    test('DrugData contains 50 essential medications', () {
      expect(DrugData.all.length, equals(50));
    });

    test('Covers all 9 clinical drug categories', () {
      final categories = DrugData.all.map((d) => d.category).toSet();
      expect(categories, containsAll(DrugCategory.values));
    });

    test('All drugs have valid clinical and safety fields', () {
      for (final drug in DrugData.all) {
        expect(drug.id.isNotEmpty, isTrue, reason: 'Missing ID');
        expect(drug.genericName.isNotEmpty, isTrue, reason: '${drug.id} missing genericName');
        expect(drug.dosageForms.isNotEmpty, isTrue, reason: '${drug.id} missing dosage forms');
        expect(drug.indications.isNotEmpty, isTrue, reason: '${drug.id} missing indications');
        expect(drug.adultDose.isNotEmpty, isTrue, reason: '${drug.id} missing adultDose');
        expect(drug.pediatricDose.isNotEmpty, isTrue, reason: '${drug.id} missing pediatricDose');
        expect(drug.pregnancyCategory.isNotEmpty, isTrue, reason: '${drug.id} missing pregnancyCategory');
        expect(drug.pregnancySummary.isNotEmpty, isTrue, reason: '${drug.id} missing pregnancySummary');
        expect(drug.lactationSummary.isNotEmpty, isTrue, reason: '${drug.id} missing lactationSummary');
        expect(drug.contraindications.isNotEmpty, isTrue, reason: '${drug.id} missing contraindications');
        expect(drug.adverseEffects.isNotEmpty, isTrue, reason: '${drug.id} missing adverseEffects');
      }
    });

    test('Liquid suspension calculation is mathematically accurate', () {
      const susp125 = LiquidSuspension(strengthMg: 125, volumeMl: 5, label: '125 mg / 5 mL');
      const susp250 = LiquidSuspension(strengthMg: 250, volumeMl: 5, label: '250 mg / 5 mL');

      // 250 mg target
      expect(susp125.calculateMl(250), equals(10.0));
      expect(susp250.calculateMl(250), equals(5.0));

      // 375 mg target
      expect(susp125.calculateMl(375), equals(15.0));
      expect(susp250.calculateMl(375), equals(7.5));
    });

    test('Drug category extensions provide appropriate label and emoji', () {
      expect(DrugCategory.antimicrobial.label, 'Antimicrobial');
      expect(DrugCategory.antimalarial.emoji, '🦟');
      expect(DrugCategory.cardiovascular.label, 'Cardiovascular');
      expect(DrugCategory.emergencyNeuro.label, 'Emergency & Neuro');
      expect(DrugCategory.obgyn.label, 'ObGyn & Reproductive');
    });
  });

  group('Drug Formulary Screen UI Tests', () {
    testWidgets('Renders DrugFormularyScreen with search and filter chips', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: DrugFormularyScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Ethiopian Drug Formulary'), findsOneWidget);
      expect(find.byType(SearchBar), findsOneWidget);
      expect(find.widgetWithText(FilterChip, 'All'), findsOneWidget);
      expect(find.widgetWithText(FilterChip, '💊 Antimicrobial'), findsOneWidget);
      expect(find.text('Amoxicillin'), findsOneWidget);
    });

    testWidgets('Searches by generic name and Ethiopian local brand name', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: DrugFormularyScreen()),
      );
      await tester.pumpAndSettle();

      final searchBar = find.byType(SearchBar);

      // Search by Ethiopian brand name "Coartem"
      await tester.enterText(searchBar, 'Coartem');
      await tester.pumpAndSettle();
      expect(find.widgetWithText(Card, 'Artemether + Lumefantrine (Coartem)'),
          findsOneWidget);
      expect(find.widgetWithText(Card, 'Amoxicillin'), findsNothing);

      // Search by generic "Ceftriaxone"
      await tester.enterText(searchBar, 'Ceftriaxone');
      await tester.pumpAndSettle();
      expect(find.widgetWithText(Card, 'Ceftriaxone'), findsOneWidget);
      expect(find.widgetWithText(Card, 'Artemether + Lumefantrine (Coartem)'),
          findsNothing);
    });

    testWidgets('DrugDetailScreen displays dosing, safety, and suspension calculator',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final amox = DrugData.all.firstWhere((d) => d.id == 'amoxicillin');
      await tester.pumpWidget(
        MaterialApp(home: DrugDetailScreen(drug: amox)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Amoxicillin'), findsWidgets);
      expect(find.text('Formulations Available in Ethiopia'), findsOneWidget);
      expect(find.text('Dosing & Administration'), findsOneWidget);
      expect(find.text('Adult Dose'), findsOneWidget);
      expect(find.text('Pediatric Dose'), findsOneWidget);
      expect(find.text('Pediatric Liquid Suspension Calculator'), findsOneWidget);
      expect(find.text('Renal Dose Adjustments'), findsOneWidget);
      expect(find.text('Pregnancy & Lactation Safety'), findsOneWidget);
      expect(find.text('Contraindications & Adverse Effects'), findsOneWidget);

      // Test interactive calculator: enter 10 kg
      final weightField = find.byType(TextField);
      await tester.enterText(weightField, '10');
      await tester.pumpAndSettle();

      // For 10 kg with 45 mg/kg/day divided BID = 450 mg/day total, 225 mg per dose
      // 125 mg/5 mL: (225 * 5)/125 = 9.0 mL
      // 250 mg/5 mL: (225 * 5)/250 = 4.5 mL
      expect(find.text('225.0 mg per dose'), findsOneWidget);
      expect(find.text('9.0 mL per dose'), findsOneWidget);
      expect(find.text('4.5 mL per dose'), findsOneWidget);
    });
  });
}
*/