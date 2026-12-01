// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'music.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MusicTrack {

 String get id; String get name; String get audioId; double get volume; bool get loop; int get fadeInMs; int get fadeOutMs;
/// Create a copy of MusicTrack
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MusicTrackCopyWith<MusicTrack> get copyWith => _$MusicTrackCopyWithImpl<MusicTrack>(this as MusicTrack, _$identity);

  /// Serializes this MusicTrack to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MusicTrack;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MusicTrack&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.audioId, _this.audioId) || other.audioId == _this.audioId)&&(identical(other.volume, _this.volume) || other.volume == _this.volume)&&(identical(other.loop, _this.loop) || other.loop == _this.loop)&&(identical(other.fadeInMs, _this.fadeInMs) || other.fadeInMs == _this.fadeInMs)&&(identical(other.fadeOutMs, _this.fadeOutMs) || other.fadeOutMs == _this.fadeOutMs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MusicTrack;
  return Object.hash(runtimeType,_this.id,_this.name,_this.audioId,_this.volume,_this.loop,_this.fadeInMs,_this.fadeOutMs);
}

@override
String toString() {
  final _this = this as MusicTrack;
  return 'MusicTrack(id: ${_this.id}, name: ${_this.name}, audioId: ${_this.audioId}, volume: ${_this.volume}, loop: ${_this.loop}, fadeInMs: ${_this.fadeInMs}, fadeOutMs: ${_this.fadeOutMs})';
}


}

/// @nodoc
abstract mixin class $MusicTrackCopyWith<$Res>  {
  factory $MusicTrackCopyWith(MusicTrack value, $Res Function(MusicTrack) _then) = _$MusicTrackCopyWithImpl;
@useResult
$Res call({
 String id, String name, String audioId, double volume, bool loop, int fadeInMs, int fadeOutMs
});




}
/// @nodoc
class _$MusicTrackCopyWithImpl<$Res>
    implements $MusicTrackCopyWith<$Res> {
  _$MusicTrackCopyWithImpl(this._self, this._then);

  final MusicTrack _self;
  final $Res Function(MusicTrack) _then;

/// Create a copy of MusicTrack
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? audioId = null,Object? volume = null,Object? loop = null,Object? fadeInMs = null,Object? fadeOutMs = null,}) {
  return _then(MusicTrack(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,audioId: null == audioId ? _self.audioId : audioId // ignore: cast_nullable_to_non_nullable
as String,volume: null == volume ? _self.volume : volume // ignore: cast_nullable_to_non_nullable
as double,loop: null == loop ? _self.loop : loop // ignore: cast_nullable_to_non_nullable
as bool,fadeInMs: null == fadeInMs ? _self.fadeInMs : fadeInMs // ignore: cast_nullable_to_non_nullable
as int,fadeOutMs: null == fadeOutMs ? _self.fadeOutMs : fadeOutMs // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [MusicTrack].
extension MusicTrackPatterns on MusicTrack {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MusicTrack value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MusicTrack() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MusicTrack value)  $default,){
final _that = this;
switch (_that) {
case _MusicTrack():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MusicTrack value)?  $default,){
final _that = this;
switch (_that) {
case _MusicTrack() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String audioId,  double volume,  bool loop,  int fadeInMs,  int fadeOutMs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MusicTrack() when $default != null:
return $default(_that.id,_that.name,_that.audioId,_that.volume,_that.loop,_that.fadeInMs,_that.fadeOutMs);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String audioId,  double volume,  bool loop,  int fadeInMs,  int fadeOutMs)  $default,) {final _that = this;
switch (_that) {
case _MusicTrack():
return $default(_that.id,_that.name,_that.audioId,_that.volume,_that.loop,_that.fadeInMs,_that.fadeOutMs);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String audioId,  double volume,  bool loop,  int fadeInMs,  int fadeOutMs)?  $default,) {final _that = this;
switch (_that) {
case _MusicTrack() when $default != null:
return $default(_that.id,_that.name,_that.audioId,_that.volume,_that.loop,_that.fadeInMs,_that.fadeOutMs);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MusicTrack implements MusicTrack {
  const _MusicTrack({required this.id, required this.name, this.audioId = '', this.volume = 1.0, this.loop = true, this.fadeInMs = 1000, this.fadeOutMs = 1000});
  factory _MusicTrack.fromJson(Map<String, dynamic> json) => _$MusicTrackFromJson(json);

@override final  String id;
@override final  String name;
@override@JsonKey() final  String audioId;
@override@JsonKey() final  double volume;
@override@JsonKey() final  bool loop;
@override@JsonKey() final  int fadeInMs;
@override@JsonKey() final  int fadeOutMs;

/// Create a copy of MusicTrack
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MusicTrackCopyWith<_MusicTrack> get copyWith => __$MusicTrackCopyWithImpl<_MusicTrack>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MusicTrackToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MusicTrack&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.audioId, audioId) || other.audioId == audioId)&&(identical(other.volume, volume) || other.volume == volume)&&(identical(other.loop, loop) || other.loop == loop)&&(identical(other.fadeInMs, fadeInMs) || other.fadeInMs == fadeInMs)&&(identical(other.fadeOutMs, fadeOutMs) || other.fadeOutMs == fadeOutMs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,audioId,volume,loop,fadeInMs,fadeOutMs);
}

@override
String toString() {
    return 'MusicTrack(id: $id, name: $name, audioId: $audioId, volume: $volume, loop: $loop, fadeInMs: $fadeInMs, fadeOutMs: $fadeOutMs)';
}


}

/// @nodoc
abstract mixin class _$MusicTrackCopyWith<$Res> implements $MusicTrackCopyWith<$Res> {
  factory _$MusicTrackCopyWith(_MusicTrack value, $Res Function(_MusicTrack) _then) = __$MusicTrackCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String audioId, double volume, bool loop, int fadeInMs, int fadeOutMs
});




}
/// @nodoc
class __$MusicTrackCopyWithImpl<$Res>
    implements _$MusicTrackCopyWith<$Res> {
  __$MusicTrackCopyWithImpl(this._self, this._then);

  final _MusicTrack _self;
  final $Res Function(_MusicTrack) _then;

/// Create a copy of MusicTrack
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? audioId = null,Object? volume = null,Object? loop = null,Object? fadeInMs = null,Object? fadeOutMs = null,}) {
  return _then(_MusicTrack(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,audioId: null == audioId ? _self.audioId : audioId // ignore: cast_nullable_to_non_nullable
as String,volume: null == volume ? _self.volume : volume // ignore: cast_nullable_to_non_nullable
as double,loop: null == loop ? _self.loop : loop // ignore: cast_nullable_to_non_nullable
as bool,fadeInMs: null == fadeInMs ? _self.fadeInMs : fadeInMs // ignore: cast_nullable_to_non_nullable
as int,fadeOutMs: null == fadeOutMs ? _self.fadeOutMs : fadeOutMs // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$ScreenMusic {

 String get audioId; double get volume; bool get loop; int get fadeInMs; int get fadeOutMs;
/// Create a copy of ScreenMusic
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScreenMusicCopyWith<ScreenMusic> get copyWith => _$ScreenMusicCopyWithImpl<ScreenMusic>(this as ScreenMusic, _$identity);

  /// Serializes this ScreenMusic to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ScreenMusic;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScreenMusic&&(identical(other.audioId, _this.audioId) || other.audioId == _this.audioId)&&(identical(other.volume, _this.volume) || other.volume == _this.volume)&&(identical(other.loop, _this.loop) || other.loop == _this.loop)&&(identical(other.fadeInMs, _this.fadeInMs) || other.fadeInMs == _this.fadeInMs)&&(identical(other.fadeOutMs, _this.fadeOutMs) || other.fadeOutMs == _this.fadeOutMs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ScreenMusic;
  return Object.hash(runtimeType,_this.audioId,_this.volume,_this.loop,_this.fadeInMs,_this.fadeOutMs);
}

@override
String toString() {
  final _this = this as ScreenMusic;
  return 'ScreenMusic(audioId: ${_this.audioId}, volume: ${_this.volume}, loop: ${_this.loop}, fadeInMs: ${_this.fadeInMs}, fadeOutMs: ${_this.fadeOutMs})';
}


}

/// @nodoc
abstract mixin class $ScreenMusicCopyWith<$Res>  {
  factory $ScreenMusicCopyWith(ScreenMusic value, $Res Function(ScreenMusic) _then) = _$ScreenMusicCopyWithImpl;
@useResult
$Res call({
 String audioId, double volume, bool loop, int fadeInMs, int fadeOutMs
});




}
/// @nodoc
class _$ScreenMusicCopyWithImpl<$Res>
    implements $ScreenMusicCopyWith<$Res> {
  _$ScreenMusicCopyWithImpl(this._self, this._then);

  final ScreenMusic _self;
  final $Res Function(ScreenMusic) _then;

/// Create a copy of ScreenMusic
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? audioId = null,Object? volume = null,Object? loop = null,Object? fadeInMs = null,Object? fadeOutMs = null,}) {
  return _then(ScreenMusic(
audioId: null == audioId ? _self.audioId : audioId // ignore: cast_nullable_to_non_nullable
as String,volume: null == volume ? _self.volume : volume // ignore: cast_nullable_to_non_nullable
as double,loop: null == loop ? _self.loop : loop // ignore: cast_nullable_to_non_nullable
as bool,fadeInMs: null == fadeInMs ? _self.fadeInMs : fadeInMs // ignore: cast_nullable_to_non_nullable
as int,fadeOutMs: null == fadeOutMs ? _self.fadeOutMs : fadeOutMs // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ScreenMusic].
extension ScreenMusicPatterns on ScreenMusic {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScreenMusic value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScreenMusic() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScreenMusic value)  $default,){
final _that = this;
switch (_that) {
case _ScreenMusic():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScreenMusic value)?  $default,){
final _that = this;
switch (_that) {
case _ScreenMusic() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String audioId,  double volume,  bool loop,  int fadeInMs,  int fadeOutMs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScreenMusic() when $default != null:
return $default(_that.audioId,_that.volume,_that.loop,_that.fadeInMs,_that.fadeOutMs);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String audioId,  double volume,  bool loop,  int fadeInMs,  int fadeOutMs)  $default,) {final _that = this;
switch (_that) {
case _ScreenMusic():
return $default(_that.audioId,_that.volume,_that.loop,_that.fadeInMs,_that.fadeOutMs);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String audioId,  double volume,  bool loop,  int fadeInMs,  int fadeOutMs)?  $default,) {final _that = this;
switch (_that) {
case _ScreenMusic() when $default != null:
return $default(_that.audioId,_that.volume,_that.loop,_that.fadeInMs,_that.fadeOutMs);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ScreenMusic implements ScreenMusic {
  const _ScreenMusic({required this.audioId, this.volume = 1.0, this.loop = true, this.fadeInMs = 500, this.fadeOutMs = 1000});
  factory _ScreenMusic.fromJson(Map<String, dynamic> json) => _$ScreenMusicFromJson(json);

@override final  String audioId;
@override@JsonKey() final  double volume;
@override@JsonKey() final  bool loop;
@override@JsonKey() final  int fadeInMs;
@override@JsonKey() final  int fadeOutMs;

/// Create a copy of ScreenMusic
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScreenMusicCopyWith<_ScreenMusic> get copyWith => __$ScreenMusicCopyWithImpl<_ScreenMusic>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScreenMusicToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScreenMusic&&(identical(other.audioId, audioId) || other.audioId == audioId)&&(identical(other.volume, volume) || other.volume == volume)&&(identical(other.loop, loop) || other.loop == loop)&&(identical(other.fadeInMs, fadeInMs) || other.fadeInMs == fadeInMs)&&(identical(other.fadeOutMs, fadeOutMs) || other.fadeOutMs == fadeOutMs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,audioId,volume,loop,fadeInMs,fadeOutMs);
}

@override
String toString() {
    return 'ScreenMusic(audioId: $audioId, volume: $volume, loop: $loop, fadeInMs: $fadeInMs, fadeOutMs: $fadeOutMs)';
}


}

/// @nodoc
abstract mixin class _$ScreenMusicCopyWith<$Res> implements $ScreenMusicCopyWith<$Res> {
  factory _$ScreenMusicCopyWith(_ScreenMusic value, $Res Function(_ScreenMusic) _then) = __$ScreenMusicCopyWithImpl;
@override @useResult
$Res call({
 String audioId, double volume, bool loop, int fadeInMs, int fadeOutMs
});




}
/// @nodoc
class __$ScreenMusicCopyWithImpl<$Res>
    implements _$ScreenMusicCopyWith<$Res> {
  __$ScreenMusicCopyWithImpl(this._self, this._then);

  final _ScreenMusic _self;
  final $Res Function(_ScreenMusic) _then;

/// Create a copy of ScreenMusic
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? audioId = null,Object? volume = null,Object? loop = null,Object? fadeInMs = null,Object? fadeOutMs = null,}) {
  return _then(_ScreenMusic(
audioId: null == audioId ? _self.audioId : audioId // ignore: cast_nullable_to_non_nullable
as String,volume: null == volume ? _self.volume : volume // ignore: cast_nullable_to_non_nullable
as double,loop: null == loop ? _self.loop : loop // ignore: cast_nullable_to_non_nullable
as bool,fadeInMs: null == fadeInMs ? _self.fadeInMs : fadeInMs // ignore: cast_nullable_to_non_nullable
as int,fadeOutMs: null == fadeOutMs ? _self.fadeOutMs : fadeOutMs // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
