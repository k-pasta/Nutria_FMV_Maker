// The open project: its document, undo history, save path and file actions.
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nutria_fmv_maker/core/document/project_document.dart';
import 'package:nutria_fmv_maker/core/history/document_timeline.dart';
import 'package:nutria_fmv_maker/core/protocol/export_plan.dart';
import 'package:nutria_fmv_maker/core/protocol/fmv_exporter.dart';
import 'package:nutria_fmv_maker/core/protocol/game_export.dart';
import 'package:nutria_fmv_maker/features/preferences/providers/preferences_provider.dart';
import 'package:nutria_fmv_maker/features/project/providers/recent_projects_provider.dart';
import 'package:nutria_fmv_maker/services/exe_resources.dart';
import 'package:nutria_fmv_maker/services/game_runtime.dart';
import 'package:nutria_fmv_maker/services/icon_renderer.dart';
import 'package:nutria_fmv_maker/services/project_file_service.dart';
import 'package:path/path.dart' as p;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

part 'document_provider.freezed.dart';
part 'document_provider.g.dart';

/// Makes unique ids for nodes, choices and videos. Override in tests.
/// What an export did: its [outcome], where it went ([path]: the story, or
/// a game's folder), the story's problems ([issues]), the files that
/// couldn't be found ([missing]), and whether a game's icon or name couldn't
/// be written ([brandFailed]).
typedef ExportResult = ({
  FileOutcome outcome,
  String? path,
  List<ExportIssue> issues,
  List<String> missing,
  bool brandFailed,
});

@Riverpod(keepAlive: true)
String Function() idGenerator(Ref ref) => const Uuid().v4;

/// Result of a file action. Failures are thrown, not returned (see
/// [ProjectFileService]).
enum FileOutcome { done, cancelled }

/// Everything about the open project that isn't editor UI state.
@freezed
abstract class DocumentState with _$DocumentState {
  const DocumentState._();

  const factory DocumentState({
    required DocumentTimeline timeline,

    /// The document as last saved or loaded; [isDirty] compares against it.
    required ProjectDocument savedDocument,

    /// Where the project was last saved or loaded from. `null` if never saved.
    String? savePath,

    /// Increments whenever a different project is opened or created, so
    /// editor state (selection, preview…) can reset itself.
    @Default(0) int generation,
  }) = _DocumentState;

  ProjectDocument get document => timeline.current;

  /// Whether there are unsaved changes. Identity is enough: every edit makes a
  /// new document, and undoing back to the saved state restores that instance.
  bool get isDirty => !identical(timeline.current, savedDocument);
}

/// Owns the open project. **Every** document change goes through [apply] (or a
/// transaction), which is what makes undo/redo work for every edit.
@Riverpod(keepAlive: true)
class DocumentNotifier extends _$DocumentNotifier {
  @override
  DocumentState build() => _fresh(ProjectDocument.empty(), generation: 0);

  ProjectFileService get _files => ref.read(projectFileServiceProvider);

  // ---------------------------------------------------------------- editing

  /// Applies [edit] as one undo step named [label] (or as part of the open
  /// transaction). See [DocumentTimeline.apply] for [mergeKey].
  void apply(
    String label,
    ProjectDocument Function(ProjectDocument document) edit, {
    Object? mergeKey,
  }) => _setTimeline(state.timeline.apply(label, edit, mergeKey: mergeKey));

  /// Starts grouping edits into one undo step, for continuous gestures.
  void beginTransaction(String label) =>
      _setTimeline(state.timeline.beginTransaction(label));

  /// Ends the gesture started with [beginTransaction].
  void commit() => _setTimeline(state.timeline.commit());

  /// Abandons the gesture and restores the document from before it.
  void cancel() => _setTimeline(state.timeline.cancel());

  void undo() => _setTimeline(state.timeline.undo());
  void redo() => _setTimeline(state.timeline.redo());

  void _setTimeline(DocumentTimeline timeline) {
    if (!identical(timeline, state.timeline)) {
      state = state.copyWith(timeline: timeline);
    }
  }

  // ------------------------------------------------------------------ files

  /// Replaces the project with an empty one. Callers ask about unsaved
  /// changes first.
  void newProject() =>
      state = _fresh(ProjectDocument.empty(), generation: state.generation + 1);

  /// Asks for a project file and opens it.
  Future<FileOutcome> open() async {
    final path = await _files.pickProject();
    if (path == null) return FileOutcome.cancelled;
    await openPath(path);
    return FileOutcome.done;
  }

  /// Opens the project at [path].
  Future<void> openPath(String path) async {
    final document = await _files.readProject(path);
    state = _fresh(document, generation: state.generation + 1, path: path);
    ref.read(recentProjectsProvider.notifier).add(path);
  }

  /// Saves to the current path, or asks for one if the project is new.
  Future<FileOutcome> save() async {
    final path = state.savePath;
    if (path == null) return saveAs();
    final document = state.document;
    await _files.writeProject(path, document);
    state = state.copyWith(savedDocument: document);
    return FileOutcome.done;
  }

  /// Asks where to save and saves there.
  Future<FileOutcome> saveAs() async {
    final document = state.document;
    final path = await _files.saveProjectAs(
      document,
      suggestedName: _suggestedName(),
    );
    if (path == null) return FileOutcome.cancelled;
    state = state.copyWith(savedDocument: document, savePath: path);
    ref.read(recentProjectsProvider.notifier).add(path);
    return FileOutcome.done;
  }

  /// Exports the story for the Player in [mode] (see [ExportMode]), with
  /// [onProgress] (0 to 1) while files are copied. Problems such as nodes
  /// without a video don't stop the export; they're returned so the UI can
  /// report them, with the files that couldn't be found ([missing]). A game
  /// ([ExportMode.game]) also makes a .zip of itself with [zip], and says
  /// whether its icon or name couldn't be written ([brandFailed]).
  Future<ExportResult> export({
    ExportMode mode = ExportMode.folder,
    bool zip = false,
    void Function(double done)? onProgress,
  }) async {
    if (mode == ExportMode.game) {
      return _exportGame(zip: zip, onProgress: onProgress);
    }
    final path = await _files.pickExportPath(
      mode: mode,
      suggestedName: _suggestedName(),
    );
    if (path == null) return _cancelled;
    final plan = planExport(state.document, mode, exportDir: p.dirname(path));
    final export = _exportOf(plan);
    final missing = await _files.writeExport(
      path,
      mode,
      export.project.encode(),
      plan.copies,
      onProgress: onProgress,
    );
    return (
      outcome: FileOutcome.done,
      path: path,
      issues: export.issues,
      missing: missing,
      brandFailed: false,
    );
  }

  static const ExportResult _cancelled = (
    outcome: FileOutcome.cancelled,
    path: null,
    issues: <ExportIssue>[],
    missing: <String>[],
    brandFailed: false,
  );

  FmvExport _exportOf(ExportPlan plan) => exportFmv(
    plan.document,
    allowSingleChoice: ref.read(preferencesProvider).allowNoBrainers,
  );

  /// A game: the Player's runtime copied into a folder picked for it and
  /// renamed after the story, its icon written in, the story as a bundle
  /// next to it, and (with [zip]) all of it zipped. The progress is shared
  /// between the steps by how much each copies.
  Future<ExportResult> _exportGame({
    required bool zip,
    void Function(double done)? onProgress,
  }) async {
    final runtime = ref.read(gameRuntimeProvider).folder;
    if (runtime == null) return _cancelled;
    final parent = await _files.pickFolder();
    if (parent == null) return _cancelled;
    final document = state.document;
    final name = gameFileName(document.info.title, fallback: _suggestedName());
    final folder = _files.gameFolder(parent, name);
    final plan = planExport(document, ExportMode.bundle, exportDir: folder);
    final export = _exportOf(plan);

    final runtimeSize = _files.sizeOfFolder(runtime);
    final mediaSize = _files.sizeOfFiles([for (final c in plan.copies) c.from]);
    final total = (runtimeSize + mediaSize) * (zip ? 2 : 1);
    var start = 0;
    void Function(double) step(int size) {
      final from = start;
      start += size;
      return (done) =>
          onProgress?.call(total == 0 ? 1 : (from + done * size) / total);
    }

    final exe = await _files.copyRuntime(
      runtime,
      folder,
      p.basename(folder),
      onProgress: step(runtimeSize),
    );
    final icon = document.mediaById(document.info.iconId);
    final images = icon == null
        ? const <IcoImage>[]
        : await ref
              .read(iconRendererProvider)
              .render(icon.path, kGameIconSizes);
    final branded = await ref
        .read(exeResourceWriterProvider)
        .brand(exe, title: p.basename(folder), images: images);
    final brandFailed = !branded || (icon != null && images.isEmpty);
    final missing = await _files.writeExport(
      p.join(folder, kGameStoryFile),
      ExportMode.bundle,
      export.project.encode(),
      plan.copies,
      onProgress: step(mediaSize),
    );
    if (zip) {
      await _files.zipFolder(
        folder,
        '$folder.zip',
        onProgress: step(runtimeSize + mediaSize),
      );
    }
    onProgress?.call(1);
    return (
      outcome: FileOutcome.done,
      path: folder,
      issues: export.issues,
      missing: missing,
      brandFailed: brandFailed,
    );
  }

  String _suggestedName() {
    final path = state.savePath;
    if (path != null) return p.basenameWithoutExtension(path);
    final title = state.document.info.title?.trim() ?? '';
    return title.isEmpty ? 'project' : title;
  }

  DocumentState _fresh(
    ProjectDocument document, {
    required int generation,
    String? path,
  }) => DocumentState(
    timeline: DocumentTimeline.start(document),
    savedDocument: document,
    savePath: path,
    generation: generation,
  );
}
