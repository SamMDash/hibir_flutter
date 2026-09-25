// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'drug_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Drug _$DrugFromJson(Map<String, dynamic> json) => _Drug(
  id: json['id'] as String,
  name: json['name'] as String,
  genericName: json['genericName'] as String?,
  category: json['category'] as String,
  brandNames: (json['brandNames'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  dosageForms: (json['dosageForms'] as List<dynamic>)
      .map((e) => DosageForm.fromJson(e as Map<String, dynamic>))
      .toList(),
  facilityLevels:
      (json['facilityLevels'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$FacilityLevelEnumMap, e))
          .toList() ??
      const [
        FacilityLevel.healthPost,
        FacilityLevel.healthCentre,
        FacilityLevel.primaryHospital,
        FacilityLevel.generalHospital,
        FacilityLevel.specializedHospital,
      ],
  therapeuticClasses: (json['therapeuticClasses'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  allergyClasses: (json['allergyClasses'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  isHighAlert: json['isHighAlert'] as bool? ?? false,
  isAntibiotic: json['isAntibiotic'] as bool? ?? false,
  lasaNote: json['lasaNote'] as String?,
  lookAlikeSoundAlike: (json['lookAlikeSoundAlike'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  interactions: (json['interactions'] as List<dynamic>?)
      ?.map((e) => DrugInteraction.fromJson(e as Map<String, dynamic>))
      .toList(),
  antibioticInfo: json['antibioticInfo'] == null
      ? null
      : AntibioticStewardshipInfo.fromJson(
          json['antibioticInfo'] as Map<String, dynamic>,
        ),
  monitoring: (json['monitoring'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  localStockNote: json['localStockNote'] as String?,
);

Map<String, dynamic> _$DrugToJson(_Drug instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'genericName': instance.genericName,
  'category': instance.category,
  'brandNames': instance.brandNames,
  'dosageForms': instance.dosageForms,
  'facilityLevels': instance.facilityLevels
      .map((e) => _$FacilityLevelEnumMap[e]!)
      .toList(),
  'therapeuticClasses': instance.therapeuticClasses,
  'allergyClasses': instance.allergyClasses,
  'isHighAlert': instance.isHighAlert,
  'isAntibiotic': instance.isAntibiotic,
  'lasaNote': instance.lasaNote,
  'lookAlikeSoundAlike': instance.lookAlikeSoundAlike,
  'interactions': instance.interactions,
  'antibioticInfo': instance.antibioticInfo,
  'monitoring': instance.monitoring,
  'localStockNote': instance.localStockNote,
};

const _$FacilityLevelEnumMap = {
  FacilityLevel.healthPost: 'healthPost',
  FacilityLevel.healthCentre: 'healthCentre',
  FacilityLevel.primaryHospital: 'primaryHospital',
  FacilityLevel.generalHospital: 'generalHospital',
  FacilityLevel.specializedHospital: 'specializedHospital',
};

_DosageForm _$DosageFormFromJson(Map<String, dynamic> json) => _DosageForm(
  form: json['form'] as String,
  strengths: (json['strengths'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  routes:
      (json['routes'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$AdministrationRouteEnumMap, e))
          .toList() ??
      const [AdministrationRoute.oral],
  indications: (json['indications'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  adultDosing: DosingInfo.fromJson(json['adultDosing'] as Map<String, dynamic>),
  pediatricDosing: DosingInfo.fromJson(
    json['pediatricDosing'] as Map<String, dynamic>,
  ),
  renalDosing: RenalDosing.fromJson(
    json['renalDosing'] as Map<String, dynamic>,
  ),
  hepaticDosing: json['hepaticDosing'] == null
      ? null
      : HepaticDosing.fromJson(json['hepaticDosing'] as Map<String, dynamic>),
  pregnancyInfo: PregnancyInfo.fromJson(
    json['pregnancyInfo'] as Map<String, dynamic>,
  ),
  contraindications: (json['contraindications'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  adverseEffects: (json['adverseEffects'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  clinicalPearls: (json['clinicalPearls'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  frequency: json['frequency'] as String?,
  duration: json['duration'] as String?,
  dilutionReconstitution: json['dilutionReconstitution'] as String?,
  infusionRate: json['infusionRate'] as String?,
  monitoringRequirements: (json['monitoringRequirements'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  isHighAlert: json['isHighAlert'] as bool? ?? false,
);

Map<String, dynamic> _$DosageFormToJson(_DosageForm instance) =>
    <String, dynamic>{
      'form': instance.form,
      'strengths': instance.strengths,
      'routes': instance.routes
          .map((e) => _$AdministrationRouteEnumMap[e]!)
          .toList(),
      'indications': instance.indications,
      'adultDosing': instance.adultDosing,
      'pediatricDosing': instance.pediatricDosing,
      'renalDosing': instance.renalDosing,
      'hepaticDosing': instance.hepaticDosing,
      'pregnancyInfo': instance.pregnancyInfo,
      'contraindications': instance.contraindications,
      'adverseEffects': instance.adverseEffects,
      'clinicalPearls': instance.clinicalPearls,
      'frequency': instance.frequency,
      'duration': instance.duration,
      'dilutionReconstitution': instance.dilutionReconstitution,
      'infusionRate': instance.infusionRate,
      'monitoringRequirements': instance.monitoringRequirements,
      'isHighAlert': instance.isHighAlert,
    };

const _$AdministrationRouteEnumMap = {
  AdministrationRoute.oral: 'oral',
  AdministrationRoute.intravenous: 'intravenous',
  AdministrationRoute.intramuscular: 'intramuscular',
  AdministrationRoute.subcutaneous: 'subcutaneous',
  AdministrationRoute.topical: 'topical',
  AdministrationRoute.rectal: 'rectal',
  AdministrationRoute.inhaled: 'inhaled',
  AdministrationRoute.intrathecal: 'intrathecal',
  AdministrationRoute.ophthalmic: 'ophthalmic',
  AdministrationRoute.otic: 'otic',
  AdministrationRoute.vaginal: 'vaginal',
};

_DosingInfo _$DosingInfoFromJson(Map<String, dynamic> json) => _DosingInfo(
  dose: json['dose'] as String,
  dosePerKg: json['dosePerKg'] as String?,
  dosePerBsa: json['dosePerBsa'] as String?,
  maxDose: json['maxDose'] as String?,
  frequency: json['frequency'] as String?,
  duration: json['duration'] as String?,
  dilution: json['dilution'] as String?,
  infusionRate: json['infusionRate'] as String?,
  useWeightBased: json['useWeightBased'] as bool? ?? false,
  useBsaBased: json['useBsaBased'] as bool? ?? false,
  monitoring: json['monitoring'] as String?,
);

Map<String, dynamic> _$DosingInfoToJson(_DosingInfo instance) =>
    <String, dynamic>{
      'dose': instance.dose,
      'dosePerKg': instance.dosePerKg,
      'dosePerBsa': instance.dosePerBsa,
      'maxDose': instance.maxDose,
      'frequency': instance.frequency,
      'duration': instance.duration,
      'dilution': instance.dilution,
      'infusionRate': instance.infusionRate,
      'useWeightBased': instance.useWeightBased,
      'useBsaBased': instance.useBsaBased,
      'monitoring': instance.monitoring,
    };

_RenalDosing _$RenalDosingFromJson(Map<String, dynamic> json) => _RenalDosing(
  crclOver50: json['crclOver50'] as String,
  crcl10to50: json['crcl10to50'] as String,
  crclUnder10: json['crclUnder10'] as String,
  dialysisNotes: json['dialysisNotes'] as String?,
);

Map<String, dynamic> _$RenalDosingToJson(_RenalDosing instance) =>
    <String, dynamic>{
      'crclOver50': instance.crclOver50,
      'crcl10to50': instance.crcl10to50,
      'crclUnder10': instance.crclUnder10,
      'dialysisNotes': instance.dialysisNotes,
    };

_HepaticDosing _$HepaticDosingFromJson(Map<String, dynamic> json) =>
    _HepaticDosing(
      mildImpairment: json['mildImpairment'] as String?,
      moderateImpairment: json['moderateImpairment'] as String?,
      severeImpairment: json['severeImpairment'] as String?,
      notes: json['notes'] as String?,
    );

Map<String, dynamic> _$HepaticDosingToJson(_HepaticDosing instance) =>
    <String, dynamic>{
      'mildImpairment': instance.mildImpairment,
      'moderateImpairment': instance.moderateImpairment,
      'severeImpairment': instance.severeImpairment,
      'notes': instance.notes,
    };

_PregnancyInfo _$PregnancyInfoFromJson(Map<String, dynamic> json) =>
    _PregnancyInfo(
      category: json['category'] as String,
      summary: json['summary'] as String,
      lactation: json['lactation'] as String,
      source: json['source'] as String?,
    );

Map<String, dynamic> _$PregnancyInfoToJson(_PregnancyInfo instance) =>
    <String, dynamic>{
      'category': instance.category,
      'summary': instance.summary,
      'lactation': instance.lactation,
      'source': instance.source,
    };

_DrugInteraction _$DrugInteractionFromJson(Map<String, dynamic> json) =>
    _DrugInteraction(
      agent: json['agent'] as String,
      effect: json['effect'] as String,
      severity: json['severity'] as String?,
      management: json['management'] as String?,
    );

Map<String, dynamic> _$DrugInteractionToJson(_DrugInteraction instance) =>
    <String, dynamic>{
      'agent': instance.agent,
      'effect': instance.effect,
      'severity': instance.severity,
      'management': instance.management,
    };

_AntibioticStewardshipInfo _$AntibioticStewardshipInfoFromJson(
  Map<String, dynamic> json,
) => _AntibioticStewardshipInfo(
  awareCategory: $enumDecode(_$AWaReCategoryEnumMap, json['awareCategory']),
  culturesToCollect: (json['culturesToCollect'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  defaultReviewStopDays: json['defaultReviewStopDays'] as String?,
  spectrumOfActivity: (json['spectrumOfActivity'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  restrictedIndications: (json['restrictedIndications'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  stewardshipNotes: json['stewardshipNotes'] as String?,
);

Map<String, dynamic> _$AntibioticStewardshipInfoToJson(
  _AntibioticStewardshipInfo instance,
) => <String, dynamic>{
  'awareCategory': _$AWaReCategoryEnumMap[instance.awareCategory]!,
  'culturesToCollect': instance.culturesToCollect,
  'defaultReviewStopDays': instance.defaultReviewStopDays,
  'spectrumOfActivity': instance.spectrumOfActivity,
  'restrictedIndications': instance.restrictedIndications,
  'stewardshipNotes': instance.stewardshipNotes,
};

const _$AWaReCategoryEnumMap = {
  AWaReCategory.access: 'access',
  AWaReCategory.watch: 'watch',
  AWaReCategory.reserve: 'reserve',
};
