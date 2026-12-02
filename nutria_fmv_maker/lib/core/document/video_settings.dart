// Playback settings for video nodes: project-wide defaults and per-node overrides.
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nutria_fmv_maker/core/document/music.dart';

part 'video_settings.freezed.dart';
part 'video_settings.g.dart';

/// How a video is fitted into the player frame.
enum VideoFit { fit, fill, fillWidth, fillHeight, stretch }

/// Which choice the Player picks when the viewer doesn't choose in time.
enum DefaultSelectionMethod { first, last, lastSelected, random, specified }

/// Every setting a video node can override. The ones in [kFmvSettingTypes]
/// are the keys used in exported `.fmv` files (renaming one is a protocol
/// change); the others are resolved per node when exporting.
enum VideoSettingType {
  selectionTime,
  pauseOnEnd,
  showTimer,

  /// Whether a branched node shows its question above the answers.
  showQuestion,
  videoFit,
  defaultSelection,

  /// The background music track: keep what plays, none, or a track.
  music,

  /// The answer screen the node uses.
  choiceScreen,
}

/// The settings in the order the editor lists them.
const kVideoSettingOrder = [
  VideoSettingType.selectionTime,
  VideoSettingType.pauseOnEnd,
  VideoSettingType.showTimer,
  VideoSettingType.showQuestion,
  VideoSettingType.videoFit,
  VideoSettingType.defaultSelection,
  VideoSettingType.choiceScreen,
  VideoSettingType.music,
];

/// The settings the `.fmv` format has as playback settings ("overrides").
const kFmvSettingTypes = [
  VideoSettingType.selectionTime,
  VideoSettingType.pauseOnEnd,
  VideoSettingType.showTimer,
  VideoSettingType.videoFit,
  VideoSettingType.defaultSelection,
];

/// The full set of playback settings. Used as the project defaults, and as the
/// result of merging a node's [VideoSettingsOverride] onto those defaults.
@freezed
abstract class VideoSettings with _$VideoSettings {
  const VideoSettings._();

  const factory VideoSettings({
    /// Time, in milliseconds before the end of the video, when choices appear.
    @Default(6000) int selectionTimeMs,

    /// Whether playback pauses when the choices appear instead of auto-selecting.
    @Default(false) bool pauseOnEnd,

    /// Whether the Player shows the remaining-time bar.
    @Default(true) bool showTimer,

    /// Whether branched nodes show their question above the answers.
    @Default(false) bool showQuestion,
    @Default(VideoFit.fit) VideoFit videoFit,
    @Default(DefaultSelectionMethod.first)
    DefaultSelectionMethod defaultSelection,

    /// The background music: a track's id, [kKeepMusic] (what plays goes
    /// on) or [kNoMusicTrack] (it fades out).
    @Default(kKeepMusic) String musicTrackId,

    /// The id of the answer screen. A screen that's gone falls back to the
    /// first one.
    @Default('choice') String choiceScreenId,
  }) = _VideoSettings;

  factory VideoSettings.fromJson(Map<String, dynamic> json) =>
      _$VideoSettingsFromJson(json);

  /// The value of setting [type], for comparing two sets of settings.
  Object valueOf(VideoSettingType type) => VideoSetting.of(type).read(this);
}

/// A node's deviations from the project [VideoSettings]. A `null` field means
/// "use the project default".
@freezed
abstract class VideoSettingsOverride with _$VideoSettingsOverride {
  const VideoSettingsOverride._();

  const factory VideoSettingsOverride({
    int? selectionTimeMs,
    bool? pauseOnEnd,
    bool? showTimer,
    bool? showQuestion,
    VideoFit? videoFit,
    DefaultSelectionMethod? defaultSelection,
    String? musicTrackId,
    String? choiceScreenId,
  }) = _VideoSettingsOverride;

  factory VideoSettingsOverride.fromJson(Map<String, dynamic> json) =>
      _$VideoSettingsOverrideFromJson(json);

  /// The setting types this override actually changes.
  List<VideoSettingType> get activeTypes => [
    for (final type in VideoSettingType.values)
      if (VideoSetting.of(type).readOverride(this) != null) type,
  ];

  bool get isEmpty => activeTypes.isEmpty;

  /// Returns [base] with every non-null field of this override applied.
  VideoSettings applyTo(VideoSettings base) => [
    for (final type in VideoSettingType.values) VideoSetting.of(type),
  ].fold(base, (settings, setting) => setting.apply(this, settings));

  /// Starts overriding [type], copying its current value from [base] so the
  /// effective behavior doesn't change until the user edits it.
  VideoSettingsOverride enable(VideoSettingType type, VideoSettings base) =>
      VideoSetting.of(type).enable(this, base);

  /// This override, plus every setting of [types] it leaves alone in which
  /// [layer] differs from [base]. Used to export a node whose color has its
  /// own defaults ([layer]) as overrides of the project defaults ([base]).
  VideoSettingsOverride layeredOver(
    VideoSettings base,
    VideoSettings layer,
    Iterable<VideoSettingType> types,
  ) {
    var result = this;
    final own = activeTypes;
    for (final type in types) {
      if (!own.contains(type) && base.valueOf(type) != layer.valueOf(type)) {
        result = result.enable(type, layer);
      }
    }
    return result;
  }

  /// Stops overriding [type] (falls back to the project default).
  VideoSettingsOverride disable(VideoSettingType type) =>
      VideoSetting.of(type).writeOverride(this, null);
}

/// What one setting is: where it's kept in [VideoSettings] and in a
/// [VideoSettingsOverride]. Everything that works on "a setting of a type"
/// (overriding, comparing, the editor's rows) goes through these, so a new
/// setting is its two fields and one entry here.
///
/// The functions are private fields behind methods: read through a
/// `VideoSetting<Object>`, a function-typed field of a narrower type would
/// fail at runtime.
class VideoSetting<T extends Object> {
  const VideoSetting._(
    this.type,
    this._read,
    this._write,
    this._readOverride,
    this._writeOverride,
  );

  final VideoSettingType type;
  final T Function(VideoSettings s) _read;
  final VideoSettings Function(VideoSettings s, T value) _write;
  final T? Function(VideoSettingsOverride o) _readOverride;
  final VideoSettingsOverride Function(VideoSettingsOverride o, T? value)
  _writeOverride;

  T read(VideoSettings settings) => _read(settings);

  VideoSettings write(VideoSettings settings, T value) =>
      _write(settings, value);

  /// The overriding value, or `null` when it isn't overridden.
  T? readOverride(VideoSettingsOverride override) => _readOverride(override);

  /// Overrides it with [value], or with `null` stops overriding it.
  VideoSettingsOverride writeOverride(
    VideoSettingsOverride override,
    T? value,
  ) => _writeOverride(override, value);

  /// Overrides it with its value in [base].
  VideoSettingsOverride enable(
    VideoSettingsOverride override,
    VideoSettings base,
  ) => _writeOverride(override, _read(base));

  /// [base] with the overriding value, if there's one.
  VideoSettings apply(VideoSettingsOverride override, VideoSettings base) =>
      switch (_readOverride(override)) {
        final value? => _write(base, value),
        null => base,
      };

  static final selectionTime = VideoSetting<int>._(
    VideoSettingType.selectionTime,
    (s) => s.selectionTimeMs,
    (s, v) => s.copyWith(selectionTimeMs: v),
    (o) => o.selectionTimeMs,
    (o, v) => o.copyWith(selectionTimeMs: v),
  );

  static final pauseOnEnd = VideoSetting<bool>._(
    VideoSettingType.pauseOnEnd,
    (s) => s.pauseOnEnd,
    (s, v) => s.copyWith(pauseOnEnd: v),
    (o) => o.pauseOnEnd,
    (o, v) => o.copyWith(pauseOnEnd: v),
  );

  static final showTimer = VideoSetting<bool>._(
    VideoSettingType.showTimer,
    (s) => s.showTimer,
    (s, v) => s.copyWith(showTimer: v),
    (o) => o.showTimer,
    (o, v) => o.copyWith(showTimer: v),
  );

  static final showQuestion = VideoSetting<bool>._(
    VideoSettingType.showQuestion,
    (s) => s.showQuestion,
    (s, v) => s.copyWith(showQuestion: v),
    (o) => o.showQuestion,
    (o, v) => o.copyWith(showQuestion: v),
  );

  static final videoFit = VideoSetting<VideoFit>._(
    VideoSettingType.videoFit,
    (s) => s.videoFit,
    (s, v) => s.copyWith(videoFit: v),
    (o) => o.videoFit,
    (o, v) => o.copyWith(videoFit: v),
  );

  static final defaultSelection = VideoSetting<DefaultSelectionMethod>._(
    VideoSettingType.defaultSelection,
    (s) => s.defaultSelection,
    (s, v) => s.copyWith(defaultSelection: v),
    (o) => o.defaultSelection,
    (o, v) => o.copyWith(defaultSelection: v),
  );

  static final music = VideoSetting<String>._(
    VideoSettingType.music,
    (s) => s.musicTrackId,
    (s, v) => s.copyWith(musicTrackId: v),
    (o) => o.musicTrackId,
    (o, v) => o.copyWith(musicTrackId: v),
  );

  static final choiceScreen = VideoSetting<String>._(
    VideoSettingType.choiceScreen,
    (s) => s.choiceScreenId,
    (s, v) => s.copyWith(choiceScreenId: v),
    (o) => o.choiceScreenId,
    (o, v) => o.copyWith(choiceScreenId: v),
  );

  /// The setting of [type].
  static VideoSetting<Object> of(VideoSettingType type) => switch (type) {
    VideoSettingType.selectionTime => selectionTime,
    VideoSettingType.pauseOnEnd => pauseOnEnd,
    VideoSettingType.showTimer => showTimer,
    VideoSettingType.showQuestion => showQuestion,
    VideoSettingType.videoFit => videoFit,
    VideoSettingType.defaultSelection => defaultSelection,
    VideoSettingType.music => music,
    VideoSettingType.choiceScreen => choiceScreen,
  };
}
