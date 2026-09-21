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

 String get id; String get name; String get category; List<String> get brandNames; List<DosageForm> get dosageForms;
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Drug&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.category, _this.category) || other.category == _this.category)&&const DeepCollectionEquality().equals(other.brandNames, _this.brandNames)&&const DeepCollectionEquality().equals(other.dosageForms, _this.dosageForms));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Drug;
  return Object.hash(runtimeType,_this.id,_this.name,_this.category,const DeepCollectionEquality().hash(_this.brandNames),const DeepCollectionEquality().hash(_this.dosageForms));
}

@override
String toString() {
  final _this = this as Drug;
  return 'Drug(id: ${_this.id}, name: ${_this.name}, category: ${_this.category}, brandNames: ${_this.brandNames}, dosageForms: ${_this.dosageForms})';
}


}

/// @nodoc
abstract mixin class $DrugCopyWith<$Res>  {
  factory $DrugCopyWith(Drug value, $Res Function(Drug) _then) = _$DrugCopyWithImpl;
@useResult
$Res call({
 String id, String name, String category, List<String> brandNames, List<DosageForm> dosageForms
});




}
/// @nodoc
class _$DrugCopyWithImpl<$Res>
    implements $DrugCopyWith<$Res> {
  _$DrugCopyWithImpl(this._self, this._then);

  final Drug _self;
  final $Res Function(Drug) _then;

/// Create a copy of Drug
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? category = null,Object? brandNames = null,Object? dosageForms = null,}) {
  return _then(Drug(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,brandNames: null == brandNames ? _self.brandNames : brandNames // ignore: cast_nullable_to_non_nullable
as List<String>,dosageForms: null == dosageForms ? _self.dosageForms : dosageForms // ignore: cast_nullable_to_non_nullable
as List<DosageForm>,
  ));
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String category,  List<String> brandNames,  List<DosageForm> dosageForms)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Drug() when $default != null:
return $default(_that.id,_that.name,_that.category,_that.brandNames,_that.dosageForms);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String category,  List<String> brandNames,  List<DosageForm> dosageForms)  $default,) {final _that = this;
switch (_that) {
case _Drug():
return $default(_that.id,_that.name,_that.category,_that.brandNames,_that.dosageForms);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String category,  List<String> brandNames,  List<DosageForm> dosageForms)?  $default,) {final _that = this;
switch (_that) {
case _Drug() when $default != null:
return $default(_that.id,_that.name,_that.category,_that.brandNames,_that.dosageForms);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Drug implements Drug {
  const _Drug({required this.id, required this.name, required this.category, required  List<String> brandNames, required  List<DosageForm> dosageForms}): _brandNames = brandNames,_dosageForms = dosageForms;
  factory _Drug.fromJson(Map<String, dynamic> json) => _$DrugFromJson(json);

@override final  String id;
@override final  String name;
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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Drug&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.category, category) || other.category == category)&&const DeepCollectionEquality().equals(other.brandNames, _brandNames)&&const DeepCollectionEquality().equals(other.dosageForms, _dosageForms));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,category,const DeepCollectionEquality().hash(_brandNames),const DeepCollectionEquality().hash(_dosageForms));
}

@override
String toString() {
    return 'Drug(id: $id, name: $name, category: $category, brandNames: $brandNames, dosageForms: $dosageForms)';
}


}

/// @nodoc
abstract mixin class _$DrugCopyWith<$Res> implements $DrugCopyWith<$Res> {
  factory _$DrugCopyWith(_Drug value, $Res Function(_Drug) _then) = __$DrugCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String category, List<String> brandNames, List<DosageForm> dosageForms
});




}
/// @nodoc
class __$DrugCopyWithImpl<$Res>
    implements _$DrugCopyWith<$Res> {
  __$DrugCopyWithImpl(this._self, this._then);

  final _Drug _self;
  final $Res Function(_Drug) _then;

/// Create a copy of Drug
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? category = null,Object? brandNames = null,Object? dosageForms = null,}) {
  return _then(_Drug(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,brandNames: null == brandNames ? _self._brandNames : brandNames // ignore: cast_nullable_to_non_nullable
as List<String>,dosageForms: null == dosageForms ? _self._dosageForms : dosageForms // ignore: cast_nullable_to_non_nullable
as List<DosageForm>,
  ));
}


}


/// @nodoc
mixin _$DosageForm {

 String get form; List<String> get strengths; List<String> get indications; DosingInfo get adultDosing; DosingInfo get pediatricDosing; RenalDosing get renalDosing; PregnancyInfo get pregnancyInfo; List<String> get contraindications; List<String> get adverseEffects; List<String> get clinicalPearls;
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DosageForm&&(identical(other.form, _this.form) || other.form == _this.form)&&const DeepCollectionEquality().equals(other.strengths, _this.strengths)&&const DeepCollectionEquality().equals(other.indications, _this.indications)&&(identical(other.adultDosing, _this.adultDosing) || other.adultDosing == _this.adultDosing)&&(identical(other.pediatricDosing, _this.pediatricDosing) || other.pediatricDosing == _this.pediatricDosing)&&(identical(other.renalDosing, _this.renalDosing) || other.renalDosing == _this.renalDosing)&&(identical(other.pregnancyInfo, _this.pregnancyInfo) || other.pregnancyInfo == _this.pregnancyInfo)&&const DeepCollectionEquality().equals(other.contraindications, _this.contraindications)&&const DeepCollectionEquality().equals(other.adverseEffects, _this.adverseEffects)&&const DeepCollectionEquality().equals(other.clinicalPearls, _this.clinicalPearls));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DosageForm;
  return Object.hash(runtimeType,_this.form,const DeepCollectionEquality().hash(_this.strengths),const DeepCollectionEquality().hash(_this.indications),_this.adultDosing,_this.pediatricDosing,_this.renalDosing,_this.pregnancyInfo,const DeepCollectionEquality().hash(_this.contraindications),const DeepCollectionEquality().hash(_this.adverseEffects),const DeepCollectionEquality().hash(_this.clinicalPearls));
}

@override
String toString() {
  final _this = this as DosageForm;
  return 'DosageForm(form: ${_this.form}, strengths: ${_this.strengths}, indications: ${_this.indications}, adultDosing: ${_this.adultDosing}, pediatricDosing: ${_this.pediatricDosing}, renalDosing: ${_this.renalDosing}, pregnancyInfo: ${_this.pregnancyInfo}, contraindications: ${_this.contraindications}, adverseEffects: ${_this.adverseEffects}, clinicalPearls: ${_this.clinicalPearls})';
}


}

/// @nodoc
abstract mixin class $DosageFormCopyWith<$Res>  {
  factory $DosageFormCopyWith(DosageForm value, $Res Function(DosageForm) _then) = _$DosageFormCopyWithImpl;
@useResult
$Res call({
 String form, List<String> strengths, List<String> indications, DosingInfo adultDosing, DosingInfo pediatricDosing, RenalDosing renalDosing, PregnancyInfo pregnancyInfo, List<String> contraindications, List<String> adverseEffects, List<String> clinicalPearls
});


$DosingInfoCopyWith<$Res> get adultDosing;$DosingInfoCopyWith<$Res> get pediatricDosing;$RenalDosingCopyWith<$Res> get renalDosing;$PregnancyInfoCopyWith<$Res> get pregnancyInfo;

}
/// @nodoc
class _$DosageFormCopyWithImpl<$Res>
    implements $DosageFormCopyWith<$Res> {
  _$DosageFormCopyWithImpl(this._self, this._then);

  final DosageForm _self;
  final $Res Function(DosageForm) _then;

/// Create a copy of DosageForm
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? form = null,Object? strengths = null,Object? indications = null,Object? adultDosing = null,Object? pediatricDosing = null,Object? renalDosing = null,Object? pregnancyInfo = null,Object? contraindications = null,Object? adverseEffects = null,Object? clinicalPearls = null,}) {
  return _then(DosageForm(
form: null == form ? _self.form : form // ignore: cast_nullable_to_non_nullable
as String,strengths: null == strengths ? _self.strengths : strengths // ignore: cast_nullable_to_non_nullable
as List<String>,indications: null == indications ? _self.indications : indications // ignore: cast_nullable_to_non_nullable
as List<String>,adultDosing: null == adultDosing ? _self.adultDosing : adultDosing // ignore: cast_nullable_to_non_nullable
as DosingInfo,pediatricDosing: null == pediatricDosing ? _self.pediatricDosing : pediatricDosing // ignore: cast_nullable_to_non_nullable
as DosingInfo,renalDosing: null == renalDosing ? _self.renalDosing : renalDosing // ignore: cast_nullable_to_non_nullable
as RenalDosing,pregnancyInfo: null == pregnancyInfo ? _self.pregnancyInfo : pregnancyInfo // ignore: cast_nullable_to_non_nullable
as PregnancyInfo,contraindications: null == contraindications ? _self.contraindications : contraindications // ignore: cast_nullable_to_non_nullable
as List<String>,adverseEffects: null == adverseEffects ? _self.adverseEffects : adverseEffects // ignore: cast_nullable_to_non_nullable
as List<String>,clinicalPearls: null == clinicalPearls ? _self.clinicalPearls : clinicalPearls // ignore: cast_nullable_to_non_nullable
as List<String>,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String form,  List<String> strengths,  List<String> indications,  DosingInfo adultDosing,  DosingInfo pediatricDosing,  RenalDosing renalDosing,  PregnancyInfo pregnancyInfo,  List<String> contraindications,  List<String> adverseEffects,  List<String> clinicalPearls)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DosageForm() when $default != null:
return $default(_that.form,_that.strengths,_that.indications,_that.adultDosing,_that.pediatricDosing,_that.renalDosing,_that.pregnancyInfo,_that.contraindications,_that.adverseEffects,_that.clinicalPearls);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String form,  List<String> strengths,  List<String> indications,  DosingInfo adultDosing,  DosingInfo pediatricDosing,  RenalDosing renalDosing,  PregnancyInfo pregnancyInfo,  List<String> contraindications,  List<String> adverseEffects,  List<String> clinicalPearls)  $default,) {final _that = this;
switch (_that) {
case _DosageForm():
return $default(_that.form,_that.strengths,_that.indications,_that.adultDosing,_that.pediatricDosing,_that.renalDosing,_that.pregnancyInfo,_that.contraindications,_that.adverseEffects,_that.clinicalPearls);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String form,  List<String> strengths,  List<String> indications,  DosingInfo adultDosing,  DosingInfo pediatricDosing,  RenalDosing renalDosing,  PregnancyInfo pregnancyInfo,  List<String> contraindications,  List<String> adverseEffects,  List<String> clinicalPearls)?  $default,) {final _that = this;
switch (_that) {
case _DosageForm() when $default != null:
return $default(_that.form,_that.strengths,_that.indications,_that.adultDosing,_that.pediatricDosing,_that.renalDosing,_that.pregnancyInfo,_that.contraindications,_that.adverseEffects,_that.clinicalPearls);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DosageForm implements DosageForm {
  const _DosageForm({required this.form, required  List<String> strengths, required  List<String> indications, required this.adultDosing, required this.pediatricDosing, required this.renalDosing, required this.pregnancyInfo, required  List<String> contraindications, required  List<String> adverseEffects, required  List<String> clinicalPearls}): _strengths = strengths,_indications = indications,_contraindications = contraindications,_adverseEffects = adverseEffects,_clinicalPearls = clinicalPearls;
  factory _DosageForm.fromJson(Map<String, dynamic> json) => _$DosageFormFromJson(json);

@override final  String form;
 final  List<String> _strengths;
@override List<String> get strengths {
  if (_strengths is EqualUnmodifiableListView) return _strengths;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_strengths);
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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DosageForm&&(identical(other.form, form) || other.form == form)&&const DeepCollectionEquality().equals(other.strengths, _strengths)&&const DeepCollectionEquality().equals(other.indications, _indications)&&(identical(other.adultDosing, adultDosing) || other.adultDosing == adultDosing)&&(identical(other.pediatricDosing, pediatricDosing) || other.pediatricDosing == pediatricDosing)&&(identical(other.renalDosing, renalDosing) || other.renalDosing == renalDosing)&&(identical(other.pregnancyInfo, pregnancyInfo) || other.pregnancyInfo == pregnancyInfo)&&const DeepCollectionEquality().equals(other.contraindications, _contraindications)&&const DeepCollectionEquality().equals(other.adverseEffects, _adverseEffects)&&const DeepCollectionEquality().equals(other.clinicalPearls, _clinicalPearls));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,form,const DeepCollectionEquality().hash(_strengths),const DeepCollectionEquality().hash(_indications),adultDosing,pediatricDosing,renalDosing,pregnancyInfo,const DeepCollectionEquality().hash(_contraindications),const DeepCollectionEquality().hash(_adverseEffects),const DeepCollectionEquality().hash(_clinicalPearls));
}

@override
String toString() {
    return 'DosageForm(form: $form, strengths: $strengths, indications: $indications, adultDosing: $adultDosing, pediatricDosing: $pediatricDosing, renalDosing: $renalDosing, pregnancyInfo: $pregnancyInfo, contraindications: $contraindications, adverseEffects: $adverseEffects, clinicalPearls: $clinicalPearls)';
}


}

/// @nodoc
abstract mixin class _$DosageFormCopyWith<$Res> implements $DosageFormCopyWith<$Res> {
  factory _$DosageFormCopyWith(_DosageForm value, $Res Function(_DosageForm) _then) = __$DosageFormCopyWithImpl;
@override @useResult
$Res call({
 String form, List<String> strengths, List<String> indications, DosingInfo adultDosing, DosingInfo pediatricDosing, RenalDosing renalDosing, PregnancyInfo pregnancyInfo, List<String> contraindications, List<String> adverseEffects, List<String> clinicalPearls
});


@override $DosingInfoCopyWith<$Res> get adultDosing;@override $DosingInfoCopyWith<$Res> get pediatricDosing;@override $RenalDosingCopyWith<$Res> get renalDosing;@override $PregnancyInfoCopyWith<$Res> get pregnancyInfo;

}
/// @nodoc
class __$DosageFormCopyWithImpl<$Res>
    implements _$DosageFormCopyWith<$Res> {
  __$DosageFormCopyWithImpl(this._self, this._then);

  final _DosageForm _self;
  final $Res Function(_DosageForm) _then;

/// Create a copy of DosageForm
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? form = null,Object? strengths = null,Object? indications = null,Object? adultDosing = null,Object? pediatricDosing = null,Object? renalDosing = null,Object? pregnancyInfo = null,Object? contraindications = null,Object? adverseEffects = null,Object? clinicalPearls = null,}) {
  return _then(_DosageForm(
form: null == form ? _self.form : form // ignore: cast_nullable_to_non_nullable
as String,strengths: null == strengths ? _self._strengths : strengths // ignore: cast_nullable_to_non_nullable
as List<String>,indications: null == indications ? _self._indications : indications // ignore: cast_nullable_to_non_nullable
as List<String>,adultDosing: null == adultDosing ? _self.adultDosing : adultDosing // ignore: cast_nullable_to_non_nullable
as DosingInfo,pediatricDosing: null == pediatricDosing ? _self.pediatricDosing : pediatricDosing // ignore: cast_nullable_to_non_nullable
as DosingInfo,renalDosing: null == renalDosing ? _self.renalDosing : renalDosing // ignore: cast_nullable_to_non_nullable
as RenalDosing,pregnancyInfo: null == pregnancyInfo ? _self.pregnancyInfo : pregnancyInfo // ignore: cast_nullable_to_non_nullable
as PregnancyInfo,contraindications: null == contraindications ? _self._contraindications : contraindications // ignore: cast_nullable_to_non_nullable
as List<String>,adverseEffects: null == adverseEffects ? _self._adverseEffects : adverseEffects // ignore: cast_nullable_to_non_nullable
as List<String>,clinicalPearls: null == clinicalPearls ? _self._clinicalPearls : clinicalPearls // ignore: cast_nullable_to_non_nullable
as List<String>,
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
$PregnancyInfoCopyWith<$Res> get pregnancyInfo {
  
  return $PregnancyInfoCopyWith<$Res>(_self.pregnancyInfo, (value) {
    return _then(_self.copyWith(pregnancyInfo: value));
  });
}
}


/// @nodoc
mixin _$DosingInfo {

 String get dose; String? get dosePerKg; String? get maxDose;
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DosingInfo&&(identical(other.dose, _this.dose) || other.dose == _this.dose)&&(identical(other.dosePerKg, _this.dosePerKg) || other.dosePerKg == _this.dosePerKg)&&(identical(other.maxDose, _this.maxDose) || other.maxDose == _this.maxDose));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DosingInfo;
  return Object.hash(runtimeType,_this.dose,_this.dosePerKg,_this.maxDose);
}

@override
String toString() {
  final _this = this as DosingInfo;
  return 'DosingInfo(dose: ${_this.dose}, dosePerKg: ${_this.dosePerKg}, maxDose: ${_this.maxDose})';
}


}

/// @nodoc
abstract mixin class $DosingInfoCopyWith<$Res>  {
  factory $DosingInfoCopyWith(DosingInfo value, $Res Function(DosingInfo) _then) = _$DosingInfoCopyWithImpl;
@useResult
$Res call({
 String dose, String? dosePerKg, String? maxDose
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
@pragma('vm:prefer-inline') @override $Res call({Object? dose = null,Object? dosePerKg = freezed,Object? maxDose = freezed,}) {
  return _then(DosingInfo(
dose: null == dose ? _self.dose : dose // ignore: cast_nullable_to_non_nullable
as String,dosePerKg: freezed == dosePerKg ? _self.dosePerKg : dosePerKg // ignore: cast_nullable_to_non_nullable
as String?,maxDose: freezed == maxDose ? _self.maxDose : maxDose // ignore: cast_nullable_to_non_nullable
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String dose,  String? dosePerKg,  String? maxDose)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DosingInfo() when $default != null:
return $default(_that.dose,_that.dosePerKg,_that.maxDose);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String dose,  String? dosePerKg,  String? maxDose)  $default,) {final _that = this;
switch (_that) {
case _DosingInfo():
return $default(_that.dose,_that.dosePerKg,_that.maxDose);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String dose,  String? dosePerKg,  String? maxDose)?  $default,) {final _that = this;
switch (_that) {
case _DosingInfo() when $default != null:
return $default(_that.dose,_that.dosePerKg,_that.maxDose);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DosingInfo implements DosingInfo {
  const _DosingInfo({required this.dose, this.dosePerKg, this.maxDose});
  factory _DosingInfo.fromJson(Map<String, dynamic> json) => _$DosingInfoFromJson(json);

@override final  String dose;
@override final  String? dosePerKg;
@override final  String? maxDose;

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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DosingInfo&&(identical(other.dose, dose) || other.dose == dose)&&(identical(other.dosePerKg, dosePerKg) || other.dosePerKg == dosePerKg)&&(identical(other.maxDose, maxDose) || other.maxDose == maxDose));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,dose,dosePerKg,maxDose);
}

@override
String toString() {
    return 'DosingInfo(dose: $dose, dosePerKg: $dosePerKg, maxDose: $maxDose)';
}


}

/// @nodoc
abstract mixin class _$DosingInfoCopyWith<$Res> implements $DosingInfoCopyWith<$Res> {
  factory _$DosingInfoCopyWith(_DosingInfo value, $Res Function(_DosingInfo) _then) = __$DosingInfoCopyWithImpl;
@override @useResult
$Res call({
 String dose, String? dosePerKg, String? maxDose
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
@override @pragma('vm:prefer-inline') $Res call({Object? dose = null,Object? dosePerKg = freezed,Object? maxDose = freezed,}) {
  return _then(_DosingInfo(
dose: null == dose ? _self.dose : dose // ignore: cast_nullable_to_non_nullable
as String,dosePerKg: freezed == dosePerKg ? _self.dosePerKg : dosePerKg // ignore: cast_nullable_to_non_nullable
as String?,maxDose: freezed == maxDose ? _self.maxDose : maxDose // ignore: cast_nullable_to_non_nullable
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
mixin _$PregnancyInfo {

 String get category; String get summary; String get lactation;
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PregnancyInfo&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&(identical(other.lactation, _this.lactation) || other.lactation == _this.lactation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PregnancyInfo;
  return Object.hash(runtimeType,_this.category,_this.summary,_this.lactation);
}

@override
String toString() {
  final _this = this as PregnancyInfo;
  return 'PregnancyInfo(category: ${_this.category}, summary: ${_this.summary}, lactation: ${_this.lactation})';
}


}

/// @nodoc
abstract mixin class $PregnancyInfoCopyWith<$Res>  {
  factory $PregnancyInfoCopyWith(PregnancyInfo value, $Res Function(PregnancyInfo) _then) = _$PregnancyInfoCopyWithImpl;
@useResult
$Res call({
 String category, String summary, String lactation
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
@pragma('vm:prefer-inline') @override $Res call({Object? category = null,Object? summary = null,Object? lactation = null,}) {
  return _then(PregnancyInfo(
category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,lactation: null == lactation ? _self.lactation : lactation // ignore: cast_nullable_to_non_nullable
as String,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String category,  String summary,  String lactation)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PregnancyInfo() when $default != null:
return $default(_that.category,_that.summary,_that.lactation);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String category,  String summary,  String lactation)  $default,) {final _that = this;
switch (_that) {
case _PregnancyInfo():
return $default(_that.category,_that.summary,_that.lactation);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String category,  String summary,  String lactation)?  $default,) {final _that = this;
switch (_that) {
case _PregnancyInfo() when $default != null:
return $default(_that.category,_that.summary,_that.lactation);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PregnancyInfo implements PregnancyInfo {
  const _PregnancyInfo({required this.category, required this.summary, required this.lactation});
  factory _PregnancyInfo.fromJson(Map<String, dynamic> json) => _$PregnancyInfoFromJson(json);

@override final  String category;
@override final  String summary;
@override final  String lactation;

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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PregnancyInfo&&(identical(other.category, category) || other.category == category)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.lactation, lactation) || other.lactation == lactation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,category,summary,lactation);
}

@override
String toString() {
    return 'PregnancyInfo(category: $category, summary: $summary, lactation: $lactation)';
}


}

/// @nodoc
abstract mixin class _$PregnancyInfoCopyWith<$Res> implements $PregnancyInfoCopyWith<$Res> {
  factory _$PregnancyInfoCopyWith(_PregnancyInfo value, $Res Function(_PregnancyInfo) _then) = __$PregnancyInfoCopyWithImpl;
@override @useResult
$Res call({
 String category, String summary, String lactation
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
@override @pragma('vm:prefer-inline') $Res call({Object? category = null,Object? summary = null,Object? lactation = null,}) {
  return _then(_PregnancyInfo(
category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,lactation: null == lactation ? _self.lactation : lactation // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
