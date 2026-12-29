import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hibir/screens/calculators/medicine/sofa_calculator.dart';
import 'package:hibir/screens/calculators/medicine/wells_score_calculator.dart';
import 'package:hibir/screens/calculators/obgyn/gestational_age_calculator.dart';
import 'package:hibir/screens/calculators/pediatrics/comprehensive_growth_calculator.dart';
import 'package:hibir/screens/calculators/pediatrics/dehydration_fluid_calculator.dart';
import 'package:hibir/screens/calculators/pediatrics/ga_delivery_calculator.dart';
import 'package:hibir/screens/calculators/pediatrics/hcfa_calculator.dart';
import 'package:hibir/screens/calculators/pediatrics/lhfa_calculator.dart';
import 'package:hibir/screens/calculators/pediatrics/maintenance_fluid_calculator.dart';
import 'package:hibir/screens/calculators/pediatrics/neonate_growth_calculator.dart';
import 'package:hibir/screens/calculators/pediatrics/wfa_calculator.dart';
import 'package:hibir/screens/calculators/pediatrics/wfh_calculator.dart';
import 'package:hibir/screens/calculators/surgery/braden_calculator.dart';
import 'package:hibir/screens/calculators/surgery/parkland_calculator.dart';
import 'package:hibir/screens/calculators/surgery/triage_calculator.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';

void main() {
  final calculators = <String, Widget>{
    'SOFA': const SofaScoreCalculator(),
    'Wells Score': const WellsScoreCalculator(),
    'Gestational Age': const GestationalAgeCalculator(),
    'Comprehensive Growth': const ComprehensiveGrowthCalculator(),
    'Dehydration Fluid': const DehydrationFluidCalculator(),
    'Gestational Age at Delivery': const GADeliveryCalculator(),
    'Head Circumference for Age': const HCFACalculator(),
    'Length/Height for Age': const LHFACalculator(),
    'Maintenance Fluid': const MaintenanceFluidCalculator(),
    'Neonate Growth': const NeonateGrowthCalculator(),
    'Weight for Age': const WFACalculator(),
    'Weight for Height': const WFHCalculator(),
    'Braden Scale': const BradenScoreCalculator(),
    'Parkland Formula': const ParklandCalculator(),
    'Emergency Triage': const TriageCalculator(),
  };

  for (final entry in calculators.entries) {
    testWidgets('${entry.key} renders its borderless header backdrop',
        (tester) async {
      await tester.pumpWidget(MaterialApp(home: entry.value));
      await tester.pump();

      expect(find.byType(HibirHeaderBackdrop), findsAtLeastNWidgets(1));
    });
  }
}
