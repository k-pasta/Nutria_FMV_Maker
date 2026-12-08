// Designed screens (menus, answers, settings, saves): positions and sizes
// are fractions of the screen, so they fit any resolution.
import 'dart:math' as math;

import 'package:nutria_fmv_protocol/src/music.dart';

/// The fonts both apps ship (all SIL Open Font License, with Latin, Greek
/// and Cyrillic), by the name a style gives in "fontFamily".
const kFmvBuiltInFonts = {
  'inter': 'Inter',
  'manrope': 'Manrope',
  'ebGaramond': 'EB Garamond',
  'comfortaa': 'Comfortaa',
  'jetBrainsMono': 'JetBrains Mono',
};

/// How the "choices" element lays out its answers.
enum FmvChoiceLayout {
  /// One under the other; more columns when they don't fit.
  vertical,

  /// Side by side; more rows when they don't fit.
  horizontal,

  /// The screen split into side-by-side columns, one per answer.
  columns,

  /// The screen split into rows, one per answer.
  rows,

  /// The screen split like a pie around its middle.
  radial;

  /// Whether the answers fill the whole screen (the element's place and
  /// width aren't used).
  bool get fillsScreen => this == columns || this == rows || this == radial;
}

/// How an answer screen comes in.
enum FmvScreenEntrance {
  /// Fades in.
  fade,

  /// Fades in while rising a little.
  slideUp,

  /// Fades in while growing a little.
  zoom,
}

/// What an answer screen does to the video behind it.
enum FmvScreenEffect {
  none,

  /// Darkens it.
  darken,

  /// Blurs it.
  blur,

  /// Darkens its edges; with a [FmvEffect.throb], they beat.
  vignette,

  /// Now and then, a short burst of shifted, tinted bands, like a broken
  /// signal. (Added after the first effects.)
  glitch,

  /// Leaves it, and makes the answers breathe slowly.
  pulse,

  /// Leaves it, and makes each answer drift a little around its place, on
  /// its own. (Added after the first effects.)
  wiggle;

  /// Whether it moves the answers (the others change what's behind them).
  bool get onAnswers => this == pulse || this == wiggle;

  /// Whether it has a speed ([FmvEffect.bpm]).
  bool get hasSpeed => this == pulse || this == wiggle || this == vignette;
}

/// One effect of an answer screen ([FmvMenuScreen.effects]): [type] at
/// [amount] (0 to 1). A screen has at most one of each type; they're drawn
/// in a fixed order whatever the list's (see [kFmvEffectOrder]).
class FmvEffect {
  const FmvEffect(this.type, {this.amount = 0.5, this.bpm, this.throb = 0});

  final FmvScreenEffect type;
  final double amount;

  /// The speed of breathing, wiggling or a vignette's throb, in beats per
  /// minute; `null` for the type's default ([defaultBpm]). (Added after the
  /// first effects.)
  final double? bpm;

  /// A vignette's beat, 0 (steady) to 1. (Added after the first effects.)
  final double throb;

  /// Slowest and fastest speed, in beats per minute.
  static const minBpm = 6.0;
  static const maxBpm = 180.0;

  /// The speed [type] has without its own.
  static double defaultBpm(FmvScreenEffect type) => switch (type) {
        FmvScreenEffect.vignette => 60,
        FmvScreenEffect.wiggle => 30,
        // A slow breath, as answers breathed before speeds could be set.
        _ => 12,
      };

  /// The speed, in beats per minute.
  double get beatsPerMinute => (bpm ?? defaultBpm(type)).clamp(minBpm, maxBpm);

  Map<String, Object?> toJson() => {
        'type': type.name,
        'amount': amount,
        if (bpm != null) 'bpm': bpm,
        if (throb > 0) 'throb': throb,
      };

  static FmvEffect? fromJson(Object? json) {
    if (json is! Map) return null;
    final type =
        _enumOr(FmvScreenEffect.values, json['type'], FmvScreenEffect.none);
    if (type == FmvScreenEffect.none) return null;
    double? unit(Object? v) => v is num ? v.toDouble().clamp(0, 1) : null;
    final bpm = json['bpm'];
    return FmvEffect(
      type,
      amount: unit(json['amount']) ?? 0.5,
      bpm: bpm is num ? bpm.toDouble().clamp(minBpm, maxBpm) : null,
      throb: unit(json['throb']) ?? 0,
    );
  }
}

/// [effects] with only the first of each type.
List<FmvEffect> _oneOfEach(List<FmvEffect> effects) {
  final seen = <FmvScreenEffect>{};
  return [
    for (final e in effects)
      if (seen.add(e.type)) e,
  ];
}

/// The order effects are drawn in: on the video, blur, darken, vignette,
/// then glitch; then the answers breathe and wiggle.
const kFmvEffectOrder = [
  FmvScreenEffect.blur,
  FmvScreenEffect.darken,
  FmvScreenEffect.vignette,
  FmvScreenEffect.glitch,
  FmvScreenEffect.pulse,
  FmvScreenEffect.wiggle,
];

/// How the "timer" bar runs down.
enum FmvTimerMode {
  /// From the right end to the left.
  toStart,

  /// From both ends to the middle.
  toMiddle,

  /// From the middle out to both ends.
  fromMiddle,
}

T _enumOr<T extends Enum>(List<T> values, Object? name, T fallback) {
  for (final v in values) {
    if (v.name == name) return v;
  }
  return fallback;
}

/// One answer's part of the screen in a full-screen layout. [left], [top],
/// [width] and [height] are fractions of the screen; the label goes at
/// ([labelX], [labelY]). Radial parts are the pie slice from [startAngle]
/// sweeping [sweepAngle] (radians, clockwise from straight up); the others
/// are the rectangle.
class FmvChoiceRegion {
  const FmvChoiceRegion({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    required this.labelX,
    required this.labelY,
    this.startAngle,
    this.sweepAngle,
  });

  final double left;
  final double top;
  final double width;
  final double height;
  final double labelX;
  final double labelY;
  final double? startAngle;
  final double? sweepAngle;
}

/// The parts of the screen [count] answers take in full-screen [layout],
/// on a screen [aspect] (width / height) wide. Empty for the other
/// layouts. Radial slices start at the bottom and go clockwise, so two
/// answers are left and right, and three are left, top and right; a
/// [rotation] (degrees, clockwise) turns the whole pie.
List<FmvChoiceRegion> fmvChoiceRegions(
  FmvChoiceLayout layout,
  int count, {
  double aspect = 16 / 9,
  double rotation = 0,
}) {
  if (count <= 0) return const [];
  switch (layout) {
    case FmvChoiceLayout.columns:
      return [
        for (var i = 0; i < count; i++)
          FmvChoiceRegion(
            left: i / count,
            top: 0,
            width: 1 / count,
            height: 1,
            labelX: (i + 0.5) / count,
            labelY: 0.5,
          ),
      ];
    case FmvChoiceLayout.rows:
      return [
        for (var i = 0; i < count; i++)
          FmvChoiceRegion(
            left: 0,
            top: i / count,
            width: 1,
            height: 1 / count,
            labelX: 0.5,
            labelY: (i + 0.5) / count,
          ),
      ];
    case FmvChoiceLayout.radial:
      final sweep = 2 * math.pi / count;
      return [
        for (var i = 0; i < count; i++)
          _slice(
            math.pi + rotation * math.pi / 180 + i * sweep,
            sweep,
            count,
            aspect,
          ),
      ];
    case FmvChoiceLayout.vertical || FmvChoiceLayout.horizontal:
      return const [];
  }
}

FmvChoiceRegion _slice(double start, double sweep, int count, double aspect) {
  final middle = start + sweep / 2;
  // Over a third of the screen height from the middle, clear of the
  // question there (in the middle for one answer, which is the whole
  // screen).
  final r = count == 1 ? 0.0 : 0.36;
  return FmvChoiceRegion(
    left: 0,
    top: 0,
    width: 1,
    height: 1,
    labelX: 0.5 + math.sin(middle) * r / aspect,
    labelY: 0.5 - math.cos(middle) * r,
    startAngle: start,
    sweepAngle: sweep,
  );
}

/// Which of [count] radial answers the point ([x], [y]) (fractions of a
/// screen [aspect] wide) is in, for a pie turned by [rotation] degrees.
int fmvRadialIndexAt(
  double x,
  double y,
  int count, {
  double aspect = 16 / 9,
  double rotation = 0,
}) {
  if (count <= 1) return 0;
  // Clockwise from straight up, in screen proportions.
  var angle = math.atan2((x - 0.5) * aspect, 0.5 - y);
  final sweep = 2 * math.pi / count;
  angle = (angle - math.pi - rotation * math.pi / 180) % (2 * math.pi);
  if (angle < 0) angle += 2 * math.pi;
  return (angle ~/ sweep).clamp(0, count - 1);
}

/// How an element looks. Sizes are fractions of the screen height; colors
/// are written as "#AARRGGBB".
class FmvScreenStyle {
  const FmvScreenStyle({
    this.fontSize = 0.05,
    this.bold = false,
    this.font,
    this.textColor = 0xFFFFFFFF,
    this.backgroundColor = 0xFF000000,
    this.backgroundOpacity = 0,
    this.radius = 0,
    this.padding = 0.01,
    this.blur = 0,
    this.fontFamily,
  });

  final double fontSize;
  final bool bold;

  /// Path of a font file, or `null` for [fontFamily].
  final String? font;

  /// One of [kFmvBuiltInFonts], used when there is no [font] file; `null`
  /// for the Player's font. (Added after the first screens.)
  final String? fontFamily;

  /// How much what's behind the box is blurred, as a fraction of the
  /// screen height (0 for none). (Added after the first screens.)
  final double blur;

  /// ARGB.
  final int textColor;
  final int backgroundColor;
  final double backgroundOpacity;
  final double radius;
  final double padding;

  static String _hex(int argb) =>
      '#${argb.toRadixString(16).padLeft(8, '0').toUpperCase()}';

  static int? _color(Object? value) {
    if (value is! String || !value.startsWith('#')) return null;
    return int.tryParse(value.substring(1), radix: 16);
  }

  Map<String, Object?> toJson() => {
        'fontSize': fontSize,
        'bold': bold,
        if (font != null) 'font': font,
        'textColor': _hex(textColor),
        'backgroundColor': _hex(backgroundColor),
        'backgroundOpacity': backgroundOpacity,
        'radius': radius,
        'padding': padding,
        if (blur > 0) 'blur': blur,
        if (fontFamily != null) 'fontFamily': fontFamily,
      };

  factory FmvScreenStyle.fromJson(Map<String, Object?> json) {
    double number(Object? v, double fallback) =>
        v is num ? v.toDouble() : fallback;
    final font = json['font'];
    final family = json['fontFamily'];
    return FmvScreenStyle(
      fontSize: number(json['fontSize'], 0.05),
      bold: json['bold'] == true,
      font: font is String ? font : null,
      textColor: _color(json['textColor']) ?? 0xFFFFFFFF,
      backgroundColor: _color(json['backgroundColor']) ?? 0xFF000000,
      backgroundOpacity: number(json['backgroundOpacity'], 0),
      radius: number(json['radius'], 0),
      padding: number(json['padding'], 0.01),
      blur: number(json['blur'], 0),
      fontFamily: family is String && kFmvBuiltInFonts.containsKey(family)
          ? family
          : null,
    );
  }
}

/// One element, centered at ([x], [y]) and [width] wide (fractions).
/// [kind] is one of:
/// - text: "title", "description", "question" (the choice's question);
/// - buttons: "start", "load", "save", "settings", "credits", "quit",
///   "resume", "mainMenu" (back to the main menu) and "back" (from the
///   settings or saves screen);
/// - "choices": the answers, laid out by [layout], [gap] apart;
/// - "timer": a bar [thickness] high that runs down by [timerMode] while
///   the viewer chooses;
/// - settings: "volume", "subtitles" (the language) and "fullScreen";
/// - "saves": the saved games, to load (or save over);
/// - "text": the author's own [text], not clickable;
/// - "caption": where (and how) subtitles show, on the subtitles screen.
///
/// A radial "choices" element turns its pie by [rotation] degrees.
///
/// [text] replaces the default text. Readers skip kinds they don't know.
class FmvScreenElement {
  const FmvScreenElement({
    required this.kind,
    required this.x,
    required this.y,
    required this.width,
    this.text,
    this.gap,
    this.layout = FmvChoiceLayout.vertical,
    this.timerMode = FmvTimerMode.toStart,
    this.thickness,
    this.rotation = 0,
    this.video,
    this.screen,
    this.image,
    this.style = const FmvScreenStyle(),
  });

  final String kind;
  final double x;
  final double y;
  final double width;
  final String? text;

  /// "choices": the space between answers, as a fraction of the screen
  /// height. (Added with the choice screen.)
  final double? gap;

  /// "choices": how the answers are laid out. (Added after the first
  /// screens.)
  final FmvChoiceLayout layout;

  /// "timer": how the bar runs down, and how high it is (a fraction of the
  /// screen height; `null`: from the text size, as the first screens
  /// did). (Added after the first screens.)
  final FmvTimerMode timerMode;
  final double? thickness;

  /// "choices" as a pie: how far it's turned, in degrees (0 to 180). (Added
  /// after the first screens.)
  final double rotation;

  /// "credits": the video it plays (a path, like a node's), or …
  final String? video;

  /// … the credits screen it opens (an id in `FmvProject.screens`). (Both
  /// added after the first screens.)
  final String? screen;

  /// "image": the picture it shows (a path, like a background), as wide as
  /// the element and as high as the picture's proportions make it. (Added
  /// after the first screens; older Players draw an image as a button
  /// named "image".)
  final String? image;

  final FmvScreenStyle style;

  Map<String, Object?> toJson() => {
        'kind': kind,
        'x': x,
        'y': y,
        'width': width,
        if (text != null) 'text': text,
        if (gap != null) 'gap': gap,
        if (layout != FmvChoiceLayout.vertical) 'layout': layout.name,
        if (timerMode != FmvTimerMode.toStart) 'timerMode': timerMode.name,
        if (thickness != null) 'thickness': thickness,
        if (rotation != 0) 'rotation': rotation,
        if (video != null) 'video': video,
        if (screen != null) 'screen': screen,
        if (image != null) 'image': image,
        'style': style.toJson(),
      };

  static FmvScreenElement? fromJson(Map<String, Object?> json) {
    final kind = json['kind'];
    if (kind is! String) return null;
    double number(Object? v, double fallback) =>
        v is num ? v.toDouble() : fallback;
    final text = json['text'];
    final style = json['style'];
    return FmvScreenElement(
      kind: kind,
      x: number(json['x'], 0.5),
      y: number(json['y'], 0.5),
      width: number(json['width'], 0.3),
      text: text is String ? text : null,
      gap: json['gap'] is num ? (json['gap'] as num).toDouble() : null,
      layout: _enumOr(
        FmvChoiceLayout.values,
        json['layout'],
        FmvChoiceLayout.vertical,
      ),
      timerMode: _enumOr(
        FmvTimerMode.values,
        json['timerMode'],
        FmvTimerMode.toStart,
      ),
      thickness: json['thickness'] is num
          ? (json['thickness'] as num).toDouble()
          : null,
      rotation: number(json['rotation'], 0),
      video: json['video'] is String ? json['video'] as String : null,
      screen: json['screen'] is String ? json['screen'] as String : null,
      image: json['image'] is String ? json['image'] as String : null,
      style: FmvScreenStyle.fromJson(
        style is Map ? Map<String, Object?>.from(style) : const {},
      ),
    );
  }
}

/// A designed screen: a background (image or video path) and elements.
/// Used for the main menu, the answers, the pause menu, settings and saved
/// games. On an answer screen the background is drawn over the video (an
/// image with see-through parts frames it).
///
/// Answer screens also say how they come and go: [entrance] over [fadeInMs]
/// (which, for a video that waits with no time to choose before its end,
/// starts that long before the end), fading out over [fadeOutMs] after an
/// answer is picked, and [effects] (one of each type, drawn in
/// [kFmvEffectOrder]).
/// (Added after the first screens; files that had a single "effect" are
/// read as a stack of one.)
class FmvMenuScreen {
  const FmvMenuScreen({
    this.background,
    this.elements = const [],
    this.fadeInMs = 0,
    this.fadeOutMs = 0,
    this.entrance = FmvScreenEntrance.fade,
    this.effects = const [],
    this.music,
  });

  final String? background;
  final List<FmvScreenElement> elements;
  final int fadeInMs;
  final int fadeOutMs;
  final FmvScreenEntrance entrance;
  final List<FmvEffect> effects;

  /// Music while it shows: the main menu's, the pause menu's, or on an
  /// answer screen while the viewer chooses (over the story's music, which
  /// pauses meanwhile). (Added after the first music.)
  final FmvMusicTrack? music;

  /// The screen's effect of [type], or `null` without one.
  FmvEffect? effect(FmvScreenEffect type) {
    for (final e in effects) {
      if (e.type == type) return e;
    }
    return null;
  }

  bool get isEmpty => background == null && elements.isEmpty && music == null;

  Map<String, Object?> toJson() => {
        if (background != null) 'background': background,
        if (music != null) 'music': music!.toJson(),
        'elements': [for (final e in elements) e.toJson()],
        if (fadeInMs > 0) 'fadeIn': fadeInMs,
        if (fadeOutMs > 0) 'fadeOut': fadeOutMs,
        if (entrance != FmvScreenEntrance.fade) 'entrance': entrance.name,
        if (effects.isNotEmpty)
          'effects': [for (final e in effects) e.toJson()],
      };

  factory FmvMenuScreen.fromJson(Map<String, Object?> json) {
    final background = json['background'];
    final elements = json['elements'];
    int ms(Object? v) => v is num && v > 0 ? v.round() : 0;
    return FmvMenuScreen(
      music: json['music'] is Map
          ? FmvMusicTrack.fromJson(
              Map<String, Object?>.from(json['music'] as Map),
            )
          : null,
      fadeInMs: ms(json['fadeIn']),
      fadeOutMs: ms(json['fadeOut']),
      entrance: _enumOr(
        FmvScreenEntrance.values,
        json['entrance'],
        FmvScreenEntrance.fade,
      ),
      effects: switch (json['effects']) {
        final List<Object?> list => _oneOfEach([
            for (final e in list)
              if (FmvEffect.fromJson(e) case final effect?) effect,
          ]),
        _ => switch (_enumOr(
            FmvScreenEffect.values,
            json['effect'],
            FmvScreenEffect.none,
          )) {
            FmvScreenEffect.none => const [],
            final type => [FmvEffect(type)],
          },
      },
      background: background is String ? background : null,
      elements: [
        if (elements is List)
          for (final e in elements)
            if (e is Map)
              if (FmvScreenElement.fromJson(Map<String, Object?>.from(e))
                  case final element?)
                element,
      ],
    );
  }
}
