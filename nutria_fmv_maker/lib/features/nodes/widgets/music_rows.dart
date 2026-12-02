// Music rows: the track a video node (or its defaults) picks, a screen's
// music, and a background track's own settings (the Music section).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/core/document/media.dart';
import 'package:nutria_fmv_maker/core/document/music.dart';
import 'package:nutria_fmv_maker/core/document/node.dart';
import 'package:nutria_fmv_maker/core/document/video_settings.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_selectors.dart';
import 'package:nutria_fmv_maker/features/project/providers/graph_editor.dart';
import 'package:nutria_fmv_maker/features/screens/providers/screen_editor.dart';
import 'package:nutria_fmv_maker/features/shell/providers/overlay_provider.dart';
import 'package:nutria_fmv_maker/features/video_preview/providers/video_preview_provider.dart';
import 'package:nutria_fmv_maker/l10n/generated/app_localizations.dart';
import 'package:nutria_fmv_maker/ui/theme/app_theme.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_context_menu.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_number_field.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_search_menu.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_setting_row.dart';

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
/// An override is accented, with (x) ([onReset]) to drop it.
Widget musicPickRow(
  BuildContext context,
  WidgetRef ref, {
  required String trackId,
  required ValueChanged<String> onPicked,
  bool isAccented = false,
  VoidCallback? onReset,
}) {
  final t = AppLocalizations.of(context);
  final tracks = ref.watch(
    projectDocumentProvider.select((d) => d.musicTracks),
  );
  final ids = [kKeepMusic, kNoMusicTrack, for (final x in tracks) x.id];
  return NutriaSettingRow(
    label: t.musicTrack,
    value: '',
    isAccented: isAccented,
    onReset: onReset,
    resetTooltip: t.tooltipResetOverride,
    field: NutriaSearchMenu(
      label: musicPickLabel(trackId, tracks, t),
      isPlaceholder: trackId == kKeepMusic,
      isAccented: isAccented,
      options: [for (final id in ids) musicPickLabel(id, tracks, t)],
      searchHint: t.logicSearchVariables,
      onSelected: (i) => onPicked(ids[i]),
      onOpenChanged: ref.read(overlayProvider.notifier).setContextMenuOpen,
    ),
  );
}

/// The music rows of video node [node]: its track, from its defaults unless
/// it overrides it.
List<Widget> musicRows(BuildContext context, WidgetRef ref, Node node) {
  final editor = ref.read(graphEditorProvider);
  final settings = ref.watch(effectiveSettingsProvider(node.id));
  final overridden =
      node.overridesOrNull?.activeTypes.contains(VideoSettingType.music) ??
      false;
  return [
    musicPickRow(
      context,
      ref,
      trackId: settings.musicTrackId,
      isAccented: overridden,
      onReset: overridden
          ? () => editor.disableOverride(node.id, VideoSettingType.music)
          : null,
      onPicked: (id) => editor.editOverrides(
        node.id,
        (o) => o.enable(
          VideoSettingType.music,
          settings.copyWith(musicTrackId: id),
        ),
      ),
    ),
  ];
}

/// A row picking imported audio (or none), with right-click to hear it.
Widget audioRow(
  BuildContext context,
  WidgetRef ref, {
  required String label,
  required String? audioId,
  required ValueChanged<String?> onPicked,
}) {
  final t = AppLocalizations.of(context);
  final menuOpen = ref.read(overlayProvider.notifier).setContextMenuOpen;
  final audio = [
    for (final m in ref.watch(mediaAssetsProvider))
      if (m.kind == MediaKind.audio) m,
  ];
  final name = ref.watch(
    mediaAssetProvider(audioId ?? '').select((a) => a?.fileName),
  );
  return NutriaSettingRow(
    label: label,
    value: '',
    onReset: audioId == null ? null : () => onPicked(null),
    resetTooltip: t.musicRemove,
    field: NutriaSearchMenu(
      label: name ?? t.musicNone,
      isPlaceholder: name == null,
      options: [for (final m in audio) m.fileName],
      searchHint: t.logicSearchVariables,
      emptyText: t.musicNoAudio,
      onSelected: (i) => onPicked(audio[i].id),
      onOpenChanged: menuOpen,
    ),
    options: audioId == null
        ? null
        : [
            NutriaContextMenuItem(
              icon: Icons.play_arrow,
              label: t.musicPlayPreview,
              onSelected: () =>
                  ref.read(videoPreviewProvider.notifier).showMedia(audioId),
            ),
          ],
    onOptionsOpenChanged: menuOpen,
  );
}

/// How a piece of music plays: volume, loop, fade in and out. [mergeKey]
/// makes one typing session or drag a single undo step.
List<Widget> musicPlayRows(
  BuildContext context,
  WidgetRef ref, {
  required double volume,
  required bool loop,
  required int fadeInMs,
  required int fadeOutMs,
  required void Function({
    double? volume,
    bool? loop,
    int? fadeInMs,
    int? fadeOutMs,
    Object? mergeKey,
  })
  onChanged,
  required Object mergeKey,
}) {
  final t = AppLocalizations.of(context);
  final editor = ref.read(graphEditorProvider);
  final menuOpen = ref.read(overlayProvider.notifier).setContextMenuOpen;
  Widget fade(String label, int ms, void Function(int ms, Object? key) set) =>
      NutriaSettingRow(
        label: label,
        value: '',
        field: NutriaNumberField(
          text: (ms / 1000).toStringAsFixed(2),
          decimals: true,
          onStep: (d) => set(stepFade(ms, d), null),
          onDragStart: editor.beginValueDrag,
          onDragEnd: editor.endValueDrag,
          onChanged: (text) {
            final value = fadeFromSeconds(NutriaNumberField.parse(text));
            if (value != null) set(value, (mergeKey, label));
          },
        ),
        options: [
          for (final step in kMusicFadeSteps)
            NutriaContextMenuItem(
              icon: step == ms ? Icons.check : Icons.circle_outlined,
              label: fadeLabel(step),
              onSelected: () => set(step, null),
            ),
        ],
        onOptionsOpenChanged: menuOpen,
      );
  return [
    NutriaSettingRow(
      label: t.musicVolume,
      value: '',
      field: NutriaNumberField(
        text: '${(volume * 100).round()}',
        onStep: (d) => onChanged(volume: (volume + d * 0.05).clamp(0.0, 1.0)),
        onDragStart: editor.beginValueDrag,
        onDragEnd: editor.endValueDrag,
        onChanged: (text) {
          if (NutriaNumberField.parse(text) case final v?) {
            onChanged(
              volume: (v / 100).clamp(0.0, 1.0),
              mergeKey: (mergeKey, 'volume'),
            );
          }
        },
      ),
    ),
    NutriaSettingRow(
      label: t.musicLoop,
      value: loop ? t.essentialsYes : t.essentialsNo,
      onTap: () => onChanged(loop: !loop),
    ),
    fade(
      t.musicFadeIn,
      fadeInMs,
      (ms, key) => onChanged(fadeInMs: ms, mergeKey: key),
    ),
    fade(
      t.musicFadeOut,
      fadeOutMs,
      (ms, key) => onChanged(fadeOutMs: ms, mergeKey: key),
    ),
  ];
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
    final gap = SizedBox(height: context.appTheme.dPanelPadding);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        audioRow(
          context,
          ref,
          label: t.musicScreen,
          audioId: music?.audioId,
          onPicked: (id) => set(
            id == null
                ? null
                : (music ?? ScreenMusic(audioId: id)).copyWith(audioId: id),
          ),
        ),
        if (music != null)
          for (final row in musicPlayRows(
            context,
            ref,
            volume: music.volume,
            loop: music.loop,
            fadeInMs: music.fadeInMs,
            fadeOutMs: music.fadeOutMs,
            mergeKey: ('screen music', screenId),
            onChanged: ({volume, loop, fadeInMs, fadeOutMs, mergeKey}) => set(
              music.copyWith(
                volume: volume ?? music.volume,
                loop: loop ?? music.loop,
                fadeInMs: fadeInMs ?? music.fadeInMs,
                fadeOutMs: fadeOutMs ?? music.fadeOutMs,
              ),
              mergeKey: mergeKey,
            ),
          )) ...[gap, row],
      ],
    );
  }
}
