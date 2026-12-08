// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'screen.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ScreenStyle {

 String get id; String get name;/// Text height, as a fraction of the screen height.
 double get fontSize; bool get bold;/// An imported font file; else [builtInFont].
 String? get fontId;/// One of the fonts both apps ship (a key of `kFmvBuiltInFonts`), or
/// `null` for the Player's own.
 String? get builtInFont;/// ARGB.
 int get textColor; int get backgroundColor;/// 0 (no background) to 1.
 double get backgroundOpacity;/// Corner radius, as a fraction of the screen height.
 double get radius;/// Space around the text, as a fraction of the screen height.
 double get padding;/// Blur of what's behind the background, as a fraction of the screen
/// height (0 for none).
 double get blur;
/// Create a copy of ScreenStyle
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScreenStyleCopyWith<ScreenStyle> get copyWith => _$ScreenStyleCopyWithImpl<ScreenStyle>(this as ScreenStyle, _$identity);

  /// Serializes this ScreenStyle to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ScreenStyle;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScreenStyle&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.fontSize, _this.fontSize) || other.fontSize == _this.fontSize)&&(identical(other.bold, _this.bold) || other.bold == _this.bold)&&(identical(other.fontId, _this.fontId) || other.fontId == _this.fontId)&&(identical(other.builtInFont, _this.builtInFont) || other.builtInFont == _this.builtInFont)&&(identical(other.textColor, _this.textColor) || other.textColor == _this.textColor)&&(identical(other.backgroundColor, _this.backgroundColor) || other.backgroundColor == _this.backgroundColor)&&(identical(other.backgroundOpacity, _this.backgroundOpacity) || other.backgroundOpacity == _this.backgroundOpacity)&&(identical(other.radius, _this.radius) || other.radius == _this.radius)&&(identical(other.padding, _this.padding) || other.padding == _this.padding)&&(identical(other.blur, _this.blur) || other.blur == _this.blur));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ScreenStyle;
  return Object.hash(runtimeType,_this.id,_this.name,_this.fontSize,_this.bold,_this.fontId,_this.builtInFont,_this.textColor,_this.backgroundColor,_this.backgroundOpacity,_this.radius,_this.padding,_this.blur);
}

@override
String toString() {
  final _this = this as ScreenStyle;
  return 'ScreenStyle(id: ${_this.id}, name: ${_this.name}, fontSize: ${_this.fontSize}, bold: ${_this.bold}, fontId: ${_this.fontId}, builtInFont: ${_this.builtInFont}, textColor: ${_this.textColor}, backgroundColor: ${_this.backgroundColor}, backgroundOpacity: ${_this.backgroundOpacity}, radius: ${_this.radius}, padding: ${_this.padding}, blur: ${_this.blur})';
}


}

/// @nodoc
abstract mixin class $ScreenStyleCopyWith<$Res>  {
  factory $ScreenStyleCopyWith(ScreenStyle value, $Res Function(ScreenStyle) _then) = _$ScreenStyleCopyWithImpl;
@useResult
$Res call({
 String id, String name, double fontSize, bool bold, String? fontId, String? builtInFont, int textColor, int backgroundColor, double backgroundOpacity, double radius, double padding, double blur
});




}
/// @nodoc
class _$ScreenStyleCopyWithImpl<$Res>
    implements $ScreenStyleCopyWith<$Res> {
  _$ScreenStyleCopyWithImpl(this._self, this._then);

  final ScreenStyle _self;
  final $Res Function(ScreenStyle) _then;

/// Create a copy of ScreenStyle
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? fontSize = null,Object? bold = null,Object? fontId = freezed,Object? builtInFont = freezed,Object? textColor = null,Object? backgroundColor = null,Object? backgroundOpacity = null,Object? radius = null,Object? padding = null,Object? blur = null,}) {
  return _then(ScreenStyle(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,fontSize: null == fontSize ? _self.fontSize : fontSize // ignore: cast_nullable_to_non_nullable
as double,bold: null == bold ? _self.bold : bold // ignore: cast_nullable_to_non_nullable
as bool,fontId: freezed == fontId ? _self.fontId : fontId // ignore: cast_nullable_to_non_nullable
as String?,builtInFont: freezed == builtInFont ? _self.builtInFont : builtInFont // ignore: cast_nullable_to_non_nullable
as String?,textColor: null == textColor ? _self.textColor : textColor // ignore: cast_nullable_to_non_nullable
as int,backgroundColor: null == backgroundColor ? _self.backgroundColor : backgroundColor // ignore: cast_nullable_to_non_nullable
as int,backgroundOpacity: null == backgroundOpacity ? _self.backgroundOpacity : backgroundOpacity // ignore: cast_nullable_to_non_nullable
as double,radius: null == radius ? _self.radius : radius // ignore: cast_nullable_to_non_nullable
as double,padding: null == padding ? _self.padding : padding // ignore: cast_nullable_to_non_nullable
as double,blur: null == blur ? _self.blur : blur // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [ScreenStyle].
extension ScreenStylePatterns on ScreenStyle {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScreenStyle value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScreenStyle() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScreenStyle value)  $default,){
final _that = this;
switch (_that) {
case _ScreenStyle():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScreenStyle value)?  $default,){
final _that = this;
switch (_that) {
case _ScreenStyle() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  double fontSize,  bool bold,  String? fontId,  String? builtInFont,  int textColor,  int backgroundColor,  double backgroundOpacity,  double radius,  double padding,  double blur)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScreenStyle() when $default != null:
return $default(_that.id,_that.name,_that.fontSize,_that.bold,_that.fontId,_that.builtInFont,_that.textColor,_that.backgroundColor,_that.backgroundOpacity,_that.radius,_that.padding,_that.blur);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  double fontSize,  bool bold,  String? fontId,  String? builtInFont,  int textColor,  int backgroundColor,  double backgroundOpacity,  double radius,  double padding,  double blur)  $default,) {final _that = this;
switch (_that) {
case _ScreenStyle():
return $default(_that.id,_that.name,_that.fontSize,_that.bold,_that.fontId,_that.builtInFont,_that.textColor,_that.backgroundColor,_that.backgroundOpacity,_that.radius,_that.padding,_that.blur);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  double fontSize,  bool bold,  String? fontId,  String? builtInFont,  int textColor,  int backgroundColor,  double backgroundOpacity,  double radius,  double padding,  double blur)?  $default,) {final _that = this;
switch (_that) {
case _ScreenStyle() when $default != null:
return $default(_that.id,_that.name,_that.fontSize,_that.bold,_that.fontId,_that.builtInFont,_that.textColor,_that.backgroundColor,_that.backgroundOpacity,_that.radius,_that.padding,_that.blur);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ScreenStyle implements ScreenStyle {
  const _ScreenStyle({required this.id, required this.name, this.fontSize = 0.05, this.bold = false, this.fontId, this.builtInFont, this.textColor = 0xFFFFFFFF, this.backgroundColor = 0xFF000000, this.backgroundOpacity = 0.0, this.radius = 0.0, this.padding = 0.01, this.blur = 0.0});
  factory _ScreenStyle.fromJson(Map<String, dynamic> json) => _$ScreenStyleFromJson(json);

@override final  String id;
@override final  String name;
/// Text height, as a fraction of the screen height.
@override@JsonKey() final  double fontSize;
@override@JsonKey() final  bool bold;
/// An imported font file; else [builtInFont].
@override final  String? fontId;
/// One of the fonts both apps ship (a key of `kFmvBuiltInFonts`), or
/// `null` for the Player's own.
@override final  String? builtInFont;
/// ARGB.
@override@JsonKey() final  int textColor;
@override@JsonKey() final  int backgroundColor;
/// 0 (no background) to 1.
@override@JsonKey() final  double backgroundOpacity;
/// Corner radius, as a fraction of the screen height.
@override@JsonKey() final  double radius;
/// Space around the text, as a fraction of the screen height.
@override@JsonKey() final  double padding;
/// Blur of what's behind the background, as a fraction of the screen
/// height (0 for none).
@override@JsonKey() final  double blur;

/// Create a copy of ScreenStyle
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScreenStyleCopyWith<_ScreenStyle> get copyWith => __$ScreenStyleCopyWithImpl<_ScreenStyle>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScreenStyleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScreenStyle&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.fontSize, fontSize) || other.fontSize == fontSize)&&(identical(other.bold, bold) || other.bold == bold)&&(identical(other.fontId, fontId) || other.fontId == fontId)&&(identical(other.builtInFont, builtInFont) || other.builtInFont == builtInFont)&&(identical(other.textColor, textColor) || other.textColor == textColor)&&(identical(other.backgroundColor, backgroundColor) || other.backgroundColor == backgroundColor)&&(identical(other.backgroundOpacity, backgroundOpacity) || other.backgroundOpacity == backgroundOpacity)&&(identical(other.radius, radius) || other.radius == radius)&&(identical(other.padding, padding) || other.padding == padding)&&(identical(other.blur, blur) || other.blur == blur));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,fontSize,bold,fontId,builtInFont,textColor,backgroundColor,backgroundOpacity,radius,padding,blur);
}

@override
String toString() {
    return 'ScreenStyle(id: $id, name: $name, fontSize: $fontSize, bold: $bold, fontId: $fontId, builtInFont: $builtInFont, textColor: $textColor, backgroundColor: $backgroundColor, backgroundOpacity: $backgroundOpacity, radius: $radius, padding: $padding, blur: $blur)';
}


}

/// @nodoc
abstract mixin class _$ScreenStyleCopyWith<$Res> implements $ScreenStyleCopyWith<$Res> {
  factory _$ScreenStyleCopyWith(_ScreenStyle value, $Res Function(_ScreenStyle) _then) = __$ScreenStyleCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, double fontSize, bool bold, String? fontId, String? builtInFont, int textColor, int backgroundColor, double backgroundOpacity, double radius, double padding, double blur
});




}
/// @nodoc
class __$ScreenStyleCopyWithImpl<$Res>
    implements _$ScreenStyleCopyWith<$Res> {
  __$ScreenStyleCopyWithImpl(this._self, this._then);

  final _ScreenStyle _self;
  final $Res Function(_ScreenStyle) _then;

/// Create a copy of ScreenStyle
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? fontSize = null,Object? bold = null,Object? fontId = freezed,Object? builtInFont = freezed,Object? textColor = null,Object? backgroundColor = null,Object? backgroundOpacity = null,Object? radius = null,Object? padding = null,Object? blur = null,}) {
  return _then(_ScreenStyle(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,fontSize: null == fontSize ? _self.fontSize : fontSize // ignore: cast_nullable_to_non_nullable
as double,bold: null == bold ? _self.bold : bold // ignore: cast_nullable_to_non_nullable
as bool,fontId: freezed == fontId ? _self.fontId : fontId // ignore: cast_nullable_to_non_nullable
as String?,builtInFont: freezed == builtInFont ? _self.builtInFont : builtInFont // ignore: cast_nullable_to_non_nullable
as String?,textColor: null == textColor ? _self.textColor : textColor // ignore: cast_nullable_to_non_nullable
as int,backgroundColor: null == backgroundColor ? _self.backgroundColor : backgroundColor // ignore: cast_nullable_to_non_nullable
as int,backgroundOpacity: null == backgroundOpacity ? _self.backgroundOpacity : backgroundOpacity // ignore: cast_nullable_to_non_nullable
as double,radius: null == radius ? _self.radius : radius // ignore: cast_nullable_to_non_nullable
as double,padding: null == padding ? _self.padding : padding // ignore: cast_nullable_to_non_nullable
as double,blur: null == blur ? _self.blur : blur // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$ScreenElement {

 String get id; ScreenElementKind get kind; double get x; double get y; double get width;/// The style, or `null` for the default of its kind.
 String? get styleId;/// Text instead of the default (the project title, "Start", …).
 String? get text;/// [ScreenElementKind.choices] and [ScreenElementKind.saves]: the space
/// between entries, as a fraction of the screen height.
 double get gap;/// [ScreenElementKind.choices]: how the answers are laid out.
 FmvChoiceLayout get layout;/// [ScreenElementKind.timer]: how the bar runs down, and how thick it
/// is (a fraction of the screen height).
 FmvTimerMode get timerMode; double get thickness;/// [ScreenElementKind.choices] as a pie: how far it's turned, in
/// degrees (0 to 180).
 double get rotation;/// [ScreenElementKind.credits]: what it opens, an imported video's id
/// or a credits screen's id; `null` until linked (an export problem).
 String? get linkId;/// [ScreenElementKind.image]: the imported image it shows; `null` shows
/// nothing in the Player.
 String? get imageId;
/// Create a copy of ScreenElement
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScreenElementCopyWith<ScreenElement> get copyWith => _$ScreenElementCopyWithImpl<ScreenElement>(this as ScreenElement, _$identity);

  /// Serializes this ScreenElement to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ScreenElement;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScreenElement&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.x, _this.x) || other.x == _this.x)&&(identical(other.y, _this.y) || other.y == _this.y)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.styleId, _this.styleId) || other.styleId == _this.styleId)&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.gap, _this.gap) || other.gap == _this.gap)&&(identical(other.layout, _this.layout) || other.layout == _this.layout)&&(identical(other.timerMode, _this.timerMode) || other.timerMode == _this.timerMode)&&(identical(other.thickness, _this.thickness) || other.thickness == _this.thickness)&&(identical(other.rotation, _this.rotation) || other.rotation == _this.rotation)&&(identical(other.linkId, _this.linkId) || other.linkId == _this.linkId)&&(identical(other.imageId, _this.imageId) || other.imageId == _this.imageId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ScreenElement;
  return Object.hash(runtimeType,_this.id,_this.kind,_this.x,_this.y,_this.width,_this.styleId,_this.text,_this.gap,_this.layout,_this.timerMode,_this.thickness,_this.rotation,_this.linkId,_this.imageId);
}

@override
String toString() {
  final _this = this as ScreenElement;
  return 'ScreenElement(id: ${_this.id}, kind: ${_this.kind}, x: ${_this.x}, y: ${_this.y}, width: ${_this.width}, styleId: ${_this.styleId}, text: ${_this.text}, gap: ${_this.gap}, layout: ${_this.layout}, timerMode: ${_this.timerMode}, thickness: ${_this.thickness}, rotation: ${_this.rotation}, linkId: ${_this.linkId}, imageId: ${_this.imageId})';
}


}

/// @nodoc
abstract mixin class $ScreenElementCopyWith<$Res>  {
  factory $ScreenElementCopyWith(ScreenElement value, $Res Function(ScreenElement) _then) = _$ScreenElementCopyWithImpl;
@useResult
$Res call({
 String id, ScreenElementKind kind, double x, double y, double width, String? styleId, String? text, double gap, FmvChoiceLayout layout, FmvTimerMode timerMode, double thickness, double rotation, String? linkId, String? imageId
});




}
/// @nodoc
class _$ScreenElementCopyWithImpl<$Res>
    implements $ScreenElementCopyWith<$Res> {
  _$ScreenElementCopyWithImpl(this._self, this._then);

  final ScreenElement _self;
  final $Res Function(ScreenElement) _then;

/// Create a copy of ScreenElement
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? kind = null,Object? x = null,Object? y = null,Object? width = null,Object? styleId = freezed,Object? text = freezed,Object? gap = null,Object? layout = null,Object? timerMode = null,Object? thickness = null,Object? rotation = null,Object? linkId = freezed,Object? imageId = freezed,}) {
  return _then(ScreenElement(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ScreenElementKind,x: null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double,y: null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double,styleId: freezed == styleId ? _self.styleId : styleId // ignore: cast_nullable_to_non_nullable
as String?,text: freezed == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String?,gap: null == gap ? _self.gap : gap // ignore: cast_nullable_to_non_nullable
as double,layout: null == layout ? _self.layout : layout // ignore: cast_nullable_to_non_nullable
as FmvChoiceLayout,timerMode: null == timerMode ? _self.timerMode : timerMode // ignore: cast_nullable_to_non_nullable
as FmvTimerMode,thickness: null == thickness ? _self.thickness : thickness // ignore: cast_nullable_to_non_nullable
as double,rotation: null == rotation ? _self.rotation : rotation // ignore: cast_nullable_to_non_nullable
as double,linkId: freezed == linkId ? _self.linkId : linkId // ignore: cast_nullable_to_non_nullable
as String?,imageId: freezed == imageId ? _self.imageId : imageId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ScreenElement].
extension ScreenElementPatterns on ScreenElement {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScreenElement value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScreenElement() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScreenElement value)  $default,){
final _that = this;
switch (_that) {
case _ScreenElement():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScreenElement value)?  $default,){
final _that = this;
switch (_that) {
case _ScreenElement() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  ScreenElementKind kind,  double x,  double y,  double width,  String? styleId,  String? text,  double gap,  FmvChoiceLayout layout,  FmvTimerMode timerMode,  double thickness,  double rotation,  String? linkId,  String? imageId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScreenElement() when $default != null:
return $default(_that.id,_that.kind,_that.x,_that.y,_that.width,_that.styleId,_that.text,_that.gap,_that.layout,_that.timerMode,_that.thickness,_that.rotation,_that.linkId,_that.imageId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  ScreenElementKind kind,  double x,  double y,  double width,  String? styleId,  String? text,  double gap,  FmvChoiceLayout layout,  FmvTimerMode timerMode,  double thickness,  double rotation,  String? linkId,  String? imageId)  $default,) {final _that = this;
switch (_that) {
case _ScreenElement():
return $default(_that.id,_that.kind,_that.x,_that.y,_that.width,_that.styleId,_that.text,_that.gap,_that.layout,_that.timerMode,_that.thickness,_that.rotation,_that.linkId,_that.imageId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  ScreenElementKind kind,  double x,  double y,  double width,  String? styleId,  String? text,  double gap,  FmvChoiceLayout layout,  FmvTimerMode timerMode,  double thickness,  double rotation,  String? linkId,  String? imageId)?  $default,) {final _that = this;
switch (_that) {
case _ScreenElement() when $default != null:
return $default(_that.id,_that.kind,_that.x,_that.y,_that.width,_that.styleId,_that.text,_that.gap,_that.layout,_that.timerMode,_that.thickness,_that.rotation,_that.linkId,_that.imageId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ScreenElement implements ScreenElement {
  const _ScreenElement({required this.id, required this.kind, this.x = 0.5, this.y = 0.5, this.width = 0.3, this.styleId, this.text, this.gap = 0.015, this.layout = FmvChoiceLayout.vertical, this.timerMode = FmvTimerMode.toStart, this.thickness = 0.012, this.rotation = 0.0, this.linkId, this.imageId});
  factory _ScreenElement.fromJson(Map<String, dynamic> json) => _$ScreenElementFromJson(json);

@override final  String id;
@override final  ScreenElementKind kind;
@override@JsonKey() final  double x;
@override@JsonKey() final  double y;
@override@JsonKey() final  double width;
/// The style, or `null` for the default of its kind.
@override final  String? styleId;
/// Text instead of the default (the project title, "Start", …).
@override final  String? text;
/// [ScreenElementKind.choices] and [ScreenElementKind.saves]: the space
/// between entries, as a fraction of the screen height.
@override@JsonKey() final  double gap;
/// [ScreenElementKind.choices]: how the answers are laid out.
@override@JsonKey() final  FmvChoiceLayout layout;
/// [ScreenElementKind.timer]: how the bar runs down, and how thick it
/// is (a fraction of the screen height).
@override@JsonKey() final  FmvTimerMode timerMode;
@override@JsonKey() final  double thickness;
/// [ScreenElementKind.choices] as a pie: how far it's turned, in
/// degrees (0 to 180).
@override@JsonKey() final  double rotation;
/// [ScreenElementKind.credits]: what it opens, an imported video's id
/// or a credits screen's id; `null` until linked (an export problem).
@override final  String? linkId;
/// [ScreenElementKind.image]: the imported image it shows; `null` shows
/// nothing in the Player.
@override final  String? imageId;

/// Create a copy of ScreenElement
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScreenElementCopyWith<_ScreenElement> get copyWith => __$ScreenElementCopyWithImpl<_ScreenElement>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScreenElementToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScreenElement&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.x, x) || other.x == x)&&(identical(other.y, y) || other.y == y)&&(identical(other.width, width) || other.width == width)&&(identical(other.styleId, styleId) || other.styleId == styleId)&&(identical(other.text, text) || other.text == text)&&(identical(other.gap, gap) || other.gap == gap)&&(identical(other.layout, layout) || other.layout == layout)&&(identical(other.timerMode, timerMode) || other.timerMode == timerMode)&&(identical(other.thickness, thickness) || other.thickness == thickness)&&(identical(other.rotation, rotation) || other.rotation == rotation)&&(identical(other.linkId, linkId) || other.linkId == linkId)&&(identical(other.imageId, imageId) || other.imageId == imageId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,kind,x,y,width,styleId,text,gap,layout,timerMode,thickness,rotation,linkId,imageId);
}

@override
String toString() {
    return 'ScreenElement(id: $id, kind: $kind, x: $x, y: $y, width: $width, styleId: $styleId, text: $text, gap: $gap, layout: $layout, timerMode: $timerMode, thickness: $thickness, rotation: $rotation, linkId: $linkId, imageId: $imageId)';
}


}

/// @nodoc
abstract mixin class _$ScreenElementCopyWith<$Res> implements $ScreenElementCopyWith<$Res> {
  factory _$ScreenElementCopyWith(_ScreenElement value, $Res Function(_ScreenElement) _then) = __$ScreenElementCopyWithImpl;
@override @useResult
$Res call({
 String id, ScreenElementKind kind, double x, double y, double width, String? styleId, String? text, double gap, FmvChoiceLayout layout, FmvTimerMode timerMode, double thickness, double rotation, String? linkId, String? imageId
});




}
/// @nodoc
class __$ScreenElementCopyWithImpl<$Res>
    implements _$ScreenElementCopyWith<$Res> {
  __$ScreenElementCopyWithImpl(this._self, this._then);

  final _ScreenElement _self;
  final $Res Function(_ScreenElement) _then;

/// Create a copy of ScreenElement
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? kind = null,Object? x = null,Object? y = null,Object? width = null,Object? styleId = freezed,Object? text = freezed,Object? gap = null,Object? layout = null,Object? timerMode = null,Object? thickness = null,Object? rotation = null,Object? linkId = freezed,Object? imageId = freezed,}) {
  return _then(_ScreenElement(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ScreenElementKind,x: null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double,y: null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double,styleId: freezed == styleId ? _self.styleId : styleId // ignore: cast_nullable_to_non_nullable
as String?,text: freezed == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String?,gap: null == gap ? _self.gap : gap // ignore: cast_nullable_to_non_nullable
as double,layout: null == layout ? _self.layout : layout // ignore: cast_nullable_to_non_nullable
as FmvChoiceLayout,timerMode: null == timerMode ? _self.timerMode : timerMode // ignore: cast_nullable_to_non_nullable
as FmvTimerMode,thickness: null == thickness ? _self.thickness : thickness // ignore: cast_nullable_to_non_nullable
as double,rotation: null == rotation ? _self.rotation : rotation // ignore: cast_nullable_to_non_nullable
as double,linkId: freezed == linkId ? _self.linkId : linkId // ignore: cast_nullable_to_non_nullable
as String?,imageId: freezed == imageId ? _self.imageId : imageId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$ScreenEffect {

 String get id; FmvScreenEffect get type; double get amount; bool get enabled;/// Breathing, wiggling or a vignette's beat: beats per minute, `null`
/// for the type's default (`FmvEffect.defaultBpm`).
 double? get bpm;/// A vignette's beat, 0 (steady) to 1.
 double get throb;
/// Create a copy of ScreenEffect
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScreenEffectCopyWith<ScreenEffect> get copyWith => _$ScreenEffectCopyWithImpl<ScreenEffect>(this as ScreenEffect, _$identity);

  /// Serializes this ScreenEffect to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ScreenEffect;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScreenEffect&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&(identical(other.bpm, _this.bpm) || other.bpm == _this.bpm)&&(identical(other.throb, _this.throb) || other.throb == _this.throb));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ScreenEffect;
  return Object.hash(runtimeType,_this.id,_this.type,_this.amount,_this.enabled,_this.bpm,_this.throb);
}

@override
String toString() {
  final _this = this as ScreenEffect;
  return 'ScreenEffect(id: ${_this.id}, type: ${_this.type}, amount: ${_this.amount}, enabled: ${_this.enabled}, bpm: ${_this.bpm}, throb: ${_this.throb})';
}


}

/// @nodoc
abstract mixin class $ScreenEffectCopyWith<$Res>  {
  factory $ScreenEffectCopyWith(ScreenEffect value, $Res Function(ScreenEffect) _then) = _$ScreenEffectCopyWithImpl;
@useResult
$Res call({
 String id, FmvScreenEffect type, double amount, bool enabled, double? bpm, double throb
});




}
/// @nodoc
class _$ScreenEffectCopyWithImpl<$Res>
    implements $ScreenEffectCopyWith<$Res> {
  _$ScreenEffectCopyWithImpl(this._self, this._then);

  final ScreenEffect _self;
  final $Res Function(ScreenEffect) _then;

/// Create a copy of ScreenEffect
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? amount = null,Object? enabled = null,Object? bpm = freezed,Object? throb = null,}) {
  return _then(ScreenEffect(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as FmvScreenEffect,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,bpm: freezed == bpm ? _self.bpm : bpm // ignore: cast_nullable_to_non_nullable
as double?,throb: null == throb ? _self.throb : throb // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [ScreenEffect].
extension ScreenEffectPatterns on ScreenEffect {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScreenEffect value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScreenEffect() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScreenEffect value)  $default,){
final _that = this;
switch (_that) {
case _ScreenEffect():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScreenEffect value)?  $default,){
final _that = this;
switch (_that) {
case _ScreenEffect() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  FmvScreenEffect type,  double amount,  bool enabled,  double? bpm,  double throb)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScreenEffect() when $default != null:
return $default(_that.id,_that.type,_that.amount,_that.enabled,_that.bpm,_that.throb);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  FmvScreenEffect type,  double amount,  bool enabled,  double? bpm,  double throb)  $default,) {final _that = this;
switch (_that) {
case _ScreenEffect():
return $default(_that.id,_that.type,_that.amount,_that.enabled,_that.bpm,_that.throb);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  FmvScreenEffect type,  double amount,  bool enabled,  double? bpm,  double throb)?  $default,) {final _that = this;
switch (_that) {
case _ScreenEffect() when $default != null:
return $default(_that.id,_that.type,_that.amount,_that.enabled,_that.bpm,_that.throb);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ScreenEffect implements ScreenEffect {
  const _ScreenEffect({required this.id, required this.type, this.amount = 0.5, this.enabled = true, this.bpm, this.throb = 0});
  factory _ScreenEffect.fromJson(Map<String, dynamic> json) => _$ScreenEffectFromJson(json);

@override final  String id;
@override final  FmvScreenEffect type;
@override@JsonKey() final  double amount;
@override@JsonKey() final  bool enabled;
/// Breathing, wiggling or a vignette's beat: beats per minute, `null`
/// for the type's default (`FmvEffect.defaultBpm`).
@override final  double? bpm;
/// A vignette's beat, 0 (steady) to 1.
@override@JsonKey() final  double throb;

/// Create a copy of ScreenEffect
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScreenEffectCopyWith<_ScreenEffect> get copyWith => __$ScreenEffectCopyWithImpl<_ScreenEffect>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScreenEffectToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScreenEffect&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.bpm, bpm) || other.bpm == bpm)&&(identical(other.throb, throb) || other.throb == throb));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,type,amount,enabled,bpm,throb);
}

@override
String toString() {
    return 'ScreenEffect(id: $id, type: $type, amount: $amount, enabled: $enabled, bpm: $bpm, throb: $throb)';
}


}

/// @nodoc
abstract mixin class _$ScreenEffectCopyWith<$Res> implements $ScreenEffectCopyWith<$Res> {
  factory _$ScreenEffectCopyWith(_ScreenEffect value, $Res Function(_ScreenEffect) _then) = __$ScreenEffectCopyWithImpl;
@override @useResult
$Res call({
 String id, FmvScreenEffect type, double amount, bool enabled, double? bpm, double throb
});




}
/// @nodoc
class __$ScreenEffectCopyWithImpl<$Res>
    implements _$ScreenEffectCopyWith<$Res> {
  __$ScreenEffectCopyWithImpl(this._self, this._then);

  final _ScreenEffect _self;
  final $Res Function(_ScreenEffect) _then;

/// Create a copy of ScreenEffect
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? amount = null,Object? enabled = null,Object? bpm = freezed,Object? throb = null,}) {
  return _then(_ScreenEffect(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as FmvScreenEffect,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,bpm: freezed == bpm ? _self.bpm : bpm // ignore: cast_nullable_to_non_nullable
as double?,throb: null == throb ? _self.throb : throb // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$ScreenDesign {

 String get id; ScreenKind get kind;/// Music while it shows (main menu, pause menu, answer screens), or
/// `null` for none.
 ScreenMusic? get music;/// The author's name for it; `null` shows the kind's name.
 String? get name; String? get backgroundId; List<ScreenElement> get elements;/// Answer screens: how they come in ([entrance] over [fadeInMs]; for a
/// video that waits with no time to choose, starting that long before
/// its end), fade out after a pick ([fadeOutMs]), and what they do to
/// the video behind ([effects], applied in order).
 int get fadeInMs; int get fadeOutMs; FmvScreenEntrance get entrance; List<ScreenEffect> get effects;
/// Create a copy of ScreenDesign
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScreenDesignCopyWith<ScreenDesign> get copyWith => _$ScreenDesignCopyWithImpl<ScreenDesign>(this as ScreenDesign, _$identity);

  /// Serializes this ScreenDesign to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ScreenDesign;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScreenDesign&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.music, _this.music) || other.music == _this.music)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.backgroundId, _this.backgroundId) || other.backgroundId == _this.backgroundId)&&const DeepCollectionEquality().equals(other.elements, _this.elements)&&(identical(other.fadeInMs, _this.fadeInMs) || other.fadeInMs == _this.fadeInMs)&&(identical(other.fadeOutMs, _this.fadeOutMs) || other.fadeOutMs == _this.fadeOutMs)&&(identical(other.entrance, _this.entrance) || other.entrance == _this.entrance)&&const DeepCollectionEquality().equals(other.effects, _this.effects));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ScreenDesign;
  return Object.hash(runtimeType,_this.id,_this.kind,_this.music,_this.name,_this.backgroundId,const DeepCollectionEquality().hash(_this.elements),_this.fadeInMs,_this.fadeOutMs,_this.entrance,const DeepCollectionEquality().hash(_this.effects));
}

@override
String toString() {
  final _this = this as ScreenDesign;
  return 'ScreenDesign(id: ${_this.id}, kind: ${_this.kind}, music: ${_this.music}, name: ${_this.name}, backgroundId: ${_this.backgroundId}, elements: ${_this.elements}, fadeInMs: ${_this.fadeInMs}, fadeOutMs: ${_this.fadeOutMs}, entrance: ${_this.entrance}, effects: ${_this.effects})';
}


}

/// @nodoc
abstract mixin class $ScreenDesignCopyWith<$Res>  {
  factory $ScreenDesignCopyWith(ScreenDesign value, $Res Function(ScreenDesign) _then) = _$ScreenDesignCopyWithImpl;
@useResult
$Res call({
 String id, ScreenKind kind, ScreenMusic? music, String? name, String? backgroundId, List<ScreenElement> elements, int fadeInMs, int fadeOutMs, FmvScreenEntrance entrance, List<ScreenEffect> effects
});


$ScreenMusicCopyWith<$Res>? get music;

}
/// @nodoc
class _$ScreenDesignCopyWithImpl<$Res>
    implements $ScreenDesignCopyWith<$Res> {
  _$ScreenDesignCopyWithImpl(this._self, this._then);

  final ScreenDesign _self;
  final $Res Function(ScreenDesign) _then;

/// Create a copy of ScreenDesign
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? kind = null,Object? music = freezed,Object? name = freezed,Object? backgroundId = freezed,Object? elements = null,Object? fadeInMs = null,Object? fadeOutMs = null,Object? entrance = null,Object? effects = null,}) {
  return _then(ScreenDesign(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ScreenKind,music: freezed == music ? _self.music : music // ignore: cast_nullable_to_non_nullable
as ScreenMusic?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,backgroundId: freezed == backgroundId ? _self.backgroundId : backgroundId // ignore: cast_nullable_to_non_nullable
as String?,elements: null == elements ? _self.elements : elements // ignore: cast_nullable_to_non_nullable
as List<ScreenElement>,fadeInMs: null == fadeInMs ? _self.fadeInMs : fadeInMs // ignore: cast_nullable_to_non_nullable
as int,fadeOutMs: null == fadeOutMs ? _self.fadeOutMs : fadeOutMs // ignore: cast_nullable_to_non_nullable
as int,entrance: null == entrance ? _self.entrance : entrance // ignore: cast_nullable_to_non_nullable
as FmvScreenEntrance,effects: null == effects ? _self.effects : effects // ignore: cast_nullable_to_non_nullable
as List<ScreenEffect>,
  ));
}
/// Create a copy of ScreenDesign
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScreenMusicCopyWith<$Res>? get music {
    if (_self.music == null) {
    return null;
  }

  return $ScreenMusicCopyWith<$Res>(_self.music!, (value) {
    return _then(_self.copyWith(music: value));
  });
}
}


/// Adds pattern-matching-related methods to [ScreenDesign].
extension ScreenDesignPatterns on ScreenDesign {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScreenDesign value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScreenDesign() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScreenDesign value)  $default,){
final _that = this;
switch (_that) {
case _ScreenDesign():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScreenDesign value)?  $default,){
final _that = this;
switch (_that) {
case _ScreenDesign() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  ScreenKind kind,  ScreenMusic? music,  String? name,  String? backgroundId,  List<ScreenElement> elements,  int fadeInMs,  int fadeOutMs,  FmvScreenEntrance entrance,  List<ScreenEffect> effects)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScreenDesign() when $default != null:
return $default(_that.id,_that.kind,_that.music,_that.name,_that.backgroundId,_that.elements,_that.fadeInMs,_that.fadeOutMs,_that.entrance,_that.effects);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  ScreenKind kind,  ScreenMusic? music,  String? name,  String? backgroundId,  List<ScreenElement> elements,  int fadeInMs,  int fadeOutMs,  FmvScreenEntrance entrance,  List<ScreenEffect> effects)  $default,) {final _that = this;
switch (_that) {
case _ScreenDesign():
return $default(_that.id,_that.kind,_that.music,_that.name,_that.backgroundId,_that.elements,_that.fadeInMs,_that.fadeOutMs,_that.entrance,_that.effects);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  ScreenKind kind,  ScreenMusic? music,  String? name,  String? backgroundId,  List<ScreenElement> elements,  int fadeInMs,  int fadeOutMs,  FmvScreenEntrance entrance,  List<ScreenEffect> effects)?  $default,) {final _that = this;
switch (_that) {
case _ScreenDesign() when $default != null:
return $default(_that.id,_that.kind,_that.music,_that.name,_that.backgroundId,_that.elements,_that.fadeInMs,_that.fadeOutMs,_that.entrance,_that.effects);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ScreenDesign implements ScreenDesign {
  const _ScreenDesign({required this.id, required this.kind, this.music, this.name, this.backgroundId,  List<ScreenElement> elements = const <ScreenElement>[], this.fadeInMs = 400, this.fadeOutMs = 300, this.entrance = FmvScreenEntrance.fade,  List<ScreenEffect> effects = const <ScreenEffect>[]}): _elements = elements,_effects = effects;
  factory _ScreenDesign.fromJson(Map<String, dynamic> json) => _$ScreenDesignFromJson(json);

@override final  String id;
@override final  ScreenKind kind;
/// Music while it shows (main menu, pause menu, answer screens), or
/// `null` for none.
@override final  ScreenMusic? music;
/// The author's name for it; `null` shows the kind's name.
@override final  String? name;
@override final  String? backgroundId;
 final  List<ScreenElement> _elements;
@override@JsonKey() List<ScreenElement> get elements {
  if (_elements is EqualUnmodifiableListView) return _elements;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_elements);
}

/// Answer screens: how they come in ([entrance] over [fadeInMs]; for a
/// video that waits with no time to choose, starting that long before
/// its end), fade out after a pick ([fadeOutMs]), and what they do to
/// the video behind ([effects], applied in order).
@override@JsonKey() final  int fadeInMs;
@override@JsonKey() final  int fadeOutMs;
@override@JsonKey() final  FmvScreenEntrance entrance;
 final  List<ScreenEffect> _effects;
@override@JsonKey() List<ScreenEffect> get effects {
  if (_effects is EqualUnmodifiableListView) return _effects;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_effects);
}


/// Create a copy of ScreenDesign
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScreenDesignCopyWith<_ScreenDesign> get copyWith => __$ScreenDesignCopyWithImpl<_ScreenDesign>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScreenDesignToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScreenDesign&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.music, music) || other.music == music)&&(identical(other.name, name) || other.name == name)&&(identical(other.backgroundId, backgroundId) || other.backgroundId == backgroundId)&&const DeepCollectionEquality().equals(other.elements, _elements)&&(identical(other.fadeInMs, fadeInMs) || other.fadeInMs == fadeInMs)&&(identical(other.fadeOutMs, fadeOutMs) || other.fadeOutMs == fadeOutMs)&&(identical(other.entrance, entrance) || other.entrance == entrance)&&const DeepCollectionEquality().equals(other.effects, _effects));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,kind,music,name,backgroundId,const DeepCollectionEquality().hash(_elements),fadeInMs,fadeOutMs,entrance,const DeepCollectionEquality().hash(_effects));
}

@override
String toString() {
    return 'ScreenDesign(id: $id, kind: $kind, music: $music, name: $name, backgroundId: $backgroundId, elements: $elements, fadeInMs: $fadeInMs, fadeOutMs: $fadeOutMs, entrance: $entrance, effects: $effects)';
}


}

/// @nodoc
abstract mixin class _$ScreenDesignCopyWith<$Res> implements $ScreenDesignCopyWith<$Res> {
  factory _$ScreenDesignCopyWith(_ScreenDesign value, $Res Function(_ScreenDesign) _then) = __$ScreenDesignCopyWithImpl;
@override @useResult
$Res call({
 String id, ScreenKind kind, ScreenMusic? music, String? name, String? backgroundId, List<ScreenElement> elements, int fadeInMs, int fadeOutMs, FmvScreenEntrance entrance, List<ScreenEffect> effects
});


@override $ScreenMusicCopyWith<$Res>? get music;

}
/// @nodoc
class __$ScreenDesignCopyWithImpl<$Res>
    implements _$ScreenDesignCopyWith<$Res> {
  __$ScreenDesignCopyWithImpl(this._self, this._then);

  final _ScreenDesign _self;
  final $Res Function(_ScreenDesign) _then;

/// Create a copy of ScreenDesign
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? kind = null,Object? music = freezed,Object? name = freezed,Object? backgroundId = freezed,Object? elements = null,Object? fadeInMs = null,Object? fadeOutMs = null,Object? entrance = null,Object? effects = null,}) {
  return _then(_ScreenDesign(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ScreenKind,music: freezed == music ? _self.music : music // ignore: cast_nullable_to_non_nullable
as ScreenMusic?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,backgroundId: freezed == backgroundId ? _self.backgroundId : backgroundId // ignore: cast_nullable_to_non_nullable
as String?,elements: null == elements ? _self._elements : elements // ignore: cast_nullable_to_non_nullable
as List<ScreenElement>,fadeInMs: null == fadeInMs ? _self.fadeInMs : fadeInMs // ignore: cast_nullable_to_non_nullable
as int,fadeOutMs: null == fadeOutMs ? _self.fadeOutMs : fadeOutMs // ignore: cast_nullable_to_non_nullable
as int,entrance: null == entrance ? _self.entrance : entrance // ignore: cast_nullable_to_non_nullable
as FmvScreenEntrance,effects: null == effects ? _self._effects : effects // ignore: cast_nullable_to_non_nullable
as List<ScreenEffect>,
  ));
}

/// Create a copy of ScreenDesign
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScreenMusicCopyWith<$Res>? get music {
    if (_self.music == null) {
    return null;
  }

  return $ScreenMusicCopyWith<$Res>(_self.music!, (value) {
    return _then(_self.copyWith(music: value));
  });
}
}

// dart format on
