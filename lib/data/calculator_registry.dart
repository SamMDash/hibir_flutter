import 'package:flutter/material.dart';
import '../constants/theme.dart';
import '../screens/calculators/medicine/cha2ds2_vasc_calculator.dart';
import '../screens/calculators/medicine/curb65_calculator.dart';
import '../screens/calculators/medicine/wells_score_calculator.dart';
import '../screens/calculators/medicine/sofa_calculator.dart';
import '../screens/calculators/medicine/vasopressor_calculator.dart';
import '../screens/calculators/medicine/egfr_crcl_calculator.dart';
import '../screens/calculators/medicine/dka_protocol_calculator.dart';
import '../screens/calculators/surgery/parkland_calculator.dart';
import '../screens/calculators/surgery/braden_calculator.dart';
import '../screens/calculators/surgery/alvarado_score_calculator.dart';
import '../screens/calculators/surgery/gcs_calculator.dart';
import '../screens/calculators/surgery/rabies_pep_calculator.dart';
import '../screens/calculators/surgery/triage_calculator.dart';
import '../screens/calculators/obgyn/gestational_age_calculator.dart';
import '../screens/calculators/obgyn/bishop_score_calculator.dart';
import '../screens/calculators/obgyn/mgso4_protocol_calculator.dart';
import '../screens/calculators/pediatrics/ga_delivery_calculator.dart';
import '../screens/calculators/pediatrics/apgar_calculator.dart';
import '../screens/calculators/pediatrics/maintenance_fluid_calculator.dart';
import '../screens/calculators/pediatrics/neonate_growth_calculator.dart';
import '../screens/calculators/pediatrics/sam_calculator.dart';
import '../screens/calculators/pediatrics/dehydration_fluid_calculator.dart';
import '../screens/growth_assessment_screen.dart';
import '../screens/lab_interpretation_screen.dart';
import '../screens/calculators/pediatrics/pediatric_dosing_calculator.dart';
import '../screens/formulary/drug_formulary_screen.dart';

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
    // === OBGYN ===
    CalculatorItem(
      id: 'obgyn_ga_edd',
      module: CalculatorModules.obgyn,
      name: 'Gestational Age & EDD Calculator',
      description:
          'Ethiopian calendar (ዓ.ም.) & early ultrasound dating correlation',
      icon: Icons.calendar_month_rounded,
      color: AppTheme.obgynColor,
      builder: (context) => const GestationalAgeCalculator(),
    ),
    CalculatorItem(
      id: 'obgyn_bishop',
      module: CalculatorModules.obgyn,
      name: 'Bishop Score (Induction)',
      description: 'Cervical ripening and labor induction readiness assessment',
      icon: Icons.pregnant_woman,
      color: AppTheme.obgynColor,
      builder: (context) => const BishopScoreCalculator(),
    ),
    CalculatorItem(
      id: 'obgyn_mgso4',
      module: CalculatorModules.obgyn,
      name: 'MgSO₄ Protocol (Eclampsia)',
      description: 'Pritchard & Zuspan dosing, toxicity checklist & antidote',
      icon: Icons.shield_outlined,
      color: const Color(0xFF9333EA),
      builder: (context) => const MgSO4ProtocolCalculator(),
    ),

    // === INTERNAL MEDICINE ===
    CalculatorItem(
      id: 'medicine_curb65',
      module: CalculatorModules.medicine,
      name: 'CURB-65 & CRB-65 Calculator',
      description: 'Pneumonia severity assessment & Ethiopian STG antibiotics',
      icon: Icons.air,
      color: AppTheme.accentBlue,
      builder: (context) => const Curb65Calculator(),
    ),
    CalculatorItem(
      id: 'medicine_wells',
      module: CalculatorModules.medicine,
      name: 'Wells DVT Score & Management',
      description: 'Deep vein thrombosis probability & Ethiopian anticoagulation',
      icon: Icons.bloodtype,
      color: AppTheme.pediatricsColor,
      builder: (context) => const WellsScoreCalculator(),
    ),
    CalculatorItem(
      id: 'medicine_egfr_crcl',
      module: CalculatorModules.medicine,
      name: 'eGFR & CrCl Calculator',
      description: 'CKD-EPI 2021, Cockcroft-Gault & renal drug dose adjustments',
      icon: Icons.filter_alt_outlined,
      color: AppTheme.accentTeal,
      builder: (context) => const EgfrCrclCalculator(),
    ),
    CalculatorItem(
      id: 'medicine_dka',
      module: CalculatorModules.medicine,
      name: 'DKA Management Protocol',
      description: 'Adult & pediatric fluid resuscitation, insulin & potassium',
      icon: Icons.monitor_heart,
      color: const Color(0xFFDC2626),
      builder: (context) => const DkaProtocolCalculator(),
    ),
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
      name: 'Lab Interpretation & Tools',
      description: 'Reference ranges, anion gap & corrected calcium',
      icon: Icons.science,
      color: AppTheme.accentTeal,
      builder: (context) => const LabInterpretationScreen(),
    ),

    CalculatorItem(
      id: 'medicine_drug_formulary',
      module: CalculatorModules.medicine,
      name: 'Essential Drug Formulary',
      description: 'EFDA/NEML 50+ drugs, suspensions, renal adjustments & local brands',
      icon: Icons.medication_outlined,
      color: AppTheme.medicineColor,
      builder: (context) => const DrugFormularyScreen(),
    ),

    // === SURGERY & EMERGENCY ===
    CalculatorItem(
      id: 'surgery_triage',
      module: CalculatorModules.surgery,
      name: 'Emergency Triage (EHMI)',
      description: 'Ethiopian Hospital Management Initiative triage & TEWS',
      icon: Icons.emergency,
      color: const Color(0xFFDC2626),
      builder: (context) => const TriageCalculator(),
    ),
    CalculatorItem(
      id: 'surgery_gcs',
      module: CalculatorModules.surgery,
      name: 'Glasgow Coma Scale (GCS)',
      description: 'Adult & pediatric neurological trauma scale with GCS-P',
      icon: Icons.psychology,
      color: const Color(0xFF4F46E5),
      builder: (context) => const GcsCalculator(),
    ),
    CalculatorItem(
      id: 'surgery_alvarado',
      module: CalculatorModules.surgery,
      name: 'Alvarado Appendicitis Score',
      description: 'MANTRELS acute appendicitis decision aid & antibiotics',
      icon: Icons.healing,
      color: AppTheme.surgeryColor,
      builder: (context) => const AlvaradoScoreCalculator(),
    ),
    CalculatorItem(
      id: 'surgery_parkland',
      module: CalculatorModules.surgery,
      name: 'Burn Resuscitation (Parkland)',
      description: 'Rule of Nines, 24h Ringer\'s Lactate & urine output titration',
      icon: Icons.local_fire_department,
      color: AppTheme.errorColor,
      builder: (context) => const ParklandCalculator(),
    ),
    CalculatorItem(
      id: 'surgery_rabies',
      module: CalculatorModules.surgery,
      name: 'Rabies PEP (EPHI Protocol)',
      description: 'Wound care, RIG dosage & dual calendar vaccination schedule',
      icon: Icons.pets,
      color: const Color(0xFFD97706),
      builder: (context) => const RabiesPepCalculator(),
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

    // === PEDIATRICS ===
    CalculatorItem(
      id: 'peds_dosing',
      module: CalculatorModules.pediatrics,
      name: 'Pediatric Drug Dosing',
      description: 'Weight-based dosing & liquid suspension (mL) for 30+ NEML drugs',
      icon: Icons.medication_liquid,
      color: AppTheme.primaryColor,
      builder: (context) => const PediatricDosingCalculator(),
    ),
    CalculatorItem(
      id: 'peds_sam',
      module: CalculatorModules.pediatrics,
      name: 'SAM Protocol & Feeding',
      description: 'Inpatient F-75/ReSoMal & OTP RUTF sachets (Ethiopian FMOH)',
      icon: Icons.child_care,
      color: AppTheme.pediatricsColor,
      builder: (context) => const SAMCalculator(),
    ),
    CalculatorItem(
      id: 'peds_dehydration',
      module: CalculatorModules.pediatrics,
      name: 'Dehydration Fluid Planner',
      description: 'WHO/IMNCI diarrhea Plan A, Plan B (ORS) & Plan C (IV fluids)',
      icon: Icons.water_drop_outlined,
      color: AppTheme.accentBlue,
      builder: (context) => const DehydrationFluidCalculator(),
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
      id: 'peds_ga_delivery',
      module: CalculatorModules.pediatrics,
      name: 'Gestational Age at Delivery',
      description: 'Calculate GA at delivery and classify term/preterm status',
      icon: Icons.schedule,
      color: AppTheme.pediatricsColor,
      builder: (context) => const GADeliveryCalculator(),
    ),
    CalculatorItem(
      id: 'peds_maintenance_fluid',
      module: CalculatorModules.pediatrics,
      name: 'Maintenance Fluid Calculator',
      description: 'Holliday-Segar 4-2-1 pediatric daily fluid requirements',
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
      description: 'Corrected-age growth assessment for neonates (WFA, WFH, LHFA, HCFA)',
      icon: Icons.baby_changing_station,
      color: AppTheme.accentTeal,
      builder: (context) => const NeonateGrowthCalculator(),
    ),
  ];

  static List<CalculatorItem> byModule(String module) {
    return all.where((item) => item.module == module).toList();
  }
}
