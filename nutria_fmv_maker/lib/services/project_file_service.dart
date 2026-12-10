// Reads and writes project files (.nfmv) and exports (a .fmv with its
// media, or a .fmvpack bundle) on disk.
import 'dart:convert';
import 'dart:io';

import 'package:nutria_fmv_maker/core/document/media.dart';
import 'package:nutria_fmv_maker/core/document/project_document.dart';
import 'package:nutria_fmv_maker/core/protocol/export_plan.dart';
import 'package:nutria_fmv_maker/core/protocol/game_export.dart';
import 'package:nutria_fmv_maker/core/serialization/nfmv_codec.dart';
import 'package:nutria_fmv_maker/services/file_dialogs.dart';
import 'package:nutria_fmv_maker/services/windows_open_dialog.dart';
import 'package:nutria_fmv_protocol/bundle.dart';
import 'package:path/path.dart' as p;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'project_file_service.g.dart';

/// File extension of project saves.
const kProjectExtension = 'nfmv';

/// File extension of exports for the Player.
const kExportExtension = 'fmv';

/// A file couldn't be read or written. [cause] is the underlying error.
class ProjectIoException implements Exception {
  const ProjectIoException(this.path, this.cause);

  final String path;
  final FileSystemException cause;

  @override
  String toString() => 'ProjectIoException($path): ${cause.message}';
}

/// Disk access for projects. Holds no state: the current save path and the
/// dirty flag live in the document provider.
///
/// Errors are thrown as [ProjectIoException] (disk) or [NfmvFormatException]
/// (bad file contents). Cancelled dialogs return `null`, never throw.
class ProjectFileService {
  const ProjectFileService(this._dialogs);

  final FileDialogs _dialogs;

  /// Asks the user for a project file to open.
  Future<String?> pickProject() =>
      _dialogs.pickFile(extensions: const [kProjectExtension]);

  /// Asks the user for files to import, of every kind the library takes.
  /// [filters] (named in the editor's language) let the dialog show one
  /// kind at a time; [selected] is the one it starts on.
  Future<List<String>> pickMedia({
    List<FileFilter>? filters,
    int selected = 0,
  }) => _dialogs.pickFiles(
    extensions: kAllMediaExtensions,
    filters: filters,
    selected: selected,
  );

  /// Asks the user for one file of [kind].
  Future<String?> pickFileOf(MediaKind kind) =>
      _dialogs.pickFile(extensions: kMediaExtensions[kind]!);

  /// Asks the user for a folder.
  Future<String?> pickFolder() => _dialogs.pickFolder();

  /// Asks the user for a Twine story: Twee, or the HTML Twine publishes.
  Future<String?> pickTwineStory() =>
      _dialogs.pickFile(extensions: const ['twee', 'tw', 'html', 'htm', 'txt']);

  /// The text in the file at [path].
  Future<String> readText(String path) =>
      _guard(path, () => File(path).readAsString());

  /// Asks the user for video files only.
  Future<List<String>> pickVideoFiles() =>
      _dialogs.pickFiles(extensions: kMediaExtensions[MediaKind.video]!);

  /// Reads the project at [path]. Video paths stored relative to the project
  /// are preferred when those files exist, so moved project folders still work.
  Future<ProjectDocument> readProject(String path) async {
    final source = await _guard(path, () => File(path).readAsString());
    return NfmvCodec.decode(
      source,
      projectDir: p.dirname(path),
      fileExists: (file) => File(file).existsSync(),
    );
  }

  /// Saves [document] to [path], overwriting it.
  Future<void> writeProject(String path, ProjectDocument document) => _guard(
    path,
    () => File(
      path,
    ).writeAsString(NfmvCodec.encode(document, projectDir: p.dirname(path))),
  );

  /// Asks where to save [document], saves it, and returns the chosen path.
  Future<String?> saveProjectAs(
    ProjectDocument document, {
    String suggestedName = 'project',
  }) async {
    // The dialog writes the bytes itself, before we know the folder. Write a
    // valid file first, then rewrite it with paths relative to that folder.
    final chosen = await _saveWithDialog(
      '$suggestedName.$kProjectExtension',
      NfmvCodec.encode(document),
      kProjectExtension,
    );
    if (chosen == null) return null;
    await writeProject(chosen, document);
    return chosen;
  }

  /// Asks where to export (a .fmv, or a .fmvpack for [ExportMode.bundle])
  /// and returns the chosen path; the file there is written by
  /// [writeExport].
  Future<String?> pickExportPath({
    required ExportMode mode,
    String suggestedName = 'project',
  }) {
    final extension = mode == ExportMode.bundle
        ? kFmvBundleExtension
        : kExportExtension;
    return _saveWithDialog('$suggestedName.$extension', '', extension);
  }

  /// Writes an export at [path]: the story ([story], the .fmv text) and the
  /// [copies] of its media, next to it ([ExportMode.folder] and
  /// [ExportMode.relative]) or inside one bundle. [onProgress] gets the
  /// share done (0 to 1). Returns the files that couldn't be found (left
  /// out).
  Future<List<String>> writeExport(
    String path,
    ExportMode mode,
    String story,
    List<ExportCopy> copies, {
    void Function(double done)? onProgress,
  }) => _guard(path, () async {
    final missing = <String>[];
    final present = <ExportCopy>[];
    var total = 0;
    for (final copy in copies) {
      final file = File(copy.from);
      if (file.existsSync()) {
        present.add(copy);
        total += file.lengthSync();
      } else {
        missing.add(copy.from);
      }
    }
    var before = 0;
    void progress(int copied) =>
        onProgress?.call(total == 0 ? 1 : (before + copied) / total);

    if (mode == ExportMode.bundle) {
      final writer = await FmvBundleWriter.create(path);
      await writer.addText(kFmvBundleStory, story);
      for (final copy in present) {
        await writer.addFile(copy.to, copy.from, onProgress: progress);
        before += File(copy.from).lengthSync();
      }
      await writer.close();
    } else {
      await File(path).writeAsString(story);
      final dir = p.dirname(path);
      for (final copy in present) {
        final source = File(copy.from);
        final target = File(p.join(dir, p.joinAll(copy.to.split('/'))));
        if (!_upToDate(source, target)) {
          await target.parent.create(recursive: true);
          final sink = target.openWrite();
          var copied = 0;
          await for (final chunk in source.openRead()) {
            sink.add(chunk);
            copied += chunk.length;
            progress(copied);
          }
          await sink.close();
        }
        before += source.lengthSync();
        progress(0);
      }
    }
    onProgress?.call(1);
    return missing;
  });

  /// The total size of the files of [paths] that exist, in bytes.
  int sizeOfFiles(Iterable<String> paths) => [
    for (final path in paths)
      if (File(path).existsSync()) File(path).lengthSync(),
  ].fold(0, (a, b) => a + b);

  /// The size of everything in [folder], in bytes.
  int sizeOfFolder(String folder) => Directory(folder)
      .listSync(recursive: true)
      .whereType<File>()
      .fold(0, (sum, f) => sum + f.lengthSync());

  /// Where a game named [name] goes in [parent]: `<parent>/<name>`, unless
  /// something other than an earlier export of a game (with its
  /// [kGameStoryFile]) is there; then `<name> (2)`, and so on. Nothing the
  /// user made is overwritten.
  String gameFolder(String parent, String name) {
    for (var n = 1; ; n++) {
      final folder = p.join(parent, n == 1 ? name : '$name ($n)');
      final dir = Directory(folder);
      if (!dir.existsSync() ||
          dir.listSync().isEmpty ||
          File(p.join(folder, kGameStoryFile)).existsSync()) {
        return folder;
      }
    }
  }

  /// Copies the Player's [runtime] folder into [folder], its program
  /// ([kRuntimeExe]) as `<exeName>.exe`, and returns that program's path.
  /// Files copied by an earlier export that haven't changed are kept; the
  /// program is always copied anew (its icon is written afterwards).
  Future<String> copyRuntime(
    String runtime,
    String folder,
    String exeName, {
    void Function(double done)? onProgress,
  }) => _guard(folder, () async {
    final files = Directory(
      runtime,
    ).listSync(recursive: true).whereType<File>().toList();
    final total = files.fold(0, (sum, f) => sum + f.lengthSync());
    final exe = p.join(folder, '$exeName.exe');
    var done = 0;
    for (final file in files) {
      final relative = p.relative(file.path, from: runtime);
      final isExe = relative.toLowerCase() == kRuntimeExe;
      final target = File(isExe ? exe : p.join(folder, relative));
      if (isExe || !_upToDate(file, target)) {
        await target.parent.create(recursive: true);
        await file.copy(target.path);
      }
      done += file.lengthSync();
      onProgress?.call(total == 0 ? 1 : done / total);
    }
    return exe;
  });

  /// Zips [folder] as [zipPath], its files under the folder's own name, so
  /// unzipping gives the folder. Everything is compressed but the bundle.
  Future<void> zipFolder(
    String folder,
    String zipPath, {
    void Function(double done)? onProgress,
  }) => _guard(zipPath, () async {
    final files = Directory(
      folder,
    ).listSync(recursive: true).whereType<File>().toList();
    final total = files.fold(0, (sum, f) => sum + f.lengthSync());
    final root = p.basename(folder);
    final writer = await FmvBundleWriter.create(zipPath);
    var before = 0;
    for (final file in files) {
      final name = [
        root,
        ...p.split(p.relative(file.path, from: folder)),
      ].join('/');
      await writer.addFile(
        name,
        file.path,
        deflate: compressInGameZip(name),
        onProgress: (n) =>
            onProgress?.call(total == 0 ? 1 : (before + n) / total),
      );
      before += file.lengthSync();
    }
    await writer.close();
    onProgress?.call(1);
  });

  /// Whether [target] already is [source] or a copy of it made since it
  /// last changed (exporting again doesn't copy everything again).
  static bool _upToDate(File source, File target) {
    if (p.equals(source.absolute.path, target.absolute.path)) return true;
    if (!target.existsSync()) return false;
    return target.lengthSync() == source.lengthSync() &&
        !target.lastModifiedSync().isBefore(source.lastModifiedSync());
  }

  Future<String?> _saveWithDialog(
    String fileName,
    String contents,
    String extension,
  ) async {
    final chosen = await _dialogs.saveFile(
      fileName: fileName,
      bytes: utf8.encode(contents),
    );
    if (chosen == null) return null;
    // The Windows dialog has no type filter, so the user can drop the
    // extension. Move the file to the name with the extension.
    if (p.extension(chosen).toLowerCase() == '.$extension') return chosen;
    final fixed = '$chosen.$extension';
    await _guard(fixed, () => File(chosen).rename(fixed));
    return fixed;
  }

  Future<T> _guard<T>(String path, Future<T> Function() action) async {
    try {
      return await action();
    } on FileSystemException catch (e) {
      throw ProjectIoException(path, e);
    }
  }
}

/// The app's [ProjectFileService].
@Riverpod(keepAlive: true)
ProjectFileService projectFileService(Ref ref) =>
    ProjectFileService(ref.watch(fileDialogsProvider));
