// Music: background tracks that video nodes pick, the music of screens, and
// (read from older files) per-video music and pause music.
import 'package:nutria_fmv_protocol/src/enums.dart';

/// When a video's music stops.
enum FmvMusicEnd {
  /// When the track has played once (never, if it loops).
  trackEnds,

  /// When the choices appear.
  choicesAppear,

  /// When the video ends.
  videoEnds,

  /// It goes on into the next nodes, until one with music of its own.
  laterNodeChanges;

  static FmvMusicEnd? parse(Object? value) =>
      value is String ? fmvParseEnum(values, value) : null;
}

/// The music that plays with a video.
class FmvMusic {
  const FmvMusic({
    required this.track,
    this.end = FmvMusicEnd.videoEnds,
    this.loop = false,
    this.fadeOutMs = 1000,
    this.pauseWithVideo = true,
  });

  /// Path of the audio file.
  final String track;
  final FmvMusicEnd end;
  final bool loop;

  /// How long it fades out when it stops, in milliseconds.
  final int fadeOutMs;

  /// Whether it pauses while the video is paused at its end (see
  /// "pauseOnEnd"), not when the player is paused.
  final bool pauseWithVideo;

  Map<String, Object?> toJson() => {
        'track': track,
        'end': end.name,
        'loop': loop,
        'fadeOut': fadeOutMs,
        'pauseWithVideo': pauseWithVideo,
      };

  /// Reads music; `null` without a track.
  static FmvMusic? fromJson(Map<String, Object?> json) {
    final track = json['track'];
    if (track is! String) return null;
    final fadeOut = json['fadeOut'];
    return FmvMusic(
      track: track,
      end: FmvMusicEnd.parse(json['end']) ?? FmvMusicEnd.videoEnds,
      loop: json['loop'] == true,
      fadeOutMs: fadeOut is num ? fadeOut.round() : 1000,
      pauseWithVideo: json['pauseWithVideo'] != false,
    );
  }
}

/// The music that loops while the viewer chooses (ending when they have),
/// or in the main menu.
class FmvLoopMusic {
  const FmvLoopMusic({required this.track, this.fadeOutMs = 1000});

  final String track;

  /// How long it fades out when it stops, in milliseconds.
  final int fadeOutMs;

  Map<String, Object?> toJson() => {'track': track, 'fadeOut': fadeOutMs};

  static FmvLoopMusic? fromJson(Map<String, Object?> json) {
    final track = json['track'];
    if (track is! String) return null;
    final fadeOut = json['fadeOut'];
    return FmvLoopMusic(
      track: track,
      fadeOutMs: fadeOut is num ? fadeOut.round() : 1000,
    );
  }
}

/// A node's [FmvNode.musicTrack] that fades the music out.
const kFmvNoMusic = 'none';

/// A piece of music: a background track ("MusicTracks"), or a screen's
/// music. [volume] 0 to 1; it fades in over [fadeInMs] and out over
/// [fadeOutMs]. (Added after the first music.)
///
/// The rule for background tracks: a video node whose `musicTrack` is the
/// track playing lets it go on; another track crossfades to it; "none"
/// fades it out; a node without one keeps what plays.
class FmvMusicTrack {
  const FmvMusicTrack({
    required this.track,
    this.volume = 1,
    this.loop = true,
    this.fadeInMs = 0,
    this.fadeOutMs = 1000,
  });

  /// Path of the audio file.
  final String track;
  final double volume;
  final bool loop;
  final int fadeInMs;
  final int fadeOutMs;

  Map<String, Object?> toJson() => {
        'track': track,
        if (volume != 1) 'volume': volume,
        if (!loop) 'loop': false,
        if (fadeInMs > 0) 'fadeIn': fadeInMs,
        'fadeOut': fadeOutMs,
      };

  /// Reads a track; `null` without a file.
  static FmvMusicTrack? fromJson(Map<String, Object?> json) {
    final track = json['track'];
    if (track is! String) return null;
    int ms(Object? v, int fallback) => v is num ? v.round() : fallback;
    final volume = json['volume'];
    return FmvMusicTrack(
      track: track,
      volume: volume is num ? volume.toDouble().clamp(0, 1) : 1,
      loop: json['loop'] != false,
      fadeInMs: ms(json['fadeIn'], 0),
      fadeOutMs: ms(json['fadeOut'], 1000),
    );
  }
}
