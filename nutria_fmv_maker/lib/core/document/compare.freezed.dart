// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'compare.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CompareRow {

 String? get variableId; ConditionSign get sign; String get value;
/// Create a copy of CompareRow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CompareRowCopyWith<CompareRow> get copyWith => _$CompareRowCopyWithImpl<CompareRow>(this as CompareRow, _$identity);

  /// Serializes this CompareRow to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CompareRow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CompareRow&&(identical(other.variableId, _this.variableId) || other.variableId == _this.variableId)&&(identical(other.sign, _this.sign) || other.sign == _this.sign)&&(identical(other.value, _this.value) || other.value == _this.value));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CompareRow;
  return Object.hash(runtimeType,_this.variableId,_this.sign,_this.value);
}

@override
String toString() {
  final _this = this as CompareRow;
  return 'CompareRow(variableId: ${_this.variableId}, sign: ${_this.sign}, value: ${_this.value})';
}


}

/// @nodoc
abstract mixin class $CompareRowCopyWith<$Res>  {
  factory $CompareRowCopyWith(CompareRow value, $Res Function(CompareRow) _then) = _$CompareRowCopyWithImpl;
@useResult
$Res call({
 String? variableId, ConditionSign sign, String value
});




}
/// @nodoc
class _$CompareRowCopyWithImpl<$Res>
    implements $CompareRowCopyWith<$Res> {
  _$CompareRowCopyWithImpl(this._self, this._then);

  final CompareRow _self;
  final $Res Function(CompareRow) _then;

/// Create a copy of CompareRow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? variableId = freezed,Object? sign = null,Object? value = null,}) {
  return _then(CompareRow(
variableId: freezed == variableId ? _self.variableId : variableId // ignore: cast_nullable_to_non_nullable
as String?,sign: null == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as ConditionSign,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CompareRow].
extension CompareRowPatterns on CompareRow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CompareRow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CompareRow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CompareRow value)  $default,){
final _that = this;
switch (_that) {
case _CompareRow():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CompareRow value)?  $default,){
final _that = this;
switch (_that) {
case _CompareRow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? variableId,  ConditionSign sign,  String value)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CompareRow() when $default != null:
return $default(_that.variableId,_that.sign,_that.value);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? variableId,  ConditionSign sign,  String value)  $default,) {final _that = this;
switch (_that) {
case _CompareRow():
return $default(_that.variableId,_that.sign,_that.value);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? variableId,  ConditionSign sign,  String value)?  $default,) {final _that = this;
switch (_that) {
case _CompareRow() when $default != null:
return $default(_that.variableId,_that.sign,_that.value);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CompareRow implements CompareRow {
  const _CompareRow({this.variableId, this.sign = ConditionSign.equal, this.value = ''});
  factory _CompareRow.fromJson(Map<String, dynamic> json) => _$CompareRowFromJson(json);

@override final  String? variableId;
@override@JsonKey() final  ConditionSign sign;
@override@JsonKey() final  String value;

/// Create a copy of CompareRow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CompareRowCopyWith<_CompareRow> get copyWith => __$CompareRowCopyWithImpl<_CompareRow>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CompareRowToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CompareRow&&(identical(other.variableId, variableId) || other.variableId == variableId)&&(identical(other.sign, sign) || other.sign == sign)&&(identical(other.value, value) || other.value == value));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,variableId,sign,value);
}

@override
String toString() {
    return 'CompareRow(variableId: $variableId, sign: $sign, value: $value)';
}


}

/// @nodoc
abstract mixin class _$CompareRowCopyWith<$Res> implements $CompareRowCopyWith<$Res> {
  factory _$CompareRowCopyWith(_CompareRow value, $Res Function(_CompareRow) _then) = __$CompareRowCopyWithImpl;
@override @useResult
$Res call({
 String? variableId, ConditionSign sign, String value
});




}
/// @nodoc
class __$CompareRowCopyWithImpl<$Res>
    implements _$CompareRowCopyWith<$Res> {
  __$CompareRowCopyWithImpl(this._self, this._then);

  final _CompareRow _self;
  final $Res Function(_CompareRow) _then;

/// Create a copy of CompareRow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? variableId = freezed,Object? sign = null,Object? value = null,}) {
  return _then(_CompareRow(
variableId: freezed == variableId ? _self.variableId : variableId // ignore: cast_nullable_to_non_nullable
as String?,sign: null == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as ConditionSign,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
