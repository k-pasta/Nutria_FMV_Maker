// Music rows: the track a video node (or its defaults) picks, a screen's
// music, and a background track's own settings (the Music section).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/core/document/media.dart';
import 'package:nutria_fmv_maker/core/document/music.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_selectors.dart';
import 'package:nutria_fmv_maker/features/project_settings/widgets/setting_rows.dart';
import 'package:nutria_fmv_maker/features/screens/providers/screen_editor.dart';
import 'package:nutria_fmv_maker/features/video_preview/providers/video_preview_provider.dart';
import 'package:nutria_fmv_maker/l10n/generated/app_localizations.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_context_menu.dart';

/// A fade length as the rows show it, e.g. "0.5 s".
String fadeLabel(int ms) =>
    '${(ms / 1000).toStringAsFixed(ms % 1000 == 0 ? 0 : (ms % 100 == 0 ? 1 : 2))} s';

/// The name of music setting [id]: keep, none, or a track's name.
String musicPickLabel(String id, List<MusicTrack> tracks, AppLocalizations t) =>
    switch (id) {
      kKeepMusic => t.musicKeep,
      kNoMusicTrack => t.musicNone,
      _ => tracks.where((x) => x.id == id).firstOrNull?.name ?? t.musicKeep,
    };

/// The music row of a video node's settings, or (without [onReset]) of a
/// color's defaults: keep what plays, none, or one of the project's tracks.
class MusicTrackRow extends ConsumerWidget {
  const MusicTrackRow({
    super.key,
    required this.trackId,
    required this.onPicked,
    this.onReset,
  });

  final String trackId;
  final ValueChanged<String> onPicked;

  /// Drops the override (shown accented).
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final tracks = ref.watch(
      projectDocumentProvider.select((d) => d.musicTracks),
    );
    final ids = [kKeepMusic, kNoMusicTrack, for (final x in tracks) x.id];
    return SearchRow(
      label: t.musicTrack,
      text: musicPickLabel(trackId, tracks, t),
      isPlaceholder: trackId == kKeepMusic,
      isAccented: onReset != null,
      options: [for (final id in ids) musicPickLabel(id, tracks, t)],
      onSelected: (i) => onPicked(ids[i]),
      onReset: onReset,
    );
  }
}

/// Picks imported audio (or none), with right-click to hear it.
class AudioRow extends ConsumerWidget {
  const AudioRow({
    super.key,
    required this.label,
    required this.audioId,
    required this.onPicked,
  });

  final String label;
  final String? audioId;
  final ValueChanged<String?> onPicked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final audioId = this.audioId;
    final audio = [
      for (final m in ref.watch(mediaAssetsProvider))
        if (m.kind == MediaKind.audio) m,
    ];
    final name = ref.watch(
      mediaAssetProvider(audioId ?? '').select((a) => a?.fileName),
    );
    return SearchRow(
      label: label,
      text: name ?? t.musicNone,
      isPlaceholder: name == null,
      options: [for (final m in audio) m.fileName],
      emptyText: t.musicNoAudio,
      onSelected: (i) => onPicked(audio[i].id),
      onReset: audioId == null ? null : () => onPicked(null),
      resetTooltip: t.musicRemove,
      menu: audioId == null
          ? null
          : [
              NutriaContextMenuItem(
                icon: Icons.play_arrow,
                label: t.musicPlayPreview,
                onSelected: () =>
                    ref.read(videoPreviewProvider.notifier).showMedia(audioId),
              ),
            ],
    );
  }
}

/// How a piece of music plays: volume, loop, fade in and out.
class MusicPlayRows extends StatelessWidget {
  const MusicPlayRows({
    super.key,
    required this.volume,
    required this.loop,
    required this.fadeInMs,
    required this.fadeOutMs,
    required this.onChanged,
  });

  final double volume;
  final bool loop;
  final int fadeInMs;
  final int fadeOutMs;

  /// What the user changed (the rest is `null`).
  final void Function({
    double? volume,
    bool? loop,
    int? fadeInMs,
    int? fadeOutMs,
    Object? mergeKey,
  })
  onChanged;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return SpacedRows(
      rows: [
        NumberRow(
          label: t.musicVolume,
          text: '${(volume * 100).round()}',
          onStep: (d) => onChanged(volume: (volume + d * 0.05).clamp(0.0, 1.0)),
          onTyped: (v, {mergeKey}) =>
              onChanged(volume: (v / 100).clamp(0.0, 1.0), mergeKey: mergeKey),
        ),
        SwitchRow(
          label: t.musicLoop,
          value: loop,
          onChanged: (v) => onChanged(loop: v),
        ),
        _fade(
          t.musicFadeIn,
          fadeInMs,
          (ms, {mergeKey}) => onChanged(fadeInMs: ms, mergeKey: mergeKey),
        ),
        _fade(
          t.musicFadeOut,
          fadeOutMs,
          (ms, {mergeKey}) => onChanged(fadeOutMs: ms, mergeKey: mergeKey),
        ),
      ],
    );
  }

  Widget _fade(String label, int ms, MergedChange<int> set) => NumberRow(
    label: label,
    text: (ms / 1000).toStringAsFixed(2),
    decimals: true,
    onStep: (d) => set(stepFade(ms, d)),
    onTyped: (seconds, {mergeKey}) {
      if (fadeFromSeconds(seconds) case final value?) {
        set(value, mergeKey: mergeKey);
      }
    },
    options: optionsMenu(kMusicFadeSteps, ms, fadeLabel, (v) => set(v)),
  );
}

/// The music of screen [screenId] (main menu, pause menu, answer screen):
/// the file, then how it plays.
class ScreenMusicRows extends ConsumerWidget {
  const ScreenMusicRows({super.key, required this.screenId});

  final String screenId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final screenEditor = ref.read(screenEditorProvider);
    final music = ref.watch(
      projectDocumentProvider.select(
        (d) => d.screens.where((s) => s.id == screenId).firstOrNull?.music,
      ),
    );
    void set(ScreenMusic? next, {Object? mergeKey}) =>
        screenEditor.setMusic(screenId, next, mergeKey: mergeKey);
    return SpacedRows(
      rows: [
        AudioRow(
          label: t.musicScreen,
          audioId: music?.audioId,
          onPicked: (id) => set(
            id == null
                ? null
                : (music ?? ScreenMusic(audioId: id)).copyWith(audioId: id),
          ),
        ),
        if (music != null)
          MusicPlayRows(
            volume: music.volume,
            loop: music.loop,
            fadeInMs: music.fadeInMs,
            fadeOutMs: music.fadeOutMs,
            onChanged: ({volume, loop, fadeInMs, fadeOutMs, mergeKey}) => set(
              music.copyWith(
                volume: volume ?? music.volume,
                loop: loop ?? music.loop,
                fadeInMs: fadeInMs ?? music.fadeInMs,
                fadeOutMs: fadeOutMs ?? music.fadeOutMs,
              ),
              mergeKey: mergeKey,
            ),
          ),
      ],
    );
  }
}
