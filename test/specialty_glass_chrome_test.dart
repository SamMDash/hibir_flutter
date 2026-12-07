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
import 'package:hibir/widgets/clinical_calculator_card.dart';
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
    testWidgets('${entry.key} uses glass app bar and hub banner',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: entry.value),
      );
      await tester.pump();

      // One surface is the floating SliverAppBar background; the other is
      // the specialty/bedside hub banner. Clinical cards stay solid.
      expect(find.byType(HibirGlassSurface), findsNWidgets(2));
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


  testWidgets('Lab Interpretation uses glass app bar and reference banner',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: LabInterpretationScreen()),
    );
    await tester.pump();

    expect(find.byType(HibirGlassSurface), findsNWidgets(2));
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

    expect(find.byType(HibirGlassActionButton), findsNWidgets(2));
  });


  testWidgets('About screen uses glass preference, feedback and link surfaces',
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
    expect(find.byType(HibirGlassSurface), findsNWidgets(5));
    expect(find.byType(HibirGlassActionButton), findsNWidgets(3));
    expect(find.text('We Value Your Feedback'), findsOneWidget);
  });

}
