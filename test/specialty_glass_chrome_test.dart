import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hibir/screens/favorites_screen.dart';
import 'package:hibir/screens/medicine_screen.dart';
import 'package:hibir/screens/obgyn_screen.dart';
import 'package:hibir/screens/pediatrics_screen.dart';
import 'package:hibir/screens/surgery_screen.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';
import 'package:hibir/widgets/clinical_calculator_card.dart';

void main() {
  final specialtyScreens = <String, Widget>{
    'Favorites': const FavoritesScreen(),
    'ObGyn': const ObGynScreen(),
    'Pediatrics': const PediatricsScreen(),
    'Medicine': const MedicineScreen(),
    'Surgery': const SurgeryScreen(),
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
  testWidgets('Favorites quick tools use standalone Liquid Glass actions',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: FavoritesScreen()),
    );
    await tester.pump();

    expect(find.byTooltip('Dual Calendar: 🇪🇹 Ethio ↔ 🌐 Greg'), findsOneWidget);
    expect(find.byTooltip('Drug Formulary: EFDA 50+ medicines'), findsOneWidget);
    expect(find.byType(HibirGlassActionButton), findsNWidgets(2));
  });

}
