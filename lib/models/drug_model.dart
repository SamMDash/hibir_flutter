import 'package:freezed_annotation/freezed_annotation.dart';

part 'drug_model.g.dart';
part 'drug_model.freezed.dart';

@freezed
abstract class Drug with _$Drug {
  const factory Drug({
    required String id,
    required String name,
    required String category,
    required List<String> brandNames,
    required List<DosageForm> dosageForms,
  }) = _Drug;

  factory Drug.fromJson(Map<String, dynamic> json) => _$DrugFromJson(json);
}

@freezed
abstract class DosageForm with _$DosageForm {
  const factory DosageForm({
    required String form,
    required List<String> strengths,
    required List<String> indications,
    required DosingInfo adultDosing,
    required DosingInfo pediatricDosing,
    required RenalDosing renalDosing,
    required PregnancyInfo pregnancyInfo,
    required List<String> contraindications,
    required List<String> adverseEffects,
    required List<String> clinicalPearls,
  }) = _DosageForm;

  factory DosageForm.fromJson(Map<String, dynamic> json) =>
      _$DosageFormFromJson(json);
}

@freezed
abstract class DosingInfo with _$DosingInfo {
  const factory DosingInfo({
    required String dose,
    String? dosePerKg,
    String? maxDose,
  }) = _DosingInfo;

  factory DosingInfo.fromJson(Map<String, dynamic> json) =>
      _$DosingInfoFromJson(json);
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
      _$RenalDosingFromJson(json);
}

@freezed
abstract class PregnancyInfo with _$PregnancyInfo {
  const factory PregnancyInfo({
    required String category,
    required String summary,
    required String lactation,
  }) = _PregnancyInfo;

  factory PregnancyInfo.fromJson(Map<String, dynamic> json) =>
      _$PregnancyInfoFromJson(json);
}