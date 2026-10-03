import 'package:freezed_annotation/freezed_annotation.dart';

part 'drug_model.g.dart';
part 'drug_model.freezed.dart';

enum FacilityLevel {
  healthPost,
  healthCentre,
  primaryHospital,
  generalHospital,
  specializedHospital,
}

extension FacilityLevelX on FacilityLevel {
  String get label {
    switch (this) {
      case FacilityLevel.healthPost:
        return 'Health Post';
      case FacilityLevel.healthCentre:
        return 'Health Centre';
      case FacilityLevel.primaryHospital:
        return 'Primary Hospital';
      case FacilityLevel.generalHospital:
        return 'General Hospital';
      case FacilityLevel.specializedHospital:
        return 'Specialized Hospital';
    }
  }

  String get shortLabel {
    switch (this) {
      case FacilityLevel.healthPost:
        return 'HP';
      case FacilityLevel.healthCentre:
        return 'HC';
      case FacilityLevel.primaryHospital:
        return 'PH';
      case FacilityLevel.generalHospital:
        return 'GH';
      case FacilityLevel.specializedHospital:
        return 'SH';
    }
  }
}

enum AWaReCategory {
  access,
  watch,
  reserve,
}

extension AWaReCategoryX on AWaReCategory {
  String get label {
    switch (this) {
      case AWaReCategory.access:
        return 'Access';
      case AWaReCategory.watch:
        return 'Watch';
      case AWaReCategory.reserve:
        return 'Reserve';
    }
  }

  String get description {
    switch (this) {
      case AWaReCategory.access:
        return 'First-line, widely available, narrow-spectrum agents. Preferred for empiric use when indicated.';
      case AWaReCategory.watch:
        return 'Broad-spectrum agents with higher resistance potential. Use with clear indication and review.';
      case AWaReCategory.reserve:
        return 'Last-resort agents for multi-drug resistant organisms. Restricted use only.';
    }
  }
}

enum AdministrationRoute {
  oral,
  intravenous,
  intramuscular,
  subcutaneous,
  topical,
  rectal,
  inhaled,
  intrathecal,
  ophthalmic,
  otic,
  vaginal,
}

extension AdministrationRouteX on AdministrationRoute {
  String get label {
    switch (this) {
      case AdministrationRoute.oral:
        return 'Oral (PO)';
      case AdministrationRoute.intravenous:
        return 'Intravenous (IV)';
      case AdministrationRoute.intramuscular:
        return 'Intramuscular (IM)';
      case AdministrationRoute.subcutaneous:
        return 'Subcutaneous (SC)';
      case AdministrationRoute.topical:
        return 'Topical';
      case AdministrationRoute.rectal:
        return 'Rectal (PR)';
      case AdministrationRoute.inhaled:
        return 'Inhaled';
      case AdministrationRoute.intrathecal:
        return 'Intrathecal (IT)';
      case AdministrationRoute.ophthalmic:
        return 'Ophthalmic (Eye)';
      case AdministrationRoute.otic:
        return 'Otic (Ear)';
      case AdministrationRoute.vaginal:
        return 'Vaginal';
    }
  }

  String get shortLabel {
    switch (this) {
      case AdministrationRoute.oral:
        return 'PO';
      case AdministrationRoute.intravenous:
        return 'IV';
      case AdministrationRoute.intramuscular:
        return 'IM';
      case AdministrationRoute.subcutaneous:
        return 'SC';
      case AdministrationRoute.topical:
        return 'Top';
      case AdministrationRoute.rectal:
        return 'PR';
      case AdministrationRoute.inhaled:
        return 'Inh';
      case AdministrationRoute.intrathecal:
        return 'IT';
      case AdministrationRoute.ophthalmic:
        return 'Eye';
      case AdministrationRoute.otic:
        return 'Ear';
      case AdministrationRoute.vaginal:
        return 'PV';
    }
  }
}

@freezed
abstract class Drug with _$Drug {
  const factory Drug({
    required String id,
    required String name,
    String? genericName,
    required String category,
    required List<String> brandNames,
    required List<DosageForm> dosageForms,
    @Default([
      FacilityLevel.healthPost,
      FacilityLevel.healthCentre,
      FacilityLevel.primaryHospital,
      FacilityLevel.generalHospital,
      FacilityLevel.specializedHospital,
    ])
    List<FacilityLevel> facilityLevels,
    List<String>? therapeuticClasses,
    List<String>? allergyClasses,
    @Default(false) bool isHighAlert,
    @Default(false) bool isAntibiotic,
    String? lasaNote,
    List<String>? lookAlikeSoundAlike,
    List<DrugInteraction>? interactions,
    AntibioticStewardshipInfo? antibioticInfo,
    List<String>? monitoring,
    String? localStockNote,
  }) = _Drug;

  factory Drug.fromJson(Map<String, dynamic> json) => DrugJsonParser.fromJson(json);
}

@freezed
abstract class DosageForm with _$DosageForm {
  const factory DosageForm({
    required String form,
    required List<String> strengths,
    @Default([AdministrationRoute.oral]) List<AdministrationRoute> routes,
    required List<String> indications,
    required DosingInfo adultDosing,
    required DosingInfo pediatricDosing,
    required RenalDosing renalDosing,
    HepaticDosing? hepaticDosing,
    required PregnancyInfo pregnancyInfo,
    required List<String> contraindications,
    required List<String> adverseEffects,
    required List<String> clinicalPearls,
    String? frequency,
    String? duration,
    String? dilutionReconstitution,
    String? infusionRate,
    List<String>? monitoringRequirements,
    @Default(false) bool isHighAlert,
  }) = _DosageForm;

  factory DosageForm.fromJson(Map<String, dynamic> json) =>
      DrugJsonParser.dosageFormFromJson(json);
}

@freezed
abstract class DosingInfo with _$DosingInfo {
  const factory DosingInfo({
    required String dose,
    String? dosePerKg,
    String? dosePerBsa,
    String? maxDose,
    String? frequency,
    String? duration,
    String? dilution,
    String? infusionRate,
    @Default(false) bool useWeightBased,
    @Default(false) bool useBsaBased,
    String? monitoring,
  }) = _DosingInfo;

  factory DosingInfo.fromJson(Map<String, dynamic> json) =>
      DrugJsonParser.dosingInfoFromJson(json);
}

@freezed
abstract class RenalDosing with _$RenalDosing {
  const factory RenalDosing({
    required String crclOver50,
    required String crcl10to50,
    required String crclUnder10,
    String? dialysisNotes,
  }) = _RenalDosing;

  factory RenalDosing.fromJson(Map<String, dynamic> json) =>
      DrugJsonParser.renalDosingFromJson(json);
}

@freezed
abstract class HepaticDosing with _$HepaticDosing {
  const factory HepaticDosing({
    String? mildImpairment,
    String? moderateImpairment,
    String? severeImpairment,
    String? notes,
  }) = _HepaticDosing;

  factory HepaticDosing.fromJson(Map<String, dynamic> json) =>
      DrugJsonParser.hepaticDosingFromJson(json);
}

@freezed
abstract class PregnancyInfo with _$PregnancyInfo {
  const factory PregnancyInfo({
    required String category,
    required String summary,
    required String lactation,
    String? source,
  }) = _PregnancyInfo;

  factory PregnancyInfo.fromJson(Map<String, dynamic> json) =>
      DrugJsonParser.pregnancyInfoFromJson(json);
}

@freezed
abstract class DrugInteraction with _$DrugInteraction {
  const factory DrugInteraction({
    required String agent,
    required String effect,
    String? severity,
    String? management,
  }) = _DrugInteraction;

  factory DrugInteraction.fromJson(Map<String, dynamic> json) =>
      DrugJsonParser.drugInteractionFromJson(json);
}

@freezed
abstract class AntibioticStewardshipInfo with _$AntibioticStewardshipInfo {
  const factory AntibioticStewardshipInfo({
    required AWaReCategory awareCategory,
    List<String>? culturesToCollect,
    String? defaultReviewStopDays,
    List<String>? spectrumOfActivity,
    List<String>? restrictedIndications,
    String? stewardshipNotes,
  }) = _AntibioticStewardshipInfo;

  factory AntibioticStewardshipInfo.fromJson(Map<String, dynamic> json) =>
      DrugJsonParser.antibioticInfoFromJson(json);
}

class PrescriptionChecklist {
  static const List<Map<String, String>> items = [
    {
      'check': 'Right Patient',
      'detail': 'Confirm identity and allergies before writing or administering.',
    },
    {
      'check': 'Right Medicine',
      'detail': 'Verify generic name, brand if applicable, and indication match.',
    },
    {
      'check': 'Right Dose',
      'detail': 'Confirm weight/age/BSA basis, maximum dose, and rounding.',
    },
    {
      'check': 'Right Route',
      'detail': 'Route matches formulation and clinical context (PO/IV/IM/etc.).',
    },
    {
      'check': 'Right Time & Frequency',
      'detail': 'Dosing interval, start time, and duration are documented.',
    },
    {
      'check': 'Right Duration',
      'detail': 'Course length, review/stop date, and indication documented.',
    },
    {
      'check': 'Allergies & Reactions',
      'detail': 'Documented drug/food allergies and previous reactions checked.',
    },
    {
      'check': 'Indication Documented',
      'detail': 'Clinical reason and, for antibiotics, empiric vs targeted noted.',
    },
    {
      'check': 'Monitoring Plan',
      'detail': 'Labs, observations, efficacy, and toxicity follow-up planned.',
    },
    {
      'check': 'Counselling & Consent',
      'detail': 'Patient informed of expected effect, adverse effects, and adherence.',
    },
  ];
}

FacilityLevel? _stringToFacilityLevel(String? raw) {
  if (raw == null) return null;
  for (final v in FacilityLevel.values) {
    if (v.name == raw) return v;
  }
  const aliases = {
    'hp': FacilityLevel.healthPost,
    'health post': FacilityLevel.healthPost,
    'hc': FacilityLevel.healthCentre,
    'health centre': FacilityLevel.healthCentre,
    'health center': FacilityLevel.healthCentre,
    'ph': FacilityLevel.primaryHospital,
    'primary hospital': FacilityLevel.primaryHospital,
    'gh': FacilityLevel.generalHospital,
    'general hospital': FacilityLevel.generalHospital,
    'sh': FacilityLevel.specializedHospital,
    'specialized hospital': FacilityLevel.specializedHospital,
    'tertiary': FacilityLevel.specializedHospital,
  };
  return aliases[raw.trim().toLowerCase()];
}

AdministrationRoute? _stringToRoute(String? raw) {
  if (raw == null) return null;
  for (final v in AdministrationRoute.values) {
    if (v.name == raw) return v;
  }
  const aliases = {
    'po': AdministrationRoute.oral,
    'per os': AdministrationRoute.oral,
    'by mouth': AdministrationRoute.oral,
    'oral': AdministrationRoute.oral,
    'iv': AdministrationRoute.intravenous,
    'i.v.': AdministrationRoute.intravenous,
    'intravenous': AdministrationRoute.intravenous,
    'im': AdministrationRoute.intramuscular,
    'i.m.': AdministrationRoute.intramuscular,
    'intramuscular': AdministrationRoute.intramuscular,
    'sc': AdministrationRoute.subcutaneous,
    's.c.': AdministrationRoute.subcutaneous,
    'sq': AdministrationRoute.subcutaneous,
    'subcutaneous': AdministrationRoute.subcutaneous,
    'pr': AdministrationRoute.rectal,
    'per rectum': AdministrationRoute.rectal,
    'rectal': AdministrationRoute.rectal,
    'topical': AdministrationRoute.topical,
    'top': AdministrationRoute.topical,
    'inhaled': AdministrationRoute.inhaled,
    'inhalation': AdministrationRoute.inhaled,
    'neb': AdministrationRoute.inhaled,
    'nebulised': AdministrationRoute.inhaled,
    'nebulized': AdministrationRoute.inhaled,
    'it': AdministrationRoute.intrathecal,
    'intrathecal': AdministrationRoute.intrathecal,
    'eye': AdministrationRoute.ophthalmic,
    'ophthalmic': AdministrationRoute.ophthalmic,
    'topical eye': AdministrationRoute.ophthalmic,
    'ear': AdministrationRoute.otic,
    'otic': AdministrationRoute.otic,
    'topical ear': AdministrationRoute.otic,
    'pv': AdministrationRoute.vaginal,
    'per vaginam': AdministrationRoute.vaginal,
    'vaginal': AdministrationRoute.vaginal,
  };
  return aliases[raw.trim().toLowerCase()];
}

AWaReCategory? _stringToAWaRe(String? raw) {
  if (raw == null) return null;
  for (final v in AWaReCategory.values) {
    if (v.name == raw) return v;
  }
  const aliases = {
    'access': AWaReCategory.access,
    '1st line': AWaReCategory.access,
    'first line': AWaReCategory.access,
    '1-line': AWaReCategory.access,
    'watch': AWaReCategory.watch,
    '2nd line': AWaReCategory.watch,
    'second line': AWaReCategory.watch,
    '2-line': AWaReCategory.watch,
    'broad spectrum': AWaReCategory.watch,
    'reserve': AWaReCategory.reserve,
    '3rd line': AWaReCategory.reserve,
    'third line': AWaReCategory.reserve,
    'restricted': AWaReCategory.reserve,
    'last resort': AWaReCategory.reserve,
  };
  return aliases[raw.trim().toLowerCase()];
}

List<String> _asStringList(dynamic value) {
  if (value == null) return const [];
  if (value is List) return value.map((e) => e.toString()).toList();
  return const [];
}

List<FacilityLevel> _asFacilityLevels(dynamic value) {
  if (value == null) {
    return [
    FacilityLevel.healthPost,
    FacilityLevel.healthCentre,
    FacilityLevel.primaryHospital,
    FacilityLevel.generalHospital,
    FacilityLevel.specializedHospital,
  ];
  }
  final list = <FacilityLevel>[];
  if (value is List) {
    for (final e in value) {
      final v = _stringToFacilityLevel(e?.toString());
      if (v != null) list.add(v);
    }
  }
  if (list.isEmpty) {
    return [
      FacilityLevel.healthPost,
      FacilityLevel.healthCentre,
      FacilityLevel.primaryHospital,
      FacilityLevel.generalHospital,
      FacilityLevel.specializedHospital,
    ];
  }
  return list;
}

List<AdministrationRoute> _asRoutes(dynamic value) {
  if (value == null) return [AdministrationRoute.oral];
  final list = <AdministrationRoute>[];
  if (value is List) {
    for (final e in value) {
      final v = _stringToRoute(e?.toString());
      if (v != null) list.add(v);
    }
  }
  if (list.isEmpty) return [AdministrationRoute.oral];
  return list;
}

class DrugJsonParser {
  DrugJsonParser._();

  static Drug fromJson(Map<String, dynamic> json) {
    final dosageFormsRaw = json['dosageForms'] as List? ?? const [];
    final List<DosageForm> dosageForms = dosageFormsRaw
        .map((e) => e is Map<String, dynamic> ? dosageFormFromJson(e) : null)
        .whereType<DosageForm>()
        .toList();

    final isHighAlert = (json['isHighAlert'] as bool?) ??
        dosageForms.any((d) => d.isHighAlert);
    final isAntibiotic = (json['isAntibiotic'] as bool?) ??
        (json['antibioticInfo'] != null) ||
        _looksLikeAntibiotic(json['category']?.toString());

    final therapeuticClasses =
        json['therapeuticClasses'] as List<String>? ?? _asStringList(json['therapeuticClasses']);
    final allergyClasses =
        json['allergyClasses'] as List<String>? ?? _asStringList(json['allergyClasses']);
    final lasaNote = json['lasaNote'] as String?;
    final lookAlikeSoundAlike =
        json['lookAlikeSoundAlike'] as List<String>? ?? _asStringList(json['lookAlikeSoundAlike']);
    final monitoring = json['monitoring'] as List<String>? ?? _asStringList(json['monitoring']);
    final interactionsRaw = json['interactions'] as List?;
    final interactions = interactionsRaw
        ?.map((e) => e is Map<String, dynamic> ? drugInteractionFromJson(e) : null)
        .whereType<DrugInteraction>()
        .toList();
    final antibioticInfoRaw = json['antibioticInfo'] as Map<String, dynamic>?;
    final antibioticInfo = antibioticInfoRaw != null
        ? antibioticInfoFromJson(antibioticInfoRaw)
        : null;
    final localStockNote = json['localStockNote'] as String?;
    final facilityLevels = _asFacilityLevels(json['facilityLevels']);

    return Drug(
      id: json['id'] as String,
      name: json['name'] as String,
      genericName: json['genericName'] as String?,
      category: json['category'] as String,
      brandNames: _asStringList(json['brandNames']),
      dosageForms: dosageForms,
      facilityLevels: facilityLevels,
      therapeuticClasses: therapeuticClasses.isEmpty ? null : therapeuticClasses,
      allergyClasses: allergyClasses.isEmpty ? null : allergyClasses,
      isHighAlert: isHighAlert,
      isAntibiotic: isAntibiotic,
      lasaNote: lasaNote,
      lookAlikeSoundAlike:
          lookAlikeSoundAlike.isEmpty ? null : lookAlikeSoundAlike,
      interactions: interactions?.isEmpty ?? true ? null : interactions,
      antibioticInfo: antibioticInfo,
      monitoring: monitoring.isEmpty ? null : monitoring,
      localStockNote: localStockNote,
    );
  }

  static DosageForm dosageFormFromJson(Map<String, dynamic> json) {
    final isHighAlert = (json['isHighAlert'] as bool?) ?? false;
    final monitoringRequirements =
        _asStringList(json['monitoringRequirements']);
    final hepaticRaw = json['hepaticDosing'] as Map<String, dynamic>?;

    return DosageForm(
      form: json['form'] as String,
      strengths: _asStringList(json['strengths']),
      routes: _asRoutes(json['routes']),
      indications: _asStringList(json['indications']),
      adultDosing: dosingInfoFromJson(
          (json['adultDosing'] as Map<String, dynamic>?) ?? const {}),
      pediatricDosing: dosingInfoFromJson(
          (json['pediatricDosing'] as Map<String, dynamic>?) ?? const {}),
      renalDosing: renalDosingFromJson(
          (json['renalDosing'] as Map<String, dynamic>?) ?? const {}),
      hepaticDosing: hepaticRaw != null ? hepaticDosingFromJson(hepaticRaw) : null,
      pregnancyInfo: pregnancyInfoFromJson(
          (json['pregnancyInfo'] as Map<String, dynamic>?) ?? const {}),
      contraindications: _asStringList(json['contraindications']),
      adverseEffects: _asStringList(json['adverseEffects']),
      clinicalPearls: _asStringList(json['clinicalPearls']),
      frequency: json['frequency'] as String?,
      duration: json['duration'] as String?,
      dilutionReconstitution: json['dilutionReconstitution'] as String?,
      infusionRate: json['infusionRate'] as String?,
      monitoringRequirements:
          monitoringRequirements.isEmpty ? null : monitoringRequirements,
      isHighAlert: isHighAlert,
    );
  }

  static DosingInfo dosingInfoFromJson(Map<String, dynamic> json) {
    return DosingInfo(
      dose: (json['dose'] as String?) ?? 'See local guideline',
      dosePerKg: json['dosePerKg'] as String?,
      dosePerBsa: json['dosePerBsa'] as String?,
      maxDose: json['maxDose'] as String?,
      frequency: json['frequency'] as String?,
      duration: json['duration'] as String?,
      dilution: json['dilution'] as String?,
      infusionRate: json['infusionRate'] as String?,
      useWeightBased: (json['useWeightBased'] as bool?) ??
          (json['dosePerKg'] != null ? true : false),
      useBsaBased: (json['useBsaBased'] as bool?) ??
          (json['dosePerBsa'] != null ? true : false),
      monitoring: json['monitoring'] as String?,
    );
  }

  static RenalDosing renalDosingFromJson(Map<String, dynamic> json) {
    return RenalDosing(
      crclOver50: (json['crclOver50'] as String?) ??
          'No adjustment usually required — confirm local policy',
      crcl10to50: (json['crcl10to50'] as String?) ??
          'Reduce dose or extend interval — check eGFR and local guideline',
      crclUnder10: (json['crclUnder10'] as String?) ??
          'AVOID or reduce dose significantly — consult specialist',
      dialysisNotes: json['dialysisNotes'] as String?,
    );
  }

  static HepaticDosing hepaticDosingFromJson(Map<String, dynamic> json) {
    return HepaticDosing(
      mildImpairment: json['mildImpairment'] as String?,
      moderateImpairment: json['moderateImpairment'] as String?,
      severeImpairment: json['severeImpairment'] as String?,
      notes: json['notes'] as String?,
    );
  }

  static PregnancyInfo pregnancyInfoFromJson(Map<String, dynamic> json) {
    return PregnancyInfo(
      category: (json['category'] as String?) ?? 'C',
      summary: (json['summary'] as String?) ??
          'Risk not ruled out — use only if benefit outweighs risk and safer alternatives not available.',
      lactation: (json['lactation'] as String?) ??
          'Assess risk/benefit; prefer alternatives with established safety in breastfeeding when possible.',
      source: json['source'] as String?,
    );
  }

  static DrugInteraction drugInteractionFromJson(Map<String, dynamic> json) {
    return DrugInteraction(
      agent: json['agent'] as String,
      effect: json['effect'] as String,
      severity: json['severity'] as String?,
      management: json['management'] as String?,
    );
  }

  static AntibioticStewardshipInfo antibioticInfoFromJson(
      Map<String, dynamic> json) {
    final aware =
        _stringToAWaRe(json['awareCategory']?.toString()) ?? AWaReCategory.watch;
    return AntibioticStewardshipInfo(
      awareCategory: aware,
      culturesToCollect:
          _asStringList(json['culturesToCollect']).isEmpty
              ? null
              : _asStringList(json['culturesToCollect']),
      defaultReviewStopDays: json['defaultReviewStopDays'] as String?,
      spectrumOfActivity:
          _asStringList(json['spectrumOfActivity']).isEmpty
              ? null
              : _asStringList(json['spectrumOfActivity']),
      restrictedIndications:
          _asStringList(json['restrictedIndications']).isEmpty
              ? null
              : _asStringList(json['restrictedIndications']),
      stewardshipNotes: json['stewardshipNotes'] as String?,
    );
  }
}

bool _looksLikeAntibiotic(String? category) {
  if (category == null) return false;
  final lc = category.toLowerCase();
  return lc.contains('antibiot') ||
      lc.contains('antimicrob') ||
      lc.contains('anti-infect') ||
      lc.contains('antibacter');
}

