import 'package:flutter/material.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';
import 'package:hibir/widgets/responsive_sliver_padding.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../../../constants/theme.dart';
import '../../../data/calculator_registry.dart';
import '../../../models/history_entry.dart';
import '../../../services/history_database.dart';

class PediatricDosingCalculator extends StatefulWidget {
  /// Optional formulary link used to open the calculator with a medicine selected.
  final String? initialMedicationId;

  const PediatricDosingCalculator({super.key, this.initialMedicationId});

  @override
  State<PediatricDosingCalculator> createState() => _PediatricDosingCalculatorState();
}

class _PediatricDosingCalculatorState extends State<PediatricDosingCalculator> {
  final _weightController = TextEditingController();
  final _ageController = TextEditingController();
  final _patientIdController = TextEditingController();
  final _searchController = TextEditingController();

  String? _selectedMedicationId;
  String _weight = '';
  String _patientId = '';
  String _ageMonths = '';
  String _searchQuery = '';
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    final initialId = widget.initialMedicationId;
    final initialMedication =
        initialId == null ? null : medicationsData[initialId];
    if (initialMedication != null) {
      _selectedMedicationId = initialId;
      _searchQuery = initialMedication['name'] as String? ?? '';
      _searchController.text = _searchQuery;
    }
  }

  @override
  void dispose() {
    _weightController.dispose();
    _ageController.dispose();
    _patientIdController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  final List<String> _categories = [
    'All',
    'Antibiotics',
    'Antimalarials',
    'Emergency & Neuro',
    'Allergy & Respiratory',
    'Analgesics',
    'Nutrition & GI',
  ];

  static const Map<String, Map<String, dynamic>> medicationsData = {
    // === ANTIBIOTICS ===
    'amoxicillin': {
      'safetyNote': 'Check penicillin allergy; choose the regimen for the specific infection and local guideline.',
      'aware': 'Access',
      'neonatalRequiresSpecialist': true,
      'name': 'Amoxicillin (Oral Suspension)',
      'source': 'Ethiopian Primary Health Care Guidelines 2021; Ethiopian Medicines Formulary, 3rd edition 2025; Ethiopian EML 2024 (formulations).',
      'category': 'Antibiotics',
      'dosePerKg': 30.0,
      'dosePerKgMax': 30.0,
      'unit': 'mg/kg/dose',
      'dividedDoses': 3,
      'frequency': '30 mg/kg per dose every 8 hours for 5 days for non-severe childhood pneumonia as specified by the Ethiopian primary-care guideline.',
      'indication': 'Non-severe childhood pneumonia with fast breathing/wheeze under the Ethiopian primary-care algorithm; other infections may require a different regimen.',
      'suspensionOptions': [
        {'strengthMg': 125, 'volumeMl': 5, 'label': '125 mg / 5 mL'},
        {'strengthMg': 250, 'volumeMl': 5, 'label': '250 mg / 5 mL'},
      ],
      'maxDailyDoseMg': 3000,
      'maxSingleDoseMg': 1000,
    },
    'amox_clav': {
      'safetyNote': 'Calculate using the amoxicillin component only; check penicillin allergy and avoid unnecessary broad-spectrum use.',
      'aware': 'Access',
      'neonatalRequiresSpecialist': true,
      'name': 'Amoxicillin-Clavulanate (Augmentin)',
      'source': 'Ethiopian Medicines Formulary, 3rd edition 2025; Ethiopian EML 7th edition 2024 (formulations).',
      'category': 'Antibiotics',
      'dosePerKg': 45.0,
      'dosePerKgMax': 45.0,
      'unit': 'mg/kg/day (amoxicillin component)',
      'dividedDoses': 3,
      'frequency': '45 mg/kg/day of the amoxicillin component, divided every 8 hours; duration depends on the infection and local guideline.',
      'indication': 'Persistent otitis media, sinusitis, animal bites, complicated skin infections',
      'suspensionOptions': [
        {'strengthMg': 125, 'volumeMl': 5, 'label': '156.25 mg / 5 mL (125 mg amoxicillin + 31.25 mg clavulanate)'},
        {'strengthMg': 250, 'volumeMl': 5, 'label': '312.5 mg / 5 mL (250 mg amoxicillin + 62.5 mg clavulanate)'},
      ],
      'maxDailyDoseMg': 2000,
    },
    'ampicillin': {
      'doseConcentrationMgPerMl': 100.0,
      'safetyNote': 'IV/IM administration and interval depend on age and infection severity; neonatal regimen is not calculated here.',
      'aware': 'Access',
      'neonatalRequiresSpecialist': true,
      'name': 'Ampicillin (IV / IM)',
      'source': 'Ethiopia IMNCI Guideline 2022; Ethiopian Pediatric Hospital Care guidance.',
      'category': 'Antibiotics',
      'dosePerKg': 50.0,
      'dosePerKgMax': 50.0,
      'unit': 'mg/kg/dose',
      'dividedDoses': 4,
      'frequency': 'Every 6 hours IV slow push over 3–5 minutes',
      'indication': 'Severe pneumonia and suspected sepsis; neonatal infections require a separate neonatal protocol.',
      'vialOptions': [
        {'strengthMg': 500, 'label': '500 mg vial (reconstitute with 5 mL sterile water = 100 mg/mL)'},
        {'strengthMg': 1000, 'label': '1 g vial (reconstitute with 10 mL = 100 mg/mL)'},
      ],
      'maxSingleDoseMg': 2000,
    },
    'ceftriaxone': {
      'safetyNote': 'Avoid in neonates with hyperbilirubinaemia and follow neonatal restrictions; do not use this routine dose for meningitis.',
      'aware': 'Watch',
      'neonatalRequiresSpecialist': true,
      'name': 'Ceftriaxone (IV / IM)',
      'source': 'Ethiopian Standard Treatment Guidelines for General Hospitals, 4th edition 2021.',
      'category': 'Antibiotics',
      'dosePerKg': 50.0,
      'dosePerKgMax': 50.0,
      'unit': 'mg/kg/dose (routine regimen; meningitis requires a separate protocol)',
      'dividedDoses': 1,
      'frequency': 'Once daily IV infusion over 30 min (or deep IM reconstituted with 1% lidocaine)',
      'indication': 'Selected severe bacterial infections and pyelonephritis; meningitis requires a separate high-dose protocol.',
      'vialOptions': [
        {'strengthMg': 500, 'label': '500 mg vial'},
        {'strengthMg': 1000, 'label': '1 g vial'},
      ],
      'maxDailyDoseMg': 2000,
    },
    'cefixime': {
      'aware': 'Watch',
      'neonatalRequiresSpecialist': true,
      'name': 'Cefixime (Oral Suspension)',
      'source': 'Ethiopian Standard Treatment Guidelines for General Hospitals, 4th edition 2021; Ethiopian EML 2024 (strengths).',
      'category': 'Antibiotics',
      'dosePerKg': 8.0,
      'dosePerKgMax': 8.0,
      'unit': 'mg/kg/day',
      'dividedDoses': 1,
      'frequency': 'Once daily (or divided q12h) for 7–10 days',
      'indication': 'Uncomplicated UTI, shigellosis, switch therapy for respiratory infections',
      'suspensionOptions': [
        {'strengthMg': 100, 'volumeMl': 5, 'label': '100 mg / 5 mL'},
        {'strengthMg': 200, 'volumeMl': 5, 'label': '200 mg / 5 mL'},
        {'strengthMg': 500, 'volumeMl': 5, 'label': '500 mg / 5 mL'},
      ],
      'maxDailyDoseMg': 400,
    },
    'gentamicin': {
      'neonatalRequiresSpecialist': true,
      'doseConcentrationMgPerMl': 40.0,
      'safetyNote': 'Check renal function and urine output; monitor levels where available. Do not use this calculator for neonates.',
      'aware': 'Access',
      'name': 'Gentamicin (IV / IM)',
      'source': 'Ethiopia IMNCI Guideline 2022 and national pediatric infection protocols; neonatal dosing is excluded from this calculator.',
      'category': 'Antibiotics',
      'dosePerKg': 5.0,
      'dosePerKgMax': 5.0,
      'unit': 'mg/kg/dose (children > 1 month; neonatal dosing is separate)',
      'dividedDoses': 1,
      'frequency': 'Single daily dose IV infusion over 30–60 min or deep IM',
      'indication': 'Selected serious gram-negative infections in children older than 1 month; neonatal dosing is excluded.',
      'vialOptions': [
        {'strengthMg': 80, 'volumeMl': 2, 'label': '80 mg / 2 mL ampoule (40 mg/mL)'},
        {'strengthMg': 20, 'volumeMl': 2, 'label': '20 mg / 2 mL ampoule (10 mg/mL for neonates)'},
      ],
      'maxDailyDoseMg': 360,
    },
    'metronidazole': {
      'safetyNote': 'Dose and duration vary by indication; use a disease-specific regimen.',
      'aware': 'Access',
      'neonatalRequiresSpecialist': true,
      'name': 'Metronidazole (Oral / IV)',
      'source': 'Ethiopian Medicines Formulary, 3rd edition 2025; WHO Pocket Book of Hospital Care for Children; Ethiopian EML 2024 (formulations).',
      'category': 'Antibiotics',
      'dosePerKg': 7.5,
      'dosePerKgMax': 7.5,
      'unit': 'mg/kg/dose',
      'dividedDoses': 3,
      'frequency': '7.5 mg/kg per dose every 8 hours for selected anaerobic infections; duration depends on infection.',
      'indication': 'Selected anaerobic infections; protozoal infections such as amoebiasis and giardiasis require different regimens.',
      'suspensionOptions': [
        {'strengthMg': 200, 'volumeMl': 5, 'label': '200 mg / 5 mL (as benzoate)'},
        {'strengthMg': 125, 'volumeMl': 5, 'label': '125 mg / 5 mL'},
      ],
      'maxSingleDoseMg': 400,
    },
    'azithromycin': {
      'safetyNote': 'Dose schedule is day-specific; use only for an appropriate indication and review QT-prolonging risk.',
      'aware': 'Watch',
      'neonatalRequiresSpecialist': true,
      'name': 'Azithromycin (Oral Suspension)',
      'source': 'WHO AWaRe Antibiotic Book 2022; Ethiopian EML 2024 (Watch classification and formulations).',
      'category': 'Antibiotics',
      'dosePerKg': 10.0,
      'dosePerKgMax': 10.0,
      'unit': 'mg/kg/dose (Day 1 10 mg/kg; Days 2–5 5 mg/kg)',
      'dividedDoses': 1,
      'frequency': 'Day 1: 10 mg/kg once; Days 2–5: 5 mg/kg once daily. This result shows both daily dose amounts.',
      'maintenanceDosePerKg': 5.0,
      'indication': 'Selected atypical respiratory infections; pertussis and other indications may require a different regimen.',
      'suspensionOptions': [
        {'strengthMg': 200, 'volumeMl': 5, 'label': '200 mg / 5 mL'},
      ],
      'maxDailyDoseMg': 500,
    },
    'cotrimoxazole': {
      'safetyNote': 'Dose is expressed as trimethoprim; avoid in young infants and check sulfonamide allergy.',
      'aware': 'Access',
      'name': 'Cotrimoxazole (TMP-SMX Oral Suspension)',
      'source': 'Ethiopia IMNCI Guideline 2022; dose expressed as trimethoprim component.',
      'category': 'Antibiotics',
      'dosePerKg': 4.0,
      'dosePerKgMax': 4.0,
      'unit': 'mg/kg/dose of TMP (20 mg/kg SMX)',
      'dividedDoses': 2,
      'frequency': 'Every 12 hours for 5 days for the selected treatment indication.',
      'indication': 'Selected bacterial infections including UTI and shigellosis; prophylaxis uses a different regimen and is not calculated here.',
      'suspensionOptions': [
        {'strengthMg': 40, 'volumeMl': 5, 'label': '240 mg / 5 mL (40 mg TMP + 200 mg SMX)'},
      ],
      'maxSingleDoseMg': 160,
      'minAgeMonths': 2,
    },
    'crystalline_penicillin': {
      'safetyNote': 'Confirm units (IU), route, indication and interval; high-dose penicillin requires careful preparation.',
      'aware': 'Access',
      'neonatalRequiresSpecialist': true,
      'name': 'Crystalline Penicillin G (IV / IM)',
      'source': 'WHO Pocket Book of Hospital Care for Children, 2nd edition; indication-specific regimens must be checked.',
      'category': 'Antibiotics',
      'dosePerKg': 50000.0,
      'dosePerKgMax': 50000.0,
      'unit': 'IU/kg/dose',
      'dividedDoses': 4,
      'frequency': 'Every 6 hours IV slow infusion over 15–30 min',
      'indication': 'Severe pneumonia, congenital syphilis, infective endocarditis, tetanus',
      'vialOptions': [
        {'strengthMg': 1000000, 'label': '1,000,000 IU (1 MU) vial'},
        {'strengthMg': 5000000, 'label': '5,000,000 IU (5 MU) vial'},
      ],
      'maxDailyDoseMg': 24000000,
    },

    // === ANTIMALARIALS ===
    'coartem': {
      'neonatalRequiresSpecialist': true,
      'name': 'Artemether-Lumefantrine (Coartem 20/120mg)',
      'source': 'Ethiopian National Malaria Guideline, 5th edition 2022.',
      'category': 'Antimalarials',
      'dosePerKg': 0.0,
      'unit': 'tablets per dose',
      'isWeightBanded': true,
      'frequency': '6-dose regimen given over 3 days (0h, 8h, 24h, 36h, 48h, 60h) with fatty food/milk',
      'indication': 'Uncomplicated P. falciparum malaria, mixed malaria infections',
      'bands': [
        {'minKg': 5.0, 'maxKg': 14.9, 'tabs': '1 tablet per dose (6 doses total = 6 tabs)'},
        {'minKg': 15.0, 'maxKg': 24.9, 'tabs': '2 tablets per dose (6 doses total = 12 tabs)'},
        {'minKg': 25.0, 'maxKg': 34.9, 'tabs': '3 tablets per dose (6 doses total = 18 tabs)'},
        {'minKg': 35.0, 'maxKg': 100.0, 'tabs': '4 tablets per dose (6 doses total = 24 tabs)'},
      ],
    },
    'artesunate_iv': {
      'neonatalRequiresSpecialist': true,
      'doseConcentrationMgPerMl': 10.0,
      'showDailyTotal': false,
      'name': 'Artesunate (IV / IM for Severe Malaria)',
      'source': 'Ethiopian National Malaria Guideline, 5th edition 2022; WHO malaria guidance.',
      'category': 'Antimalarials',
      'dosePerKg': 3.0,
      'dosePerKgMax': 3.0,
      'weightThresholdKg': 20,
      'doseAtOrAboveThreshold': 2.4,
      'unit': 'mg/kg/dose (3.0 mg/kg if < 20 kg; 2.4 mg/kg if ≥ 20 kg)',
      'dividedDoses': 1,
      'frequency': 'Given at 0 hours, 12 hours, 24 hours, then once daily until patient can tolerate oral Coartem',
      'indication': 'Severe/complicated malaria (cerebral, severe anemia, prostration, hypoglycemia)',
      'vialOptions': [
        {'strengthMg': 60, 'label': '60 mg vial (dissolve in 1 mL 5% sodium bicarbonate, then dilute with 5 mL saline = 10 mg/mL)'},
      ],
      'maxSingleDoseMg': 240,
    },

    // === EMERGENCY & NEUROLOGY ===
    'diazepam': {
      'neonatalRequiresSpecialist': true,
      'doseConcentrationMgPerMl': 5.0,
      'showDailyTotal': false,
      'name': 'Diazepam (IV for Convulsions)',
      'source': 'WHO Pocket Book of Hospital Care for Children, 2nd edition; route-specific dosing must be selected.',
      'category': 'Emergency & Neuro',
      'dosePerKg': 0.2,
      'dosePerKgMax': 0.2,
      'unit': 'mg/kg/dose (IV only)',
      'dividedDoses': 1,
      'frequency': 'Give slowly IV over 2–3 minutes. May repeat once after 10 minutes if seizures continue; monitor airway and breathing.',
      'indication': 'Status epilepticus (IV route; respiratory monitoring and airway support required).',
      'vialOptions': [
        {'strengthMg': 10, 'volumeMl': 2, 'label': '10 mg / 2 mL ampoule (5 mg/mL)'},
      ],
      'maxSingleDoseMg': 10,
    },
    'diazepam_rectal': {
      'neonatalRequiresSpecialist': true,
      'doseConcentrationMgPerMl': 5.0,
      'showDailyTotal': false,
      'name': 'Diazepam (Rectal for Convulsions)',
      'aliases': ['rectal diazepam', 'stesolid'],
      'category': 'Emergency & Neuro',
      'dosePerKg': 0.5,
      'dosePerKgMax': 0.5,
      'unit': 'mg/kg/dose',
      'dividedDoses': 1,
      'frequency': 'Single rectal dose; may repeat only according to the emergency seizure protocol. Monitor breathing and arrange urgent assessment.',
      'indication': 'Prolonged convulsive seizure when IV access is not available.',
      'vialOptions': [
        {'strengthMg': 10, 'volumeMl': 2, 'label': '10 mg / 2 mL ampoule (5 mg/mL; route-specific use)'},
      ],
      'maxSingleDoseMg': 10,
      'source': 'WHO Pocket Book of Hospital Care for Children, 2nd edition; route-specific emergency protocol.',
    },
    'phenobarbital': {
      'neonatalRequiresSpecialist': true,
      'doseConcentrationMgPerMl': 200.0,
      'showDailyTotal': false,
      'name': 'Phenobarbital (IV / IM / Oral)',
      'source': 'WHO Pocket Book of Hospital Care for Children, 2nd edition; neonatal seizure protocols.',
      'category': 'Emergency & Neuro',
      'dosePerKg': 20.0,
      'dosePerKgMax': 20.0,
      'unit': 'mg/kg loading dose (maintenance: 3–5 mg/kg/day)',
      'dividedDoses': 1,
      'frequency': 'Loading: 20 mg/kg IV infused over 20–30 min. Maintenance started 12–24h later.',
      'indication': 'First-line anticonvulsant in neonates, recurrent status epilepticus in infants',
      'vialOptions': [
        {'strengthMg': 200, 'volumeMl': 1, 'label': '200 mg / 1 mL ampoule'},
      ],
      'maxSingleDoseMg': 1000,
    },
    'adrenaline_anaphylaxis': {
      'name': 'Adrenaline 1:1000 (IM) — Anaphylaxis',
      'aliases': ['epinephrine', 'adrenaline', 'anaphylaxis'],
      'category': 'Emergency & Neuro',
      'isAgeBanded': true,
      'showDailyTotal': false,
      'frequency': 'Inject IM into the anterolateral thigh. Repeat every 5–15 minutes if symptoms persist; reassess ABCs and arrange urgent transfer. Do not delay adrenaline for IV access.',
      'indication': 'First-line treatment of suspected anaphylaxis. Use the 1 mg/mL (1:1000) solution for IM injection; do not give IV bolus adrenaline for routine anaphylaxis.',
      'ageBands': [
        {'minMonths': 0, 'maxMonths': 5, 'label': 'Infants under 6 months', 'dose': '100–150 micrograms (0.10–0.15 mL of 1 mg/mL); use clinical judgement within the formulary range'},
        {'minMonths': 6, 'maxMonths': 71, 'label': 'Children 6 months–5 years', 'dose': '150 micrograms (0.15 mL of 1 mg/mL)'},
        {'minMonths': 72, 'maxMonths': 143, 'label': 'Children 6–11 years', 'dose': '300 micrograms (0.30 mL of 1 mg/mL)'},
        {'minMonths': 144, 'maxMonths': 215, 'label': 'Children 12–17 years', 'dose': '500 micrograms (0.50 mL); consider 300 micrograms in a small or prepubertal child'},
      ],
      'source': 'Ethiopian Medicines Formulary, 3rd edition 2025, Adrenaline — emergency treatment of acute anaphylaxis.',
    },
    'adrenaline_asthma': {
      'name': 'Adrenaline 1:1000 (IM/SC) — Severe Wheeze Rescue',
      'aliases': ['epinephrine', 'adrenaline asthma', 'refractory asthma'],
      'category': 'Emergency & Neuro',
      'doseConcentrationMgPerMl': 1.0,
      'showDailyTotal': false,
      'dosePerKg': 0.01,
      'dosePerKgMax': 0.01,
      'unit': 'mg/kg/dose IM/SC (1 mg/mL solution)',
      'dividedDoses': 1,
      'frequency': 'Only for absent air entry or no response after 3 salbutamol doses in severe wheeze: IM/SC every 15–20 minutes if indicated; avoid repeat if pulse ≥180/min and refer urgently.',
      'indication': 'Rescue adjunct for life-threatening severe wheeze/asthma under the Ethiopian child wheeze protocol. This is NOT the anaphylaxis regimen.',
      'vialOptions': [
        {'strengthMg': 1, 'volumeMl': 1, 'label': '1 mg / 1 mL ampoule (1:1000 neat)'},
      ],
      'maxSingleDoseMg': 0.4,
      'source': 'Ethiopian Primary Health Care Guidelines 2021, Child Wheeze — severe asthma rescue protocol (0.01 mL/kg, maximum 0.4 mL).',
      'safetyNote': 'Do not use this entry for anaphylaxis. For suspected anaphylaxis, select the separate age-banded anaphylaxis entry.',
    },
    'dextrose_10': {
      'neonatalRequiresSpecialist': true,
      'showDailyTotal': false,
      'name': 'Dextrose 10% (Hypoglycemia Bolus)',
      'source': 'Ethiopian Primary Health Care Guidelines; pediatric emergency hypoglycemia protocol.',
      'category': 'Emergency & Neuro',
      'dosePerKg': 5.0,
      'dosePerKgMax': 5.0,
      'unit': 'mL/kg IV bolus',
      'dividedDoses': 1,
      'frequency': 'Give 5 mL/kg D10W (0.5 g/kg) IV push over 3–5 min, then maintain with D5W infusion',
      'indication': 'Pediatric hypoglycemia (RBS < 54 mg/dL or < 3 mmol/L). Recheck glucose in 15–30 min.',
    },
    'dexamethasone': {
      'neonatalRequiresSpecialist': true,
      'doseConcentrationMgPerMl': 4.0,
      'showDailyTotal': false,
      'name': 'Dexamethasone (Oral / IM for Croup)',
      'source': 'Ethiopian Primary Health Care Guidelines 2021; indication-specific maximums apply.',
      'category': 'Emergency & Neuro',
      'dosePerKg': 0.6,
      'dosePerKgMax': 0.6,
      'unit': 'mg/kg/dose',
      'dividedDoses': 1,
      'frequency': 'Single oral/IM dose for croup; do not reuse this dose for meningitis or other indications.',
      'indication': 'Moderate to severe croup (single-dose regimen); other indications require a separate protocol.',
      'vialOptions': [
        {'strengthMg': 4, 'volumeMl': 1, 'label': '4 mg / 1 mL ampoule'},
      ],
      'maxSingleDoseMg': 20,
    },
    'hydrocortisone': {
      'neonatalRequiresSpecialist': true,
      'name': 'Hydrocortisone (IV / IM)',
      'source': 'Ethiopian Primary Health Care Guidelines 2021; severe asthma protocol.',
      'category': 'Emergency & Neuro',
      'dosePerKg': 4.0,
      'dosePerKgMax': 4.0,
      'unit': 'mg/kg/dose',
      'dividedDoses': 1,
      'frequency': 'Single slow IV dose for moderate asthma when oral prednisolone cannot be given; follow the acute asthma protocol.',
      'indication': 'Moderate asthma exacerbation when oral prednisolone cannot be given; other indications require separate protocols.',
      'vialOptions': [
        {'strengthMg': 100, 'label': '100 mg vial'},
      ],
      'maxSingleDoseMg': 250,
      'showDailyTotal': false,
    },

    // === ANALGESICS & ANTIPYRETICS ===
    'paracetamol': {
      'safetyNote': 'Check all other paracetamol-containing products and reduce/avoid in significant liver disease.',
      'neonatalRequiresSpecialist': true,
      'neonatalAgeCutoffMonths': 1,
      'name': 'Paracetamol / Acetaminophen (Syrup & Drops)',
      'aliases': ['acetaminophen', 'calpol', 'panadol'],
      'source': 'Ethiopia IMNCI Guideline 2022; Ethiopian EML 2024 (available formulations).',
      'category': 'Analgesics',
      'dosePerKg': 15.0,
      'dosePerKgMax': 15.0,
      'unit': 'mg/kg/dose',
      'dividedDoses': 4,
      'frequency': 'Every 4–6 hours as needed for fever or mild-to-moderate pain (max 4 doses/24h)',
      'indication': 'Fever > 38.5°C, mild to moderate pain, post-vaccination discomfort',
      'suspensionOptions': [
        {'strengthMg': 120, 'volumeMl': 5, 'label': '120 mg / 5 mL syrup'},
        {'strengthMg': 250, 'volumeMl': 5, 'label': '250 mg / 5 mL syrup'},
        {'strengthMg': 100, 'volumeMl': 1, 'label': '100 mg / 1 mL pediatric drops'},
      ],
      'maxSingleDoseMg': 1000,
      'maxDailyDosePerKg': 60,
    },
    'ibuprofen': {
      'safetyNote': 'Avoid in dehydration, renal impairment, active GI bleeding or NSAID hypersensitivity.',
      'name': 'Ibuprofen (Oral Suspension)',
      'aliases': ['brufen'],
      'category': 'Analgesics',
      'dosePerKg': 10.0,
      'dosePerKgMax': 10.0,
      'unit': 'mg/kg/dose',
      'dividedDoses': 3,
      'frequency': 'Every 8 hours with food if needed; maximum 30 mg/kg/day. Avoid dehydration and renal impairment. Not for children under 6 months.',
      'indication': 'Fever, inflammatory musculoskeletal pain, juvenile arthritis',
      'suspensionOptions': [
        {'strengthMg': 100, 'volumeMl': 5, 'label': '100 mg / 5 mL syrup'},
      ],
      'maxSingleDoseMg': 400,
      'maxDailyDosePerKg': 30,
      'minAgeMonths': 6,
      'source': 'MSF Paediatric Care Guidelines 2024 (avoid under 6 months); Ethiopian EML 7th edition 2024 (formulations).',
    },

    // === NUTRITION & GI ===
    'zinc_sulfate': {
      'name': 'Zinc Sulfate (Dispersible Tablets)',
      'source': 'Ethiopia IMNCI Guideline 2022.',
      'category': 'Nutrition & GI',
      'dosePerKg': 0.0,
      'unit': 'tablets daily for 10–14 days',
      'isAgeBanded': true,
      'frequency': 'Once daily dissolved in clean water or breastmilk for 10–14 days',
      'indication': 'Acute diarrhea / gastroenteritis management in children under 5 years',
      'ageBands': [
        {'minMonths': 0, 'maxMonths': 5, 'label': 'Infants < 6 months', 'dose': '10 mg once daily (1/2 of 20 mg dispersible tablet)'},
        {'minMonths': 6, 'maxMonths': 59, 'label': 'Children 6 months to 5 years', 'dose': '20 mg once daily (1 whole 20 mg dispersible tablet)'},
      ],
    },
    'albendazole': {
      'name': 'Albendazole (Chewable Tablet / Suspension)',
      'source': 'Ethiopia IMNCI Guideline 2022; age-specific deworming guidance.',
      'category': 'Nutrition & GI',
      'dosePerKg': 0.0,
      'unit': 'single dose',
      'isAgeBanded': true,
      'frequency': 'Single oral dose with meals, repeat in 2–4 weeks if heavy pinworm infestation',
      'indication': 'Soil-transmitted helminths (Ascaris, hookworm, whipworm, Enterobius)',
      'ageBands': [
        {'minMonths': 12, 'maxMonths': 23, 'label': 'Children 12–23 months', 'dose': '200 mg single dose (1/2 of 400 mg tablet or 5 mL of 200mg/5mL)'},
        {'minMonths': 24, 'maxMonths': 2400, 'label': 'Children ≥ 2 years and adults', 'dose': '400 mg single dose (1 whole 400 mg tablet)'},
      ],
    },
    'ciprofloxacin': {
      'neonatalRequiresSpecialist': true,
      'safetyNote': 'Watch antibiotic: reserve for specific indications such as dysentery under national guidance; not routine for watery diarrhoea.',
      'aware': 'Watch',
      'name': 'Ciprofloxacin (Oral)',
      'aliases': ['cipro'],
      'category': 'Antibiotics',
      'dosePerKg': 15.0,
      'dosePerKgMax': 15.0,
      'unit': 'mg/kg/dose',
      'dividedDoses': 2,
      'frequency': '15 mg/kg per dose every 12 hours for 3 days; use only for dysentery when indicated by the national IMNCI guideline.',
      'indication': 'Dysentery (Shigella) in children; not for routine watery diarrhea.',
      'maxSingleDoseMg': 500,
      'source': 'Ethiopia IMNCI Guideline 2022; Ethiopian EML 7th edition 2024 (Watch antibiotic).',
      'vialOptions': [],
    },
    'cefalexin': {
      'safetyNote': 'Check beta-lactam allergy and renal function; use only for susceptible infections.',
      'aware': 'Access',
      'neonatalRequiresSpecialist': true,
      'name': 'Cefalexin (Oral Suspension)',
      'aliases': ['cephalexin', 'keflex'],
      'category': 'Antibiotics',
      'dosePerKg': 25.0,
      'dosePerKgMax': 25.0,
      'unit': 'mg/kg/dose',
      'dividedDoses': 4,
      'frequency': 'Every 6 hours for 5–7 days for susceptible skin/soft-tissue infection; review local protocol and severity.',
      'indication': 'Selected uncomplicated skin and soft-tissue infections.',
      'suspensionOptions': [
        {'strengthMg': 125, 'volumeMl': 5, 'label': '125 mg / 5 mL'},
        {'strengthMg': 250, 'volumeMl': 5, 'label': '250 mg / 5 mL'},
      ],
      'maxSingleDoseMg': 1000,
      'source': 'Ethiopian Medicines Formulary, 3rd edition 2025; Ethiopian EML 7th edition 2024 (formulations).',
    },
    'cloxacillin': {
      'safetyNote': 'Check penicillin allergy; dose varies with infection severity and neonatal age.',
      'aware': 'Access',
      'neonatalRequiresSpecialist': true,
      'name': 'Cloxacillin (Oral Suspension)',
      'aliases': ['cloxacillin sodium'],
      'category': 'Antibiotics',
      'dosePerKg': 50.0,
      'dosePerKgMax': 50.0,
      'unit': 'mg/kg/day',
      'dividedDoses': 4,
      'frequency': '50 mg/kg/day divided every 6 hours for susceptible skin/soft-tissue infection; use the facility protocol and adjust to severity.',
      'indication': 'Susceptible staphylococcal impetigo, cellulitis and other skin/soft-tissue infections; not a general empiric antibiotic.',
      'suspensionOptions': [
        {'strengthMg': 125, 'volumeMl': 5, 'label': '125 mg / 5 mL'},
        {'strengthMg': 250, 'volumeMl': 5, 'label': '250 mg / 5 mL'},
      ],
      'source': 'Ethiopian Medicines Formulary, 3rd edition 2025; Ethiopian EML 7th edition 2024 (formulations).',
      'maxDailyDoseMg': 4000,
    },
    'prednisolone_asthma': {
      'neonatalRequiresSpecialist': true,
      'name': 'Prednisolone (Asthma course)',
      'aliases': ['prednisolone', 'steroid'],
      'category': 'Emergency & Neuro',
      'dosePerKg': 1.0,
      'dosePerKgMax': 1.0,
      'unit': 'mg/kg/dose',
      'dividedDoses': 2,
      'frequency': 'For known asthma after acute exacerbation: twice daily for 4 days as specified by the Ethiopian primary-care guideline.',
      'indication': 'Short oral course after an asthma exacerbation; not for undifferentiated wheeze.',
      'maxDailyDoseMg': 40,
      'suspensionOptions': [
        {'strengthMg': 2.5, 'volumeMl': 5, 'label': '2.5 mg / 5 mL syrup'},
        {'strengthMg': 5, 'volumeMl': 1, 'label': '5 mg / 1 mL oral liquid'},
      ],
      'source': 'Ethiopian Primary Health Care Guidelines 2021; Ethiopian EML 7th edition 2024 (oral liquid strengths).',
    },
    'nitrofurantoin': {
      'safetyNote': 'Use only for lower UTI/cystitis; not for pyelonephritis or sepsis. Avoid significant renal impairment and G6PD deficiency.',
      'aware': 'Access',
      'name': 'Nitrofurantoin (Oral Suspension)',
      'aliases': ['macrodantin', 'macrobid'],
      'category': 'Antibiotics',
      'dosePerKg': 0.75,
      'dosePerKgMax': 0.75,
      'unit': 'mg/kg/dose',
      'dividedDoses': 4,
      'frequency': 'Every 6 hours for uncomplicated lower UTI only; use culture results and local UTI guidance.',
      'indication': 'Uncomplicated cystitis. Not suitable for pyelonephritis, sepsis or systemic infection.',
      'suspensionOptions': [
        {'strengthMg': 25, 'volumeMl': 5, 'label': '25 mg / 5 mL'},
      ],
      'maxSingleDoseMg': 100,
      'minAgeMonths': 3,
      'source': 'Ethiopian Medicines Formulary, 3rd edition 2025; Ethiopian EML 7th edition 2024 (25 mg/5 mL liquid). Avoid in renal impairment and G6PD deficiency.',
    },
    'ondansetron': {
      'safetyNote': 'Use only after an oral rehydration trial when indicated; consider QT prolongation and electrolyte abnormalities.',
      'showDailyTotal': false,
      'name': 'Ondansetron (Oral Liquid)',
      'aliases': ['zofran'],
      'category': 'Nutrition & GI',
      'dosePerKg': 0.15,
      'dosePerKgMax': 0.15,
      'unit': 'mg/kg/dose',
      'dividedDoses': 1,
      'frequency': 'Usually a single oral dose only after an oral rehydration trial has failed and a surgical abdomen has been excluded. Avoid routine repeated dosing for gastroenteritis.',
      'indication': 'Persistent vomiting in acute gastroenteritis to facilitate oral rehydration; not for every child with vomiting.',
      'suspensionOptions': [
        {'strengthMg': 4, 'volumeMl': 5, 'label': '4 mg / 5 mL oral liquid'},
      ],
      'maxSingleDoseMg': 4,
      'minAgeMonths': 6,
      'source': 'MSF Paediatric Care Guidelines 2024; Ethiopian EML 7th edition 2024 (oral liquid formulation). Check QT risk and correct electrolyte abnormalities.',
    },
    'salbutamol_inhaler': {
      'neonatalRequiresSpecialist': true,
      'name': 'Salbutamol (Metered-Dose Inhaler)',
      'aliases': ['albuterol', 'ventolin', 'asthalin'],
      'category': 'Allergy & Respiratory',
      'isAgeBanded': true,
      'unit': 'puffs',
      'frequency': 'Acute exacerbation: reassess after each dose; repeat up to 3 doses in the first hour according to severity and response. Discharge dosing is a separate plan.',
      'indication': 'Acute wheeze/asthma exacerbation; not a substitute for assessment, oxygen or referral when severe.',
      'ageBands': [
        {'minMonths': 0, 'maxMonths': 2400, 'label': 'Children', 'dose': '12 puffs (100 micrograms per puff; total 1,200 micrograms) via spacer every 20 minutes for up to 3 doses in the first hour, as specified by the Ethiopian primary-care guideline.'},
      ],
      'source': 'Ethiopian Primary Health Care Guidelines 2021; Ethiopian EML 7th edition 2024 (100 micrograms per inhaled dose).',
    },
    'loratadine': {
      'name': 'Loratadine (Oral Syrup)',
      'aliases': ['clarityn', 'allergy syrup'],
      'category': 'Allergy & Respiratory',
      'isWeightBanded': true,
      'dosePerKg': 0.0,
      'unit': 'mg once daily',
      'regimenLabel': 'Weight-based once-daily dose for allergic symptoms',
      'frequency': 'Once daily for symptomatic allergic rhinitis or urticaria; use the shortest appropriate duration.',
      'indication': 'Allergic rhinitis and urticaria in children aged 2 years and older.',
      'bands': [
        {'minKg': 0.1, 'maxKg': 29.9, 'tabs': '5 mg (5 mL of 5 mg/5 mL syrup) once daily'},
        {'minKg': 30.0, 'maxKg': 100.0, 'tabs': '10 mg (10 mL of 5 mg/5 mL syrup) once daily'},
      ],
      'minAgeMonths': 24,
      'source': 'MSF Medical Guidelines 2024; Ethiopian EML 7th edition 2024 (loratadine syrup 5 mg/5 mL; cetirizine/desloratadine listed as alternatives).',
    },
    'vitamin_a': {
      'name': 'Vitamin A (Retinol Soft Gelatin Capsules)',
      'source': 'Ethiopia IMNCI Guideline 2022; age-specific supplementation guidance.',
      'category': 'Nutrition & GI',
      'dosePerKg': 0.0,
      'unit': 'oral capsule',
      'isAgeBanded': true,
      'frequency': 'Single dose cut open and squeezed into mouth. For measles: give 2 doses (Days 1 & 2).',
      'indication': 'Routine national vitamin A supplementation, measles infection, severe acute malnutrition',
      'ageBands': [
        {'minMonths': 0, 'maxMonths': 5, 'label': 'Infants < 6 months (non-breastfed)', 'dose': '50,000 IU single dose'},
        {'minMonths': 6, 'maxMonths': 11, 'label': 'Infants 6–11 months', 'dose': '100,000 IU (blue capsule) single dose'},
        {'minMonths': 12, 'maxMonths': 59, 'label': 'Children 12–59 months', 'dose': '200,000 IU (red capsule) single dose every 6 months'},
      ],
    },
  };

  void _saveToHistory(String medName, String summaryText) {
    final entry = HistoryEntry(
      module: CalculatorModules.pediatrics,
      calculatorId: 'peds_dosing',
      title: '$medName Dosing',
      summary: summaryText,
      patientId: _patientId.trim().isEmpty ? null : _patientId.trim(),
      detailsJson: null,
      createdAt: DateTime.now(),
    );

    HistoryDatabase.instance.insertEntry(entry).then((_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Saved to history')),
        );
      }
    });
  }

  void _clearAll() {
    setState(() {
      _selectedMedicationId = null;
      _weight = '';
      _ageMonths = '';
      _patientId = '';
      _searchQuery = '';
      _searchController.clear();
      _selectedCategory = 'All';
      _weightController.clear();
      _ageController.clear();
      _patientIdController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final color = AppTheme.pediatricsColor;
    final weightVal = double.tryParse(_weight.trim());
    final ageMonthsVal = int.tryParse(_ageMonths.trim());
    final query = _searchQuery.trim().toLowerCase();

    final filteredMedKeys = medicationsData.keys.where((k) {
      final med = medicationsData[k]!;
      final categoryMatches = _selectedCategory == 'All' || med['category'] == _selectedCategory;
      final aliases = (med['aliases'] as List<dynamic>?)?.join(' ') ?? '';
      final searchable = '${k.replaceAll('_', ' ')} ${med['name']} ${med['category']} ${med['indication']} $aliases'.toLowerCase();
      return categoryMatches && (query.isEmpty || searchable.contains(query));
    }).toList();

    final selectedMed = _selectedMedicationId != null ? medicationsData[_selectedMedicationId] : null;
    final canShowResult = selectedMed != null &&
        ageMonthsVal != null && ageMonthsVal >= 0 &&
        (selectedMed['isAgeBanded'] == true || (weightVal != null && weightVal > 0));

    return GlassScaffold(
      backgroundColor: Colors.transparent,
      body: HibirAmbientBackground(
        accentColor: AppTheme.pediatricsColor,
        child: Material(
        type: MaterialType.transparency,
        child: DefaultTextStyle(
          style: TextStyle(
            color: cs.onSurface,
            decoration: TextDecoration.none,
            fontFamilyFallback: AppTheme.fontFallback,
          ),
          child: CustomScrollView(
            slivers: [
              // ── Collapsible SliverAppBar Header ───────────────────────
              SliverAppBar(
                expandedHeight: 140,
                pinned: true,
                backgroundColor: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                foregroundColor: cs.onSurface,
                elevation: 0,
                scrolledUnderElevation: 0,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: _clearAll,
                    tooltip: 'Reset',
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.fromLTRB(
                      60, 0, AppTheme.spaceLg, AppTheme.spaceMd),
                  title: Text(
                    'Medication & Dosing',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  background: HibirHeaderBackdrop(
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                            60, AppTheme.spaceSm, AppTheme.spaceLg, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: AppTheme.spaceMd,
                                  vertical: AppTheme.spaceXs),
                              decoration: BoxDecoration(
                                color: color.withAlpha(30),
                                borderRadius:
                                    BorderRadius.circular(AppTheme.radiusMd),
                              ),
                              child: Text(
                                '👶 Pediatrics • Pharmacology',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: color,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppTheme.spaceXs),
                            Text(
                              'Pediatric weight-based dosing and formulation calculator',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // ── Main Content ──────────────────────────────────────────
              ResponsiveSliverPadding(
                padding: const EdgeInsets.fromLTRB(AppTheme.spaceLg,
                    AppTheme.spaceSm, AppTheme.spaceLg, AppTheme.spaceXxl),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '1. Patient Parameters',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spaceMd),
                      TextFormField(
                        controller: _weightController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Weight (kg)',
                          hintText: 'e.g., 12.5',
                          helperText: 'Required for weight-based medicines.',
                          suffixText: 'kg',
                          prefixIcon: Icon(Icons.monitor_weight_outlined),
                        ),
                        onChanged: (v) => setState(() => _weight = v),
                      ),
                      const SizedBox(height: AppTheme.spaceMd),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _ageController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Age (months) *',
                                hintText: 'e.g., 18 (120 = 10 years)',
                                helperText: '12 months = 1 year',
                                suffixText: 'mo',
                                prefixIcon: Icon(Icons.cake_outlined),
                              ),
                              onChanged: (v) => setState(() => _ageMonths = v),
                            ),
                          ),
                          const SizedBox(width: AppTheme.spaceMd),
                          Expanded(
                            child: TextFormField(
                              controller: _patientIdController,
                              decoration: const InputDecoration(
                                labelText: 'MRN / ID (optional)',
                                hintText: 'e.g., P-1042',
                                prefixIcon: Icon(Icons.badge_outlined),
                              ),
                              onChanged: (v) => setState(() => _patientId = v),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTheme.spaceLg),
                      Text(
                        '2. Find a medication',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spaceMd),
                      TextField(
                        controller: _searchController,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: 'Search medicine (e.g. amoxicillin)',
                          helperText: 'Search generic name, brand or indication. Category filter is optional.',
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (_searchQuery.isNotEmpty)
                                IconButton(
                                  tooltip: 'Clear search',
                                  icon: const Icon(Icons.close_rounded),
                                  onPressed: () => setState(() {
                                    _searchQuery = '';
                                    _searchController.clear();
                                    _selectedMedicationId = null;
                                  }),
                                ),
                              PopupMenuButton<String>(
                                tooltip: 'Filter by category',
                                icon: Icon(
                                  Icons.tune_rounded,
                                  color: _selectedCategory == 'All'
                                      ? cs.onSurfaceVariant
                                      : AppTheme.pediatricsColor,
                                ),
                                onSelected: (category) => setState(() {
                                  _selectedCategory = category;
                                  if (_selectedMedicationId != null &&
                                      category != 'All' &&
                                      medicationsData[_selectedMedicationId]?['category'] != category) {
                                    _selectedMedicationId = null;
                                  }
                                }),
                                itemBuilder: (context) => _categories.map((category) =>
                                  PopupMenuItem<String>(
                                    value: category,
                                    child: Row(
                                      children: [
                                        if (_selectedCategory == category)
                                          const Icon(Icons.check, size: 18)
                                        else
                                          const SizedBox(width: 18),
                                        const SizedBox(width: 8),
                                        Text(category),
                                      ],
                                    ),
                                  ),
                                ).toList(),
                              ),
                            ],
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                          ),
                        ),
                        onChanged: (value) => setState(() {
                          _searchQuery = value;
                          _selectedMedicationId = null;
                        }),
                      ),
                      const SizedBox(height: AppTheme.spaceSm),
                      if (_selectedCategory != 'All')
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppTheme.spaceSm),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: InputChip(
                              label: Text(_selectedCategory),
                              onDeleted: () => setState(() => _selectedCategory = 'All'),
                            ),
                          ),
                        ),
                      if (filteredMedKeys.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceLg),
                          child: Center(
                            child: Text(
                              'No medicines found. Try a generic name or clear the category filter.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: cs.onSurfaceVariant),
                            ),
                          ),
                        )
                      else
                        Container(
                          decoration: BoxDecoration(
                            color: cs.surface.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                            border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.55)),
                          ),
                          child: Column(
                            children: filteredMedKeys.take(_searchQuery.trim().isEmpty ? 6 : 12).map((key) {
                              final med = medicationsData[key]!;
                              final selected = key == _selectedMedicationId;
                              return Material(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                                clipBehavior: Clip.antiAlias,
                                child: ListTile(
                                  dense: true,
                                  selected: selected,
                                  selectedTileColor: AppTheme.pediatricsColor.withValues(alpha: 0.10),
                                  leading: CircleAvatar(
                                    radius: 17,
                                    backgroundColor: AppTheme.pediatricsColor.withValues(alpha: 0.12),
                                    child: Icon(Icons.medication_outlined, size: 18, color: AppTheme.pediatricsColor),
                                  ),
                                  title: Text(
                                    med['name'] as String,
                                    style: const TextStyle(fontWeight: FontWeight.w600),
                                  ),
                                  subtitle: Text(
                                    '${med['category']} • ${med['indication']}',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  trailing: selected
                                      ? Icon(Icons.check_circle, color: AppTheme.pediatricsColor)
                                      : const Icon(Icons.chevron_right_rounded),
                                  onTap: () => setState(() {
                                    _selectedMedicationId = key;
                                    _searchQuery = med['name'] as String;
                                    _searchController.text = _searchQuery;
                                  }),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      if (filteredMedKeys.length > (_searchQuery.trim().isEmpty ? 6 : 12))
                        Padding(
                          padding: const EdgeInsets.only(top: AppTheme.spaceXs),
                          child: Text(
                            'Showing ${_searchQuery.trim().isEmpty ? 6 : 12} of ${filteredMedKeys.length} matches. Type to narrow the list.',
                            style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                          ),
                        ),
                      if (selectedMed != null && !canShowResult) ...[
                        const SizedBox(height: AppTheme.spaceMd),
                        Text(
                          ageMonthsVal == null
                              ? 'Enter the child’s age in months to check age-related dosing and safety.'
                              : 'Enter a valid weight in kilograms to calculate the dose.',
                          style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13),
                        ),
                      ],
                      if (canShowResult) ...[
                        const SizedBox(height: AppTheme.spaceXl),
                        _buildMedicationResultCard(context, selectedMed, weightVal, ageMonthsVal),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }

  Widget _buildMedicationResultCard(
    BuildContext context,
    Map<String, dynamic> med,
    double? weight,
    int? ageMonths,
  ) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final medName = med['name'];
    final indication = med['indication'];
    final frequency = med['frequency'];
    final source = med['source'] as String?;
    final safetyNote = med['safetyNote'] as String?;

    final minimumAgeMonths = (med['minAgeMonths'] as num?)?.toInt();
    if (minimumAgeMonths != null && ageMonths == null) {
      return HibirGlassSurface(
        radius: AppTheme.radiusXl,
        padding: const EdgeInsets.all(AppTheme.spaceLg),
        accentColor: AppTheme.warningColor,
        child: const Text('Enter the child’s age in months before calculating this medicine’s dose. Check age-specific contraindications.'),
      );
    }
    if (minimumAgeMonths != null && ageMonths != null && ageMonths < minimumAgeMonths) {
      return HibirGlassSurface(
        radius: AppTheme.radiusXl,
        padding: const EdgeInsets.all(AppTheme.spaceLg),
        accentColor: AppTheme.warningColor,
        child: Text('Not recommended below $minimumAgeMonths months of age according to the selected reference. Do not calculate a dose.'),
      );
    }
    final neonatalCutoffMonths =
        (med['neonatalAgeCutoffMonths'] as num?)?.toInt() ?? 2;
    if (med['neonatalRequiresSpecialist'] == true &&
        ageMonths != null &&
        ageMonths < neonatalCutoffMonths) {
      return HibirGlassSurface(
        radius: AppTheme.radiusXl,
        padding: const EdgeInsets.all(AppTheme.spaceLg),
        accentColor: AppTheme.warningColor,
        child: const Text('Neonatal and young-infant dosing requires exact postnatal age in days, gestational age and additional clinical factors. Use the neonatal/young-infant protocol; this calculator will not estimate this dose.'),
      );
    }
    if (med['isWeightBanded'] == true) {
      final bands = med['bands'] as List<Map<String, dynamic>>;
      String recommendedBand = 'Enter patient weight to see exact table band';
      if (weight != null && weight > 0) {
        final match = bands.firstWhere(
          (b) => weight >= b['minKg'] && weight <= b['maxKg'],
          orElse: () => {'tabs': 'Weight out of standard pediatric band (> 100 kg or < 5 kg)'},
        );
        recommendedBand = match['tabs'];
      }

      return HibirGlassSurface(
        radius: AppTheme.radiusXl,
        padding: const EdgeInsets.all(AppTheme.spaceLg),
        accentColor: AppTheme.warningColor,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.wb_sunny_outlined, color: AppTheme.warningColor, size: 26),
                const SizedBox(width: AppTheme.spaceMd),
                Expanded(
                  child: Text(
                    medName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.warningColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceSm),
            Text('Indication: $indication', style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant)),
            if (med['aware'] != null)
              Padding(
                padding: const EdgeInsets.only(top: AppTheme.spaceXs),
                child: Text('WHO AWaRe: ${med['aware']}', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: med['aware'] == 'Watch' ? AppTheme.warningColor : AppTheme.successColor)),
              ),
            const Divider(height: AppTheme.spaceXl),
            Text(
              (med['regimenLabel'] as String?) ?? 'Recommended weight-based regimen:',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: AppTheme.spaceXs),
            Text(
              recommendedBand,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppTheme.warningColor,
              ),
            ),
            const SizedBox(height: AppTheme.spaceXs),
            Text('Schedule: $frequency', style: TextStyle(fontSize: 12, height: 1.35, color: cs.onSurfaceVariant)),
            if (source != null) ...[
              const SizedBox(height: AppTheme.spaceSm),
              Text('Reference: $source', style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
            ],
            const SizedBox(height: AppTheme.spaceMd),
            HibirGlassActionButton(
              label: 'Save pediatric dose to history',
              tooltip: 'Save to History',
              onPressed: () => _saveToHistory(
                medName,
                '$recommendedBand ($weight kg)',
              ),
              width: double.infinity,
              height: 52,
              icon: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.bookmark_add_outlined),
                  SizedBox(width: AppTheme.spaceSm),
                  Text('Save to History'),
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (med['isAgeBanded'] == true) {
      final ageBands = med['ageBands'] as List<Map<String, dynamic>>;
      final matchingBand = ageBands.where((band) =>
        ageMonths != null &&
        ageMonths >= ((band['minMonths'] as num?)?.toInt() ?? 0) &&
        ageMonths <= ((band['maxMonths'] as num?)?.toInt() ?? 2400)
      ).toList();
      return HibirGlassSurface(
        radius: AppTheme.radiusXl,
        padding: const EdgeInsets.all(AppTheme.spaceLg),
        accentColor: AppTheme.pediatricsColor,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              medName,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppTheme.pediatricsColor,
              ),
            ),
            const SizedBox(height: AppTheme.spaceXs),
            Text('Indication: $indication', style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant)),
            const Divider(height: AppTheme.spaceXl),
            Text(
              'Age-specific dose from the selected reference:',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: AppTheme.spaceSm),
            if (matchingBand.isEmpty)
              Text(
                'No age-specific regimen is listed for this age in the current reference. Do not extrapolate; consult the relevant protocol.',
                style: TextStyle(fontSize: 13, color: AppTheme.warningColor),
              )
            else
              ...matchingBand.map((band) {
              return Padding(
                padding: const EdgeInsets.only(bottom: AppTheme.spaceXs),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.check, size: 16, color: AppTheme.successColor),
                    const SizedBox(width: AppTheme.spaceXs),
                    Expanded(
                      child: Text(
                        '${band['label']}: ${band['dose']}',
                        style: TextStyle(fontSize: 13, height: 1.3, color: cs.onSurface),
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: AppTheme.spaceXs),
            Text('Administration: $frequency', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
            if (source != null) ...[
              const SizedBox(height: AppTheme.spaceSm),
              Text('Reference: $source', style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
            ],
          ],
        ),
      );
    }

    if (weight == null || weight <= 0) {
      return const SizedBox.shrink();
    }

    final unit = (med['unit'] as String? ?? 'mg/kg/dose');
    final normalizedUnit = unit.toLowerCase();
    final amountUnit = normalizedUnit.contains('ml/kg')
        ? 'mL'
        : (normalizedUnit.contains('iu') ? 'IU' : 'mg');
    final isDailyDose = normalizedUnit.contains('/day');
    var dosePerKg = (med['dosePerKg'] as num).toDouble();
    final threshold = (med['weightThresholdKg'] as num?)?.toDouble();
    final aboveThresholdDose = (med['doseAtOrAboveThreshold'] as num?)?.toDouble();
    if (threshold != null && aboveThresholdDose != null && weight >= threshold) {
      dosePerKg = aboveThresholdDose;
    }
    final dividedDoses = (med['dividedDoses'] as num?)?.toInt() ?? 1;
    final maxSingle = (med['maxSingleDoseMg'] as num?)?.toDouble();
    final maxDaily = (med['maxDailyDoseMg'] as num?)?.toDouble();
    final maxDailyPerKg = (med['maxDailyDosePerKg'] as num?)?.toDouble();

    // mg/kg/day is a TOTAL DAILY dose and must be divided; mg/kg/dose is
    // already the SINGLE dose and must never be divided again.
    double calculatedTotalDailyMg = isDailyDose
        ? dosePerKg * weight
        : dosePerKg * weight * dividedDoses;
    if (maxDaily != null && calculatedTotalDailyMg > maxDaily) {
      calculatedTotalDailyMg = maxDaily;
    }
    if (maxDailyPerKg != null && calculatedTotalDailyMg > maxDailyPerKg * weight) {
      calculatedTotalDailyMg = maxDailyPerKg * weight;
    }
    double calculatedSingleDoseMg = calculatedTotalDailyMg / dividedDoses;
    if (!isDailyDose && maxSingle != null && calculatedSingleDoseMg > maxSingle) {
      calculatedSingleDoseMg = maxSingle;
      calculatedTotalDailyMg = calculatedSingleDoseMg * dividedDoses;
    }

    final isVolumeDose = amountUnit == 'mL';
    final concentration = (med['doseConcentrationMgPerMl'] as num?)?.toDouble();
    final injectableVolumeMl = concentration != null && amountUnit == 'mg'
        ? calculatedSingleDoseMg / concentration
        : null;
    final displayDose = isVolumeDose
        ? calculatedSingleDoseMg.toStringAsFixed(2)
        : calculatedSingleDoseMg.toStringAsFixed(1);


    final suspensionOptions = med['suspensionOptions'] as List<dynamic>?;
    final vialOptions = med['vialOptions'] as List<dynamic>?;
    final isWeightVolume = normalizedUnit.contains('ml/kg');

    final summaryText =
        '${displayDose} $amountUnit per dose ($weight kg); $frequency';
    final showDailyTotal = med['showDailyTotal'] != false;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(
          color: AppTheme.pediatricsColor.withValues(alpha: 0.6),
          width: 1.5,
        ),
      ),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
              Icon(Icons.check_circle_outline, color: AppTheme.pediatricsColor, size: 26),
              const SizedBox(width: AppTheme.spaceMd),
              Expanded(
                child: Text(
                  medName,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.pediatricsColor,
                  ),
                ),
              ),
            ],
          ),
            const SizedBox(height: AppTheme.spaceSm),
            Text('Indication: $indication', style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant)),
            if (med['aware'] != null)
              Padding(
                padding: const EdgeInsets.only(top: AppTheme.spaceXs),
                child: Text(
                  'WHO AWaRe: ${med['aware']}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: med['aware'] == 'Watch'
                        ? AppTheme.warningColor
                        : AppTheme.successColor,
                  ),
                ),
              ),
            const Divider(height: AppTheme.spaceXl),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Dose per Administration:', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                      const SizedBox(height: AppTheme.spaceXs),
                      Text(
                        '${displayDose} $amountUnit',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.pediatricsColor),
                      ),
                      if (showDailyTotal)
                        Text('(${calculatedTotalDailyMg.toStringAsFixed(1)} $amountUnit/day total)', style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Schedule:', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                      const SizedBox(height: AppTheme.spaceXs),
                      Text(
                        frequency,
                        style: theme.textTheme.bodySmall?.copyWith(height: 1.3),
                        maxLines: 5,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (isWeightVolume) ...[
              const Divider(height: AppTheme.spaceXl),
              Text('Calculated volume: ${displayDose} mL per dose', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.successColor)),
            ],
            if (injectableVolumeMl != null) ...[
              const Divider(height: AppTheme.spaceXl),
              Text(
                'At ${concentration!.toStringAsFixed(2)} mg/mL: ${injectableVolumeMl.toStringAsFixed(2)} mL per dose',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.successColor),
              ),
            ],
            if (med['maintenanceDosePerKg'] != null) ...[
              const Divider(height: AppTheme.spaceXl),
              Builder(builder: (context) {
                final maintenanceMg = (med['maintenanceDosePerKg'] as num).toDouble() * weight;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Days 2–5: ${maintenanceMg.toStringAsFixed(1)} mg once daily', style: TextStyle(fontWeight: FontWeight.w700, color: AppTheme.pediatricsColor)),
                    if (suspensionOptions != null)
                      ...suspensionOptions.map((opt) {
                        final strength = (opt['strengthMg'] as num).toDouble();
                        final volume = (opt['volumeMl'] as num).toDouble();
                        final ml = maintenanceMg * volume / strength;
                        return Text('${opt['label']}: ${ml.toStringAsFixed(2)} mL once daily');
                      }),
                  ],
                );
              }),
            ],
            if (suspensionOptions != null && suspensionOptions.isNotEmpty) ...[
              const Divider(height: AppTheme.spaceXl),
              Text(
                'Liquid dose volume (check the bottle concentration):',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: AppTheme.successColor,
                ),
              ),
              const SizedBox(height: AppTheme.spaceXs),
              ...suspensionOptions.map((opt) {
                final strMg = (opt['strengthMg'] as num).toDouble();
                final volMl = (opt['volumeMl'] as num).toDouble();
                final mlPerDose = (calculatedSingleDoseMg * volMl) / strMg;
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppTheme.spaceXs),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceMd, vertical: AppTheme.spaceSm),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                      border: Border.all(color: cs.outlineVariant),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: Text(opt['label'], style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: cs.onSurface))),
                        Text(
                          '${mlPerDose.toStringAsFixed(1)} mL per dose',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.successColor),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
            if (vialOptions != null && vialOptions.isNotEmpty) ...[
              const Divider(height: AppTheme.spaceXl),
              Text(
                'Available vial presentations (check local stock):',
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: AppTheme.spaceXs),
              ...vialOptions.map((v) => Text('• ${v['label']}', style: TextStyle(fontSize: 12, height: 1.3, color: cs.onSurfaceVariant))),
            ],
            const SizedBox(height: AppTheme.spaceMd),
            if (med['category'] == 'Antibiotics')
              Padding(
                padding: const EdgeInsets.only(top: AppTheme.spaceSm),
                child: Text(
                  'Antimicrobial stewardship: use only for an appropriate bacterial indication; check allergy, cultures when indicated, renal function and the recommended duration.',
                  style: TextStyle(fontSize: 12, color: AppTheme.warningColor),
                ),
              ),
            if (safetyNote != null)
              Padding(
                padding: const EdgeInsets.only(top: AppTheme.spaceSm),
                child: Text('Safety: $safetyNote', style: TextStyle(fontSize: 12, color: AppTheme.warningColor)),
              ),
            if (source != null) ...[
              const SizedBox(height: AppTheme.spaceSm),
              Text('Reference: $source', style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
            ],
            const SizedBox(height: AppTheme.spaceLg),
            HibirGlassActionButton(
              label: 'Save pediatric dose to history',
              tooltip: 'Save to History',
              onPressed: () => _saveToHistory(medName, summaryText),
              width: double.infinity,
              height: 52,
              icon: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.bookmark_add_outlined),
                  SizedBox(width: AppTheme.spaceSm),
                  Text('Save to History'),
                ],
              ),
            ),
          ],
        ),
      );
  }
}
