import 'package:flutter/material.dart';
import '../constants/theme.dart';
import '../screens/calculators/medicine/cha2ds2_vasc_calculator.dart';
import '../screens/calculators/medicine/curb65_calculator.dart';
import '../screens/calculators/medicine/wells_score_calculator.dart';
import '../screens/calculators/medicine/sofa_calculator.dart';
import '../screens/calculators/medicine/vasopressor_calculator.dart';
import '../screens/calculators/surgery/parkland_calculator.dart';
import '../screens/calculators/surgery/braden_calculator.dart';
import '../screens/calculators/pediatrics/ga_delivery_calculator.dart';
import '../screens/calculators/pediatrics/apgar_calculator.dart';
import '../screens/calculators/pediatrics/maintenance_fluid_calculator.dart';
import '../screens/calculators/pediatrics/neonate_growth_calculator.dart';
import '../screens/growth_assessment_screen.dart';
import '../screens/lab_interpretation_screen.dart';
import '../screens/calculators/pediatrics/pediatric_dosing_calculator.dart';

class CalculatorItem {
  final String id;
  final String module;
  final String name;
  final String description;
  final IconData icon;
  final Color color;
  final WidgetBuilder builder;

  const CalculatorItem({
    required this.id,
    required this.module,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.builder,
  });
}

class CalculatorModules {
  static const obgyn = 'obgyn';
  static const medicine = 'medicine';
  static const surgery = 'surgery';
  static const pediatrics = 'pediatrics';
}

class CalculatorRegistry {
  static final List<CalculatorItem> all = [
    CalculatorItem(
      id: 'medicine_cha2ds2_vasc',
      module: CalculatorModules.medicine,
      name: 'CHA2DS2-VASc Calculator',
      description: 'Stroke risk assessment in atrial fibrillation patients',
      icon: Icons.favorite,
      color: AppTheme.errorColor,
      builder: (context) => const CHA2DS2VAScCalculator(),
    ),
    CalculatorItem(
      id: 'medicine_curb65',
      module: CalculatorModules.medicine,
      name: 'CURB-65 Calculator',
      description: 'Pneumonia severity assessment and management',
      icon: Icons.air,
      color: AppTheme.accentBlue,
      builder: (context) => const Curb65Calculator(),
    ),
    CalculatorItem(
      id: 'medicine_wells',
      module: CalculatorModules.medicine,
      name: 'Wells Score Calculator',
      description: 'Deep vein thrombosis probability assessment',
      icon: Icons.bloodtype,
      color: AppTheme.pediatricsColor,
      builder: (context) => const WellsScoreCalculator(),
    ),
    CalculatorItem(
      id: 'medicine_sofa',
      module: CalculatorModules.medicine,
      name: 'SOFA Score Calculator',
      description: 'Sequential organ failure assessment in ICU',
      icon: Icons.monitor_heart,
      color: AppTheme.warningColor,
      builder: (context) => const SofaScoreCalculator(),
    ),
    CalculatorItem(
      id: 'medicine_vasopressor',
      module: CalculatorModules.medicine,
      name: 'Vasopressor Calculator',
      description: 'Critical care vasopressor dosing calculations',
      icon: Icons.medication,
      color: AppTheme.successColor,
      builder: (context) => const VasopressorCalculator(),
    ),
    CalculatorItem(
      id: 'medicine_labs',
      module: CalculatorModules.medicine,
      name: 'Lab Interpretation & Calculators',
      description: 'Reference ranges and quick lab tools',
      icon: Icons.science,
      color: AppTheme.accentTeal,
      builder: (context) => const LabInterpretationScreen(),
    ),
    CalculatorItem(
      id: 'surgery_parkland',
      module: CalculatorModules.surgery,
      name: 'Burn Resuscitation Calculator',
      description: 'Parkland formula for fluid resuscitation',
      icon: Icons.local_fire_department,
      color: AppTheme.errorColor,
      builder: (context) => const ParklandCalculator(),
    ),
    CalculatorItem(
      id: 'surgery_braden',
      module: CalculatorModules.surgery,
      name: 'Braden Score Calculator',
      description: 'Pressure ulcer risk assessment',
      icon: Icons.health_and_safety,
      color: AppTheme.accentTeal,
      builder: (context) => const BradenScoreCalculator(),
    ),
    CalculatorItem(
      id: 'peds_ga_delivery',
      module: CalculatorModules.pediatrics,
      name: 'Gestational Age at Delivery',
      description: 'Calculate GA at delivery and classify term/preterm status',
      icon: Icons.schedule,
      color: AppTheme.pediatricsColor,
      builder: (context) => const GADeliveryCalculator(),
    ),
    CalculatorItem(
      id: 'peds_apgar',
      module: CalculatorModules.pediatrics,
      name: 'Apgar Score Calculator',
      description: 'Newborn assessment tool for immediate postnatal care',
      icon: Icons.baby_changing_station,
      color: AppTheme.obgynColor,
      builder: (context) => const ApgarCalculator(),
    ),
    CalculatorItem(
      id: 'peds_maintenance_fluid',
      module: CalculatorModules.pediatrics,
      name: 'Maintenance Fluid Calculator',
      description: 'Pediatric fluid requirements calculation',
      icon: Icons.water_drop,
      color: AppTheme.accentTeal,
      builder: (context) => const MaintenanceFluidCalculator(),
    ),
    CalculatorItem(
      id: 'peds_growth',
      module: CalculatorModules.pediatrics,
      name: 'Pediatric Growth Assessment',
      description: 'WHO growth standards and anthropometric calculators',
      icon: Icons.child_care,
      color: AppTheme.accentBlue,
      builder: (context) => const GrowthAssessmentScreen(),
    ),
    CalculatorItem(
      id: 'peds_neonate_growth',
      module: CalculatorModules.pediatrics,
      name: 'Neonate Growth Calculator',
      description:
          'Corrected-age growth assessment for neonates (WFA, WFH, LHFA, HCFA)',
      icon: Icons.baby_changing_station,
      color: AppTheme.accentTeal,
      builder: (context) => const NeonateGrowthCalculator(),
    ),
    CalculatorItem(
      id: 'peds_dosing',
      module: CalculatorModules.pediatrics,
      name: 'Pediatric Drug Dosing',
      description: 'Weight-based dosing for common medications',
      icon: Icons.medication,
      color: AppTheme.primaryColor,
      builder: (context) => const PediatricDosingCalculator(),
    ),
  ];

  static List<CalculatorItem> byModule(String module) {
    return all.where((item) => item.module == module).toList();
  }
}
