// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'drug_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Drug {

 String get id; String get name; String? get genericName; String get category; List<String> get brandNames; List<DosageForm> get dosageForms; List<FacilityLevel> get facilityLevels; List<String>? get therapeuticClasses; List<String>? get allergyClasses; bool get isHighAlert; bool get isAntibiotic; String? get lasaNote; List<String>? get lookAlikeSoundAlike; List<DrugInteraction>? get interactions; AntibioticStewardshipInfo? get antibioticInfo; List<String>? get monitoring; String? get localStockNote;
/// Create a copy of Drug
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DrugCopyWith<Drug> get copyWith => _$DrugCopyWithImpl<Drug>(this as Drug, _$identity);

  /// Serializes this Drug to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Drug;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Drug&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.genericName, _this.genericName) || other.genericName == _this.genericName)&&(identical(other.category, _this.category) || other.category == _this.category)&&const DeepCollectionEquality().equals(other.brandNames, _this.brandNames)&&const DeepCollectionEquality().equals(other.dosageForms, _this.dosageForms)&&const DeepCollectionEquality().equals(other.facilityLevels, _this.facilityLevels)&&const DeepCollectionEquality().equals(other.therapeuticClasses, _this.therapeuticClasses)&&const DeepCollectionEquality().equals(other.allergyClasses, _this.allergyClasses)&&(identical(other.isHighAlert, _this.isHighAlert) || other.isHighAlert == _this.isHighAlert)&&(identical(other.isAntibiotic, _this.isAntibiotic) || other.isAntibiotic == _this.isAntibiotic)&&(identical(other.lasaNote, _this.lasaNote) || other.lasaNote == _this.lasaNote)&&const DeepCollectionEquality().equals(other.lookAlikeSoundAlike, _this.lookAlikeSoundAlike)&&const DeepCollectionEquality().equals(other.interactions, _this.interactions)&&(identical(other.antibioticInfo, _this.antibioticInfo) || other.antibioticInfo == _this.antibioticInfo)&&const DeepCollectionEquality().equals(other.monitoring, _this.monitoring)&&(identical(other.localStockNote, _this.localStockNote) || other.localStockNote == _this.localStockNote));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Drug;
  return Object.hash(runtimeType,_this.id,_this.name,_this.genericName,_this.category,const DeepCollectionEquality().hash(_this.brandNames),const DeepCollectionEquality().hash(_this.dosageForms),const DeepCollectionEquality().hash(_this.facilityLevels),const DeepCollectionEquality().hash(_this.therapeuticClasses),const DeepCollectionEquality().hash(_this.allergyClasses),_this.isHighAlert,_this.isAntibiotic,_this.lasaNote,const DeepCollectionEquality().hash(_this.lookAlikeSoundAlike),const DeepCollectionEquality().hash(_this.interactions),_this.antibioticInfo,const DeepCollectionEquality().hash(_this.monitoring),_this.localStockNote);
}

@override
String toString() {
  final _this = this as Drug;
  return 'Drug(id: ${_this.id}, name: ${_this.name}, genericName: ${_this.genericName}, category: ${_this.category}, brandNames: ${_this.brandNames}, dosageForms: ${_this.dosageForms}, facilityLevels: ${_this.facilityLevels}, therapeuticClasses: ${_this.therapeuticClasses}, allergyClasses: ${_this.allergyClasses}, isHighAlert: ${_this.isHighAlert}, isAntibiotic: ${_this.isAntibiotic}, lasaNote: ${_this.lasaNote}, lookAlikeSoundAlike: ${_this.lookAlikeSoundAlike}, interactions: ${_this.interactions}, antibioticInfo: ${_this.antibioticInfo}, monitoring: ${_this.monitoring}, localStockNote: ${_this.localStockNote})';
}


}

/// @nodoc
abstract mixin class $DrugCopyWith<$Res>  {
  factory $DrugCopyWith(Drug value, $Res Function(Drug) _then) = _$DrugCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? genericName, String category, List<String> brandNames, List<DosageForm> dosageForms, List<FacilityLevel> facilityLevels, List<String>? therapeuticClasses, List<String>? allergyClasses, bool isHighAlert, bool isAntibiotic, String? lasaNote, List<String>? lookAlikeSoundAlike, List<DrugInteraction>? interactions, AntibioticStewardshipInfo? antibioticInfo, List<String>? monitoring, String? localStockNote
});


$AntibioticStewardshipInfoCopyWith<$Res>? get antibioticInfo;

}
/// @nodoc
class _$DrugCopyWithImpl<$Res>
    implements $DrugCopyWith<$Res> {
  _$DrugCopyWithImpl(this._self, this._then);

  final Drug _self;
  final $Res Function(Drug) _then;

/// Create a copy of Drug
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? genericName = freezed,Object? category = null,Object? brandNames = null,Object? dosageForms = null,Object? facilityLevels = null,Object? therapeuticClasses = freezed,Object? allergyClasses = freezed,Object? isHighAlert = null,Object? isAntibiotic = null,Object? lasaNote = freezed,Object? lookAlikeSoundAlike = freezed,Object? interactions = freezed,Object? antibioticInfo = freezed,Object? monitoring = freezed,Object? localStockNote = freezed,}) {
  return _then(Drug(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,genericName: freezed == genericName ? _self.genericName : genericName // ignore: cast_nullable_to_non_nullable
as String?,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,brandNames: null == brandNames ? _self.brandNames : brandNames // ignore: cast_nullable_to_non_nullable
as List<String>,dosageForms: null == dosageForms ? _self.dosageForms : dosageForms // ignore: cast_nullable_to_non_nullable
as List<DosageForm>,facilityLevels: null == facilityLevels ? _self.facilityLevels : facilityLevels // ignore: cast_nullable_to_non_nullable
as List<FacilityLevel>,therapeuticClasses: freezed == therapeuticClasses ? _self.therapeuticClasses : therapeuticClasses // ignore: cast_nullable_to_non_nullable
as List<String>?,allergyClasses: freezed == allergyClasses ? _self.allergyClasses : allergyClasses // ignore: cast_nullable_to_non_nullable
as List<String>?,isHighAlert: null == isHighAlert ? _self.isHighAlert : isHighAlert // ignore: cast_nullable_to_non_nullable
as bool,isAntibiotic: null == isAntibiotic ? _self.isAntibiotic : isAntibiotic // ignore: cast_nullable_to_non_nullable
as bool,lasaNote: freezed == lasaNote ? _self.lasaNote : lasaNote // ignore: cast_nullable_to_non_nullable
as String?,lookAlikeSoundAlike: freezed == lookAlikeSoundAlike ? _self.lookAlikeSoundAlike : lookAlikeSoundAlike // ignore: cast_nullable_to_non_nullable
as List<String>?,interactions: freezed == interactions ? _self.interactions : interactions // ignore: cast_nullable_to_non_nullable
as List<DrugInteraction>?,antibioticInfo: freezed == antibioticInfo ? _self.antibioticInfo : antibioticInfo // ignore: cast_nullable_to_non_nullable
as AntibioticStewardshipInfo?,monitoring: freezed == monitoring ? _self.monitoring : monitoring // ignore: cast_nullable_to_non_nullable
as List<String>?,localStockNote: freezed == localStockNote ? _self.localStockNote : localStockNote // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of Drug
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AntibioticStewardshipInfoCopyWith<$Res>? get antibioticInfo {
    if (_self.antibioticInfo == null) {
    return null;
  }

  return $AntibioticStewardshipInfoCopyWith<$Res>(_self.antibioticInfo!, (value) {
    return _then(_self.copyWith(antibioticInfo: value));
  });
}
}


/// Adds pattern-matching-related methods to [Drug].
extension DrugPatterns on Drug {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Drug value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Drug() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Drug value)  $default,){
final _that = this;
switch (_that) {
case _Drug():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Drug value)?  $default,){
final _that = this;
switch (_that) {
case _Drug() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? genericName,  String category,  List<String> brandNames,  List<DosageForm> dosageForms,  List<FacilityLevel> facilityLevels,  List<String>? therapeuticClasses,  List<String>? allergyClasses,  bool isHighAlert,  bool isAntibiotic,  String? lasaNote,  List<String>? lookAlikeSoundAlike,  List<DrugInteraction>? interactions,  AntibioticStewardshipInfo? antibioticInfo,  List<String>? monitoring,  String? localStockNote)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Drug() when $default != null:
return $default(_that.id,_that.name,_that.genericName,_that.category,_that.brandNames,_that.dosageForms,_that.facilityLevels,_that.therapeuticClasses,_that.allergyClasses,_that.isHighAlert,_that.isAntibiotic,_that.lasaNote,_that.lookAlikeSoundAlike,_that.interactions,_that.antibioticInfo,_that.monitoring,_that.localStockNote);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? genericName,  String category,  List<String> brandNames,  List<DosageForm> dosageForms,  List<FacilityLevel> facilityLevels,  List<String>? therapeuticClasses,  List<String>? allergyClasses,  bool isHighAlert,  bool isAntibiotic,  String? lasaNote,  List<String>? lookAlikeSoundAlike,  List<DrugInteraction>? interactions,  AntibioticStewardshipInfo? antibioticInfo,  List<String>? monitoring,  String? localStockNote)  $default,) {final _that = this;
switch (_that) {
case _Drug():
return $default(_that.id,_that.name,_that.genericName,_that.category,_that.brandNames,_that.dosageForms,_that.facilityLevels,_that.therapeuticClasses,_that.allergyClasses,_that.isHighAlert,_that.isAntibiotic,_that.lasaNote,_that.lookAlikeSoundAlike,_that.interactions,_that.antibioticInfo,_that.monitoring,_that.localStockNote);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? genericName,  String category,  List<String> brandNames,  List<DosageForm> dosageForms,  List<FacilityLevel> facilityLevels,  List<String>? therapeuticClasses,  List<String>? allergyClasses,  bool isHighAlert,  bool isAntibiotic,  String? lasaNote,  List<String>? lookAlikeSoundAlike,  List<DrugInteraction>? interactions,  AntibioticStewardshipInfo? antibioticInfo,  List<String>? monitoring,  String? localStockNote)?  $default,) {final _that = this;
switch (_that) {
case _Drug() when $default != null:
return $default(_that.id,_that.name,_that.genericName,_that.category,_that.brandNames,_that.dosageForms,_that.facilityLevels,_that.therapeuticClasses,_that.allergyClasses,_that.isHighAlert,_that.isAntibiotic,_that.lasaNote,_that.lookAlikeSoundAlike,_that.interactions,_that.antibioticInfo,_that.monitoring,_that.localStockNote);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Drug implements Drug {
  const _Drug({required this.id, required this.name, this.genericName, required this.category, required  List<String> brandNames, required  List<DosageForm> dosageForms,  List<FacilityLevel> facilityLevels = const [FacilityLevel.healthPost, FacilityLevel.healthCentre, FacilityLevel.primaryHospital, FacilityLevel.generalHospital, FacilityLevel.specializedHospital],  List<String>? therapeuticClasses,  List<String>? allergyClasses, this.isHighAlert = false, this.isAntibiotic = false, this.lasaNote,  List<String>? lookAlikeSoundAlike,  List<DrugInteraction>? interactions, this.antibioticInfo,  List<String>? monitoring, this.localStockNote}): _brandNames = brandNames,_dosageForms = dosageForms,_facilityLevels = facilityLevels,_therapeuticClasses = therapeuticClasses,_allergyClasses = allergyClasses,_lookAlikeSoundAlike = lookAlikeSoundAlike,_interactions = interactions,_monitoring = monitoring;
  factory _Drug.fromJson(Map<String, dynamic> json) => _$DrugFromJson(json);

@override final  String id;
@override final  String name;
@override final  String? genericName;
@override final  String category;
 final  List<String> _brandNames;
@override List<String> get brandNames {
  if (_brandNames is EqualUnmodifiableListView) return _brandNames;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_brandNames);
}

 final  List<DosageForm> _dosageForms;
@override List<DosageForm> get dosageForms {
  if (_dosageForms is EqualUnmodifiableListView) return _dosageForms;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_dosageForms);
}

 final  List<FacilityLevel> _facilityLevels;
@override@JsonKey() List<FacilityLevel> get facilityLevels {
  if (_facilityLevels is EqualUnmodifiableListView) return _facilityLevels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_facilityLevels);
}

 final  List<String>? _therapeuticClasses;
@override List<String>? get therapeuticClasses {
  final value = _therapeuticClasses;
  if (value == null) return null;
  if (_therapeuticClasses is EqualUnmodifiableListView) return _therapeuticClasses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<String>? _allergyClasses;
@override List<String>? get allergyClasses {
  final value = _allergyClasses;
  if (value == null) return null;
  if (_allergyClasses is EqualUnmodifiableListView) return _allergyClasses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey() final  bool isHighAlert;
@override@JsonKey() final  bool isAntibiotic;
@override final  String? lasaNote;
 final  List<String>? _lookAlikeSoundAlike;
@override List<String>? get lookAlikeSoundAlike {
  final value = _lookAlikeSoundAlike;
  if (value == null) return null;
  if (_lookAlikeSoundAlike is EqualUnmodifiableListView) return _lookAlikeSoundAlike;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<DrugInteraction>? _interactions;
@override List<DrugInteraction>? get interactions {
  final value = _interactions;
  if (value == null) return null;
  if (_interactions is EqualUnmodifiableListView) return _interactions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  AntibioticStewardshipInfo? antibioticInfo;
 final  List<String>? _monitoring;
@override List<String>? get monitoring {
  final value = _monitoring;
  if (value == null) return null;
  if (_monitoring is EqualUnmodifiableListView) return _monitoring;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  String? localStockNote;

/// Create a copy of Drug
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DrugCopyWith<_Drug> get copyWith => __$DrugCopyWithImpl<_Drug>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DrugToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Drug&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.genericName, genericName) || other.genericName == genericName)&&(identical(other.category, category) || other.category == category)&&const DeepCollectionEquality().equals(other.brandNames, _brandNames)&&const DeepCollectionEquality().equals(other.dosageForms, _dosageForms)&&const DeepCollectionEquality().equals(other.facilityLevels, _facilityLevels)&&const DeepCollectionEquality().equals(other.therapeuticClasses, _therapeuticClasses)&&const DeepCollectionEquality().equals(other.allergyClasses, _allergyClasses)&&(identical(other.isHighAlert, isHighAlert) || other.isHighAlert == isHighAlert)&&(identical(other.isAntibiotic, isAntibiotic) || other.isAntibiotic == isAntibiotic)&&(identical(other.lasaNote, lasaNote) || other.lasaNote == lasaNote)&&const DeepCollectionEquality().equals(other.lookAlikeSoundAlike, _lookAlikeSoundAlike)&&const DeepCollectionEquality().equals(other.interactions, _interactions)&&(identical(other.antibioticInfo, antibioticInfo) || other.antibioticInfo == antibioticInfo)&&const DeepCollectionEquality().equals(other.monitoring, _monitoring)&&(identical(other.localStockNote, localStockNote) || other.localStockNote == localStockNote));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,genericName,category,const DeepCollectionEquality().hash(_brandNames),const DeepCollectionEquality().hash(_dosageForms),const DeepCollectionEquality().hash(_facilityLevels),const DeepCollectionEquality().hash(_therapeuticClasses),const DeepCollectionEquality().hash(_allergyClasses),isHighAlert,isAntibiotic,lasaNote,const DeepCollectionEquality().hash(_lookAlikeSoundAlike),const DeepCollectionEquality().hash(_interactions),antibioticInfo,const DeepCollectionEquality().hash(_monitoring),localStockNote);
}

@override
String toString() {
    return 'Drug(id: $id, name: $name, genericName: $genericName, category: $category, brandNames: $brandNames, dosageForms: $dosageForms, facilityLevels: $facilityLevels, therapeuticClasses: $therapeuticClasses, allergyClasses: $allergyClasses, isHighAlert: $isHighAlert, isAntibiotic: $isAntibiotic, lasaNote: $lasaNote, lookAlikeSoundAlike: $lookAlikeSoundAlike, interactions: $interactions, antibioticInfo: $antibioticInfo, monitoring: $monitoring, localStockNote: $localStockNote)';
}


}

/// @nodoc
abstract mixin class _$DrugCopyWith<$Res> implements $DrugCopyWith<$Res> {
  factory _$DrugCopyWith(_Drug value, $Res Function(_Drug) _then) = __$DrugCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? genericName, String category, List<String> brandNames, List<DosageForm> dosageForms, List<FacilityLevel> facilityLevels, List<String>? therapeuticClasses, List<String>? allergyClasses, bool isHighAlert, bool isAntibiotic, String? lasaNote, List<String>? lookAlikeSoundAlike, List<DrugInteraction>? interactions, AntibioticStewardshipInfo? antibioticInfo, List<String>? monitoring, String? localStockNote
});


@override $AntibioticStewardshipInfoCopyWith<$Res>? get antibioticInfo;

}
/// @nodoc
class __$DrugCopyWithImpl<$Res>
    implements _$DrugCopyWith<$Res> {
  __$DrugCopyWithImpl(this._self, this._then);

  final _Drug _self;
  final $Res Function(_Drug) _then;

/// Create a copy of Drug
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? genericName = freezed,Object? category = null,Object? brandNames = null,Object? dosageForms = null,Object? facilityLevels = null,Object? therapeuticClasses = freezed,Object? allergyClasses = freezed,Object? isHighAlert = null,Object? isAntibiotic = null,Object? lasaNote = freezed,Object? lookAlikeSoundAlike = freezed,Object? interactions = freezed,Object? antibioticInfo = freezed,Object? monitoring = freezed,Object? localStockNote = freezed,}) {
  return _then(_Drug(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,genericName: freezed == genericName ? _self.genericName : genericName // ignore: cast_nullable_to_non_nullable
as String?,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,brandNames: null == brandNames ? _self._brandNames : brandNames // ignore: cast_nullable_to_non_nullable
as List<String>,dosageForms: null == dosageForms ? _self._dosageForms : dosageForms // ignore: cast_nullable_to_non_nullable
as List<DosageForm>,facilityLevels: null == facilityLevels ? _self._facilityLevels : facilityLevels // ignore: cast_nullable_to_non_nullable
as List<FacilityLevel>,therapeuticClasses: freezed == therapeuticClasses ? _self._therapeuticClasses : therapeuticClasses // ignore: cast_nullable_to_non_nullable
as List<String>?,allergyClasses: freezed == allergyClasses ? _self._allergyClasses : allergyClasses // ignore: cast_nullable_to_non_nullable
as List<String>?,isHighAlert: null == isHighAlert ? _self.isHighAlert : isHighAlert // ignore: cast_nullable_to_non_nullable
as bool,isAntibiotic: null == isAntibiotic ? _self.isAntibiotic : isAntibiotic // ignore: cast_nullable_to_non_nullable
as bool,lasaNote: freezed == lasaNote ? _self.lasaNote : lasaNote // ignore: cast_nullable_to_non_nullable
as String?,lookAlikeSoundAlike: freezed == lookAlikeSoundAlike ? _self._lookAlikeSoundAlike : lookAlikeSoundAlike // ignore: cast_nullable_to_non_nullable
as List<String>?,interactions: freezed == interactions ? _self._interactions : interactions // ignore: cast_nullable_to_non_nullable
as List<DrugInteraction>?,antibioticInfo: freezed == antibioticInfo ? _self.antibioticInfo : antibioticInfo // ignore: cast_nullable_to_non_nullable
as AntibioticStewardshipInfo?,monitoring: freezed == monitoring ? _self._monitoring : monitoring // ignore: cast_nullable_to_non_nullable
as List<String>?,localStockNote: freezed == localStockNote ? _self.localStockNote : localStockNote // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of Drug
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AntibioticStewardshipInfoCopyWith<$Res>? get antibioticInfo {
    if (_self.antibioticInfo == null) {
    return null;
  }

  return $AntibioticStewardshipInfoCopyWith<$Res>(_self.antibioticInfo!, (value) {
    return _then(_self.copyWith(antibioticInfo: value));
  });
}
}


/// @nodoc
mixin _$DosageForm {

 String get form; List<String> get strengths; List<AdministrationRoute> get routes; List<String> get indications; DosingInfo get adultDosing; DosingInfo get pediatricDosing; RenalDosing get renalDosing; HepaticDosing? get hepaticDosing; PregnancyInfo get pregnancyInfo; List<String> get contraindications; List<String> get adverseEffects; List<String> get clinicalPearls; String? get frequency; String? get duration; String? get dilutionReconstitution; String? get infusionRate; List<String>? get monitoringRequirements; bool get isHighAlert;
/// Create a copy of DosageForm
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DosageFormCopyWith<DosageForm> get copyWith => _$DosageFormCopyWithImpl<DosageForm>(this as DosageForm, _$identity);

  /// Serializes this DosageForm to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DosageForm;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DosageForm&&(identical(other.form, _this.form) || other.form == _this.form)&&const DeepCollectionEquality().equals(other.strengths, _this.strengths)&&const DeepCollectionEquality().equals(other.routes, _this.routes)&&const DeepCollectionEquality().equals(other.indications, _this.indications)&&(identical(other.adultDosing, _this.adultDosing) || other.adultDosing == _this.adultDosing)&&(identical(other.pediatricDosing, _this.pediatricDosing) || other.pediatricDosing == _this.pediatricDosing)&&(identical(other.renalDosing, _this.renalDosing) || other.renalDosing == _this.renalDosing)&&(identical(other.hepaticDosing, _this.hepaticDosing) || other.hepaticDosing == _this.hepaticDosing)&&(identical(other.pregnancyInfo, _this.pregnancyInfo) || other.pregnancyInfo == _this.pregnancyInfo)&&const DeepCollectionEquality().equals(other.contraindications, _this.contraindications)&&const DeepCollectionEquality().equals(other.adverseEffects, _this.adverseEffects)&&const DeepCollectionEquality().equals(other.clinicalPearls, _this.clinicalPearls)&&(identical(other.frequency, _this.frequency) || other.frequency == _this.frequency)&&(identical(other.duration, _this.duration) || other.duration == _this.duration)&&(identical(other.dilutionReconstitution, _this.dilutionReconstitution) || other.dilutionReconstitution == _this.dilutionReconstitution)&&(identical(other.infusionRate, _this.infusionRate) || other.infusionRate == _this.infusionRate)&&const DeepCollectionEquality().equals(other.monitoringRequirements, _this.monitoringRequirements)&&(identical(other.isHighAlert, _this.isHighAlert) || other.isHighAlert == _this.isHighAlert));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DosageForm;
  return Object.hash(runtimeType,_this.form,const DeepCollectionEquality().hash(_this.strengths),const DeepCollectionEquality().hash(_this.routes),const DeepCollectionEquality().hash(_this.indications),_this.adultDosing,_this.pediatricDosing,_this.renalDosing,_this.hepaticDosing,_this.pregnancyInfo,const DeepCollectionEquality().hash(_this.contraindications),const DeepCollectionEquality().hash(_this.adverseEffects),const DeepCollectionEquality().hash(_this.clinicalPearls),_this.frequency,_this.duration,_this.dilutionReconstitution,_this.infusionRate,const DeepCollectionEquality().hash(_this.monitoringRequirements),_this.isHighAlert);
}

@override
String toString() {
  final _this = this as DosageForm;
  return 'DosageForm(form: ${_this.form}, strengths: ${_this.strengths}, routes: ${_this.routes}, indications: ${_this.indications}, adultDosing: ${_this.adultDosing}, pediatricDosing: ${_this.pediatricDosing}, renalDosing: ${_this.renalDosing}, hepaticDosing: ${_this.hepaticDosing}, pregnancyInfo: ${_this.pregnancyInfo}, contraindications: ${_this.contraindications}, adverseEffects: ${_this.adverseEffects}, clinicalPearls: ${_this.clinicalPearls}, frequency: ${_this.frequency}, duration: ${_this.duration}, dilutionReconstitution: ${_this.dilutionReconstitution}, infusionRate: ${_this.infusionRate}, monitoringRequirements: ${_this.monitoringRequirements}, isHighAlert: ${_this.isHighAlert})';
}


}

/// @nodoc
abstract mixin class $DosageFormCopyWith<$Res>  {
  factory $DosageFormCopyWith(DosageForm value, $Res Function(DosageForm) _then) = _$DosageFormCopyWithImpl;
@useResult
$Res call({
 String form, List<String> strengths, List<AdministrationRoute> routes, List<String> indications, DosingInfo adultDosing, DosingInfo pediatricDosing, RenalDosing renalDosing, HepaticDosing? hepaticDosing, PregnancyInfo pregnancyInfo, List<String> contraindications, List<String> adverseEffects, List<String> clinicalPearls, String? frequency, String? duration, String? dilutionReconstitution, String? infusionRate, List<String>? monitoringRequirements, bool isHighAlert
});


$DosingInfoCopyWith<$Res> get adultDosing;$DosingInfoCopyWith<$Res> get pediatricDosing;$RenalDosingCopyWith<$Res> get renalDosing;$HepaticDosingCopyWith<$Res>? get hepaticDosing;$PregnancyInfoCopyWith<$Res> get pregnancyInfo;

}
/// @nodoc
class _$DosageFormCopyWithImpl<$Res>
    implements $DosageFormCopyWith<$Res> {
  _$DosageFormCopyWithImpl(this._self, this._then);

  final DosageForm _self;
  final $Res Function(DosageForm) _then;

/// Create a copy of DosageForm
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? form = null,Object? strengths = null,Object? routes = null,Object? indications = null,Object? adultDosing = null,Object? pediatricDosing = null,Object? renalDosing = null,Object? hepaticDosing = freezed,Object? pregnancyInfo = null,Object? contraindications = null,Object? adverseEffects = null,Object? clinicalPearls = null,Object? frequency = freezed,Object? duration = freezed,Object? dilutionReconstitution = freezed,Object? infusionRate = freezed,Object? monitoringRequirements = freezed,Object? isHighAlert = null,}) {
  return _then(DosageForm(
form: null == form ? _self.form : form // ignore: cast_nullable_to_non_nullable
as String,strengths: null == strengths ? _self.strengths : strengths // ignore: cast_nullable_to_non_nullable
as List<String>,routes: null == routes ? _self.routes : routes // ignore: cast_nullable_to_non_nullable
as List<AdministrationRoute>,indications: null == indications ? _self.indications : indications // ignore: cast_nullable_to_non_nullable
as List<String>,adultDosing: null == adultDosing ? _self.adultDosing : adultDosing // ignore: cast_nullable_to_non_nullable
as DosingInfo,pediatricDosing: null == pediatricDosing ? _self.pediatricDosing : pediatricDosing // ignore: cast_nullable_to_non_nullable
as DosingInfo,renalDosing: null == renalDosing ? _self.renalDosing : renalDosing // ignore: cast_nullable_to_non_nullable
as RenalDosing,hepaticDosing: freezed == hepaticDosing ? _self.hepaticDosing : hepaticDosing // ignore: cast_nullable_to_non_nullable
as HepaticDosing?,pregnancyInfo: null == pregnancyInfo ? _self.pregnancyInfo : pregnancyInfo // ignore: cast_nullable_to_non_nullable
as PregnancyInfo,contraindications: null == contraindications ? _self.contraindications : contraindications // ignore: cast_nullable_to_non_nullable
as List<String>,adverseEffects: null == adverseEffects ? _self.adverseEffects : adverseEffects // ignore: cast_nullable_to_non_nullable
as List<String>,clinicalPearls: null == clinicalPearls ? _self.clinicalPearls : clinicalPearls // ignore: cast_nullable_to_non_nullable
as List<String>,frequency: freezed == frequency ? _self.frequency : frequency // ignore: cast_nullable_to_non_nullable
as String?,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as String?,dilutionReconstitution: freezed == dilutionReconstitution ? _self.dilutionReconstitution : dilutionReconstitution // ignore: cast_nullable_to_non_nullable
as String?,infusionRate: freezed == infusionRate ? _self.infusionRate : infusionRate // ignore: cast_nullable_to_non_nullable
as String?,monitoringRequirements: freezed == monitoringRequirements ? _self.monitoringRequirements : monitoringRequirements // ignore: cast_nullable_to_non_nullable
as List<String>?,isHighAlert: null == isHighAlert ? _self.isHighAlert : isHighAlert // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of DosageForm
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DosingInfoCopyWith<$Res> get adultDosing {
  
  return $DosingInfoCopyWith<$Res>(_self.adultDosing, (value) {
    return _then(_self.copyWith(adultDosing: value));
  });
}/// Create a copy of DosageForm
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DosingInfoCopyWith<$Res> get pediatricDosing {
  
  return $DosingInfoCopyWith<$Res>(_self.pediatricDosing, (value) {
    return _then(_self.copyWith(pediatricDosing: value));
  });
}/// Create a copy of DosageForm
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RenalDosingCopyWith<$Res> get renalDosing {
  
  return $RenalDosingCopyWith<$Res>(_self.renalDosing, (value) {
    return _then(_self.copyWith(renalDosing: value));
  });
}/// Create a copy of DosageForm
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HepaticDosingCopyWith<$Res>? get hepaticDosing {
    if (_self.hepaticDosing == null) {
    return null;
  }

  return $HepaticDosingCopyWith<$Res>(_self.hepaticDosing!, (value) {
    return _then(_self.copyWith(hepaticDosing: value));
  });
}/// Create a copy of DosageForm
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PregnancyInfoCopyWith<$Res> get pregnancyInfo {
  
  return $PregnancyInfoCopyWith<$Res>(_self.pregnancyInfo, (value) {
    return _then(_self.copyWith(pregnancyInfo: value));
  });
}
}


/// Adds pattern-matching-related methods to [DosageForm].
extension DosageFormPatterns on DosageForm {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DosageForm value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DosageForm() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DosageForm value)  $default,){
final _that = this;
switch (_that) {
case _DosageForm():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DosageForm value)?  $default,){
final _that = this;
switch (_that) {
case _DosageForm() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String form,  List<String> strengths,  List<AdministrationRoute> routes,  List<String> indications,  DosingInfo adultDosing,  DosingInfo pediatricDosing,  RenalDosing renalDosing,  HepaticDosing? hepaticDosing,  PregnancyInfo pregnancyInfo,  List<String> contraindications,  List<String> adverseEffects,  List<String> clinicalPearls,  String? frequency,  String? duration,  String? dilutionReconstitution,  String? infusionRate,  List<String>? monitoringRequirements,  bool isHighAlert)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DosageForm() when $default != null:
return $default(_that.form,_that.strengths,_that.routes,_that.indications,_that.adultDosing,_that.pediatricDosing,_that.renalDosing,_that.hepaticDosing,_that.pregnancyInfo,_that.contraindications,_that.adverseEffects,_that.clinicalPearls,_that.frequency,_that.duration,_that.dilutionReconstitution,_that.infusionRate,_that.monitoringRequirements,_that.isHighAlert);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String form,  List<String> strengths,  List<AdministrationRoute> routes,  List<String> indications,  DosingInfo adultDosing,  DosingInfo pediatricDosing,  RenalDosing renalDosing,  HepaticDosing? hepaticDosing,  PregnancyInfo pregnancyInfo,  List<String> contraindications,  List<String> adverseEffects,  List<String> clinicalPearls,  String? frequency,  String? duration,  String? dilutionReconstitution,  String? infusionRate,  List<String>? monitoringRequirements,  bool isHighAlert)  $default,) {final _that = this;
switch (_that) {
case _DosageForm():
return $default(_that.form,_that.strengths,_that.routes,_that.indications,_that.adultDosing,_that.pediatricDosing,_that.renalDosing,_that.hepaticDosing,_that.pregnancyInfo,_that.contraindications,_that.adverseEffects,_that.clinicalPearls,_that.frequency,_that.duration,_that.dilutionReconstitution,_that.infusionRate,_that.monitoringRequirements,_that.isHighAlert);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String form,  List<String> strengths,  List<AdministrationRoute> routes,  List<String> indications,  DosingInfo adultDosing,  DosingInfo pediatricDosing,  RenalDosing renalDosing,  HepaticDosing? hepaticDosing,  PregnancyInfo pregnancyInfo,  List<String> contraindications,  List<String> adverseEffects,  List<String> clinicalPearls,  String? frequency,  String? duration,  String? dilutionReconstitution,  String? infusionRate,  List<String>? monitoringRequirements,  bool isHighAlert)?  $default,) {final _that = this;
switch (_that) {
case _DosageForm() when $default != null:
return $default(_that.form,_that.strengths,_that.routes,_that.indications,_that.adultDosing,_that.pediatricDosing,_that.renalDosing,_that.hepaticDosing,_that.pregnancyInfo,_that.contraindications,_that.adverseEffects,_that.clinicalPearls,_that.frequency,_that.duration,_that.dilutionReconstitution,_that.infusionRate,_that.monitoringRequirements,_that.isHighAlert);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DosageForm implements DosageForm {
  const _DosageForm({required this.form, required  List<String> strengths,  List<AdministrationRoute> routes = const [AdministrationRoute.oral], required  List<String> indications, required this.adultDosing, required this.pediatricDosing, required this.renalDosing, this.hepaticDosing, required this.pregnancyInfo, required  List<String> contraindications, required  List<String> adverseEffects, required  List<String> clinicalPearls, this.frequency, this.duration, this.dilutionReconstitution, this.infusionRate,  List<String>? monitoringRequirements, this.isHighAlert = false}): _strengths = strengths,_routes = routes,_indications = indications,_contraindications = contraindications,_adverseEffects = adverseEffects,_clinicalPearls = clinicalPearls,_monitoringRequirements = monitoringRequirements;
  factory _DosageForm.fromJson(Map<String, dynamic> json) => _$DosageFormFromJson(json);

@override final  String form;
 final  List<String> _strengths;
@override List<String> get strengths {
  if (_strengths is EqualUnmodifiableListView) return _strengths;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_strengths);
}

 final  List<AdministrationRoute> _routes;
@override@JsonKey() List<AdministrationRoute> get routes {
  if (_routes is EqualUnmodifiableListView) return _routes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_routes);
}

 final  List<String> _indications;
@override List<String> get indications {
  if (_indications is EqualUnmodifiableListView) return _indications;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_indications);
}

@override final  DosingInfo adultDosing;
@override final  DosingInfo pediatricDosing;
@override final  RenalDosing renalDosing;
@override final  HepaticDosing? hepaticDosing;
@override final  PregnancyInfo pregnancyInfo;
 final  List<String> _contraindications;
@override List<String> get contraindications {
  if (_contraindications is EqualUnmodifiableListView) return _contraindications;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_contraindications);
}

 final  List<String> _adverseEffects;
@override List<String> get adverseEffects {
  if (_adverseEffects is EqualUnmodifiableListView) return _adverseEffects;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_adverseEffects);
}

 final  List<String> _clinicalPearls;
@override List<String> get clinicalPearls {
  if (_clinicalPearls is EqualUnmodifiableListView) return _clinicalPearls;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_clinicalPearls);
}

@override final  String? frequency;
@override final  String? duration;
@override final  String? dilutionReconstitution;
@override final  String? infusionRate;
 final  List<String>? _monitoringRequirements;
@override List<String>? get monitoringRequirements {
  final value = _monitoringRequirements;
  if (value == null) return null;
  if (_monitoringRequirements is EqualUnmodifiableListView) return _monitoringRequirements;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey() final  bool isHighAlert;

/// Create a copy of DosageForm
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DosageFormCopyWith<_DosageForm> get copyWith => __$DosageFormCopyWithImpl<_DosageForm>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DosageFormToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DosageForm&&(identical(other.form, form) || other.form == form)&&const DeepCollectionEquality().equals(other.strengths, _strengths)&&const DeepCollectionEquality().equals(other.routes, _routes)&&const DeepCollectionEquality().equals(other.indications, _indications)&&(identical(other.adultDosing, adultDosing) || other.adultDosing == adultDosing)&&(identical(other.pediatricDosing, pediatricDosing) || other.pediatricDosing == pediatricDosing)&&(identical(other.renalDosing, renalDosing) || other.renalDosing == renalDosing)&&(identical(other.hepaticDosing, hepaticDosing) || other.hepaticDosing == hepaticDosing)&&(identical(other.pregnancyInfo, pregnancyInfo) || other.pregnancyInfo == pregnancyInfo)&&const DeepCollectionEquality().equals(other.contraindications, _contraindications)&&const DeepCollectionEquality().equals(other.adverseEffects, _adverseEffects)&&const DeepCollectionEquality().equals(other.clinicalPearls, _clinicalPearls)&&(identical(other.frequency, frequency) || other.frequency == frequency)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.dilutionReconstitution, dilutionReconstitution) || other.dilutionReconstitution == dilutionReconstitution)&&(identical(other.infusionRate, infusionRate) || other.infusionRate == infusionRate)&&const DeepCollectionEquality().equals(other.monitoringRequirements, _monitoringRequirements)&&(identical(other.isHighAlert, isHighAlert) || other.isHighAlert == isHighAlert));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,form,const DeepCollectionEquality().hash(_strengths),const DeepCollectionEquality().hash(_routes),const DeepCollectionEquality().hash(_indications),adultDosing,pediatricDosing,renalDosing,hepaticDosing,pregnancyInfo,const DeepCollectionEquality().hash(_contraindications),const DeepCollectionEquality().hash(_adverseEffects),const DeepCollectionEquality().hash(_clinicalPearls),frequency,duration,dilutionReconstitution,infusionRate,const DeepCollectionEquality().hash(_monitoringRequirements),isHighAlert);
}

@override
String toString() {
    return 'DosageForm(form: $form, strengths: $strengths, routes: $routes, indications: $indications, adultDosing: $adultDosing, pediatricDosing: $pediatricDosing, renalDosing: $renalDosing, hepaticDosing: $hepaticDosing, pregnancyInfo: $pregnancyInfo, contraindications: $contraindications, adverseEffects: $adverseEffects, clinicalPearls: $clinicalPearls, frequency: $frequency, duration: $duration, dilutionReconstitution: $dilutionReconstitution, infusionRate: $infusionRate, monitoringRequirements: $monitoringRequirements, isHighAlert: $isHighAlert)';
}


}

/// @nodoc
abstract mixin class _$DosageFormCopyWith<$Res> implements $DosageFormCopyWith<$Res> {
  factory _$DosageFormCopyWith(_DosageForm value, $Res Function(_DosageForm) _then) = __$DosageFormCopyWithImpl;
@override @useResult
$Res call({
 String form, List<String> strengths, List<AdministrationRoute> routes, List<String> indications, DosingInfo adultDosing, DosingInfo pediatricDosing, RenalDosing renalDosing, HepaticDosing? hepaticDosing, PregnancyInfo pregnancyInfo, List<String> contraindications, List<String> adverseEffects, List<String> clinicalPearls, String? frequency, String? duration, String? dilutionReconstitution, String? infusionRate, List<String>? monitoringRequirements, bool isHighAlert
});


@override $DosingInfoCopyWith<$Res> get adultDosing;@override $DosingInfoCopyWith<$Res> get pediatricDosing;@override $RenalDosingCopyWith<$Res> get renalDosing;@override $HepaticDosingCopyWith<$Res>? get hepaticDosing;@override $PregnancyInfoCopyWith<$Res> get pregnancyInfo;

}
/// @nodoc
class __$DosageFormCopyWithImpl<$Res>
    implements _$DosageFormCopyWith<$Res> {
  __$DosageFormCopyWithImpl(this._self, this._then);

  final _DosageForm _self;
  final $Res Function(_DosageForm) _then;

/// Create a copy of DosageForm
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? form = null,Object? strengths = null,Object? routes = null,Object? indications = null,Object? adultDosing = null,Object? pediatricDosing = null,Object? renalDosing = null,Object? hepaticDosing = freezed,Object? pregnancyInfo = null,Object? contraindications = null,Object? adverseEffects = null,Object? clinicalPearls = null,Object? frequency = freezed,Object? duration = freezed,Object? dilutionReconstitution = freezed,Object? infusionRate = freezed,Object? monitoringRequirements = freezed,Object? isHighAlert = null,}) {
  return _then(_DosageForm(
form: null == form ? _self.form : form // ignore: cast_nullable_to_non_nullable
as String,strengths: null == strengths ? _self._strengths : strengths // ignore: cast_nullable_to_non_nullable
as List<String>,routes: null == routes ? _self._routes : routes // ignore: cast_nullable_to_non_nullable
as List<AdministrationRoute>,indications: null == indications ? _self._indications : indications // ignore: cast_nullable_to_non_nullable
as List<String>,adultDosing: null == adultDosing ? _self.adultDosing : adultDosing // ignore: cast_nullable_to_non_nullable
as DosingInfo,pediatricDosing: null == pediatricDosing ? _self.pediatricDosing : pediatricDosing // ignore: cast_nullable_to_non_nullable
as DosingInfo,renalDosing: null == renalDosing ? _self.renalDosing : renalDosing // ignore: cast_nullable_to_non_nullable
as RenalDosing,hepaticDosing: freezed == hepaticDosing ? _self.hepaticDosing : hepaticDosing // ignore: cast_nullable_to_non_nullable
as HepaticDosing?,pregnancyInfo: null == pregnancyInfo ? _self.pregnancyInfo : pregnancyInfo // ignore: cast_nullable_to_non_nullable
as PregnancyInfo,contraindications: null == contraindications ? _self._contraindications : contraindications // ignore: cast_nullable_to_non_nullable
as List<String>,adverseEffects: null == adverseEffects ? _self._adverseEffects : adverseEffects // ignore: cast_nullable_to_non_nullable
as List<String>,clinicalPearls: null == clinicalPearls ? _self._clinicalPearls : clinicalPearls // ignore: cast_nullable_to_non_nullable
as List<String>,frequency: freezed == frequency ? _self.frequency : frequency // ignore: cast_nullable_to_non_nullable
as String?,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as String?,dilutionReconstitution: freezed == dilutionReconstitution ? _self.dilutionReconstitution : dilutionReconstitution // ignore: cast_nullable_to_non_nullable
as String?,infusionRate: freezed == infusionRate ? _self.infusionRate : infusionRate // ignore: cast_nullable_to_non_nullable
as String?,monitoringRequirements: freezed == monitoringRequirements ? _self._monitoringRequirements : monitoringRequirements // ignore: cast_nullable_to_non_nullable
as List<String>?,isHighAlert: null == isHighAlert ? _self.isHighAlert : isHighAlert // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of DosageForm
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DosingInfoCopyWith<$Res> get adultDosing {
  
  return $DosingInfoCopyWith<$Res>(_self.adultDosing, (value) {
    return _then(_self.copyWith(adultDosing: value));
  });
}/// Create a copy of DosageForm
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DosingInfoCopyWith<$Res> get pediatricDosing {
  
  return $DosingInfoCopyWith<$Res>(_self.pediatricDosing, (value) {
    return _then(_self.copyWith(pediatricDosing: value));
  });
}/// Create a copy of DosageForm
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RenalDosingCopyWith<$Res> get renalDosing {
  
  return $RenalDosingCopyWith<$Res>(_self.renalDosing, (value) {
    return _then(_self.copyWith(renalDosing: value));
  });
}/// Create a copy of DosageForm
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HepaticDosingCopyWith<$Res>? get hepaticDosing {
    if (_self.hepaticDosing == null) {
    return null;
  }

  return $HepaticDosingCopyWith<$Res>(_self.hepaticDosing!, (value) {
    return _then(_self.copyWith(hepaticDosing: value));
  });
}/// Create a copy of DosageForm
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PregnancyInfoCopyWith<$Res> get pregnancyInfo {
  
  return $PregnancyInfoCopyWith<$Res>(_self.pregnancyInfo, (value) {
    return _then(_self.copyWith(pregnancyInfo: value));
  });
}
}


/// @nodoc
mixin _$DosingInfo {

 String get dose; String? get dosePerKg; String? get dosePerBsa; String? get maxDose; String? get frequency; String? get duration; String? get dilution; String? get infusionRate; bool get useWeightBased; bool get useBsaBased; String? get monitoring;
/// Create a copy of DosingInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DosingInfoCopyWith<DosingInfo> get copyWith => _$DosingInfoCopyWithImpl<DosingInfo>(this as DosingInfo, _$identity);

  /// Serializes this DosingInfo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DosingInfo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DosingInfo&&(identical(other.dose, _this.dose) || other.dose == _this.dose)&&(identical(other.dosePerKg, _this.dosePerKg) || other.dosePerKg == _this.dosePerKg)&&(identical(other.dosePerBsa, _this.dosePerBsa) || other.dosePerBsa == _this.dosePerBsa)&&(identical(other.maxDose, _this.maxDose) || other.maxDose == _this.maxDose)&&(identical(other.frequency, _this.frequency) || other.frequency == _this.frequency)&&(identical(other.duration, _this.duration) || other.duration == _this.duration)&&(identical(other.dilution, _this.dilution) || other.dilution == _this.dilution)&&(identical(other.infusionRate, _this.infusionRate) || other.infusionRate == _this.infusionRate)&&(identical(other.useWeightBased, _this.useWeightBased) || other.useWeightBased == _this.useWeightBased)&&(identical(other.useBsaBased, _this.useBsaBased) || other.useBsaBased == _this.useBsaBased)&&(identical(other.monitoring, _this.monitoring) || other.monitoring == _this.monitoring));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DosingInfo;
  return Object.hash(runtimeType,_this.dose,_this.dosePerKg,_this.dosePerBsa,_this.maxDose,_this.frequency,_this.duration,_this.dilution,_this.infusionRate,_this.useWeightBased,_this.useBsaBased,_this.monitoring);
}

@override
String toString() {
  final _this = this as DosingInfo;
  return 'DosingInfo(dose: ${_this.dose}, dosePerKg: ${_this.dosePerKg}, dosePerBsa: ${_this.dosePerBsa}, maxDose: ${_this.maxDose}, frequency: ${_this.frequency}, duration: ${_this.duration}, dilution: ${_this.dilution}, infusionRate: ${_this.infusionRate}, useWeightBased: ${_this.useWeightBased}, useBsaBased: ${_this.useBsaBased}, monitoring: ${_this.monitoring})';
}


}

/// @nodoc
abstract mixin class $DosingInfoCopyWith<$Res>  {
  factory $DosingInfoCopyWith(DosingInfo value, $Res Function(DosingInfo) _then) = _$DosingInfoCopyWithImpl;
@useResult
$Res call({
 String dose, String? dosePerKg, String? dosePerBsa, String? maxDose, String? frequency, String? duration, String? dilution, String? infusionRate, bool useWeightBased, bool useBsaBased, String? monitoring
});




}
/// @nodoc
class _$DosingInfoCopyWithImpl<$Res>
    implements $DosingInfoCopyWith<$Res> {
  _$DosingInfoCopyWithImpl(this._self, this._then);

  final DosingInfo _self;
  final $Res Function(DosingInfo) _then;

/// Create a copy of DosingInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? dose = null,Object? dosePerKg = freezed,Object? dosePerBsa = freezed,Object? maxDose = freezed,Object? frequency = freezed,Object? duration = freezed,Object? dilution = freezed,Object? infusionRate = freezed,Object? useWeightBased = null,Object? useBsaBased = null,Object? monitoring = freezed,}) {
  return _then(DosingInfo(
dose: null == dose ? _self.dose : dose // ignore: cast_nullable_to_non_nullable
as String,dosePerKg: freezed == dosePerKg ? _self.dosePerKg : dosePerKg // ignore: cast_nullable_to_non_nullable
as String?,dosePerBsa: freezed == dosePerBsa ? _self.dosePerBsa : dosePerBsa // ignore: cast_nullable_to_non_nullable
as String?,maxDose: freezed == maxDose ? _self.maxDose : maxDose // ignore: cast_nullable_to_non_nullable
as String?,frequency: freezed == frequency ? _self.frequency : frequency // ignore: cast_nullable_to_non_nullable
as String?,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as String?,dilution: freezed == dilution ? _self.dilution : dilution // ignore: cast_nullable_to_non_nullable
as String?,infusionRate: freezed == infusionRate ? _self.infusionRate : infusionRate // ignore: cast_nullable_to_non_nullable
as String?,useWeightBased: null == useWeightBased ? _self.useWeightBased : useWeightBased // ignore: cast_nullable_to_non_nullable
as bool,useBsaBased: null == useBsaBased ? _self.useBsaBased : useBsaBased // ignore: cast_nullable_to_non_nullable
as bool,monitoring: freezed == monitoring ? _self.monitoring : monitoring // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DosingInfo].
extension DosingInfoPatterns on DosingInfo {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DosingInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DosingInfo() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DosingInfo value)  $default,){
final _that = this;
switch (_that) {
case _DosingInfo():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DosingInfo value)?  $default,){
final _that = this;
switch (_that) {
case _DosingInfo() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String dose,  String? dosePerKg,  String? dosePerBsa,  String? maxDose,  String? frequency,  String? duration,  String? dilution,  String? infusionRate,  bool useWeightBased,  bool useBsaBased,  String? monitoring)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DosingInfo() when $default != null:
return $default(_that.dose,_that.dosePerKg,_that.dosePerBsa,_that.maxDose,_that.frequency,_that.duration,_that.dilution,_that.infusionRate,_that.useWeightBased,_that.useBsaBased,_that.monitoring);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String dose,  String? dosePerKg,  String? dosePerBsa,  String? maxDose,  String? frequency,  String? duration,  String? dilution,  String? infusionRate,  bool useWeightBased,  bool useBsaBased,  String? monitoring)  $default,) {final _that = this;
switch (_that) {
case _DosingInfo():
return $default(_that.dose,_that.dosePerKg,_that.dosePerBsa,_that.maxDose,_that.frequency,_that.duration,_that.dilution,_that.infusionRate,_that.useWeightBased,_that.useBsaBased,_that.monitoring);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String dose,  String? dosePerKg,  String? dosePerBsa,  String? maxDose,  String? frequency,  String? duration,  String? dilution,  String? infusionRate,  bool useWeightBased,  bool useBsaBased,  String? monitoring)?  $default,) {final _that = this;
switch (_that) {
case _DosingInfo() when $default != null:
return $default(_that.dose,_that.dosePerKg,_that.dosePerBsa,_that.maxDose,_that.frequency,_that.duration,_that.dilution,_that.infusionRate,_that.useWeightBased,_that.useBsaBased,_that.monitoring);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DosingInfo implements DosingInfo {
  const _DosingInfo({required this.dose, this.dosePerKg, this.dosePerBsa, this.maxDose, this.frequency, this.duration, this.dilution, this.infusionRate, this.useWeightBased = false, this.useBsaBased = false, this.monitoring});
  factory _DosingInfo.fromJson(Map<String, dynamic> json) => _$DosingInfoFromJson(json);

@override final  String dose;
@override final  String? dosePerKg;
@override final  String? dosePerBsa;
@override final  String? maxDose;
@override final  String? frequency;
@override final  String? duration;
@override final  String? dilution;
@override final  String? infusionRate;
@override@JsonKey() final  bool useWeightBased;
@override@JsonKey() final  bool useBsaBased;
@override final  String? monitoring;

/// Create a copy of DosingInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DosingInfoCopyWith<_DosingInfo> get copyWith => __$DosingInfoCopyWithImpl<_DosingInfo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DosingInfoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DosingInfo&&(identical(other.dose, dose) || other.dose == dose)&&(identical(other.dosePerKg, dosePerKg) || other.dosePerKg == dosePerKg)&&(identical(other.dosePerBsa, dosePerBsa) || other.dosePerBsa == dosePerBsa)&&(identical(other.maxDose, maxDose) || other.maxDose == maxDose)&&(identical(other.frequency, frequency) || other.frequency == frequency)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.dilution, dilution) || other.dilution == dilution)&&(identical(other.infusionRate, infusionRate) || other.infusionRate == infusionRate)&&(identical(other.useWeightBased, useWeightBased) || other.useWeightBased == useWeightBased)&&(identical(other.useBsaBased, useBsaBased) || other.useBsaBased == useBsaBased)&&(identical(other.monitoring, monitoring) || other.monitoring == monitoring));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,dose,dosePerKg,dosePerBsa,maxDose,frequency,duration,dilution,infusionRate,useWeightBased,useBsaBased,monitoring);
}

@override
String toString() {
    return 'DosingInfo(dose: $dose, dosePerKg: $dosePerKg, dosePerBsa: $dosePerBsa, maxDose: $maxDose, frequency: $frequency, duration: $duration, dilution: $dilution, infusionRate: $infusionRate, useWeightBased: $useWeightBased, useBsaBased: $useBsaBased, monitoring: $monitoring)';
}


}

/// @nodoc
abstract mixin class _$DosingInfoCopyWith<$Res> implements $DosingInfoCopyWith<$Res> {
  factory _$DosingInfoCopyWith(_DosingInfo value, $Res Function(_DosingInfo) _then) = __$DosingInfoCopyWithImpl;
@override @useResult
$Res call({
 String dose, String? dosePerKg, String? dosePerBsa, String? maxDose, String? frequency, String? duration, String? dilution, String? infusionRate, bool useWeightBased, bool useBsaBased, String? monitoring
});




}
/// @nodoc
class __$DosingInfoCopyWithImpl<$Res>
    implements _$DosingInfoCopyWith<$Res> {
  __$DosingInfoCopyWithImpl(this._self, this._then);

  final _DosingInfo _self;
  final $Res Function(_DosingInfo) _then;

/// Create a copy of DosingInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? dose = null,Object? dosePerKg = freezed,Object? dosePerBsa = freezed,Object? maxDose = freezed,Object? frequency = freezed,Object? duration = freezed,Object? dilution = freezed,Object? infusionRate = freezed,Object? useWeightBased = null,Object? useBsaBased = null,Object? monitoring = freezed,}) {
  return _then(_DosingInfo(
dose: null == dose ? _self.dose : dose // ignore: cast_nullable_to_non_nullable
as String,dosePerKg: freezed == dosePerKg ? _self.dosePerKg : dosePerKg // ignore: cast_nullable_to_non_nullable
as String?,dosePerBsa: freezed == dosePerBsa ? _self.dosePerBsa : dosePerBsa // ignore: cast_nullable_to_non_nullable
as String?,maxDose: freezed == maxDose ? _self.maxDose : maxDose // ignore: cast_nullable_to_non_nullable
as String?,frequency: freezed == frequency ? _self.frequency : frequency // ignore: cast_nullable_to_non_nullable
as String?,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as String?,dilution: freezed == dilution ? _self.dilution : dilution // ignore: cast_nullable_to_non_nullable
as String?,infusionRate: freezed == infusionRate ? _self.infusionRate : infusionRate // ignore: cast_nullable_to_non_nullable
as String?,useWeightBased: null == useWeightBased ? _self.useWeightBased : useWeightBased // ignore: cast_nullable_to_non_nullable
as bool,useBsaBased: null == useBsaBased ? _self.useBsaBased : useBsaBased // ignore: cast_nullable_to_non_nullable
as bool,monitoring: freezed == monitoring ? _self.monitoring : monitoring // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$RenalDosing {

 String get crclOver50; String get crcl10to50; String get crclUnder10; String? get dialysisNotes;
/// Create a copy of RenalDosing
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RenalDosingCopyWith<RenalDosing> get copyWith => _$RenalDosingCopyWithImpl<RenalDosing>(this as RenalDosing, _$identity);

  /// Serializes this RenalDosing to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RenalDosing;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RenalDosing&&(identical(other.crclOver50, _this.crclOver50) || other.crclOver50 == _this.crclOver50)&&(identical(other.crcl10to50, _this.crcl10to50) || other.crcl10to50 == _this.crcl10to50)&&(identical(other.crclUnder10, _this.crclUnder10) || other.crclUnder10 == _this.crclUnder10)&&(identical(other.dialysisNotes, _this.dialysisNotes) || other.dialysisNotes == _this.dialysisNotes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RenalDosing;
  return Object.hash(runtimeType,_this.crclOver50,_this.crcl10to50,_this.crclUnder10,_this.dialysisNotes);
}

@override
String toString() {
  final _this = this as RenalDosing;
  return 'RenalDosing(crclOver50: ${_this.crclOver50}, crcl10to50: ${_this.crcl10to50}, crclUnder10: ${_this.crclUnder10}, dialysisNotes: ${_this.dialysisNotes})';
}


}

/// @nodoc
abstract mixin class $RenalDosingCopyWith<$Res>  {
  factory $RenalDosingCopyWith(RenalDosing value, $Res Function(RenalDosing) _then) = _$RenalDosingCopyWithImpl;
@useResult
$Res call({
 String crclOver50, String crcl10to50, String crclUnder10, String? dialysisNotes
});




}
/// @nodoc
class _$RenalDosingCopyWithImpl<$Res>
    implements $RenalDosingCopyWith<$Res> {
  _$RenalDosingCopyWithImpl(this._self, this._then);

  final RenalDosing _self;
  final $Res Function(RenalDosing) _then;

/// Create a copy of RenalDosing
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? crclOver50 = null,Object? crcl10to50 = null,Object? crclUnder10 = null,Object? dialysisNotes = freezed,}) {
  return _then(RenalDosing(
crclOver50: null == crclOver50 ? _self.crclOver50 : crclOver50 // ignore: cast_nullable_to_non_nullable
as String,crcl10to50: null == crcl10to50 ? _self.crcl10to50 : crcl10to50 // ignore: cast_nullable_to_non_nullable
as String,crclUnder10: null == crclUnder10 ? _self.crclUnder10 : crclUnder10 // ignore: cast_nullable_to_non_nullable
as String,dialysisNotes: freezed == dialysisNotes ? _self.dialysisNotes : dialysisNotes // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [RenalDosing].
extension RenalDosingPatterns on RenalDosing {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RenalDosing value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RenalDosing() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RenalDosing value)  $default,){
final _that = this;
switch (_that) {
case _RenalDosing():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RenalDosing value)?  $default,){
final _that = this;
switch (_that) {
case _RenalDosing() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String crclOver50,  String crcl10to50,  String crclUnder10,  String? dialysisNotes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RenalDosing() when $default != null:
return $default(_that.crclOver50,_that.crcl10to50,_that.crclUnder10,_that.dialysisNotes);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String crclOver50,  String crcl10to50,  String crclUnder10,  String? dialysisNotes)  $default,) {final _that = this;
switch (_that) {
case _RenalDosing():
return $default(_that.crclOver50,_that.crcl10to50,_that.crclUnder10,_that.dialysisNotes);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String crclOver50,  String crcl10to50,  String crclUnder10,  String? dialysisNotes)?  $default,) {final _that = this;
switch (_that) {
case _RenalDosing() when $default != null:
return $default(_that.crclOver50,_that.crcl10to50,_that.crclUnder10,_that.dialysisNotes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RenalDosing implements RenalDosing {
  const _RenalDosing({required this.crclOver50, required this.crcl10to50, required this.crclUnder10, this.dialysisNotes});
  factory _RenalDosing.fromJson(Map<String, dynamic> json) => _$RenalDosingFromJson(json);

@override final  String crclOver50;
@override final  String crcl10to50;
@override final  String crclUnder10;
@override final  String? dialysisNotes;

/// Create a copy of RenalDosing
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RenalDosingCopyWith<_RenalDosing> get copyWith => __$RenalDosingCopyWithImpl<_RenalDosing>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RenalDosingToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RenalDosing&&(identical(other.crclOver50, crclOver50) || other.crclOver50 == crclOver50)&&(identical(other.crcl10to50, crcl10to50) || other.crcl10to50 == crcl10to50)&&(identical(other.crclUnder10, crclUnder10) || other.crclUnder10 == crclUnder10)&&(identical(other.dialysisNotes, dialysisNotes) || other.dialysisNotes == dialysisNotes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,crclOver50,crcl10to50,crclUnder10,dialysisNotes);
}

@override
String toString() {
    return 'RenalDosing(crclOver50: $crclOver50, crcl10to50: $crcl10to50, crclUnder10: $crclUnder10, dialysisNotes: $dialysisNotes)';
}


}

/// @nodoc
abstract mixin class _$RenalDosingCopyWith<$Res> implements $RenalDosingCopyWith<$Res> {
  factory _$RenalDosingCopyWith(_RenalDosing value, $Res Function(_RenalDosing) _then) = __$RenalDosingCopyWithImpl;
@override @useResult
$Res call({
 String crclOver50, String crcl10to50, String crclUnder10, String? dialysisNotes
});




}
/// @nodoc
class __$RenalDosingCopyWithImpl<$Res>
    implements _$RenalDosingCopyWith<$Res> {
  __$RenalDosingCopyWithImpl(this._self, this._then);

  final _RenalDosing _self;
  final $Res Function(_RenalDosing) _then;

/// Create a copy of RenalDosing
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? crclOver50 = null,Object? crcl10to50 = null,Object? crclUnder10 = null,Object? dialysisNotes = freezed,}) {
  return _then(_RenalDosing(
crclOver50: null == crclOver50 ? _self.crclOver50 : crclOver50 // ignore: cast_nullable_to_non_nullable
as String,crcl10to50: null == crcl10to50 ? _self.crcl10to50 : crcl10to50 // ignore: cast_nullable_to_non_nullable
as String,crclUnder10: null == crclUnder10 ? _self.crclUnder10 : crclUnder10 // ignore: cast_nullable_to_non_nullable
as String,dialysisNotes: freezed == dialysisNotes ? _self.dialysisNotes : dialysisNotes // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$HepaticDosing {

 String? get mildImpairment; String? get moderateImpairment; String? get severeImpairment; String? get notes;
/// Create a copy of HepaticDosing
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HepaticDosingCopyWith<HepaticDosing> get copyWith => _$HepaticDosingCopyWithImpl<HepaticDosing>(this as HepaticDosing, _$identity);

  /// Serializes this HepaticDosing to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as HepaticDosing;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HepaticDosing&&(identical(other.mildImpairment, _this.mildImpairment) || other.mildImpairment == _this.mildImpairment)&&(identical(other.moderateImpairment, _this.moderateImpairment) || other.moderateImpairment == _this.moderateImpairment)&&(identical(other.severeImpairment, _this.severeImpairment) || other.severeImpairment == _this.severeImpairment)&&(identical(other.notes, _this.notes) || other.notes == _this.notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as HepaticDosing;
  return Object.hash(runtimeType,_this.mildImpairment,_this.moderateImpairment,_this.severeImpairment,_this.notes);
}

@override
String toString() {
  final _this = this as HepaticDosing;
  return 'HepaticDosing(mildImpairment: ${_this.mildImpairment}, moderateImpairment: ${_this.moderateImpairment}, severeImpairment: ${_this.severeImpairment}, notes: ${_this.notes})';
}


}

/// @nodoc
abstract mixin class $HepaticDosingCopyWith<$Res>  {
  factory $HepaticDosingCopyWith(HepaticDosing value, $Res Function(HepaticDosing) _then) = _$HepaticDosingCopyWithImpl;
@useResult
$Res call({
 String? mildImpairment, String? moderateImpairment, String? severeImpairment, String? notes
});




}
/// @nodoc
class _$HepaticDosingCopyWithImpl<$Res>
    implements $HepaticDosingCopyWith<$Res> {
  _$HepaticDosingCopyWithImpl(this._self, this._then);

  final HepaticDosing _self;
  final $Res Function(HepaticDosing) _then;

/// Create a copy of HepaticDosing
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mildImpairment = freezed,Object? moderateImpairment = freezed,Object? severeImpairment = freezed,Object? notes = freezed,}) {
  return _then(HepaticDosing(
mildImpairment: freezed == mildImpairment ? _self.mildImpairment : mildImpairment // ignore: cast_nullable_to_non_nullable
as String?,moderateImpairment: freezed == moderateImpairment ? _self.moderateImpairment : moderateImpairment // ignore: cast_nullable_to_non_nullable
as String?,severeImpairment: freezed == severeImpairment ? _self.severeImpairment : severeImpairment // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [HepaticDosing].
extension HepaticDosingPatterns on HepaticDosing {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HepaticDosing value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HepaticDosing() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HepaticDosing value)  $default,){
final _that = this;
switch (_that) {
case _HepaticDosing():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HepaticDosing value)?  $default,){
final _that = this;
switch (_that) {
case _HepaticDosing() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? mildImpairment,  String? moderateImpairment,  String? severeImpairment,  String? notes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HepaticDosing() when $default != null:
return $default(_that.mildImpairment,_that.moderateImpairment,_that.severeImpairment,_that.notes);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? mildImpairment,  String? moderateImpairment,  String? severeImpairment,  String? notes)  $default,) {final _that = this;
switch (_that) {
case _HepaticDosing():
return $default(_that.mildImpairment,_that.moderateImpairment,_that.severeImpairment,_that.notes);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? mildImpairment,  String? moderateImpairment,  String? severeImpairment,  String? notes)?  $default,) {final _that = this;
switch (_that) {
case _HepaticDosing() when $default != null:
return $default(_that.mildImpairment,_that.moderateImpairment,_that.severeImpairment,_that.notes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HepaticDosing implements HepaticDosing {
  const _HepaticDosing({this.mildImpairment, this.moderateImpairment, this.severeImpairment, this.notes});
  factory _HepaticDosing.fromJson(Map<String, dynamic> json) => _$HepaticDosingFromJson(json);

@override final  String? mildImpairment;
@override final  String? moderateImpairment;
@override final  String? severeImpairment;
@override final  String? notes;

/// Create a copy of HepaticDosing
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HepaticDosingCopyWith<_HepaticDosing> get copyWith => __$HepaticDosingCopyWithImpl<_HepaticDosing>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HepaticDosingToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HepaticDosing&&(identical(other.mildImpairment, mildImpairment) || other.mildImpairment == mildImpairment)&&(identical(other.moderateImpairment, moderateImpairment) || other.moderateImpairment == moderateImpairment)&&(identical(other.severeImpairment, severeImpairment) || other.severeImpairment == severeImpairment)&&(identical(other.notes, notes) || other.notes == notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,mildImpairment,moderateImpairment,severeImpairment,notes);
}

@override
String toString() {
    return 'HepaticDosing(mildImpairment: $mildImpairment, moderateImpairment: $moderateImpairment, severeImpairment: $severeImpairment, notes: $notes)';
}


}

/// @nodoc
abstract mixin class _$HepaticDosingCopyWith<$Res> implements $HepaticDosingCopyWith<$Res> {
  factory _$HepaticDosingCopyWith(_HepaticDosing value, $Res Function(_HepaticDosing) _then) = __$HepaticDosingCopyWithImpl;
@override @useResult
$Res call({
 String? mildImpairment, String? moderateImpairment, String? severeImpairment, String? notes
});




}
/// @nodoc
class __$HepaticDosingCopyWithImpl<$Res>
    implements _$HepaticDosingCopyWith<$Res> {
  __$HepaticDosingCopyWithImpl(this._self, this._then);

  final _HepaticDosing _self;
  final $Res Function(_HepaticDosing) _then;

/// Create a copy of HepaticDosing
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mildImpairment = freezed,Object? moderateImpairment = freezed,Object? severeImpairment = freezed,Object? notes = freezed,}) {
  return _then(_HepaticDosing(
mildImpairment: freezed == mildImpairment ? _self.mildImpairment : mildImpairment // ignore: cast_nullable_to_non_nullable
as String?,moderateImpairment: freezed == moderateImpairment ? _self.moderateImpairment : moderateImpairment // ignore: cast_nullable_to_non_nullable
as String?,severeImpairment: freezed == severeImpairment ? _self.severeImpairment : severeImpairment // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$PregnancyInfo {

 String get category; String get summary; String get lactation; String? get source;
/// Create a copy of PregnancyInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PregnancyInfoCopyWith<PregnancyInfo> get copyWith => _$PregnancyInfoCopyWithImpl<PregnancyInfo>(this as PregnancyInfo, _$identity);

  /// Serializes this PregnancyInfo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PregnancyInfo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PregnancyInfo&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&(identical(other.lactation, _this.lactation) || other.lactation == _this.lactation)&&(identical(other.source, _this.source) || other.source == _this.source));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PregnancyInfo;
  return Object.hash(runtimeType,_this.category,_this.summary,_this.lactation,_this.source);
}

@override
String toString() {
  final _this = this as PregnancyInfo;
  return 'PregnancyInfo(category: ${_this.category}, summary: ${_this.summary}, lactation: ${_this.lactation}, source: ${_this.source})';
}


}

/// @nodoc
abstract mixin class $PregnancyInfoCopyWith<$Res>  {
  factory $PregnancyInfoCopyWith(PregnancyInfo value, $Res Function(PregnancyInfo) _then) = _$PregnancyInfoCopyWithImpl;
@useResult
$Res call({
 String category, String summary, String lactation, String? source
});




}
/// @nodoc
class _$PregnancyInfoCopyWithImpl<$Res>
    implements $PregnancyInfoCopyWith<$Res> {
  _$PregnancyInfoCopyWithImpl(this._self, this._then);

  final PregnancyInfo _self;
  final $Res Function(PregnancyInfo) _then;

/// Create a copy of PregnancyInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? category = null,Object? summary = null,Object? lactation = null,Object? source = freezed,}) {
  return _then(PregnancyInfo(
category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,lactation: null == lactation ? _self.lactation : lactation // ignore: cast_nullable_to_non_nullable
as String,source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PregnancyInfo].
extension PregnancyInfoPatterns on PregnancyInfo {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PregnancyInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PregnancyInfo() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PregnancyInfo value)  $default,){
final _that = this;
switch (_that) {
case _PregnancyInfo():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PregnancyInfo value)?  $default,){
final _that = this;
switch (_that) {
case _PregnancyInfo() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String category,  String summary,  String lactation,  String? source)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PregnancyInfo() when $default != null:
return $default(_that.category,_that.summary,_that.lactation,_that.source);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String category,  String summary,  String lactation,  String? source)  $default,) {final _that = this;
switch (_that) {
case _PregnancyInfo():
return $default(_that.category,_that.summary,_that.lactation,_that.source);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String category,  String summary,  String lactation,  String? source)?  $default,) {final _that = this;
switch (_that) {
case _PregnancyInfo() when $default != null:
return $default(_that.category,_that.summary,_that.lactation,_that.source);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PregnancyInfo implements PregnancyInfo {
  const _PregnancyInfo({required this.category, required this.summary, required this.lactation, this.source});
  factory _PregnancyInfo.fromJson(Map<String, dynamic> json) => _$PregnancyInfoFromJson(json);

@override final  String category;
@override final  String summary;
@override final  String lactation;
@override final  String? source;

/// Create a copy of PregnancyInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PregnancyInfoCopyWith<_PregnancyInfo> get copyWith => __$PregnancyInfoCopyWithImpl<_PregnancyInfo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PregnancyInfoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PregnancyInfo&&(identical(other.category, category) || other.category == category)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.lactation, lactation) || other.lactation == lactation)&&(identical(other.source, source) || other.source == source));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,category,summary,lactation,source);
}

@override
String toString() {
    return 'PregnancyInfo(category: $category, summary: $summary, lactation: $lactation, source: $source)';
}


}

/// @nodoc
abstract mixin class _$PregnancyInfoCopyWith<$Res> implements $PregnancyInfoCopyWith<$Res> {
  factory _$PregnancyInfoCopyWith(_PregnancyInfo value, $Res Function(_PregnancyInfo) _then) = __$PregnancyInfoCopyWithImpl;
@override @useResult
$Res call({
 String category, String summary, String lactation, String? source
});




}
/// @nodoc
class __$PregnancyInfoCopyWithImpl<$Res>
    implements _$PregnancyInfoCopyWith<$Res> {
  __$PregnancyInfoCopyWithImpl(this._self, this._then);

  final _PregnancyInfo _self;
  final $Res Function(_PregnancyInfo) _then;

/// Create a copy of PregnancyInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? category = null,Object? summary = null,Object? lactation = null,Object? source = freezed,}) {
  return _then(_PregnancyInfo(
category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,lactation: null == lactation ? _self.lactation : lactation // ignore: cast_nullable_to_non_nullable
as String,source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$DrugInteraction {

 String get agent; String get effect; String? get severity; String? get management;
/// Create a copy of DrugInteraction
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DrugInteractionCopyWith<DrugInteraction> get copyWith => _$DrugInteractionCopyWithImpl<DrugInteraction>(this as DrugInteraction, _$identity);

  /// Serializes this DrugInteraction to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DrugInteraction;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DrugInteraction&&(identical(other.agent, _this.agent) || other.agent == _this.agent)&&(identical(other.effect, _this.effect) || other.effect == _this.effect)&&(identical(other.severity, _this.severity) || other.severity == _this.severity)&&(identical(other.management, _this.management) || other.management == _this.management));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DrugInteraction;
  return Object.hash(runtimeType,_this.agent,_this.effect,_this.severity,_this.management);
}

@override
String toString() {
  final _this = this as DrugInteraction;
  return 'DrugInteraction(agent: ${_this.agent}, effect: ${_this.effect}, severity: ${_this.severity}, management: ${_this.management})';
}


}

/// @nodoc
abstract mixin class $DrugInteractionCopyWith<$Res>  {
  factory $DrugInteractionCopyWith(DrugInteraction value, $Res Function(DrugInteraction) _then) = _$DrugInteractionCopyWithImpl;
@useResult
$Res call({
 String agent, String effect, String? severity, String? management
});




}
/// @nodoc
class _$DrugInteractionCopyWithImpl<$Res>
    implements $DrugInteractionCopyWith<$Res> {
  _$DrugInteractionCopyWithImpl(this._self, this._then);

  final DrugInteraction _self;
  final $Res Function(DrugInteraction) _then;

/// Create a copy of DrugInteraction
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? agent = null,Object? effect = null,Object? severity = freezed,Object? management = freezed,}) {
  return _then(DrugInteraction(
agent: null == agent ? _self.agent : agent // ignore: cast_nullable_to_non_nullable
as String,effect: null == effect ? _self.effect : effect // ignore: cast_nullable_to_non_nullable
as String,severity: freezed == severity ? _self.severity : severity // ignore: cast_nullable_to_non_nullable
as String?,management: freezed == management ? _self.management : management // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DrugInteraction].
extension DrugInteractionPatterns on DrugInteraction {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DrugInteraction value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DrugInteraction() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DrugInteraction value)  $default,){
final _that = this;
switch (_that) {
case _DrugInteraction():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DrugInteraction value)?  $default,){
final _that = this;
switch (_that) {
case _DrugInteraction() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String agent,  String effect,  String? severity,  String? management)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DrugInteraction() when $default != null:
return $default(_that.agent,_that.effect,_that.severity,_that.management);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String agent,  String effect,  String? severity,  String? management)  $default,) {final _that = this;
switch (_that) {
case _DrugInteraction():
return $default(_that.agent,_that.effect,_that.severity,_that.management);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String agent,  String effect,  String? severity,  String? management)?  $default,) {final _that = this;
switch (_that) {
case _DrugInteraction() when $default != null:
return $default(_that.agent,_that.effect,_that.severity,_that.management);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DrugInteraction implements DrugInteraction {
  const _DrugInteraction({required this.agent, required this.effect, this.severity, this.management});
  factory _DrugInteraction.fromJson(Map<String, dynamic> json) => _$DrugInteractionFromJson(json);

@override final  String agent;
@override final  String effect;
@override final  String? severity;
@override final  String? management;

/// Create a copy of DrugInteraction
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DrugInteractionCopyWith<_DrugInteraction> get copyWith => __$DrugInteractionCopyWithImpl<_DrugInteraction>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DrugInteractionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DrugInteraction&&(identical(other.agent, agent) || other.agent == agent)&&(identical(other.effect, effect) || other.effect == effect)&&(identical(other.severity, severity) || other.severity == severity)&&(identical(other.management, management) || other.management == management));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,agent,effect,severity,management);
}

@override
String toString() {
    return 'DrugInteraction(agent: $agent, effect: $effect, severity: $severity, management: $management)';
}


}

/// @nodoc
abstract mixin class _$DrugInteractionCopyWith<$Res> implements $DrugInteractionCopyWith<$Res> {
  factory _$DrugInteractionCopyWith(_DrugInteraction value, $Res Function(_DrugInteraction) _then) = __$DrugInteractionCopyWithImpl;
@override @useResult
$Res call({
 String agent, String effect, String? severity, String? management
});




}
/// @nodoc
class __$DrugInteractionCopyWithImpl<$Res>
    implements _$DrugInteractionCopyWith<$Res> {
  __$DrugInteractionCopyWithImpl(this._self, this._then);

  final _DrugInteraction _self;
  final $Res Function(_DrugInteraction) _then;

/// Create a copy of DrugInteraction
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? agent = null,Object? effect = null,Object? severity = freezed,Object? management = freezed,}) {
  return _then(_DrugInteraction(
agent: null == agent ? _self.agent : agent // ignore: cast_nullable_to_non_nullable
as String,effect: null == effect ? _self.effect : effect // ignore: cast_nullable_to_non_nullable
as String,severity: freezed == severity ? _self.severity : severity // ignore: cast_nullable_to_non_nullable
as String?,management: freezed == management ? _self.management : management // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$AntibioticStewardshipInfo {

 AWaReCategory get awareCategory; List<String>? get culturesToCollect; String? get defaultReviewStopDays; List<String>? get spectrumOfActivity; List<String>? get restrictedIndications; String? get stewardshipNotes;
/// Create a copy of AntibioticStewardshipInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AntibioticStewardshipInfoCopyWith<AntibioticStewardshipInfo> get copyWith => _$AntibioticStewardshipInfoCopyWithImpl<AntibioticStewardshipInfo>(this as AntibioticStewardshipInfo, _$identity);

  /// Serializes this AntibioticStewardshipInfo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AntibioticStewardshipInfo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AntibioticStewardshipInfo&&(identical(other.awareCategory, _this.awareCategory) || other.awareCategory == _this.awareCategory)&&const DeepCollectionEquality().equals(other.culturesToCollect, _this.culturesToCollect)&&(identical(other.defaultReviewStopDays, _this.defaultReviewStopDays) || other.defaultReviewStopDays == _this.defaultReviewStopDays)&&const DeepCollectionEquality().equals(other.spectrumOfActivity, _this.spectrumOfActivity)&&const DeepCollectionEquality().equals(other.restrictedIndications, _this.restrictedIndications)&&(identical(other.stewardshipNotes, _this.stewardshipNotes) || other.stewardshipNotes == _this.stewardshipNotes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AntibioticStewardshipInfo;
  return Object.hash(runtimeType,_this.awareCategory,const DeepCollectionEquality().hash(_this.culturesToCollect),_this.defaultReviewStopDays,const DeepCollectionEquality().hash(_this.spectrumOfActivity),const DeepCollectionEquality().hash(_this.restrictedIndications),_this.stewardshipNotes);
}

@override
String toString() {
  final _this = this as AntibioticStewardshipInfo;
  return 'AntibioticStewardshipInfo(awareCategory: ${_this.awareCategory}, culturesToCollect: ${_this.culturesToCollect}, defaultReviewStopDays: ${_this.defaultReviewStopDays}, spectrumOfActivity: ${_this.spectrumOfActivity}, restrictedIndications: ${_this.restrictedIndications}, stewardshipNotes: ${_this.stewardshipNotes})';
}


}

/// @nodoc
abstract mixin class $AntibioticStewardshipInfoCopyWith<$Res>  {
  factory $AntibioticStewardshipInfoCopyWith(AntibioticStewardshipInfo value, $Res Function(AntibioticStewardshipInfo) _then) = _$AntibioticStewardshipInfoCopyWithImpl;
@useResult
$Res call({
 AWaReCategory awareCategory, List<String>? culturesToCollect, String? defaultReviewStopDays, List<String>? spectrumOfActivity, List<String>? restrictedIndications, String? stewardshipNotes
});




}
/// @nodoc
class _$AntibioticStewardshipInfoCopyWithImpl<$Res>
    implements $AntibioticStewardshipInfoCopyWith<$Res> {
  _$AntibioticStewardshipInfoCopyWithImpl(this._self, this._then);

  final AntibioticStewardshipInfo _self;
  final $Res Function(AntibioticStewardshipInfo) _then;

/// Create a copy of AntibioticStewardshipInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? awareCategory = null,Object? culturesToCollect = freezed,Object? defaultReviewStopDays = freezed,Object? spectrumOfActivity = freezed,Object? restrictedIndications = freezed,Object? stewardshipNotes = freezed,}) {
  return _then(AntibioticStewardshipInfo(
awareCategory: null == awareCategory ? _self.awareCategory : awareCategory // ignore: cast_nullable_to_non_nullable
as AWaReCategory,culturesToCollect: freezed == culturesToCollect ? _self.culturesToCollect : culturesToCollect // ignore: cast_nullable_to_non_nullable
as List<String>?,defaultReviewStopDays: freezed == defaultReviewStopDays ? _self.defaultReviewStopDays : defaultReviewStopDays // ignore: cast_nullable_to_non_nullable
as String?,spectrumOfActivity: freezed == spectrumOfActivity ? _self.spectrumOfActivity : spectrumOfActivity // ignore: cast_nullable_to_non_nullable
as List<String>?,restrictedIndications: freezed == restrictedIndications ? _self.restrictedIndications : restrictedIndications // ignore: cast_nullable_to_non_nullable
as List<String>?,stewardshipNotes: freezed == stewardshipNotes ? _self.stewardshipNotes : stewardshipNotes // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AntibioticStewardshipInfo].
extension AntibioticStewardshipInfoPatterns on AntibioticStewardshipInfo {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AntibioticStewardshipInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AntibioticStewardshipInfo() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AntibioticStewardshipInfo value)  $default,){
final _that = this;
switch (_that) {
case _AntibioticStewardshipInfo():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AntibioticStewardshipInfo value)?  $default,){
final _that = this;
switch (_that) {
case _AntibioticStewardshipInfo() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AWaReCategory awareCategory,  List<String>? culturesToCollect,  String? defaultReviewStopDays,  List<String>? spectrumOfActivity,  List<String>? restrictedIndications,  String? stewardshipNotes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AntibioticStewardshipInfo() when $default != null:
return $default(_that.awareCategory,_that.culturesToCollect,_that.defaultReviewStopDays,_that.spectrumOfActivity,_that.restrictedIndications,_that.stewardshipNotes);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AWaReCategory awareCategory,  List<String>? culturesToCollect,  String? defaultReviewStopDays,  List<String>? spectrumOfActivity,  List<String>? restrictedIndications,  String? stewardshipNotes)  $default,) {final _that = this;
switch (_that) {
case _AntibioticStewardshipInfo():
return $default(_that.awareCategory,_that.culturesToCollect,_that.defaultReviewStopDays,_that.spectrumOfActivity,_that.restrictedIndications,_that.stewardshipNotes);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AWaReCategory awareCategory,  List<String>? culturesToCollect,  String? defaultReviewStopDays,  List<String>? spectrumOfActivity,  List<String>? restrictedIndications,  String? stewardshipNotes)?  $default,) {final _that = this;
switch (_that) {
case _AntibioticStewardshipInfo() when $default != null:
return $default(_that.awareCategory,_that.culturesToCollect,_that.defaultReviewStopDays,_that.spectrumOfActivity,_that.restrictedIndications,_that.stewardshipNotes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AntibioticStewardshipInfo implements AntibioticStewardshipInfo {
  const _AntibioticStewardshipInfo({required this.awareCategory,  List<String>? culturesToCollect, this.defaultReviewStopDays,  List<String>? spectrumOfActivity,  List<String>? restrictedIndications, this.stewardshipNotes}): _culturesToCollect = culturesToCollect,_spectrumOfActivity = spectrumOfActivity,_restrictedIndications = restrictedIndications;
  factory _AntibioticStewardshipInfo.fromJson(Map<String, dynamic> json) => _$AntibioticStewardshipInfoFromJson(json);

@override final  AWaReCategory awareCategory;
 final  List<String>? _culturesToCollect;
@override List<String>? get culturesToCollect {
  final value = _culturesToCollect;
  if (value == null) return null;
  if (_culturesToCollect is EqualUnmodifiableListView) return _culturesToCollect;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  String? defaultReviewStopDays;
 final  List<String>? _spectrumOfActivity;
@override List<String>? get spectrumOfActivity {
  final value = _spectrumOfActivity;
  if (value == null) return null;
  if (_spectrumOfActivity is EqualUnmodifiableListView) return _spectrumOfActivity;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<String>? _restrictedIndications;
@override List<String>? get restrictedIndications {
  final value = _restrictedIndications;
  if (value == null) return null;
  if (_restrictedIndications is EqualUnmodifiableListView) return _restrictedIndications;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  String? stewardshipNotes;

/// Create a copy of AntibioticStewardshipInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AntibioticStewardshipInfoCopyWith<_AntibioticStewardshipInfo> get copyWith => __$AntibioticStewardshipInfoCopyWithImpl<_AntibioticStewardshipInfo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AntibioticStewardshipInfoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AntibioticStewardshipInfo&&(identical(other.awareCategory, awareCategory) || other.awareCategory == awareCategory)&&const DeepCollectionEquality().equals(other.culturesToCollect, _culturesToCollect)&&(identical(other.defaultReviewStopDays, defaultReviewStopDays) || other.defaultReviewStopDays == defaultReviewStopDays)&&const DeepCollectionEquality().equals(other.spectrumOfActivity, _spectrumOfActivity)&&const DeepCollectionEquality().equals(other.restrictedIndications, _restrictedIndications)&&(identical(other.stewardshipNotes, stewardshipNotes) || other.stewardshipNotes == stewardshipNotes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,awareCategory,const DeepCollectionEquality().hash(_culturesToCollect),defaultReviewStopDays,const DeepCollectionEquality().hash(_spectrumOfActivity),const DeepCollectionEquality().hash(_restrictedIndications),stewardshipNotes);
}

@override
String toString() {
    return 'AntibioticStewardshipInfo(awareCategory: $awareCategory, culturesToCollect: $culturesToCollect, defaultReviewStopDays: $defaultReviewStopDays, spectrumOfActivity: $spectrumOfActivity, restrictedIndications: $restrictedIndications, stewardshipNotes: $stewardshipNotes)';
}


}

/// @nodoc
abstract mixin class _$AntibioticStewardshipInfoCopyWith<$Res> implements $AntibioticStewardshipInfoCopyWith<$Res> {
  factory _$AntibioticStewardshipInfoCopyWith(_AntibioticStewardshipInfo value, $Res Function(_AntibioticStewardshipInfo) _then) = __$AntibioticStewardshipInfoCopyWithImpl;
@override @useResult
$Res call({
 AWaReCategory awareCategory, List<String>? culturesToCollect, String? defaultReviewStopDays, List<String>? spectrumOfActivity, List<String>? restrictedIndications, String? stewardshipNotes
});




}
/// @nodoc
class __$AntibioticStewardshipInfoCopyWithImpl<$Res>
    implements _$AntibioticStewardshipInfoCopyWith<$Res> {
  __$AntibioticStewardshipInfoCopyWithImpl(this._self, this._then);

  final _AntibioticStewardshipInfo _self;
  final $Res Function(_AntibioticStewardshipInfo) _then;

/// Create a copy of AntibioticStewardshipInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? awareCategory = null,Object? culturesToCollect = freezed,Object? defaultReviewStopDays = freezed,Object? spectrumOfActivity = freezed,Object? restrictedIndications = freezed,Object? stewardshipNotes = freezed,}) {
  return _then(_AntibioticStewardshipInfo(
awareCategory: null == awareCategory ? _self.awareCategory : awareCategory // ignore: cast_nullable_to_non_nullable
as AWaReCategory,culturesToCollect: freezed == culturesToCollect ? _self._culturesToCollect : culturesToCollect // ignore: cast_nullable_to_non_nullable
as List<String>?,defaultReviewStopDays: freezed == defaultReviewStopDays ? _self.defaultReviewStopDays : defaultReviewStopDays // ignore: cast_nullable_to_non_nullable
as String?,spectrumOfActivity: freezed == spectrumOfActivity ? _self._spectrumOfActivity : spectrumOfActivity // ignore: cast_nullable_to_non_nullable
as List<String>?,restrictedIndications: freezed == restrictedIndications ? _self._restrictedIndications : restrictedIndications // ignore: cast_nullable_to_non_nullable
as List<String>?,stewardshipNotes: freezed == stewardshipNotes ? _self.stewardshipNotes : stewardshipNotes // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
