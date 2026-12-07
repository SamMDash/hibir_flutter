import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hibir/models/drug_model.dart';
import 'package:hibir/models/protocol_model.dart';
import 'package:hibir/screens/formulary/drug_detail_screen.dart';
import 'package:hibir/screens/formulary/drug_formulary_screen.dart';
import 'package:hibir/services/content_repository.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';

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

Map<String, dynamic> _baseDrug({
  required String id,
  required String name,
  required String category,
  required List<String> brands,
  required String form,
  required List<String> strengths,
  required List<String> indications,
  String adultDose = '10 mg PO daily',
  String pedDose = '1 mg/kg PO daily',
  bool? isHighAlert,
  bool? isAntibiotic,
  Map<String, dynamic>? antibioticInfo,
  List<String>? facilityLevels,
  String? lasaNote,
  List<String>? lookAlike,
  List<Map<String, dynamic>>? interactions,
}) {
  return {
    'id': id,
    'name': name,
    'category': category,
    'brandNames': brands,
    'isHighAlert': ?isHighAlert,
    'isAntibiotic': ?isAntibiotic,
    'facilityLevels': ?facilityLevels,
    'antibioticInfo': ?antibioticInfo,
    'lasaNote': lasaNote,
    'lookAlikeSoundAlike': lookAlike,
    'interactions': interactions,
    'dosageForms': [
      {
        'form': form,
        'strengths': strengths,
        'indications': indications,
        'adultDosing': {'dose': adultDose},
        'pediatricDosing': {'dose': pedDose},
        'renalDosing': {
          'crclOver50': 'No change',
          'crcl10to50': 'Use caution',
          'crclUnder10': 'Avoid'
        },
        'pregnancyInfo': {
          'category': 'C',
          'summary': 'Use if benefit > risk',
          'lactation': 'Caution'
        },
        'contraindications': ['Hypersensitivity'],
        'adverseEffects': ['GI upset'],
        'clinicalPearls': ['Take with food']
      }
    ]
  };
}

void main() {
  group('Drug Formulary Screen UI Tests', () {
    late FakeContentRepository fakeContentRepository;

    final amoxicillin = Drug.fromJson(_baseDrug(
      id: 'amoxicillin',
      name: 'Amoxicillin',
      category: 'Antimicrobial',
      brands: ['Amoxil', 'Novamox'],
      form: 'Capsule',
      strengths: ['250 mg', '500 mg'],
      indications: ['Otitis Media', 'Sinusitis', 'CAP'],
      adultDose: '500 mg to 1 g PO TID',
      pedDose: '40-90 mg/kg/day in 2-3 divided doses',
      isAntibiotic: true,
      facilityLevels: [
        'healthPost',
        'healthCentre',
        'primaryHospital',
        'generalHospital',
        'specializedHospital'
      ],
      antibioticInfo: {
        'awareCategory': 'access',
        'culturesToCollect': ['Blood culture before first dose if sepsis'],
        'defaultReviewStopDays': '48–72 hours review, step-down',
        'spectrumOfActivity': ['Gram-positive: S. pneumoniae'],
        'stewardshipNotes':
            'Prefer narrow-spectrum amoxicillin over co-amoxiclav when indicated.'
      },
      lasaNote: null,
      lookAlike: ['Amoxicillin vs Ampicillin'],
    ));

    final gentamicin = Drug.fromJson(_baseDrug(
      id: 'gentamicin',
      name: 'Gentamicin',
      category: 'Antimicrobial',
      brands: ['Garamycin'],
      form: 'IV Injection',
      strengths: ['80 mg/2 mL'],
      indications: ['Sepsis', 'Pyelonephritis'],
      adultDose: '5 mg/kg IV ONCE daily',
      pedDose: '6–7.5 mg/kg/day q8h',
      isHighAlert: true,
      isAntibiotic: true,
      facilityLevels: [
        'healthCentre',
        'primaryHospital',
        'generalHospital',
        'specializedHospital'
      ],
      antibioticInfo: {
        'awareCategory': 'access',
        'restrictedIndications': [
          'Not for routine use at Health Post level'
        ]
      },
      lasaNote: 'LASA: Gentamicin vs Amikacin vs Tobramycin',
      lookAlike: ['Gentamicin ↔ Amikacin'],
      interactions: [
        {
          'agent': 'Loop diuretics (furosemide)',
          'effect': 'Increased ototoxicity',
          'severity': 'High',
          'management': 'Avoid combination'
        }
      ],
    ));

    final ibuprofen = Drug.fromJson(_baseDrug(
      id: 'ibuprofen',
      name: 'Ibuprofen',
      category: 'Analgesic / NSAID',
      brands: ['Brufen', 'Advil'],
      form: 'Tablet',
      strengths: ['200 mg', '400 mg'],
      indications: ['Pain', 'Fever', 'Arthritis'],
      adultDose: '200-400 mg PO q6-8h',
      pedDose: '5–10 mg/kg q6-8h',
      isHighAlert: false,
      isAntibiotic: false,
      facilityLevels: [
        'healthPost',
        'healthCentre',
        'primaryHospital',
        'generalHospital',
        'specializedHospital'
      ],
      interactions: [
        {
          'agent': 'ACE inhibitors',
          'effect': 'Reduced BP response + AKI risk',
          'severity': 'Moderate',
          'management': 'Monitor BP and Cr'
        }
      ],
    ));

    setUp(() {
      fakeContentRepository =
          FakeContentRepository([amoxicillin, gentamicin, ibuprofen]);
    });

    testWidgets('Renders DrugFormularyScreen with search and drugs',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));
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
      expect(find.text('Gentamicin'), findsOneWidget);
      expect(find.text('Ibuprofen'), findsOneWidget);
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
      expect(find.text('Amoxicillin'), findsWidgets);
    });

    testWidgets('Search filters by name and class name', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));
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
      expect(find.text('Gentamicin'), findsNothing);
    });

    testWidgets('High-alert filter shows only Gentamicin', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: DrugFormularyScreen(
            contentRepository: fakeContentRepository,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('High-Alert only'));
      await tester.pumpAndSettle();

      expect(find.text('Gentamicin'), findsOneWidget);
      expect(find.text('Amoxicillin'), findsNothing);
      expect(find.text('Ibuprofen'), findsNothing);
    });

    testWidgets('Antibiotics-only filter shows Amoxicillin + Gentamicin',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: DrugFormularyScreen(
            contentRepository: fakeContentRepository,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Antibiotics only'));
      await tester.pumpAndSettle();

      expect(find.text('Amoxicillin'), findsOneWidget);
      expect(find.text('Gentamicin'), findsOneWidget);
      expect(find.text('Ibuprofen'), findsNothing);
    });

    testWidgets('Health Post facility excludes Gentamicin (higher-level)',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: DrugFormularyScreen(
            contentRepository: fakeContentRepository,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Health Post'));
      await tester.pumpAndSettle();

      expect(find.text('Amoxicillin'), findsOneWidget);
      expect(find.text('Ibuprofen'), findsOneWidget);
      expect(find.text('Gentamicin'), findsNothing);
    });

    testWidgets('Drug card shows HIGH-ALERT badge for Gentamicin',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: DrugFormularyScreen(
            contentRepository: fakeContentRepository,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('HIGH-ALERT'), findsOneWidget);
    });

    testWidgets('Drug detail collapsible panels expose Liquid Glass controls', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(home: DrugDetailScreen(drug: amoxicillin)),
      );
      await tester.pumpAndSettle();

      final disclosure = find.byType(HibirGlassActionButton).first;
      expect(disclosure, findsOneWidget);
      await tester.tap(disclosure);
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: disclosure,
          matching: find.byIcon(Icons.keyboard_arrow_up_rounded),
        ),
        findsOneWidget,
      );
    });

    testWidgets('DrugDetail shows stewardship card for antibiotics',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: DrugDetailScreen(drug: amoxicillin),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Antibiotic Stewardship (AWaRe)'), findsOneWidget);
      await tester.tap(find.text('Antibiotic Stewardship (AWaRe)'));
      await tester.pumpAndSettle();
      expect(find.text('AWaRe: Access'), findsOneWidget);
      expect(
          find.byWidgetPredicate((w) =>
              w is Text &&
              (w.data ?? '').contains('Blood culture before first dose')),
          findsOneWidget);
    });

    testWidgets('DrugDetail shows high-alert banner for Gentamicin',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: DrugDetailScreen(drug: gentamicin),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('HIGH-ALERT MEDICATION'), findsOneWidget);
      expect(
          find.byWidgetPredicate((w) =>
              w is Text &&
              (w.data ?? '').contains('Independent double-check')),
          findsOneWidget);
    });

    testWidgets('DrugDetail shows LASA card when LASA info present',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          home: DrugDetailScreen(drug: gentamicin),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Look-Alike / Sound-Alike (LASA) Caution'),
          findsOneWidget);
      expect(find.textContaining('Gentamicin vs Amikacin vs Tobramycin'), findsOneWidget);
    });

    testWidgets('DrugDetail shows interactions with severity', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          home: DrugDetailScreen(drug: ibuprofen),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Clinically Significant Interactions'), findsOneWidget);
      await tester.tap(find.text('Clinically Significant Interactions'));
      await tester.pumpAndSettle();
      expect(find.text('ACE inhibitors'), findsOneWidget);
      expect(find.text('MODERATE'), findsOneWidget);
    });

    testWidgets('DrugDetail facility coverage: 5 levels for amoxicillin',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: DrugDetailScreen(drug: amoxicillin),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Facility Formulary Coverage'), findsOneWidget);
      await tester.tap(find.text('Facility Formulary Coverage'));
      await tester.pumpAndSettle();
      for (final l in const [
        'Health Post',
        'Health Centre',
        'Primary Hospital',
        'General Hospital',
        'Specialized Hospital'
      ]) {
        expect(find.text(l), findsOneWidget);
      }
    });

    testWidgets('DrugDetail shows prescription checklist learning card',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          home: DrugDetailScreen(drug: ibuprofen),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Prescription Writing Checklist'));
      await tester.tap(find.text('Prescription Writing Checklist'));
      await tester.pumpAndSettle();
      expect(find.text('1.  Right Patient'), findsOneWidget);
      expect(find.text('10.  Counselling & Consent'), findsOneWidget);
    });
  });
}
