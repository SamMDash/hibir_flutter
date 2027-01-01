import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hibir/screens/about_screen.dart';
import 'package:hibir/screens/favorites_screen.dart';
import 'package:hibir/screens/growth_assessment_screen.dart';
import 'package:hibir/screens/lab_interpretation_screen.dart';
import 'package:hibir/screens/medicine_screen.dart';
import 'package:hibir/screens/obgyn_screen.dart';
import 'package:hibir/screens/pediatrics_screen.dart';
import 'package:hibir/screens/surgery_screen.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';
import 'package:hibir/widgets/responsive_card_grid.dart';
import 'package:hibir/providers/theme_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final specialtyScreens = <String, Widget>{
    'Favorites': const FavoritesScreen(),
    'ObGyn': const ObGynScreen(),
    'Pediatrics': const PediatricsScreen(),
    'Medicine': const MedicineScreen(),
    'Surgery': const SurgeryScreen(),
    'Growth Assessment': const GrowthAssessmentScreen(),
    'Lab Interpretation': const LabInterpretationScreen(),
  };

  for (final entry in specialtyScreens.entries) {
    testWidgets('${entry.key} uses borderless header backdrop and glass hub banner',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: entry.value),
      );
      await tester.pump();

      expect(find.byType(HibirHeaderBackdrop), findsOneWidget);
      expect(find.byType(HibirGlassSurface), findsAtLeastNWidgets(1));
    });
  }

  for (final entry in specialtyScreens.entries.where((e) => !{'Favorites', 'Lab Interpretation'}.contains(e.key))) {
    testWidgets('${entry.key} uses the responsive calculator catalog',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(1000, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(MaterialApp(home: entry.value));
      await tester.pump();

      expect(find.byType(ResponsiveCardGrid), findsAtLeastNWidgets(1));
    });
  }


  testWidgets('Lab Interpretation uses borderless header and glass reference banner',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: LabInterpretationScreen()),
    );
    await tester.pump();

    expect(find.byType(HibirHeaderBackdrop), findsOneWidget);
    // The Reference label is a TabBar tab in the sliver app bar, not
    // content inside a glass card. Verify the actual reference-range section
    // is hosted by a glass surface instead.
    expect(
      find.ancestor(
        of: find.text('Electrolytes (Adults)'),
        matching: find.byType(HibirGlassSurface),
      ),
      findsOneWidget,
    );
    expect(find.byType(HibirGlassSurface), findsAtLeastNWidgets(1));
    expect(find.text('Lab Interpretation'), findsOneWidget);
    expect(find.text('Reference'), findsOneWidget);
    expect(find.text('Calculators'), findsOneWidget);
  });

  testWidgets('Favorites quick tools use standalone Liquid Glass actions',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: FavoritesScreen()),
    );
    await tester.pump();

    expect(find.byType(HibirGlassActionButton), findsNWidgets(3));
  });


  testWidgets('About screen uses borderless header and glass preference, feedback and link surfaces',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final themeProvider = ThemeProvider();
    addTearDown(themeProvider.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<ThemeProvider>.value(
        value: themeProvider,
        child: const MaterialApp(home: AboutScreen()),
      ),
    );
    await tester.pump();

    expect(find.text('Theme'), findsOneWidget);
    expect(find.byType(HibirHeaderBackdrop), findsOneWidget);
    expect(find.byType(HibirGlassSurface), findsAtLeastNWidgets(4));
    expect(find.byType(HibirGlassActionButton), findsNWidgets(3));
    expect(find.text('We Value Your Feedback'), findsOneWidget);
  });

}
