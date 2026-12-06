// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'voting.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$VotingSettings {

/// Whether the story can be played with an audience at all.
 bool get enabled;/// While an audience votes, answers have no timer and wait at the end of
/// their video until decided.
 bool get waitForVotes; VoteDecision get decision; VoteTies get ties;
/// Create a copy of VotingSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VotingSettingsCopyWith<VotingSettings> get copyWith => _$VotingSettingsCopyWithImpl<VotingSettings>(this as VotingSettings, _$identity);

  /// Serializes this VotingSettings to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as VotingSettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VotingSettings&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&(identical(other.waitForVotes, _this.waitForVotes) || other.waitForVotes == _this.waitForVotes)&&(identical(other.decision, _this.decision) || other.decision == _this.decision)&&(identical(other.ties, _this.ties) || other.ties == _this.ties));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as VotingSettings;
  return Object.hash(runtimeType,_this.enabled,_this.waitForVotes,_this.decision,_this.ties);
}

@override
String toString() {
  final _this = this as VotingSettings;
  return 'VotingSettings(enabled: ${_this.enabled}, waitForVotes: ${_this.waitForVotes}, decision: ${_this.decision}, ties: ${_this.ties})';
}


}

/// @nodoc
abstract mixin class $VotingSettingsCopyWith<$Res>  {
  factory $VotingSettingsCopyWith(VotingSettings value, $Res Function(VotingSettings) _then) = _$VotingSettingsCopyWithImpl;
@useResult
$Res call({
 bool enabled, bool waitForVotes, VoteDecision decision, VoteTies ties
});




}
/// @nodoc
class _$VotingSettingsCopyWithImpl<$Res>
    implements $VotingSettingsCopyWith<$Res> {
  _$VotingSettingsCopyWithImpl(this._self, this._then);

  final VotingSettings _self;
  final $Res Function(VotingSettings) _then;

/// Create a copy of VotingSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enabled = null,Object? waitForVotes = null,Object? decision = null,Object? ties = null,}) {
  return _then(VotingSettings(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,waitForVotes: null == waitForVotes ? _self.waitForVotes : waitForVotes // ignore: cast_nullable_to_non_nullable
as bool,decision: null == decision ? _self.decision : decision // ignore: cast_nullable_to_non_nullable
as VoteDecision,ties: null == ties ? _self.ties : ties // ignore: cast_nullable_to_non_nullable
as VoteTies,
  ));
}

}


/// Adds pattern-matching-related methods to [VotingSettings].
extension VotingSettingsPatterns on VotingSettings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VotingSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VotingSettings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VotingSettings value)  $default,){
final _that = this;
switch (_that) {
case _VotingSettings():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VotingSettings value)?  $default,){
final _that = this;
switch (_that) {
case _VotingSettings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool enabled,  bool waitForVotes,  VoteDecision decision,  VoteTies ties)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VotingSettings() when $default != null:
return $default(_that.enabled,_that.waitForVotes,_that.decision,_that.ties);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool enabled,  bool waitForVotes,  VoteDecision decision,  VoteTies ties)  $default,) {final _that = this;
switch (_that) {
case _VotingSettings():
return $default(_that.enabled,_that.waitForVotes,_that.decision,_that.ties);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool enabled,  bool waitForVotes,  VoteDecision decision,  VoteTies ties)?  $default,) {final _that = this;
switch (_that) {
case _VotingSettings() when $default != null:
return $default(_that.enabled,_that.waitForVotes,_that.decision,_that.ties);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _VotingSettings implements VotingSettings {
  const _VotingSettings({this.enabled = false, this.waitForVotes = true, this.decision = VoteDecision.everyoneVoted, this.ties = VoteTies.automatic});
  factory _VotingSettings.fromJson(Map<String, dynamic> json) => _$VotingSettingsFromJson(json);

/// Whether the story can be played with an audience at all.
@override@JsonKey() final  bool enabled;
/// While an audience votes, answers have no timer and wait at the end of
/// their video until decided.
@override@JsonKey() final  bool waitForVotes;
@override@JsonKey() final  VoteDecision decision;
@override@JsonKey() final  VoteTies ties;

/// Create a copy of VotingSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VotingSettingsCopyWith<_VotingSettings> get copyWith => __$VotingSettingsCopyWithImpl<_VotingSettings>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VotingSettingsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VotingSettings&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.waitForVotes, waitForVotes) || other.waitForVotes == waitForVotes)&&(identical(other.decision, decision) || other.decision == decision)&&(identical(other.ties, ties) || other.ties == ties));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,enabled,waitForVotes,decision,ties);
}

@override
String toString() {
    return 'VotingSettings(enabled: $enabled, waitForVotes: $waitForVotes, decision: $decision, ties: $ties)';
}


}

/// @nodoc
abstract mixin class _$VotingSettingsCopyWith<$Res> implements $VotingSettingsCopyWith<$Res> {
  factory _$VotingSettingsCopyWith(_VotingSettings value, $Res Function(_VotingSettings) _then) = __$VotingSettingsCopyWithImpl;
@override @useResult
$Res call({
 bool enabled, bool waitForVotes, VoteDecision decision, VoteTies ties
});




}
/// @nodoc
class __$VotingSettingsCopyWithImpl<$Res>
    implements _$VotingSettingsCopyWith<$Res> {
  __$VotingSettingsCopyWithImpl(this._self, this._then);

  final _VotingSettings _self;
  final $Res Function(_VotingSettings) _then;

/// Create a copy of VotingSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? enabled = null,Object? waitForVotes = null,Object? decision = null,Object? ties = null,}) {
  return _then(_VotingSettings(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,waitForVotes: null == waitForVotes ? _self.waitForVotes : waitForVotes // ignore: cast_nullable_to_non_nullable
as bool,decision: null == decision ? _self.decision : decision // ignore: cast_nullable_to_non_nullable
as VoteDecision,ties: null == ties ? _self.ties : ties // ignore: cast_nullable_to_non_nullable
as VoteTies,
  ));
}


}

// dart format on
