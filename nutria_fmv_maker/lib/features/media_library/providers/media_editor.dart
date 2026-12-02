// Named, undoable editing commands for imported media and music tracks:
// importing, relinking, subtitles, and the tracks nodes play.
import 'package:nutria_fmv_maker/core/document/media.dart';
import 'package:nutria_fmv_maker/core/document/music.dart';
import 'package:nutria_fmv_maker/core/graph/graph_ops.dart';
import 'package:nutria_fmv_maker/features/preferences/providers/preferences_provider.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_editor.dart';
import 'package:nutria_fmv_maker/services/media_files_service.dart';
import 'package:nutria_fmv_maker/services/project_file_service.dart';
import 'package:nutria_fmv_maker/services/windows_open_dialog.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'media_editor.g.dart';

/// The commands of Imported Media and the Music section.
class MediaEditor extends DocumentEditor {
  MediaEditor(super.ref);

  // ------------------------------------------------------------------ media

  /// Asks for files of any kind and imports them. Returns their asset ids.
  /// [filters] and [selected] are the dialog's file types (see
  /// `ProjectFileService.pickMedia`).
  Future<List<String>> pickAndImport({
    List<FileFilter>? filters,
    int selected = 0,
  }) async {
    final paths = await ref
        .read(projectFileServiceProvider)
        .pickMedia(filters: filters, selected: selected);
    return importFiles(paths);
  }

  /// Imports [paths] as one undo step. Already imported files are reused.
  /// Returns the asset id for each path, in order.
  List<String> importFiles(List<String> paths) {
    final ids = <String>[];
    document.apply('Import files', (d) {
      var doc = d;
      for (final path in paths) {
        final (next, id) = doc.importMedia(MediaAsset(id: newId(), path: path));
        doc = next;
        ids.add(id);
      }
      final autoLink = ref.read(preferencesProvider).autoLinkSubtitles;
      return autoLink ? doc.autoLinkSubtitles() : doc;
    });
    return ids;
  }

  /// Links subtitle file [subtitleId] to video [videoId] for [language]
  /// (`''`: the main one), as one undo step.
  void linkSubtitle(
    String videoId,
    String subtitleId, {
    String language = '',
  }) => document.apply(
    'Link subtitles',
    (d) => d.linkSubtitle(videoId, subtitleId, language: language),
  );

  /// Video [videoId] no longer has subtitles.
  void unlinkSubtitle(String videoId) =>
      document.apply('Unlink subtitles', (d) => d.unlinkSubtitle(videoId));

  /// Points imported file [id] at [path] instead, as one undo step. Nodes
  /// using it follow.
  void relink(String id, String path) =>
      document.apply('Relink file', (d) => d.setMediaPath(id, path));

  /// Points each missing file of [ids] at the file of the same name directly
  /// in [folder], as one undo step. Returns how many were found.
  int relinkFromFolder(Set<String> ids, String folder) {
    final files = ref.read(mediaFilesProvider).filesIn(folder);
    var found = 0;
    document.apply('Locate missing files', (d) {
      final (next, relinked) = d.relinkByName(ids, files);
      found = relinked.length;
      return next;
    });
    return found;
  }

  // ------------------------------------------------------------------ music

  /// Video node [nodeId] plays imported audio [audioId] as its music: the
  /// track that plays it (made, named after the file, if there's none
  /// yet). One undo step.
  void setNodeMusic(String nodeId, String audioId) {
    final existing = current.musicTracks
        .where((t) => t.audioId == audioId)
        .firstOrNull;
    final trackId = existing?.id ?? newId();
    final name = current.mediaById(audioId)?.fileName ?? audioId;
    document.apply('Set music', (d) {
      final doc = existing == null
          ? d.addMusicTrack(trackId, _withoutExtension(name), audioId)
          : d;
      final overrides = doc.node(nodeId).overridesOrNull;
      if (overrides == null) return doc;
      return doc.setOverrides(
        nodeId,
        overrides.copyWith(musicTrackId: trackId),
      );
    });
  }

  static String _withoutExtension(String name) {
    final dot = name.lastIndexOf('.');
    return dot > 0 ? name.substring(0, dot) : name;
  }

  /// Adds a music track (playing [audioId], if given) and returns its id.
  String addTrack(String name, {String audioId = ''}) {
    final id = newId();
    document.apply(
      'New music track',
      (d) => d.addMusicTrack(id, name, audioId),
    );
    return id;
  }

  /// Edits music track [id]; with a [mergeKey], one typing session or drag
  /// is one undo step.
  void editTrack(
    String id,
    MusicTrack Function(MusicTrack t) edit, {
    Object? mergeKey,
  }) => document.apply(
    'Change music track',
    (d) => d.editMusicTrack(id, edit),
    mergeKey: mergeKey,
  );

  void removeTrack(String id) =>
      document.apply('Delete music track', (d) => d.removeMusicTrack(id));
}

/// The app's [MediaEditor].
@Riverpod(keepAlive: true)
MediaEditor mediaEditor(Ref ref) => MediaEditor(ref);
