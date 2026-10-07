import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../../../constants/theme.dart';
import '../../../services/history_database.dart';
import '../../../models/history_entry.dart';
import '../../../data/calculator_registry.dart';

class PediatricDosingCalculator extends StatefulWidget {
  const PediatricDosingCalculator({super.key});

  @override
  State<PediatricDosingCalculator> createState() => _PediatricDosingCalculatorState();
}

class _PediatricDosingCalculatorState extends State<PediatricDosingCalculator> {
  String? _selectedMedicationId;
  String _weight = '';
  // ignore: unused_field
  String _ageYears = '';
  String _patientId = '';
  String _searchQuery = '';
  String _selectedCategory = 'All';

  final List<String> _categories = [
    'All',
    'Antibiotics',
    'Antimalarials',
    'Emergency & Neuro',
    'Analgesics',
    'Nutrition & GI',
  ];

  static const Map<String, Map<String, dynamic>> medicationsData = {
    // === ANTIBIOTICS ===
    'amoxicillin': {
      'name': 'Amoxicillin (Oral Suspension)',
      'category': 'Antibiotics',
      'dosePerKg': 45.0,
      'dosePerKgMax': 90.0,
      'unit': 'mg/kg/day',
      'dividedDoses': 2,
      'frequency': 'Divided twice daily (every 12h) with meals for 5–7 days',
      'indication': 'Community-acquired pneumonia, acute otitis media, skin infections',
      'suspensionOptions': [
        {'strengthMg': 125, 'volumeMl': 5, 'label': '125 mg / 5 mL'},
        {'strengthMg': 250, 'volumeMl': 5, 'label': '250 mg / 5 mL'},
      ],
      'maxDailyDoseMg': 3000,
    },
    'amox_clav': {
      'name': 'Amoxicillin-Clavulanate (Augmentin)',
      'category': 'Antibiotics',
      'dosePerKg': 45.0,
      'dosePerKgMax': 90.0,
      'unit': 'mg/kg/day (amoxicillin component)',
      'dividedDoses': 2,
      'frequency': 'Divided twice daily with food for 7–10 days',
      'indication': 'Persistent otitis media, sinusitis, animal bites, complicated skin infections',
      'suspensionOptions': [
        {'strengthMg': 156, 'volumeMl': 5, 'label': '156.25 mg / 5 mL (125/31.25)'},
        {'strengthMg': 312, 'volumeMl': 5, 'label': '312.5 mg / 5 mL (250/62.5)'},
      ],
      'maxDailyDoseMg': 2000,
    },
    'ampicillin': {
      'name': 'Ampicillin (IV / IM)',
      'category': 'Antibiotics',
      'dosePerKg': 50.0,
      'dosePerKgMax': 100.0,
      'unit': 'mg/kg/dose',
      'dividedDoses': 4,
      'frequency': 'Every 6 hours IV slow push over 3–5 minutes',
      'indication': 'Severe pneumonia, suspected sepsis, neonatal infections (q12h in 1st week of life)',
      'vialOptions': [
        {'strengthMg': 500, 'label': '500 mg vial (reconstitute with 5 mL sterile water = 100 mg/mL)'},
        {'strengthMg': 1000, 'label': '1 g vial (reconstitute with 10 mL = 100 mg/mL)'},
      ],
      'maxSingleDoseMg': 2000,
    },
    'ceftriaxone': {
      'name': 'Ceftriaxone (IV / IM)',
      'category': 'Antibiotics',
      'dosePerKg': 50.0,
      'dosePerKgMax': 100.0,
      'unit': 'mg/kg once daily (100 mg/kg for meningitis)',
      'dividedDoses': 1,
      'frequency': 'Once daily IV infusion over 30 min (or deep IM reconstituted with 1% lidocaine)',
      'indication': 'Severe bacterial infections, sepsis, bacterial meningitis, pyelonephritis',
      'vialOptions': [
        {'strengthMg': 500, 'label': '500 mg vial'},
        {'strengthMg': 1000, 'label': '1 g vial'},
      ],
      'maxDailyDoseMg': 4000,
    },
    'cefixime': {
      'name': 'Cefixime (Oral Suspension)',
      'category': 'Antibiotics',
      'dosePerKg': 8.0,
      'dosePerKgMax': 8.0,
      'unit': 'mg/kg/day',
      'dividedDoses': 1,
      'frequency': 'Once daily (or divided q12h) for 7–10 days',
      'indication': 'Uncomplicated UTI, shigellosis, switch therapy for respiratory infections',
      'suspensionOptions': [
        {'strengthMg': 100, 'volumeMl': 5, 'label': '100 mg / 5 mL'},
      ],
      'maxDailyDoseMg': 400,
    },
    'gentamicin': {
      'name': 'Gentamicin (IV / IM)',
      'category': 'Antibiotics',
      'dosePerKg': 7.5,
      'dosePerKgMax': 7.5,
      'unit': 'mg/kg once daily (neonates: 4–5 mg/kg once daily)',
      'dividedDoses': 1,
      'frequency': 'Single daily dose IV infusion over 30–60 min or deep IM',
      'indication': 'Gram-negative sepsis, neonatal sepsis (combined with Ampicillin), acute pyelonephritis',
      'vialOptions': [
        {'strengthMg': 80, 'volumeMl': 2, 'label': '80 mg / 2 mL ampoule (40 mg/mL)'},
        {'strengthMg': 20, 'volumeMl': 2, 'label': '20 mg / 2 mL ampoule (10 mg/mL for neonates)'},
      ],
      'maxDailyDoseMg': 360,
    },
    'metronidazole': {
      'name': 'Metronidazole (Oral / IV)',
      'category': 'Antibiotics',
      'dosePerKg': 10.0,
      'dosePerKgMax': 10.0,
      'unit': 'mg/kg/dose',
      'dividedDoses': 3,
      'frequency': 'Every 8 hours with meals for 5–7 days',
      'indication': 'Amoebiasis, giardiasis, anaerobic intra-abdominal infections, dental abscess',
      'suspensionOptions': [
        {'strengthMg': 200, 'volumeMl': 5, 'label': '200 mg / 5 mL (as benzoate)'},
        {'strengthMg': 125, 'volumeMl': 5, 'label': '125 mg / 5 mL'},
      ],
      'maxSingleDoseMg': 500,
    },
    'azithromycin': {
      'name': 'Azithromycin (Oral Suspension)',
      'category': 'Antibiotics',
      'dosePerKg': 10.0,
      'dosePerKgMax': 10.0,
      'unit': 'mg/kg once daily',
      'dividedDoses': 1,
      'frequency': 'Day 1: 10 mg/kg; Days 2–5: 5 mg/kg once daily 1 hr before or 2 hr after food',
      'indication': 'Atypical pneumonia, pertussis, trachoma, cholera alternative',
      'suspensionOptions': [
        {'strengthMg': 200, 'volumeMl': 5, 'label': '200 mg / 5 mL'},
      ],
      'maxDailyDoseMg': 500,
    },
    'cotrimoxazole': {
      'name': 'Cotrimoxazole (TMP-SMX Oral Suspension)',
      'category': 'Antibiotics',
      'dosePerKg': 4.0,
      'dosePerKgMax': 4.0,
      'unit': 'mg/kg/dose of TMP (20 mg/kg SMX)',
      'dividedDoses': 2,
      'frequency': 'Every 12 hours for 5 days (prophylaxis: once daily)',
      'indication': 'UTI, PCP prophylaxis in HIV-exposed infants, shigellosis',
      'suspensionOptions': [
        {'strengthMg': 40, 'volumeMl': 5, 'label': '240 mg / 5 mL (40 mg TMP + 200 mg SMX)'},
      ],
      'maxSingleDoseMg': 160,
    },
    'crystalline_penicillin': {
      'name': 'Crystalline Penicillin G (IV / IM)',
      'category': 'Antibiotics',
      'dosePerKg': 50000.0,
      'dosePerKgMax': 100000.0,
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
      'name': 'Artemether-Lumefantrine (Coartem 20/120mg)',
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
      'name': 'Artesunate (IV / IM for Severe Malaria)',
      'category': 'Antimalarials',
      'dosePerKg': 2.4,
      'dosePerKgMax': 3.0,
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
      'name': 'Diazepam (IV / Rectal for Convulsions)',
      'category': 'Emergency & Neuro',
      'dosePerKg': 0.3,
      'dosePerKgMax': 0.5,
      'unit': 'mg/kg/dose (IV: 0.2–0.3 mg/kg slowly; Rectal: 0.5 mg/kg)',
      'dividedDoses': 1,
      'frequency': 'Give slowly over 2–3 minutes. Can repeat once after 10 min if seizures continue.',
      'indication': 'Status epilepticus, acute prolonged febrile seizure (monitor airway and breathing!)',
      'vialOptions': [
        {'strengthMg': 10, 'volumeMl': 2, 'label': '10 mg / 2 mL ampoule (5 mg/mL)'},
      ],
      'maxSingleDoseMg': 10,
    },
    'phenobarbital': {
      'name': 'Phenobarbital (IV / IM / Oral)',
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
    'adrenaline': {
      'name': 'Epinephrine / Adrenaline 1:1000 (IM)',
      'category': 'Emergency & Neuro',
      'dosePerKg': 0.01,
      'dosePerKgMax': 0.01,
      'unit': 'mg/kg (0.01 mL/kg of 1:1000 solution) IM',
      'dividedDoses': 1,
      'frequency': 'Anterolateral mid-thigh IM injection. Can repeat every 5–15 min up to 3 doses.',
      'indication': 'Severe anaphylaxis, acute upper airway obstruction, severe croup nebulization',
      'vialOptions': [
        {'strengthMg': 1, 'volumeMl': 1, 'label': '1 mg / 1 mL ampoule (1:1000 neat)'},
      ],
      'maxSingleDoseMg': 0.5,
    },
    'dextrose_10': {
      'name': 'Dextrose 10% (Hypoglycemia Bolus)',
      'category': 'Emergency & Neuro',
      'dosePerKg': 5.0,
      'dosePerKgMax': 5.0,
      'unit': 'mL/kg IV bolus',
      'dividedDoses': 1,
      'frequency': 'Give 5 mL/kg D10W (0.5 g/kg) IV push over 3–5 min, then maintain with D5W infusion',
      'indication': 'Pediatric hypoglycemia (RBS < 54 mg/dL or < 3 mmol/L). Recheck glucose in 15–30 min.',
      'maxSingleDoseMg': 250,
    },
    'dexamethasone': {
      'name': 'Dexamethasone (Oral / IV / IM)',
      'category': 'Emergency & Neuro',
      'dosePerKg': 0.15,
      'dosePerKgMax': 0.6,
      'unit': 'mg/kg/dose',
      'dividedDoses': 1,
      'frequency': 'Single dose for croup; or every 6 hours for bacterial meningitis (before/with 1st antibiotic)',
      'indication': 'Viral croup (laryngotracheobronchitis), acute asthma, bacterial meningitis adjunctive',
      'vialOptions': [
        {'strengthMg': 4, 'volumeMl': 1, 'label': '4 mg / 1 mL ampoule'},
      ],
      'maxSingleDoseMg': 16,
    },
    'hydrocortisone': {
      'name': 'Hydrocortisone (IV / IM)',
      'category': 'Emergency & Neuro',
      'dosePerKg': 4.0,
      'dosePerKgMax': 5.0,
      'unit': 'mg/kg/dose',
      'dividedDoses': 4,
      'frequency': 'Every 6 hours IV slow push for 24–48 hours, then switch to oral prednisolone',
      'indication': 'Acute severe asthma, septic shock refractory to fluids/vasopressors, adrenal crisis',
      'vialOptions': [
        {'strengthMg': 100, 'label': '100 mg vial'},
      ],
      'maxSingleDoseMg': 100,
    },

    // === ANALGESICS & ANTIPYRETICS ===
    'paracetamol': {
      'name': 'Paracetamol / Acetaminophen (Syrup & Drops)',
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
    },
    'ibuprofen': {
      'name': 'Ibuprofen (Oral Suspension)',
      'category': 'Analgesics',
      'dosePerKg': 10.0,
      'dosePerKgMax': 10.0,
      'unit': 'mg/kg/dose',
      'dividedDoses': 3,
      'frequency': 'Every 6–8 hours with food (max 30–40 mg/kg/day). Not recommended for infants < 6 months.',
      'indication': 'Fever, inflammatory musculoskeletal pain, juvenile arthritis',
      'suspensionOptions': [
        {'strengthMg': 100, 'volumeMl': 5, 'label': '100 mg / 5 mL syrup'},
      ],
      'maxSingleDoseMg': 400,
    },

    // === NUTRITION & GI ===
    'zinc_sulfate': {
      'name': 'Zinc Sulfate (Dispersible Tablets)',
      'category': 'Nutrition & GI',
      'dosePerKg': 0.0,
      'unit': 'tablets daily for 10–14 days',
      'isAgeBanded': true,
      'frequency': 'Once daily dissolved in clean water or breastmilk for 10–14 days',
      'indication': 'Acute diarrhea / gastroenteritis management in children under 5 years',
      'ageBands': [
        {'label': 'Infants < 6 months', 'dose': '10 mg once daily (1/2 of 20 mg dispersible tablet)'},
        {'label': 'Children ≥ 6 months to 5 years', 'dose': '20 mg once daily (1 whole 20 mg dispersible tablet)'},
      ],
    },
    'albendazole': {
      'name': 'Albendazole (Chewable Tablet / Suspension)',
      'category': 'Nutrition & GI',
      'dosePerKg': 0.0,
      'unit': 'single dose',
      'isAgeBanded': true,
      'frequency': 'Single oral dose with meals, repeat in 2–4 weeks if heavy pinworm infestation',
      'indication': 'Soil-transmitted helminths (Ascaris, hookworm, whipworm, Enterobius)',
      'ageBands': [
        {'label': 'Children 12–23 months', 'dose': '200 mg single dose (1/2 of 400 mg tablet or 5 mL of 200mg/5mL)'},
        {'label': 'Children ≥ 2 years and adults', 'dose': '400 mg single dose (1 whole 400 mg tablet)'},
      ],
    },
    'vitamin_a': {
      'name': 'Vitamin A (Retinol Soft Gelatin Capsules)',
      'category': 'Nutrition & GI',
      'dosePerKg': 0.0,
      'unit': 'oral capsule',
      'isAgeBanded': true,
      'frequency': 'Single dose cut open and squeezed into mouth. For measles: give 2 doses (Days 1 & 2).',
      'indication': 'Routine national vitamin A supplementation, measles infection, severe acute malnutrition',
      'ageBands': [
        {'label': 'Infants < 6 months (non-breastfed)', 'dose': '50,000 IU single dose'},
        {'label': 'Infants 6–11 months', 'dose': '100,000 IU (blue capsule) single dose'},
        {'label': 'Children 12–59 months', 'dose': '200,000 IU (red capsule) single dose every 6 months'},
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
      _ageYears = '';
      _patientId = '';
      _searchQuery = '';
      _selectedCategory = 'All';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final color = AppTheme.pediatricsColor;
    final weightVal = double.tryParse(_weight.trim());

    final filteredMedKeys = medicationsData.keys.where((k) {
      final med = medicationsData[k]!;
      final matchesCat = _selectedCategory == 'All' || med['category'] == _selectedCategory;
      final matchesSearch = _searchQuery.isEmpty ||
          med['name'].toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
          med['indication'].toString().toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCat && matchesSearch;
    }).toList();

    final selectedMed = _selectedMedicationId != null ? medicationsData[_selectedMedicationId] : null;

    return GlassScaffold(
      backgroundColor: cs.surface,
      body: Material(
        type: MaterialType.transparency,
        child: DefaultTextStyle(
          style: TextStyle(
            color: cs.onSurface,
            decoration: TextDecoration.none,
            fontFamily: theme.textTheme.bodyMedium?.fontFamily,
          ),
          child: CustomScrollView(
            slivers: [
              // ── Collapsible SliverAppBar Header ───────────────────────
              SliverAppBar(
                expandedHeight: 140,
                pinned: true,
                backgroundColor: cs.surface,
                foregroundColor: cs.onSurface,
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
                    'Pediatric Dosing',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          color.withAlpha(30),
                          cs.surface,
                        ],
                      ),
                    ),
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
                              'Weight-Based Dosing & Liquid Suspension (mL) Calculator',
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

              // ── Content ───────────────────────────────────────────────
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(AppTheme.spaceLg,
                    AppTheme.spaceSm, AppTheme.spaceLg, AppTheme.spaceXxl),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Step 1: Patient Weight & Details',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: AppTheme.spaceMd),
                          Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: TextField(
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  decoration: const InputDecoration(
                                    labelText: 'Weight (kg) *',
                                    hintText: 'e.g., 12.5',
                                    prefixIcon: Icon(Icons.monitor_weight_outlined),
                                  ),
                                  onChanged: (v) => setState(() => _weight = v),
                                ),
                              ),
                              const SizedBox(width: AppTheme.spaceMd),
                              Expanded(
                                flex: 2,
                                child: TextField(
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'Age (Yrs)',
                                    hintText: 'e.g., 3',
                                    prefixIcon: Icon(Icons.cake_outlined),
                                  ),
                                  onChanged: (v) => setState(() => _ageYears = v),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppTheme.spaceMd),
                          TextField(
                            decoration: const InputDecoration(
                              labelText: 'Patient ID / MRN (optional)',
                              hintText: 'e.g., P-1042',
                              prefixIcon: Icon(Icons.badge_outlined),
                            ),
                            onChanged: (v) => setState(() => _patientId = v),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTheme.spaceLg),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Step 2: Select Medication (Ethiopian NEML)',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: AppTheme.spaceMd),
                          TextField(
                            decoration: InputDecoration(
                              hintText: 'Search by drug or disease (e.g. malaria, amox)...',
                              prefixIcon: const Icon(Icons.search),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppTheme.radiusMd)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceMd, vertical: AppTheme.spaceMd),
                            ),
                            onChanged: (v) => setState(() => _searchQuery = v),
                          ),
                          const SizedBox(height: AppTheme.spaceMd),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: _categories.map((cat) {
                                final isSelected = _selectedCategory == cat;
                                return Padding(
                                  padding: const EdgeInsets.only(right: AppTheme.spaceSm),
                                  child: ChoiceChip(
                                    label: Text(cat),
                                    selected: isSelected,
                                    onSelected: (_) => setState(() => _selectedCategory = cat),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                          const SizedBox(height: AppTheme.spaceMd),
                          Container(
                            constraints: const BoxConstraints(maxHeight: 220),
                            decoration: BoxDecoration(
                              border: Border.all(color: cs.outlineVariant),
                              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                            ),
                            child: ListView.separated(
                              shrinkWrap: true,
                              itemCount: filteredMedKeys.length,
                              separatorBuilder: (_, _) => const Divider(height: 1),
                              itemBuilder: (context, index) {
                                final key = filteredMedKeys[index];
                                final med = medicationsData[key]!;
                                final isSelected = _selectedMedicationId == key;
                                return ListTile(
                                  dense: true,
                                  selected: isSelected,
                                  selectedTileColor: AppTheme.pediatricsColor.withValues(alpha: 0.1),
                                  title: Text(
                                    med['name'],
                                    style: TextStyle(
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                      color: isSelected ? AppTheme.pediatricsColor : null,
                                    ),
                                  ),
                                  subtitle: Text(
                                    med['indication'],
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
                                  ),
                                  trailing: isSelected
                                      ? const Icon(Icons.check_circle, color: AppTheme.pediatricsColor, size: 18)
                                      : null,
                                  onTap: () => setState(() => _selectedMedicationId = key),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      if (selectedMed != null) ...[
                        const SizedBox(height: AppTheme.spaceLg),
                        _buildMedicationResultCard(context, selectedMed, weightVal),
                      ],
                    ],
            ),
          ),
        ),
      ],
    ),
  ),
),
);
}

  Widget _buildMedicationResultCard(
    BuildContext context,
    Map<String, dynamic> med,
    double? weight,
  ) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final medName = med['name'];
    final indication = med['indication'];
    final frequency = med['frequency'];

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

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppTheme.spaceLg),
        decoration: BoxDecoration(
          color: AppTheme.warningColor.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          border: Border.all(
            color: AppTheme.warningColor.withValues(alpha: 0.3),
          ),
        ),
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
            const Divider(height: AppTheme.spaceXl),
            Text(
              'Prescribed Regimen (Ethiopian Malaria Guideline):',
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
            const SizedBox(height: AppTheme.spaceMd),
            FilledButton.icon(
              onPressed: () => _saveToHistory(medName, '$recommendedBand ($weight kg)'),
              icon: const Icon(Icons.bookmark_add_outlined),
              label: const Text('Save to History'),
            ),
          ],
        ),
      );
    }

    if (med['isAgeBanded'] == true) {
      final ageBands = med['ageBands'] as List<Map<String, dynamic>>;
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppTheme.spaceLg),
        decoration: BoxDecoration(
          color: AppTheme.pediatricsColor.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          border: Border.all(
            color: AppTheme.pediatricsColor.withValues(alpha: 0.3),
          ),
        ),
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
              'Age-Stratified Dosage (Ethiopian STG):',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: AppTheme.spaceSm),
            ...ageBands.map((band) {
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
          ],
        ),
      );
    }

    if (weight == null || weight <= 0) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppTheme.spaceLg),
        decoration: BoxDecoration(
          color: cs.primaryContainer.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          border: Border.all(
            color: cs.primary.withValues(alpha: 0.25),
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.info_outline, color: AppTheme.warningColor),
            const SizedBox(width: AppTheme.spaceMd),
            Expanded(
              child: Text('Enter a valid patient weight above to calculate exact dose & volume in mL.', style: TextStyle(color: cs.onSurface)),
            ),
          ],
        ),
      );
    }

    final dosePerKg = (med['dosePerKg'] as num).toDouble();
    final dividedDoses = (med['dividedDoses'] as num?)?.toInt() ?? 1;
    final maxSingle = (med['maxSingleDoseMg'] as num?)?.toDouble();
    final maxDaily = (med['maxDailyDoseMg'] as num?)?.toDouble();

    double calculatedTotalDailyMg = dosePerKg * weight;
    if (maxDaily != null && calculatedTotalDailyMg > maxDaily) {
      calculatedTotalDailyMg = maxDaily;
    }

    double calculatedSingleDoseMg = calculatedTotalDailyMg / dividedDoses;
    if (maxSingle != null && calculatedSingleDoseMg > maxSingle) {
      calculatedSingleDoseMg = maxSingle;
    }

    final suspensionOptions = med['suspensionOptions'] as List<dynamic>?;
    final vialOptions = med['vialOptions'] as List<dynamic>?;

    final summaryText =
        '${calculatedSingleDoseMg.toStringAsFixed(1)} mg ($weight kg, divided ${dividedDoses}x/day)';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      decoration: BoxDecoration(
        color: AppTheme.pediatricsColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(
          color: AppTheme.pediatricsColor.withValues(alpha: 0.3),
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
            const Divider(height: AppTheme.spaceXxl),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Dose per Administration:', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                      const SizedBox(height: AppTheme.spaceXs),
                      Text(
                        '${calculatedSingleDoseMg.toStringAsFixed(1)} mg',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.pediatricsColor),
                      ),
                      Text('(${calculatedTotalDailyMg.toStringAsFixed(1)} mg/day total)', style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Frequency:', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                      const SizedBox(height: AppTheme.spaceXs),
                      Text(
                        dividedDoses == 1 ? 'Once daily' : (dividedDoses == 2 ? 'Twice daily (q12h)' : (dividedDoses == 3 ? 'Three times daily (q8h)' : 'Four times daily (q6h)')),
                        style: theme.textTheme.titleSmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (suspensionOptions != null && suspensionOptions.isNotEmpty) ...[
              const Divider(height: AppTheme.spaceXxl),
              Text(
                'Liquid Suspension Volume (mL to Prescribe):',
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
                      color: cs.surface,
                      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                      border: Border.all(color: cs.outlineVariant),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(opt['label'], style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: cs.onSurface)),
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
              const Divider(height: AppTheme.spaceXxl),
              Text(
                'Available Injectable Vials (Ethiopian Public Supply):',
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: AppTheme.spaceXs),
              ...vialOptions.map((v) => Text('• ${v['label']}', style: TextStyle(fontSize: 12, height: 1.3, color: cs.onSurfaceVariant))),
            ],
            const SizedBox(height: AppTheme.spaceMd),
            Text('Administration: $frequency', style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: cs.onSurfaceVariant)),
            const SizedBox(height: AppTheme.spaceLg),
            FilledButton.icon(
              onPressed: () => _saveToHistory(medName, summaryText),
              icon: const Icon(Icons.bookmark_add_outlined),
              label: const Text('Save to History'),
            ),
          ],
        ),
      );
  }
}
