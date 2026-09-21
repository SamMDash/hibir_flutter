// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'drug_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Drug _$DrugFromJson(Map<String, dynamic> json) => _Drug(
  id: json['id'] as String,
  name: json['name'] as String,
  category: json['category'] as String,
  brandNames: (json['brandNames'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  dosageForms: (json['dosageForms'] as List<dynamic>)
      .map((e) => DosageForm.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$DrugToJson(_Drug instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'category': instance.category,
  'brandNames': instance.brandNames,
  'dosageForms': instance.dosageForms,
};

_DosageForm _$DosageFormFromJson(Map<String, dynamic> json) => _DosageForm(
  form: json['form'] as String,
  strengths: (json['strengths'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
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
);

Map<String, dynamic> _$DosageFormToJson(_DosageForm instance) =>
    <String, dynamic>{
      'form': instance.form,
      'strengths': instance.strengths,
      'indications': instance.indications,
      'adultDosing': instance.adultDosing,
      'pediatricDosing': instance.pediatricDosing,
      'renalDosing': instance.renalDosing,
      'pregnancyInfo': instance.pregnancyInfo,
      'contraindications': instance.contraindications,
      'adverseEffects': instance.adverseEffects,
      'clinicalPearls': instance.clinicalPearls,
    };

_DosingInfo _$DosingInfoFromJson(Map<String, dynamic> json) => _DosingInfo(
  dose: json['dose'] as String,
  dosePerKg: json['dosePerKg'] as String?,
  maxDose: json['maxDose'] as String?,
);

Map<String, dynamic> _$DosingInfoToJson(_DosingInfo instance) =>
    <String, dynamic>{
      'dose': instance.dose,
      'dosePerKg': instance.dosePerKg,
      'maxDose': instance.maxDose,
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

_PregnancyInfo _$PregnancyInfoFromJson(Map<String, dynamic> json) =>
    _PregnancyInfo(
      category: json['category'] as String,
      summary: json['summary'] as String,
      lactation: json['lactation'] as String,
    );

Map<String, dynamic> _$PregnancyInfoToJson(_PregnancyInfo instance) =>
    <String, dynamic>{
      'category': instance.category,
      'summary': instance.summary,
      'lactation': instance.lactation,
    };
