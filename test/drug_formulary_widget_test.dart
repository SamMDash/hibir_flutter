import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hibir/models/drug_model.dart';
import 'package:hibir/models/protocol_model.dart';
import 'package:hibir/screens/formulary/drug_detail_screen.dart';
import 'package:hibir/screens/formulary/drug_formulary_screen.dart';
import 'package:hibir/services/content_repository.dart';

/// A simple fake implementation of [ContentRepository] for testing.
class FakeContentRepository implements ContentRepository {
  final List<Drug> _drugs;

  FakeContentRepository(this._drugs);

  @override
  Future<List<Drug>> loadAllDrugs() async => _drugs;

  @override
  Future<List<ClinicalProtocol>> getProtocols() async => [];

  @override
  Future<void> syncContent() async {}
}

void main() {
  group('Drug Formulary Screen UI Tests', () {
    late FakeContentRepository fakeContentRepository;
    final drugJson = {
      "id": "amoxicillin",
      "name": "Amoxicillin",
      "category": "Antimicrobial",
      "brandNames": ["Amoxil", "Novamox"],
      "dosageForms": [
        {
          "form": "Capsule",
          "strengths": ["250 mg", "500 mg"],
          "indications": ["Otitis Media", "Sinusitis"],
          "adultDosing": {"dose": "500 mg to 1 g PO TID"},
          "pediatricDosing": {"dose": "40-90 mg/kg/day in 2-3 divided doses"},
          "renalDosing": {
            "crclOver50": "No adjustment needed",
            "crcl10to50": "q8-12h",
            "crclUnder10": "q24h"
          },
          "pregnancyInfo": {
            "category": "B",
            "summary": "Considered safe in pregnancy.",
            "lactation": "Compatible with breastfeeding."
          },
          "contraindications": ["Hypersensitivity to penicillins"],
          "adverseEffects": ["Rash", "Diarrhea"],
          "clinicalPearls": ["Take with or without food."]
        }
      ]
    };
    final drug = Drug.fromJson(drugJson);
    final drug2Json = {
      "id": "ibuprofen",
      "name": "Ibuprofen",
      "category": "NSAID",
      "brandNames": ["Advil", "Motrin"],
      "dosageForms": [
        {
          "form": "Tablet",
          "strengths": ["200 mg", "400 mg", "600 mg", "800 mg"],
          "indications": [],
          "adultDosing": {"dose": "200-400 mg PO TID"},
          "pediatricDosing": {"dose": "5-10 mg/kg PO TID"},
          "renalDosing": {
            "crclOver50": "No adjustment",
            "crcl10to50": "Use with caution",
            "crclUnder10": "Avoid"
          },
          "pregnancyInfo": {
            "category": "C",
            "summary": "Avoid in third trimester.",
            "lactation": "Use with caution."
          },
          "contraindications": [],
          "adverseEffects": ["GI upset"],
          "clinicalPearls": []
        }
      ]
    };
    final drug2 = Drug.fromJson(drug2Json);

    setUp(() {
      fakeContentRepository = FakeContentRepository([drug, drug2]);
    });

    testWidgets('Renders DrugFormularyScreen with search and drugs',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: DrugFormularyScreen(
            contentRepository: fakeContentRepository,
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Essential Drug Formulary'), findsOneWidget);
      expect(find.byType(SearchBar), findsOneWidget);
      expect(find.text('Amoxicillin'), findsOneWidget);
    });

    testWidgets('Tapping a drug navigates to the detail screen',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: DrugFormularyScreen(
            contentRepository: fakeContentRepository,
          ),
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(find.text('Amoxicillin'));
      await tester.pumpAndSettle();

      expect(find.byType(DrugDetailScreen), findsOneWidget);
      expect(find.text('Amoxicillin'), findsOneWidget);
    });

    testWidgets('Searching for a drug filters the list', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: DrugFormularyScreen(
            contentRepository: fakeContentRepository,
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Amoxicillin'), findsOneWidget);
      expect(find.text('Ibuprofen'), findsOneWidget);

      await tester.enterText(find.byType(SearchBar), 'Amox');
      await tester.pumpAndSettle();

      expect(find.text('Amoxicillin'), findsOneWidget);
      expect(find.text('Ibuprofen'), findsNothing);
    });
  });
}