// The Music section: the project's background tracks, which video nodes
// pick (a node playing the track that plays lets it go on; another track
// crossfades; "none" fades it out).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/core/document/music.dart';
import 'package:nutria_fmv_maker/features/media_library/providers/media_editor.dart';
import 'package:nutria_fmv_maker/features/nodes/widgets/music_rows.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_selectors.dart';
import 'package:nutria_fmv_maker/l10n/generated/app_localizations.dart';
import 'package:nutria_fmv_maker/ui/theme/app_theme.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_button.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_scroll_area.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_text.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_text_field.dart';

/// One card per track, with how tracks work above them and an add (+)
/// button floating over the list.
class MusicTracksPanel extends ConsumerWidget {
  const MusicTracksPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final t = AppLocalizations.of(context);
    final tracks = ref.watch(
      projectDocumentProvider.select((d) => d.musicTracks),
    );
    return Stack(
      children: [
        Positioned.fill(
          child: NutriaScrollArea(
            padding: EdgeInsets.fromLTRB(
              theme.dSectionPadding,
              0,
              theme.dSectionPadding,
              theme.dButtonHeight + theme.dSectionPadding * 2,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.all(theme.dPanelPadding),
                  child: NutriaText(
                    text: t.musicTracksHint,
                    state: NutriaTextState.inactive,
                    maxLines: 8,
                  ),
                ),
                for (final track in tracks) ...[
                  SizedBox(height: theme.dPanelPadding),
                  _TrackCard(key: ValueKey(track.id), track: track),
                ],
              ],
            ),
          ),
        ),
        Positioned(
          right: theme.dSectionPadding + theme.dScrollbarWidth,
          bottom: theme.dSectionPadding,
          child: NutriaButton.icon(
            icon: Icons.add,
            isAccented: true,
            tooltip: t.tooltipAddMusicTrack,
            onTap: () => ref
                .read(mediaEditorProvider)
                .addTrack(t.musicTrackDefaultName(tracks.length + 1)),
          ),
        ),
      ],
    );
  }
}

/// A track: its name and delete, its file, then how it plays.
class _TrackCard extends ConsumerStatefulWidget {
  const _TrackCard({super.key, required this.track});

  final MusicTrack track;

  @override
  ConsumerState<_TrackCard> createState() => _TrackCardState();
}

class _TrackCardState extends ConsumerState<_TrackCard> {
  // One undo step per typing session of the name.
  Object _nameSession = Object();

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final t = AppLocalizations.of(context);
    final mediaEditor = ref.read(mediaEditorProvider);
    final track = widget.track;
    final gap = SizedBox(height: theme.dPanelPadding);
    return Container(
      padding: EdgeInsets.all(theme.dPanelPadding),
      decoration: BoxDecoration(
        border: Border.all(color: theme.cDivider),
        borderRadius: BorderRadius.circular(theme.dPanelBorderRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: NutriaTextField(
                  text: track.name,
                  hint: t.musicTrackName,
                  onFocusChanged: (f) {
                    if (f) _nameSession = Object();
                  },
                  onChanged: (name) => mediaEditor.editTrack(
                    track.id,
                    (x) => x.copyWith(name: name),
                    mergeKey: _nameSession,
                  ),
                ),
              ),
              SizedBox(width: theme.dPanelPadding),
              NutriaButton.icon(
                icon: Icons.delete,
                tooltip: t.musicTrackDelete,
                onTap: () => mediaEditor.removeTrack(track.id),
              ),
            ],
          ),
          gap,
          audioRow(
            context,
            ref,
            label: t.musicFile,
            audioId: track.audioId.isEmpty ? null : track.audioId,
            onPicked: (id) => mediaEditor.editTrack(
              track.id,
              (x) => x.copyWith(audioId: id ?? ''),
            ),
          ),
          for (final row in musicPlayRows(
            context,
            ref,
            volume: track.volume,
            loop: track.loop,
            fadeInMs: track.fadeInMs,
            fadeOutMs: track.fadeOutMs,
            mergeKey: ('track', track.id),
            onChanged: ({volume, loop, fadeInMs, fadeOutMs, mergeKey}) =>
                mediaEditor.editTrack(
                  track.id,
                  (x) => x.copyWith(
                    volume: volume ?? x.volume,
                    loop: loop ?? x.loop,
                    fadeInMs: fadeInMs ?? x.fadeInMs,
                    fadeOutMs: fadeOutMs ?? x.fadeOutMs,
                  ),
                  mergeKey: mergeKey,
                ),
          )) ...[gap, row],
        ],
      ),
    );
  }
}
