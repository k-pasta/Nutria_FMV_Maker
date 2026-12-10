// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'variable.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
Variable _$VariableFromJson(
  Map<String, dynamic> json
) {
        switch (json['type']) {
                  case 'boolean':
          return BoolVariable.fromJson(
            json
          );
                case 'number':
          return NumberVariable.fromJson(
            json
          );
                case 'string':
          return TextVariable.fromJson(
            json
          );
                case 'list':
          return ListVariable.fromJson(
            json
          );
        
          default:
            throw CheckedFromJsonException(
  json,
  'type',
  'Variable',
  'Invalid union type "${json['type']}"!'
);
        }
      
}

/// @nodoc
mixin _$Variable {

 String get id; String get name; Object get initial;
/// Create a copy of Variable
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VariableCopyWith<Variable> get copyWith => _$VariableCopyWithImpl<Variable>(this as Variable, _$identity);

  /// Serializes this Variable to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Variable;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Variable&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&const DeepCollectionEquality().equals(other.initial, _this.initial));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Variable;
  return Object.hash(runtimeType,_this.id,_this.name,const DeepCollectionEquality().hash(_this.initial));
}

@override
String toString() {
  final _this = this as Variable;
  return 'Variable(id: ${_this.id}, name: ${_this.name}, initial: ${_this.initial})';
}


}

/// @nodoc
abstract mixin class $VariableCopyWith<$Res>  {
  factory $VariableCopyWith(Variable value, $Res Function(Variable) _then) = _$VariableCopyWithImpl;
@useResult
$Res call({
 String id, String name
});




}
/// @nodoc
class _$VariableCopyWithImpl<$Res>
    implements $VariableCopyWith<$Res> {
  _$VariableCopyWithImpl(this._self, this._then);

  final Variable _self;
  final $Res Function(Variable) _then;

/// Create a copy of Variable
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Variable].
extension VariablePatterns on Variable {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( BoolVariable value)?  boolean,TResult Function( NumberVariable value)?  number,TResult Function( TextVariable value)?  string,TResult Function( ListVariable value)?  list,required TResult orElse(),}){
final _that = this;
switch (_that) {
case BoolVariable() when boolean != null:
return boolean(_that);case NumberVariable() when number != null:
return number(_that);case TextVariable() when string != null:
return string(_that);case ListVariable() when list != null:
return list(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( BoolVariable value)  boolean,required TResult Function( NumberVariable value)  number,required TResult Function( TextVariable value)  string,required TResult Function( ListVariable value)  list,}){
final _that = this;
switch (_that) {
case BoolVariable():
return boolean(_that);case NumberVariable():
return number(_that);case TextVariable():
return string(_that);case ListVariable():
return list(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( BoolVariable value)?  boolean,TResult? Function( NumberVariable value)?  number,TResult? Function( TextVariable value)?  string,TResult? Function( ListVariable value)?  list,}){
final _that = this;
switch (_that) {
case BoolVariable() when boolean != null:
return boolean(_that);case NumberVariable() when number != null:
return number(_that);case TextVariable() when string != null:
return string(_that);case ListVariable() when list != null:
return list(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String id,  String name,  bool initial)?  boolean,TResult Function( String id,  String name,  double initial,  double? min,  double? max)?  number,TResult Function( String id,  String name,  String initial)?  string,TResult Function( String id,  String name,  List<String> initial)?  list,required TResult orElse(),}) {final _that = this;
switch (_that) {
case BoolVariable() when boolean != null:
return boolean(_that.id,_that.name,_that.initial);case NumberVariable() when number != null:
return number(_that.id,_that.name,_that.initial,_that.min,_that.max);case TextVariable() when string != null:
return string(_that.id,_that.name,_that.initial);case ListVariable() when list != null:
return list(_that.id,_that.name,_that.initial);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String id,  String name,  bool initial)  boolean,required TResult Function( String id,  String name,  double initial,  double? min,  double? max)  number,required TResult Function( String id,  String name,  String initial)  string,required TResult Function( String id,  String name,  List<String> initial)  list,}) {final _that = this;
switch (_that) {
case BoolVariable():
return boolean(_that.id,_that.name,_that.initial);case NumberVariable():
return number(_that.id,_that.name,_that.initial,_that.min,_that.max);case TextVariable():
return string(_that.id,_that.name,_that.initial);case ListVariable():
return list(_that.id,_that.name,_that.initial);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String id,  String name,  bool initial)?  boolean,TResult? Function( String id,  String name,  double initial,  double? min,  double? max)?  number,TResult? Function( String id,  String name,  String initial)?  string,TResult? Function( String id,  String name,  List<String> initial)?  list,}) {final _that = this;
switch (_that) {
case BoolVariable() when boolean != null:
return boolean(_that.id,_that.name,_that.initial);case NumberVariable() when number != null:
return number(_that.id,_that.name,_that.initial,_that.min,_that.max);case TextVariable() when string != null:
return string(_that.id,_that.name,_that.initial);case ListVariable() when list != null:
return list(_that.id,_that.name,_that.initial);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class BoolVariable extends Variable {
  const BoolVariable({required this.id, required this.name, this.initial = false,  String? $type}): $type = $type ?? 'boolean',super._();
  factory BoolVariable.fromJson(Map<String, dynamic> json) => _$BoolVariableFromJson(json);

@override final  String id;
@override final  String name;
@override@JsonKey() final  bool initial;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of Variable
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BoolVariableCopyWith<BoolVariable> get copyWith => _$BoolVariableCopyWithImpl<BoolVariable>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BoolVariableToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BoolVariable&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.initial, initial) || other.initial == initial));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,initial);
}

@override
String toString() {
    return 'Variable.boolean(id: $id, name: $name, initial: $initial)';
}


}

/// @nodoc
abstract mixin class $BoolVariableCopyWith<$Res> implements $VariableCopyWith<$Res> {
  factory $BoolVariableCopyWith(BoolVariable value, $Res Function(BoolVariable) _then) = _$BoolVariableCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, bool initial
});




}
/// @nodoc
class _$BoolVariableCopyWithImpl<$Res>
    implements $BoolVariableCopyWith<$Res> {
  _$BoolVariableCopyWithImpl(this._self, this._then);

  final BoolVariable _self;
  final $Res Function(BoolVariable) _then;

/// Create a copy of Variable
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? initial = null,}) {
  return _then(BoolVariable(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,initial: null == initial ? _self.initial : initial // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
@JsonSerializable()

class NumberVariable extends Variable {
  const NumberVariable({required this.id, required this.name, this.initial = 0.0, this.min, this.max,  String? $type}): $type = $type ?? 'number',super._();
  factory NumberVariable.fromJson(Map<String, dynamic> json) => _$NumberVariableFromJson(json);

@override final  String id;
@override final  String name;
@override@JsonKey() final  double initial;
/// Lowest and highest allowed value; `null` means no limit.
 final  double? min;
 final  double? max;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of Variable
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NumberVariableCopyWith<NumberVariable> get copyWith => _$NumberVariableCopyWithImpl<NumberVariable>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NumberVariableToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NumberVariable&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.initial, initial) || other.initial == initial)&&(identical(other.min, min) || other.min == min)&&(identical(other.max, max) || other.max == max));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,initial,min,max);
}

@override
String toString() {
    return 'Variable.number(id: $id, name: $name, initial: $initial, min: $min, max: $max)';
}


}

/// @nodoc
abstract mixin class $NumberVariableCopyWith<$Res> implements $VariableCopyWith<$Res> {
  factory $NumberVariableCopyWith(NumberVariable value, $Res Function(NumberVariable) _then) = _$NumberVariableCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, double initial, double? min, double? max
});




}
/// @nodoc
class _$NumberVariableCopyWithImpl<$Res>
    implements $NumberVariableCopyWith<$Res> {
  _$NumberVariableCopyWithImpl(this._self, this._then);

  final NumberVariable _self;
  final $Res Function(NumberVariable) _then;

/// Create a copy of Variable
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? initial = null,Object? min = freezed,Object? max = freezed,}) {
  return _then(NumberVariable(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,initial: null == initial ? _self.initial : initial // ignore: cast_nullable_to_non_nullable
as double,min: freezed == min ? _self.min : min // ignore: cast_nullable_to_non_nullable
as double?,max: freezed == max ? _self.max : max // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class TextVariable extends Variable {
  const TextVariable({required this.id, required this.name, this.initial = '',  String? $type}): $type = $type ?? 'string',super._();
  factory TextVariable.fromJson(Map<String, dynamic> json) => _$TextVariableFromJson(json);

@override final  String id;
@override final  String name;
@override@JsonKey() final  String initial;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of Variable
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TextVariableCopyWith<TextVariable> get copyWith => _$TextVariableCopyWithImpl<TextVariable>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TextVariableToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TextVariable&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.initial, initial) || other.initial == initial));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,initial);
}

@override
String toString() {
    return 'Variable.string(id: $id, name: $name, initial: $initial)';
}


}

/// @nodoc
abstract mixin class $TextVariableCopyWith<$Res> implements $VariableCopyWith<$Res> {
  factory $TextVariableCopyWith(TextVariable value, $Res Function(TextVariable) _then) = _$TextVariableCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String initial
});




}
/// @nodoc
class _$TextVariableCopyWithImpl<$Res>
    implements $TextVariableCopyWith<$Res> {
  _$TextVariableCopyWithImpl(this._self, this._then);

  final TextVariable _self;
  final $Res Function(TextVariable) _then;

/// Create a copy of Variable
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? initial = null,}) {
  return _then(TextVariable(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,initial: null == initial ? _self.initial : initial // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
@JsonSerializable()

class ListVariable extends Variable {
  const ListVariable({required this.id, required this.name,  List<String> initial = const <String>[],  String? $type}): _initial = initial,$type = $type ?? 'list',super._();
  factory ListVariable.fromJson(Map<String, dynamic> json) => _$ListVariableFromJson(json);

@override final  String id;
@override final  String name;
 final  List<String> _initial;
@override@JsonKey() List<String> get initial {
  if (_initial is EqualUnmodifiableListView) return _initial;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_initial);
}


@JsonKey(name: 'type')
final String $type;


/// Create a copy of Variable
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListVariableCopyWith<ListVariable> get copyWith => _$ListVariableCopyWithImpl<ListVariable>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ListVariableToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ListVariable&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other.initial, _initial));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,const DeepCollectionEquality().hash(_initial));
}

@override
String toString() {
    return 'Variable.list(id: $id, name: $name, initial: $initial)';
}


}

/// @nodoc
abstract mixin class $ListVariableCopyWith<$Res> implements $VariableCopyWith<$Res> {
  factory $ListVariableCopyWith(ListVariable value, $Res Function(ListVariable) _then) = _$ListVariableCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, List<String> initial
});




}
/// @nodoc
class _$ListVariableCopyWithImpl<$Res>
    implements $ListVariableCopyWith<$Res> {
  _$ListVariableCopyWithImpl(this._self, this._then);

  final ListVariable _self;
  final $Res Function(ListVariable) _then;

/// Create a copy of Variable
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? initial = null,}) {
  return _then(ListVariable(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,initial: null == initial ? _self._initial : initial // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
