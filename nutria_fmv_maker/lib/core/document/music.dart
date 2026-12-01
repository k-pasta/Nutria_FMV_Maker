// Music: the project's background tracks, which video nodes pick, and the
// music of screens.
import 'package:freezed_annotation/freezed_annotation.dart';

part 'music.freezed.dart';
part 'music.g.dart';

/// Fade-out lengths offered in the right-click menu, in milliseconds.
const kMusicFadeSteps = [0, 250, 500, 1000, 2000, 3000, 5000];

/// One arrow click or drag step of a fade length, in milliseconds.
const kMusicFadeStepMs = 250;

/// The longest fade, in milliseconds.
const kMaxMusicFadeMs = 60000;

/// [ms] stepped [direction] (-1 or 1) by [kMusicFadeStepMs], onto the next
/// multiple of it, within 0 and [kMaxMusicFadeMs].
int stepFade(int ms, int direction) {
  final steps = direction > 0
      ? ms ~/ kMusicFadeStepMs + 1
      : (ms + kMusicFadeStepMs - 1) ~/ kMusicFadeStepMs - 1;
  return (steps * kMusicFadeStepMs).clamp(0, kMaxMusicFadeMs);
}

/// A typed fade length in seconds, as milliseconds; `null` if it isn't one.
int? fadeFromSeconds(double? seconds) => seconds == null || seconds < 0
    ? null
    : (seconds * 1000).round().clamp(0, kMaxMusicFadeMs);

/// A video node's music setting (a track's id, or one of these).
///
/// [kKeepMusic] (the default): whatever plays goes on. [kNoMusicTrack]:
/// the music fades out. A track: if it's the one playing it goes on, else
/// it crossfades in.
const kKeepMusic = '';
const kNoMusicTrack = 'none';

/// A piece of background music the project's video nodes can pick (made in
/// the Music section): imported audio [audioId] at [volume] (0 to 1),
/// looping or not, fading in and out over [fadeInMs] and [fadeOutMs].
@freezed
abstract class MusicTrack with _$MusicTrack {
  const factory MusicTrack({
    required String id,
    required String name,
    @Default('') String audioId,
    @Default(1.0) double volume,
    @Default(true) bool loop,
    @Default(1000) int fadeInMs,
    @Default(1000) int fadeOutMs,
  }) = _MusicTrack;

  factory MusicTrack.fromJson(Map<String, dynamic> json) =>
      _$MusicTrackFromJson(json);
}

/// The music of a screen (the main menu, the pause menu, an answer screen):
/// imported audio [audioId] at [volume], looping or not, with its fades.
/// On an answer screen it plays while the viewer chooses, over the story's
/// music, which pauses meanwhile.
@freezed
abstract class ScreenMusic with _$ScreenMusic {
  const factory ScreenMusic({
    required String audioId,
    @Default(1.0) double volume,
    @Default(true) bool loop,
    @Default(500) int fadeInMs,
    @Default(1000) int fadeOutMs,
  }) = _ScreenMusic;

  factory ScreenMusic.fromJson(Map<String, dynamic> json) =>
      _$ScreenMusicFromJson(json);
}
