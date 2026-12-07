import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hibir/constants/theme.dart';
import 'package:hibir/screens/calculators/medicine/egfr_crcl_calculator.dart';
import 'package:hibir/screens/calculators/medicine/sofa_calculator.dart';
import 'package:hibir/screens/calculators/medicine/vasopressor_calculator.dart';
import 'package:hibir/screens/calculators/medicine/wells_score_calculator.dart';
import 'package:hibir/screens/calculators/obgyn/bishop_score_calculator.dart';
import 'package:hibir/screens/calculators/obgyn/gestational_age_calculator.dart';
import 'package:hibir/screens/calculators/obgyn/mgso4_protocol_calculator.dart';
import 'package:hibir/screens/calculators/pediatrics/apgar_calculator.dart';
import 'package:hibir/screens/calculators/pediatrics/comprehensive_growth_calculator.dart';
import 'package:hibir/screens/calculators/pediatrics/dehydration_fluid_calculator.dart';
import 'package:hibir/screens/calculators/pediatrics/ga_delivery_calculator.dart';
import 'package:hibir/screens/calculators/pediatrics/hcfa_calculator.dart';
import 'package:hibir/screens/calculators/pediatrics/lhfa_calculator.dart';
import 'package:hibir/screens/calculators/pediatrics/maintenance_fluid_calculator.dart';
import 'package:hibir/screens/calculators/pediatrics/neonate_growth_calculator.dart';
import 'package:hibir/screens/calculators/pediatrics/pediatric_dosing_calculator.dart';
import 'package:hibir/screens/calculators/pediatrics/sam_calculator.dart';
import 'package:hibir/screens/calculators/pediatrics/wfa_calculator.dart';
import 'package:hibir/screens/calculators/pediatrics/wfh_calculator.dart';
import 'package:hibir/screens/calculators/surgery/alvarado_score_calculator.dart';
import 'package:hibir/screens/calculators/surgery/braden_calculator.dart';
import 'package:hibir/screens/calculators/surgery/gcs_calculator.dart';
import 'package:hibir/screens/calculators/surgery/parkland_calculator.dart';
import 'package:hibir/screens/calculators/surgery/rabies_pep_calculator.dart';
import 'package:hibir/screens/calculators/surgery/triage_calculator.dart';

void main() {
  final calculators = <String, Widget Function()>{
    'eGFR / CrCl': () => const EgfrCrclCalculator(),
    'SOFA': () => const SofaScoreCalculator(),
    'Vasopressor': () => const VasopressorCalculator(),
    'Wells Score': () => const WellsScoreCalculator(),
    'Bishop Score': () => const BishopScoreCalculator(),
    'Gestational Age': () => const GestationalAgeCalculator(),
    'MgSO4 Protocol': () => const MgSO4ProtocolCalculator(),
    'APGAR': () => const ApgarCalculator(),
    'Comprehensive Growth': () => const ComprehensiveGrowthCalculator(),
    'Dehydration Fluid': () => const DehydrationFluidCalculator(),
    'Gestational Age at Delivery': () => const GADeliveryCalculator(),
    'Head Circumference for Age': () => const HCFACalculator(),
    'Length/Height for Age': () => const LHFACalculator(),
    'Maintenance Fluid': () => const MaintenanceFluidCalculator(),
    'Neonate Growth': () => const NeonateGrowthCalculator(),
    'Pediatric Dosing': () => const PediatricDosingCalculator(),
    'Severe Acute Malnutrition': () => const SAMCalculator(),
    'Weight for Age': () => const WFACalculator(),
    'Weight for Height': () => const WFHCalculator(),
    'Alvarado Score': () => const AlvaradoScoreCalculator(),
    'Braden Scale': () => const BradenScoreCalculator(),
    'Glasgow Coma Scale': () => const GcsCalculator(),
    'Parkland Formula': () => const ParklandCalculator(),
    'Rabies PEP': () => const RabiesPepCalculator(),
    'Triage': () => const TriageCalculator(),
  };

  const viewports = <Size>[
    Size(390, 844),
    Size(1280, 900),
  ];

  for (final entry in calculators.entries) {
    testWidgets('${entry.key} lays out without overflow on phone and desktop',
        (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final viewport in viewports) {
        tester.view.physicalSize = viewport;
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: entry.value(),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 150));

        final exception = tester.takeException();
        if (exception != null) {
          // Preserve the render-tree creator chain so CI failures identify the
          // exact Row/RenderFlex that needs a responsive layout correction.
          debugDumpRenderTree();
          var details = exception.toString();
          try {
            final diagnostics =
                (exception as dynamic).diagnostics as List<dynamic>;
            details = diagnostics.map((node) => node.toString()).join('\\n');
          } catch (_) {
            // Keep the original exception text if detailed diagnostics are unavailable.
          }
          fail(
            '${entry.key} overflowed at ${viewport.width}x${viewport.height}:\\n$details',
          );
        }
      }
    });
  }
}
