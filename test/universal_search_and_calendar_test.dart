import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hibir/data/protocol_data.dart';
import 'package:hibir/models/drug_model.dart';
import 'package:hibir/models/ethiopian_date.dart';
import 'package:hibir/models/protocol_model.dart';
import 'package:hibir/services/content_repository.dart';
import 'package:hibir/widgets/universal_search_delegate.dart';
import 'package:hibir/widgets/calendar_converter_sheet.dart';
import 'package:hibir/widgets/ethiopian_calendar_picker.dart';
import 'package:hibir/widgets/emergency_hotlines_sheet.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';
import 'package:hibir/screens/favorites_screen.dart';

Map<String, dynamic> _baseDrug({
  required String id,
  required String name,
  required String category,
  required List<String> brands,
  required String form,
  required List<String> strengths,
  required List<String> indications,
  required String adultDose,
  required String pedDose,
  required List<String> facilityLevels,
}) {
  return {
    'id': id,
    'name': name,
    'category': category,
    'therapeuticClasses': [category],
    'brandNames': brands,
    'isHighAlert': false,
    'isAntibiotic': false,
    'dosageForms': [
      {
        'form': form,
        'strengths': strengths,
        'indications': indications,
        'adultDose': adultDose,
        'pediatricDose': pedDose,
      }
    ],
    'facilityLevels': facilityLevels,
    'pregnancyCategory': 'C',
    'pregnancyRiskSummary': 'Use with caution.',
    'lactationSafety': 'Compatible.',
    'contraindications': ['Hypersensitivity'],
    'adverseReactions': ['Headache'],
    'clinicalPearls': ['Take with food.'],
  };
}

class _FakeContentRepository extends ContentRepository {
  @override
  Future<List<ClinicalProtocol>> getProtocols() async => ProtocolData.all;

  @override
  Future<List<Drug>> loadAllDrugs() async => [
        Drug.fromJson(_baseDrug(
          id: 'coartem',
          name: 'Artemether + Lumefantrine (Coartem)',
          category: 'Antimalarial',
          brands: ['Coartem'],
          form: 'Tablet',
          strengths: ['20/120 mg'],
          indications: ['Malaria', 'Uncomplicated P. falciparum'],
          adultDose: '4 tabs at 0, 8, 24, 36, 48, 60 hr',
          pedDose: 'Weight-based 6-dose regimen',
          facilityLevels: [
            'healthCenter',
            'primaryHospital',
            'generalHospital',
            'specializedHospital'
          ],
        )),
      ];
}

void main() {
  group('Dual-Calendar Conversion Math & Model Tests', () {
    test('Ethiopian to Gregorian and back is consistent', () {
      // Meskerem 1, 2016 E.C. is September 11, 2023 G.C.
      final eth = EthiopianDate(year: 2016, month: 1, day: 1);
      final greg = eth.toGregorian();
      expect(greg.year, equals(2023));
      expect(greg.month, equals(9));
      expect(greg.day, equals(11));

      final convertedBack = EthiopianDate.fromGregorian(greg);
      expect(convertedBack.year, equals(2016));
      expect(convertedBack.month, equals(1));
      expect(convertedBack.day, equals(1));
    });

    test('Ethiopian leap year and month days', () {
      final leapYear = EthiopianDate(year: 2015, month: 13, day: 1);
      expect(leapYear.isLeap, isTrue);
      expect(leapYear.daysInMonth, equals(6));

      final normalYear = EthiopianDate(year: 2016, month: 13, day: 1);
      expect(normalYear.isLeap, isFalse);
      expect(normalYear.daysInMonth, equals(5));
    });
  });

  group('Universal Search Delegate UI Tests', () {
    testWidgets('Builds search suggestions with popular clinical queries',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              return Scaffold(
                floatingActionButton: FloatingActionButton(
                  onPressed: () {
                    showSearch(
                      context: context,
                      delegate: UniversalSearchDelegate(context),
                    );
                  },
                ),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Open search
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      expect(find.text('High-Yield Clinical Searches'), findsOneWidget);
      expect(find.byType(HibirGlassSurface), findsOneWidget);
      expect(find.byType(HibirGlassActionButton), findsOneWidget);
      expect(find.text('Instant Search Index'), findsOneWidget);
      expect(find.text('Pre-eclampsia & Eclampsia'), findsOneWidget);
      expect(find.text('Bishop Score'), findsOneWidget);

      await tester.tap(find.byType(HibirGlassActionButton).first);
      await tester.pumpAndSettle();
      expect(find.text('High-Yield Clinical Searches'), findsNothing);
    });

    testWidgets('Search query returns categorised calculators, protocols, and drugs',
        (tester) async {
      final fakeRepo = _FakeContentRepository();
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              return Scaffold(
                floatingActionButton: FloatingActionButton(
                  onPressed: () {
                    showSearch(
                      context: context,
                      delegate: UniversalSearchDelegate(
                        context,
                        contentRepository: fakeRepo,
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Open search
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      // Search for "Malaria"
      final searchField = find.byType(TextField);
      await tester.enterText(searchField, 'Malaria');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Search toolbar exposes both the back and clear actions as glass controls.
      expect(find.byType(HibirGlassActionButton), findsNWidgets(2));

      // Should find STG protocols and antimalarial drugs
      expect(find.text('Ethiopian STG Clinical Protocols'), findsOneWidget);
      expect(find.text('Essential Medicines Formulary (EFDA/NEML)'), findsOneWidget);
      expect(find.widgetWithText(HibirGlassSurface, 'Malaria'), findsWidgets);
      expect(find.text('Artemether + Lumefantrine (Coartem)'), findsOneWidget);
    });
  });

  group('Calendar Converter Sheet UI Tests', () {
    testWidgets('Opens CalendarConverterSheet and shows dual calendar dates',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CalendarConverterSheet(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Calendar Converter'), findsOneWidget);
      expect(find.byType(HibirGlassSurface), findsOneWidget);
      expect(find.text('Equivalent date'), findsOneWidget);
      expect(find.text('Ethiopian Calendar (ዓ.ም.)'), findsOneWidget);
      expect(find.text('Gregorian Calendar (G.C.)'), findsOneWidget);

      // Appointment tools are intentionally collapsed by default.
      await tester.tap(find.text('Plan a follow-up'));
      await tester.pumpAndSettle();
      expect(find.text('+7 Days (1 Wk)'), findsOneWidget);
      expect(find.text('+14 Days (2 Wks)'), findsOneWidget);

      // Switch to Gregorian mode before opening its native date picker.
      await tester.tap(find.text('Gregorian'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.event).first);
      await tester.pumpAndSettle();
      expect(find.byType(HibirGlassSurface), findsNWidgets(2));
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      // Tap +7 Days preset
      await tester.tap(find.text('+7 Days (1 Wk)'));
      await tester.pumpAndSettle();

      // Tap Today preset
      await tester.tap(find.text('Today'));
      await tester.pumpAndSettle();
    });

    testWidgets(
        'Clinical Appointment Scheduler supports manual duration, weekday filter, and calendar matrix',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CalendarConverterSheet(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Expand the optional appointment planner before testing its controls.
      await tester.tap(find.text('Plan a follow-up'));
      await tester.pumpAndSettle();

      // Verify Appointment Header and Elements
      expect(find.text('Clinical Appointment & Clinic Day Scheduler'), findsOneWidget);
      expect(find.text('Custom Follow-up Interval:'), findsOneWidget);
      expect(find.text('Target Clinic Weekday (ቀጠሮ የሚሰጥበት ቀን):'), findsOneWidget);
      expect(find.text('Calendar Matrix (ቀን መቁጠሪያ ሰንጠረዥ)'), findsOneWidget);
      expect(find.text('CONFIRMED CLINICAL APPOINTMENT'), findsOneWidget);

      // Enter a custom manual interval: 12 days
      final textField = find.widgetWithText(TextField, '14');
      if (textField.evaluate().isNotEmpty) {
        await tester.enterText(textField, '12');
        await tester.pumpAndSettle();
      }

      // Tap a clinic weekday: Monday (ሰኞ (Mon))
      final mondayChip = find.text('ሰኞ (Mon)');
      expect(mondayChip, findsOneWidget);
      await tester.tap(mondayChip);
      await tester.pumpAndSettle();

      // Nearest clinic days options should appear or exact match
      expect(
        find.textContaining('Earlier / ቀደምት').evaluate().isNotEmpty ||
            find.textContaining('Exact Match').evaluate().isNotEmpty,
        isTrue,
      );

      // Verify Calendar matrix shows weekday headers
      expect(find.text('ሰኞ'), findsWidgets);
      expect(find.text('ማክ'), findsWidgets);
      expect(find.text('ረቡ'), findsWidgets);

      // Verify copy appointment note button works without throwing
      final copyApptButton = find.text('Copy Appointment Note');
      expect(copyApptButton, findsOneWidget);
      await tester.ensureVisible(copyApptButton);
      await tester.tap(copyApptButton);
      await tester.pumpAndSettle();
    });
  });

  group('Calendar Converter Sheet UI Tests', () {
    testWidgets('modal calendar converter dismisses with system back',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => CalendarConverterSheet.show(context),
                child: const Text('Open calendar converter'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open calendar converter'));
      await tester.pumpAndSettle();
      expect(find.text('Calendar Converter'), findsOneWidget);
      expect(find.byType(HibirGlassSurface), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close_rounded).last);
      await tester.pumpAndSettle();
      expect(find.text('Calendar Converter'), findsNothing);
    });
  });

  group('Emergency Directory Glass UI', () {
    testWidgets('opens the emergency directory on a glass sheet',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => EmergencyHotlinesSheet.show(context),
                child: const Text('Emergency directory'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Emergency directory'));
      await tester.pumpAndSettle();

      expect(
        find.ancestor(
          of: find.text('Ethiopian Emergency Directory'),
          matching: find.byType(HibirGlassSurface),
        ),
        findsOneWidget,
      );
      expect(find.byType(HibirGlassSurface), findsAtLeastNWidgets(1));
      expect(find.text('Ethiopian Emergency Directory'), findsOneWidget);
      expect(find.text('991'), findsOneWidget);

      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Ethiopian Emergency Directory'), findsNothing);
    });
  });

  group('Ethiopian Calendar Picker Glass UI', () {
    testWidgets('opens the date picker inside a liquid glass surface',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EthiopianCalendarPicker(
              buttonText: 'Choose Ethiopian date',
              onDateSelected: (_) {},
            ),
          ),
        ),
      );

      expect(find.byType(OutlinedButton), findsOneWidget);
      await tester.tap(find.text('Choose Ethiopian date'));
      await tester.pumpAndSettle();

      expect(find.byType(HibirGlassSurface), findsOneWidget);
      expect(find.byType(Dialog), findsOneWidget);
    });
  });

  group('Favorites Screen UI Integration Tests', () {
    testWidgets('FavoritesScreen displays search banner and quick tool cards',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: FavoritesScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('HIBIR Medical'), findsOneWidget);
      expect(find.text('Dual Calendar'), findsOneWidget);
      expect(find.text('Drug Formulary'), findsOneWidget);
      expect(find.text('Favorite Calculators'), findsOneWidget);
      expect(find.byIcon(Icons.search_rounded), findsWidgets);
      expect(find.byIcon(Icons.calendar_month_outlined), findsOneWidget);
    });
  });
}
