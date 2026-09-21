import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hibir/models/ethiopian_date.dart';
import 'package:hibir/widgets/universal_search_delegate.dart';
import 'package:hibir/widgets/calendar_converter_sheet.dart';
import 'package:hibir/screens/favorites_screen.dart';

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
      expect(find.text('Instant Search Index'), findsOneWidget);
      expect(find.text('Pre-eclampsia & Eclampsia'), findsOneWidget);
      expect(find.text('Bishop Score'), findsOneWidget);
    });

    testWidgets('Search query returns categorised calculators, protocols, and drugs',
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

      // Search for "Malaria"
      final searchField = find.byType(TextField);
      await tester.enterText(searchField, 'Malaria');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Should find STG protocols and antimalarial drugs
      expect(find.text('Ethiopian STG Clinical Protocols'), findsOneWidget);
      expect(find.text('Essential Medicines Formulary (EFDA/NEML)'), findsOneWidget);
      expect(find.widgetWithText(Card, 'Malaria'), findsWidgets);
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

      expect(find.text('Dual-Calendar Suite'), findsOneWidget);
      expect(find.text('CONVERTED CLINICAL DATE'), findsOneWidget);
      expect(find.text('Ethiopian Calendar (ዓ.ም.)'), findsOneWidget);
      expect(find.text('Gregorian Calendar (G.C.)'), findsOneWidget);
      expect(find.text('+7 Days (1 Wk)'), findsOneWidget);
      expect(find.text('+14 Days (2 Wks)'), findsOneWidget);

      // Tap +7 Days preset
      await tester.tap(find.text('+7 Days (1 Wk)'));
      await tester.pumpAndSettle();

      // Tap Today preset
      await tester.tap(find.text('Today'));
      await tester.pumpAndSettle();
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
      expect(find.byIcon(Icons.search), findsWidgets);
      expect(find.byIcon(Icons.calendar_month_outlined), findsOneWidget);
    });
  });
}
