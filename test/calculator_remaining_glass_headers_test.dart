import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hibir/screens/calculators/medicine/sofa_calculator.dart';
import 'package:hibir/screens/calculators/medicine/wells_score_calculator.dart';
import 'package:hibir/screens/calculators/pediatrics/comprehensive_growth_calculator.dart';
import 'package:hibir/screens/calculators/pediatrics/dehydration_fluid_calculator.dart';
import 'package:hibir/screens/calculators/pediatrics/maintenance_fluid_calculator.dart';
import 'package:hibir/screens/calculators/pediatrics/wfh_calculator.dart';
import 'package:hibir/screens/calculators/surgery/braden_calculator.dart';
import 'package:hibir/screens/calculators/surgery/parkland_calculator.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';

void main() {
  final calculators = <String, Widget>{
    'SOFA / Weight for Age': const SofaScoreCalculator(),
    'Wells Score': const WellsScoreCalculator(),
    'Comprehensive Growth': const ComprehensiveGrowthCalculator(),
    'Dehydration Fluid': const DehydrationFluidCalculator(),
    'Maintenance Fluid': const MaintenanceFluidCalculator(),
    'Weight for Height': const WFHCalculator(),
    'Braden Scale': const BradenScoreCalculator(),
    'Parkland Formula': const ParklandCalculator(),
  };

  for (final entry in calculators.entries) {
    testWidgets('${entry.key} renders its liquid glass header',
        (tester) async {
      await tester.pumpWidget(MaterialApp(home: entry.value));
      await tester.pump();

      expect(find.byType(HibirGlassSurface), findsOneWidget);
    });
  }
}
