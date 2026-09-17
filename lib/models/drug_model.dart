// Strongly-typed models for the Ethiopian Essential Medicines Formulary (EFDA/NEML).
// Supports generic names, Ethiopian commercial brand names, adult & pediatric dosing,
// renal adjustments, pregnancy & lactation ratings, and liquid suspension conversion.

enum DrugCategory {
  antimicrobial,
  antimalarial,
  cardiovascular,
  emergencyNeuro,
  endocrine,
  gastrointestinal,
  respiratory,
  obgyn,
  analgesic,
}

extension DrugCategoryX on DrugCategory {
  String get label {
    switch (this) {
      case DrugCategory.antimicrobial:
        return 'Antimicrobial';
      case DrugCategory.antimalarial:
        return 'Antimalarial';
      case DrugCategory.cardiovascular:
        return 'Cardiovascular';
      case DrugCategory.emergencyNeuro:
        return 'Emergency & Neuro';
      case DrugCategory.endocrine:
        return 'Endocrine & Metabolic';
      case DrugCategory.gastrointestinal:
        return 'Gastrointestinal';
      case DrugCategory.respiratory:
        return 'Respiratory';
      case DrugCategory.obgyn:
        return 'ObGyn & Reproductive';
      case DrugCategory.analgesic:
        return 'Analgesic & NSAID';
    }
  }

  String get emoji {
    switch (this) {
      case DrugCategory.antimicrobial:
        return '💊';
      case DrugCategory.antimalarial:
        return '🦟';
      case DrugCategory.cardiovascular:
        return '❤️';
      case DrugCategory.emergencyNeuro:
        return '⚡';
      case DrugCategory.endocrine:
        return '🩸';
      case DrugCategory.gastrointestinal:
        return '🍽️';
      case DrugCategory.respiratory:
        return '🫁';
      case DrugCategory.obgyn:
        return '🤱';
      case DrugCategory.analgesic:
        return '🩹';
    }
  }
}

/// Liquid suspension concentration available in Ethiopia.
class LiquidSuspension {
  final double strengthMg;
  final double volumeMl;
  final String label;

  const LiquidSuspension({
    required this.strengthMg,
    required this.volumeMl,
    required this.label,
  });

  /// Calculate volume in mL for a target dose in mg.
  double calculateMl(double doseMg) {
    if (strengthMg <= 0) return 0;
    return (doseMg * volumeMl) / strengthMg;
  }
}

/// Renal dose adjustment cutoffs based on CrCl (mL/min).
class RenalDosing {
  final String crclOver50;
  final String crcl10to50;
  final String crclUnder10;
  final String? dialysisNotes;

  const RenalDosing({
    required this.crclOver50,
    required this.crcl10to50,
    required this.crclUnder10,
    this.dialysisNotes,
  });
}

/// Drug item model.
class DrugItem {
  final String id;
  final String genericName;
  final List<String> ethiopianBrandNames;
  final DrugCategory category;
  final List<String> dosageForms;
  final String indications;

  // Dosing
  final String adultDose;
  final String pediatricDose;
  final double? pediatricDosePerKg; // Standard mg/kg/dose or mg/kg/day
  final double? pediatricMaxDailyMg;
  final int? dividedDoses; // e.g., 2 = BID, 3 = TID, 4 = QID
  final bool isDosePerKgPerDay; // true if dose is mg/kg/day, false if per dose

  // Liquid Formulations in Ethiopia
  final List<LiquidSuspension> availableSuspensions;

  // Renal
  final RenalDosing renalDosing;

  // Safety
  final String pregnancyCategory; // A, B, C, D, X
  final String pregnancySummary;
  final String lactationSummary;

  // Warnings
  final List<String> contraindications;
  final List<String> adverseEffects;
  final List<String> clinicalPearls;

  const DrugItem({
    required this.id,
    required this.genericName,
    this.ethiopianBrandNames = const [],
    required this.category,
    required this.dosageForms,
    required this.indications,
    required this.adultDose,
    required this.pediatricDose,
    this.pediatricDosePerKg,
    this.pediatricMaxDailyMg,
    this.dividedDoses,
    this.isDosePerKgPerDay = true,
    this.availableSuspensions = const [],
    required this.renalDosing,
    required this.pregnancyCategory,
    required this.pregnancySummary,
    required this.lactationSummary,
    required this.contraindications,
    required this.adverseEffects,
    this.clinicalPearls = const [],
  });
}
