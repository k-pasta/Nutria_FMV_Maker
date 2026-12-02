// Where an export's media go and the paths the .fmv writes for them: never
// absolute (they'd give away the author's folders and break on any other
// computer), always relative to the exported story.
import 'package:nutria_fmv_maker/core/document/media.dart';
import 'package:nutria_fmv_maker/core/document/project_document.dart';
import 'package:nutria_fmv_maker/core/graph/story_stats.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';
import 'package:path/path.dart' as p;

/// How a story is exported.
enum ExportMode {
  /// The .fmv and a `media` folder next to it with copies of the files:
  /// the folder can be moved or shared as it is.
  folder,

  /// The .fmv only, with paths from it to the files where they are (files
  /// on another drive, which no relative path reaches, are copied into
  /// `media`).
  relative,

  /// One .fmvpack file with the story and the files.
  bundle,

  /// A game for Windows: a folder with the Player's runtime renamed after
  /// the story, and the story as a bundle next to it (see
  /// `game_export.dart`).
  game,
}

/// A file the export copies: from [from] (on disk) to [to] (relative to the
/// exported story, with `/`).
typedef ExportCopy = ({String from, String to});

/// What an export writes: [document] with each used file's path as the
/// .fmv should write it, and the files to copy.
typedef ExportPlan = ({ProjectDocument document, List<ExportCopy> copies});

/// Plans exporting [document] in [mode] to a story in folder [exportDir].
ExportPlan planExport(
  ProjectDocument document,
  ExportMode mode, {
  required String exportDir,
}) {
  final used = usedMediaIds(document);
  final copies = <ExportCopy>[];
  final taken = <String>{};

  /// A name in `media` no other copied file has (case aside: Windows and
  /// macOS don't tell `A.mp4` from `a.mp4`).
  String uniqueName(String fileName) {
    final base = p.basenameWithoutExtension(fileName);
    final extension = p.extension(fileName);
    var name = fileName;
    for (var n = 2; taken.contains(name.toLowerCase()); n++) {
      name = '$base ($n)$extension';
    }
    taken.add(name.toLowerCase());
    return name;
  }

  String copyIn(MediaAsset asset) {
    final to = '$kFmvMediaFolder/${uniqueName(asset.fileName)}';
    copies.add((from: asset.path, to: to));
    return to;
  }

  String exportedPath(MediaAsset asset) {
    if (mode != ExportMode.relative) return copyIn(asset);
    // Another drive: no relative path reaches it.
    if (p.rootPrefix(asset.path).toLowerCase() !=
        p.rootPrefix(exportDir).toLowerCase()) {
      return copyIn(asset);
    }
    return p.relative(asset.path, from: exportDir).replaceAll(r'\', '/');
  }

  return (
    document: document.copyWith(
      media: [
        for (final asset in document.media)
          used.contains(asset.id)
              ? asset.copyWith(path: exportedPath(asset))
              : asset,
      ],
    ),
    copies: copies,
  );
}
