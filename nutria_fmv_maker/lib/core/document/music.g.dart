// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'music.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MusicTrack _$MusicTrackFromJson(Map<String, dynamic> json) => _MusicTrack(
  id: json['id'] as String,
  name: json['name'] as String,
  audioId: json['audioId'] as String? ?? '',
  volume: (json['volume'] as num?)?.toDouble() ?? 1.0,
  loop: json['loop'] as bool? ?? true,
  fadeInMs: (json['fadeInMs'] as num?)?.toInt() ?? 1000,
  fadeOutMs: (json['fadeOutMs'] as num?)?.toInt() ?? 1000,
);

Map<String, dynamic> _$MusicTrackToJson(_MusicTrack instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'audioId': instance.audioId,
      'volume': instance.volume,
      'loop': instance.loop,
      'fadeInMs': instance.fadeInMs,
      'fadeOutMs': instance.fadeOutMs,
    };

_ScreenMusic _$ScreenMusicFromJson(Map<String, dynamic> json) => _ScreenMusic(
  audioId: json['audioId'] as String,
  volume: (json['volume'] as num?)?.toDouble() ?? 1.0,
  loop: json['loop'] as bool? ?? true,
  fadeInMs: (json['fadeInMs'] as num?)?.toInt() ?? 500,
  fadeOutMs: (json['fadeOutMs'] as num?)?.toInt() ?? 1000,
);

Map<String, dynamic> _$ScreenMusicToJson(_ScreenMusic instance) =>
    <String, dynamic>{
      'audioId': instance.audioId,
      'volume': instance.volume,
      'loop': instance.loop,
      'fadeInMs': instance.fadeInMs,
      'fadeOutMs': instance.fadeOutMs,
    };
