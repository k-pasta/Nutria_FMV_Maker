// Designed screens (the main menu, answer screens, the pause menu, settings,
// saved games): elements placed on a background in fractions of the
// screen, so they fit any resolution, and the styles they share.
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nutria_fmv_maker/core/document/music.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';

part 'screen.freezed.dart';
part 'screen.g.dart';

/// The kinds of screen an author can design.
enum ScreenKind {
  /// Before the story: title, Start, Load, …
  menu,

  /// Over the video while the viewer picks an answer (or over its last
  /// frame, when it waits). A project can have several; each node uses one
  /// (a setting).
  choice,

  /// When the viewer pauses: Resume, Save, …
  pause,

  /// Volume, subtitles and full screen. There when a menu has a Settings
  /// button.
  settings,

  /// The saved games, to load or save over. There when a menu has a Load or
  /// Save button.
  saves,

  /// How subtitles look and where they show: over the video, like answers.
  subtitles,

  /// What a menu's Credits button opens (when it isn't a video): any
  /// number of them, like answer screens.
  credits;

  /// Whether the screen shows over the playing video (answers, subtitles).
  bool get overVideo => this == choice || this == subtitles;

  /// Whether a project can have more than one screen of this kind.
  bool get isMultiple => this == choice || this == credits;

  /// The id of the screen of this kind every project has (or gets when its
  /// buttons appear).
  String get defaultId => name;
}

/// What a screen element is. The Player shows the title and description of
/// the project and the question as text, [choices] as the answers, [timer]
/// as a bar that runs down, [volume], [subtitles] and [fullScreen] as
/// settings, [saves] as the saved games, [image] as a picture; the others
/// are buttons.
enum ScreenElementKind {
  title,
  description,
  start,
  load,
  settings,
  credits,
  quit,
  question,
  choices,
  timer,
  resume,
  save,
  mainMenu,
  back,
  volume,
  subtitles,
  fullScreen,
  saves,

  /// The author's own text, not clickable. A screen can have any number
  /// of these and of [image]s.
  text,

  /// A picture (an imported image) as wide as the element, at its own
  /// proportions; not clickable.
  image,

  /// Where subtitles show (on the subtitles screen), in their style.
  caption,
}

/// The elements each kind of screen can have, in the order of its tray.
const kScreenElementKinds = {
  ScreenKind.subtitles: [ScreenElementKind.caption],
  ScreenKind.credits: [
    ScreenElementKind.title,
    ScreenElementKind.text,
    ScreenElementKind.image,
    ScreenElementKind.back,
  ],
  ScreenKind.menu: [
    ScreenElementKind.title,
    ScreenElementKind.description,
    ScreenElementKind.start,
    ScreenElementKind.load,
    ScreenElementKind.settings,
    ScreenElementKind.credits,
    ScreenElementKind.quit,
    ScreenElementKind.text,
    ScreenElementKind.image,
  ],
  ScreenKind.choice: [
    ScreenElementKind.question,
    ScreenElementKind.choices,
    ScreenElementKind.timer,
    ScreenElementKind.text,
    ScreenElementKind.image,
  ],
  ScreenKind.pause: [
    ScreenElementKind.title,
    ScreenElementKind.resume,
    ScreenElementKind.save,
    ScreenElementKind.load,
    ScreenElementKind.settings,
    ScreenElementKind.mainMenu,
    ScreenElementKind.quit,
    ScreenElementKind.text,
    ScreenElementKind.image,
  ],
  ScreenKind.settings: [
    ScreenElementKind.title,
    ScreenElementKind.volume,
    ScreenElementKind.subtitles,
    ScreenElementKind.fullScreen,
    ScreenElementKind.back,
    ScreenElementKind.text,
    ScreenElementKind.image,
  ],
  ScreenKind.saves: [
    ScreenElementKind.title,
    ScreenElementKind.saves,
    ScreenElementKind.back,
    ScreenElementKind.text,
    ScreenElementKind.image,
  ],
};

/// The elements a screen can't do without (a menu needs Start, an answer
/// screen its answers, …). Every screen has one of each; they can't be
/// removed, so the tray doesn't offer them. (A screen has at most one of
/// every kind but texts and images anyway.)
const kRequiredScreenElements = {
  ScreenKind.subtitles: {ScreenElementKind.caption},
  ScreenKind.credits: {ScreenElementKind.back},
  ScreenKind.menu: {ScreenElementKind.start},
  ScreenKind.choice: {
    ScreenElementKind.question,
    ScreenElementKind.choices,
    ScreenElementKind.timer,
  },
  ScreenKind.pause: {ScreenElementKind.resume},
  ScreenKind.settings: {
    ScreenElementKind.volume,
    ScreenElementKind.subtitles,
    ScreenElementKind.fullScreen,
    ScreenElementKind.back,
  },
  ScreenKind.saves: {ScreenElementKind.saves, ScreenElementKind.back},
};

/// Whether an element of [kind] is drawn with text (so its style's text
/// size, weight and font apply).
bool screenElementHasText(ScreenElementKind kind) =>
    kind != ScreenElementKind.timer && kind != ScreenElementKind.image;

/// Whether a screen can have any number of elements of [kind].
bool screenElementRepeats(ScreenElementKind kind) =>
    kind == ScreenElementKind.text || kind == ScreenElementKind.image;

/// How elements look. Sizes are fractions of the screen height, so a style
/// looks the same at every resolution.
@freezed
abstract class ScreenStyle with _$ScreenStyle {
  const factory ScreenStyle({
    required String id,
    required String name,

    /// Text height, as a fraction of the screen height.
    @Default(0.05) double fontSize,
    @Default(false) bool bold,

    /// An imported font file; else [builtInFont].
    String? fontId,

    /// One of the fonts both apps ship (a key of `kFmvBuiltInFonts`), or
    /// `null` for the Player's own.
    String? builtInFont,

    /// ARGB.
    @Default(0xFFFFFFFF) int textColor,
    @Default(0xFF000000) int backgroundColor,

    /// 0 (no background) to 1.
    @Default(0.0) double backgroundOpacity,

    /// Corner radius, as a fraction of the screen height.
    @Default(0.0) double radius,

    /// Space around the text, as a fraction of the screen height.
    @Default(0.01) double padding,

    /// Blur of what's behind the background, as a fraction of the screen
    /// height (0 for none).
    @Default(0.0) double blur,
  }) = _ScreenStyle;

  factory ScreenStyle.fromJson(Map<String, dynamic> json) =>
      _$ScreenStyleFromJson(json);
}

/// The styles every project starts with.
const kDefaultScreenStyles = [
  ScreenStyle(
    id: 'heading',
    name: 'Heading',
    fontSize: 0.09,
    bold: true,
    builtInFont: 'manrope',
  ),
  ScreenStyle(id: 'text', name: 'Text', fontSize: 0.035, builtInFont: 'inter'),
  ScreenStyle(
    id: 'button',
    name: 'Button',
    fontSize: 0.045,
    builtInFont: 'inter',
    backgroundOpacity: 0.55,
    radius: 0.015,
    padding: 0.015,
  ),
  // The answers: like Button at first, styled apart from menu buttons.
  ScreenStyle(
    id: 'answer',
    name: 'Answers',
    fontSize: 0.045,
    builtInFont: 'inter',
    backgroundOpacity: 0.55,
    radius: 0.015,
    padding: 0.015,
  ),
  // Subtitles: readable over any video.
  ScreenStyle(
    id: 'subtitle',
    name: 'Subtitles',
    fontSize: 0.042,
    builtInFont: 'inter',
    backgroundOpacity: 0.6,
    radius: 0.008,
    padding: 0.008,
  ),
  // Text on a dark backing, for text over busy backgrounds (the question in
  // the middle of a pie of answers).
  ScreenStyle(
    id: 'panel',
    name: 'Panel',
    fontSize: 0.035,
    builtInFont: 'inter',
    backgroundOpacity: 0.7,
    radius: 0.015,
    padding: 0.015,
  ),
  // The answers' timer: the bar in the text color, on a faint track.
  ScreenStyle(
    id: 'timer',
    name: 'Timer',
    fontSize: 0.03,
    builtInFont: 'inter',
    backgroundOpacity: 0.35,
    radius: 0.004,
    padding: 0.003,
  ),
];

/// The style an element of [kind] uses unless it has its own.
String defaultStyleIdFor(ScreenElementKind kind) => switch (kind) {
  ScreenElementKind.title => 'heading',
  ScreenElementKind.description || ScreenElementKind.question => 'text',
  ScreenElementKind.caption => 'subtitle',
  ScreenElementKind.timer => 'timer',
  ScreenElementKind.choices => 'answer',
  _ => 'button',
};

/// One element on a screen, centered at ([x], [y]) and [width] wide, all as
/// fractions of the screen (0 to 1).
@freezed
abstract class ScreenElement with _$ScreenElement {
  const factory ScreenElement({
    required String id,
    required ScreenElementKind kind,
    @Default(0.5) double x,
    @Default(0.5) double y,
    @Default(0.3) double width,

    /// The style, or `null` for the default of its kind.
    String? styleId,

    /// Text instead of the default (the project title, "Start", …).
    String? text,

    /// [ScreenElementKind.choices] and [ScreenElementKind.saves]: the space
    /// between entries, as a fraction of the screen height.
    @Default(0.015) double gap,

    /// [ScreenElementKind.choices]: how the answers are laid out.
    @Default(FmvChoiceLayout.vertical) FmvChoiceLayout layout,

    /// [ScreenElementKind.timer]: how the bar runs down, and how thick it
    /// is (a fraction of the screen height).
    @Default(FmvTimerMode.toStart) FmvTimerMode timerMode,
    @Default(0.012) double thickness,

    /// [ScreenElementKind.choices] as a pie: how far it's turned, in
    /// degrees (0 to 180).
    @Default(0.0) double rotation,

    /// [ScreenElementKind.credits]: what it opens, an imported video's id
    /// or a credits screen's id; `null` until linked (an export problem).
    String? linkId,

    /// [ScreenElementKind.image]: the imported image it shows; `null` shows
    /// nothing in the Player.
    String? imageId,
  }) = _ScreenElement;

  factory ScreenElement.fromJson(Map<String, dynamic> json) =>
      _$ScreenElementFromJson(json);
}

/// One effect of an answer screen: [type] at [amount] (0 to 1), switched
/// off without being removed when not [enabled]. A screen has at most one
/// of each type, drawn in a fixed order (`kFmvEffectOrder`).
@freezed
abstract class ScreenEffect with _$ScreenEffect {
  const factory ScreenEffect({
    required String id,
    required FmvScreenEffect type,
    @Default(0.5) double amount,
    @Default(true) bool enabled,

    /// Breathing, wiggling or a vignette's beat: beats per minute, `null`
    /// for the type's default (`FmvEffect.defaultBpm`).
    double? bpm,

    /// A vignette's beat, 0 (steady) to 1.
    @Default(0) double throb,
  }) = _ScreenEffect;

  factory ScreenEffect.fromJson(Map<String, dynamic> json) =>
      _$ScreenEffectFromJson(json);
}

/// A designed screen of [kind]: a background (an imported image or video)
/// and elements. On answer screens the background goes over the video (an
/// image with see-through parts can frame it). [id] is the kind's name for the screens every
/// project has (see [ScreenKind.defaultId]).
@freezed
abstract class ScreenDesign with _$ScreenDesign {
  const factory ScreenDesign({
    required String id,
    required ScreenKind kind,

    /// Music while it shows (main menu, pause menu, answer screens), or
    /// `null` for none.
    ScreenMusic? music,

    /// The author's name for it; `null` shows the kind's name.
    String? name,
    String? backgroundId,
    @Default(<ScreenElement>[]) List<ScreenElement> elements,

    /// Answer screens: how they come in ([entrance] over [fadeInMs]; for a
    /// video that waits with no time to choose, starting that long before
    /// its end), fade out after a pick ([fadeOutMs]), and what they do to
    /// the video behind ([effects], applied in order).
    @Default(400) int fadeInMs,
    @Default(300) int fadeOutMs,
    @Default(FmvScreenEntrance.fade) FmvScreenEntrance entrance,
    @Default(<ScreenEffect>[]) List<ScreenEffect> effects,
  }) = _ScreenDesign;

  factory ScreenDesign.fromJson(Map<String, dynamic> json) =>
      _$ScreenDesignFromJson(json);
}

/// Where a moved point snaps: to the middle, and to the centers of other
/// elements, when within [threshold]. Returns the point and the guides it
/// snapped to (x and y lines, or `null`).
({double x, double y, double? guideX, double? guideY}) snapScreenPoint(
  double x,
  double y, {
  required Iterable<ScreenElement> others,
  double threshold = 0.012,
}) {
  double? snap(double value, Iterable<double> targets) {
    double? best;
    for (final target in targets) {
      if ((target - value).abs() <= threshold &&
          (best == null || (target - value).abs() < (best - value).abs())) {
        best = target;
      }
    }
    return best;
  }

  final gx = snap(x, [0.5, for (final o in others) o.x]);
  final gy = snap(y, [0.5, for (final o in others) o.y]);
  return (x: gx ?? x, y: gy ?? y, guideX: gx, guideY: gy);
}
