// Editor state of the Screens view: which view is shown, which screen and
// element are selected, the preview scenario, and dragging elements with
// snapping.
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutria_fmv_maker/core/document/node.dart';
import 'package:nutria_fmv_maker/core/document/screen.dart';
import 'package:nutria_fmv_maker/core/document/video_settings.dart';
import 'package:nutria_fmv_maker/core/graph/screen_ops.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_provider.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_selectors.dart';
import 'package:nutria_fmv_maker/features/selection/providers/selection_provider.dart';
import 'package:nutria_fmv_maker/features/video_preview/providers/video_preview_provider.dart';
import 'package:nutria_fmv_screens/nutria_fmv_screens.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'screens_provider.g.dart';

/// The big area of the window: the story graph or the screen designer.
enum EditorView { graph, screens }

@Riverpod(keepAlive: true)
class EditorViewNotifier extends _$EditorViewNotifier {
  @override
  EditorView build() => EditorView.graph;

  void show(EditorView view) => state = view;
}

/// The id of the screen being designed (the main menu at first).
@Riverpod(keepAlive: true)
class SelectedScreen extends _$SelectedScreen {
  @override
  String build() => ScreenKind.menu.defaultId;

  void select(String id) {
    if (id == state) return;
    state = id;
    ref.read(selectedScreenElementProvider.notifier).select(null);
  }
}

/// The screen being designed: the selected one, or the main menu if it's
/// gone (deleted, or undone away).
@riverpod
ScreenDesign designedScreen(Ref ref) {
  final id = ref.watch(selectedScreenProvider);
  final doc = ref.watch(projectDocumentProvider);
  return doc.screenById(id) ?? doc.screenOf(ScreenKind.menu);
}

/// The style being edited when no element is selected (picked from the
/// style list), or `null`.
@Riverpod(keepAlive: true)
class SelectedScreenStyle extends _$SelectedScreenStyle {
  @override
  String? build() => null;

  void select(String? id) => state = id;
}

/// What the answer screens' preview shows: how many answers, whether they are
/// long, whether there is a question, and whether an audience's votes show
/// (in a story that allows voting). Not saved.
typedef ChoiceScenario = ({
  int answers,
  bool longText,
  bool question,
  bool votes,
});

@Riverpod(keepAlive: true)
class ChoiceScenarioNotifier extends _$ChoiceScenarioNotifier {
  @override
  ChoiceScenario build() =>
      (answers: 3, longText: false, question: true, votes: true);

  /// Between 1 and [kMaxChoices].
  void setAnswers(int answers) => state = (
    answers: answers.clamp(1, kMaxChoices),
    longText: state.longText,
    question: state.question,
    votes: state.votes,
  );

  void toggleLongText() => state = (
    answers: state.answers,
    longText: !state.longText,
    question: state.question,
    votes: state.votes,
  );

  void toggleQuestion() => state = (
    answers: state.answers,
    longText: state.longText,
    question: !state.question,
    votes: state.votes,
  );

  void toggleVotes() => state = (
    answers: state.answers,
    longText: state.longText,
    question: state.question,
    votes: !state.votes,
  );
}

/// The designer's groups (screens, styles, layout presets, the screen's
/// settings) that are collapsed, by key. Not saved.
@Riverpod(keepAlive: true)
class CollapsedDesignGroups extends _$CollapsedDesignGroups {
  @override
  Set<String> build() => const {};

  void toggle(String key) {
    final next = {...state};
    if (!next.remove(key)) next.add(key);
    state = next;
  }
}

/// What the designer shows behind answer screens, where the Player shows
/// the video: a solid color, the video player's frame (taken when the
/// designer opens), or the video of the node selected on the story graph
/// ([backdropVideoProvider]), the default.
enum DesignerBackdrop { none, frame, node }

/// The backdrop picked and the frame taken. Not saved.
typedef DesignerBackdropState = ({DesignerBackdrop kind, Uint8List? frame});

@Riverpod(keepAlive: true)
class DesignerBackdropNotifier extends _$DesignerBackdropNotifier {
  @override
  DesignerBackdropState build() => (kind: DesignerBackdrop.node, frame: null);

  void show(DesignerBackdrop kind) => state = (kind: kind, frame: state.frame);

  /// The video player's frame, taken as the designer opens.
  void takeFrame(Uint8List? frame) {
    if (frame == null) return;
    state = (kind: state.kind, frame: frame);
  }
}

/// The single node selected on the story graph, if it's [T].
T? _selectedNode<T extends Node>(Ref ref) {
  final selected = ref.watch(selectionProvider.select((s) => s.selected));
  if (selected.length != 1) return null;
  final id = selected.single;
  return switch (ref.watch(projectDocumentProvider).nodes[id]) {
    final T node => node,
    _ => null,
  };
}

/// The branched video node the designer previews with: the one selected on
/// the story graph (alone). Its settings, question and answers are used.
/// Read from the selection as it is, so it's right however the designer
/// was reached.
@riverpod
String? previewNode(Ref ref) => _selectedNode<BranchedVideoNode>(ref)?.id;

/// The video shown behind answer screens with the "node" backdrop: that of
/// the video node (simple or branched) selected on the story graph, alone.
/// `null` with none: the backdrop is then a solid color.
@riverpod
String? backdropVideo(Ref ref) => switch (_selectedNode<Node>(ref)) {
  SimpleVideoNode(:final videoId) ||
  BranchedVideoNode(:final videoId) => videoId,
  _ => null,
};

/// The backdrop shown: the one picked, or a solid color while it isn't
/// there (no frame taken, no video node selected).
@riverpod
DesignerBackdrop shownBackdrop(Ref ref) {
  final backdrop = ref.watch(designerBackdropProvider);
  return switch (backdrop.kind) {
    DesignerBackdrop.frame when backdrop.frame == null => DesignerBackdrop.none,
    DesignerBackdrop.node when ref.watch(backdropVideoProvider) == null =>
      DesignerBackdrop.none,
    final kind => kind,
  };
}

/// Where the designer's preview takes its settings when there is no
/// preview node (or [useNode] is off): the defaults of color [swatch] (0
/// for the project's).
typedef PreviewSettingsSource = ({bool useNode, int swatch});

@Riverpod(keepAlive: true)
class PreviewSettingsSourceNotifier extends _$PreviewSettingsSourceNotifier {
  @override
  PreviewSettingsSource build() => (useNode: true, swatch: 0);

  void useNode() => state = (useNode: true, swatch: state.swatch);

  void useDefaults(int swatch) => state = (useNode: false, swatch: swatch);
}

/// What the designer previews answer screens with: the preview node's
/// settings, question and answers (when it's used and exists), or a
/// Defaults group's settings with sample text.
typedef PreviewSetup = ({BranchedVideoNode? node, VideoSettings settings});

@riverpod
PreviewSetup previewSetup(Ref ref) {
  final doc = ref.watch(projectDocumentProvider);
  final source = ref.watch(previewSettingsSourceProvider);
  final node = switch (doc.nodes[ref.watch(previewNodeProvider)]) {
    final BranchedVideoNode n when source.useNode => n,
    _ => null,
  };
  if (node != null) {
    return (
      node: node,
      settings: node.overrides.applyTo(doc.defaultsFor(node.swatch)),
    );
  }
  return (node: null, settings: doc.defaultsFor(source.swatch));
}

/// The selected element of the screen being designed, or `null`.
@Riverpod(keepAlive: true)
class SelectedScreenElement extends _$SelectedScreenElement {
  @override
  String? build() {
    ref.watch(documentProvider.select((s) => s.generation));
    return null;
  }

  void select(String? id) {
    state = id;
    if (id != null) ref.read(selectedScreenStyleProvider.notifier).select(null);
  }
}

/// The lines a dragged element snapped to (fractions), for drawing guides.
typedef ScreenGuides = ({double? x, double? y});

/// Dragging an element on the stage: one undo step per drag, snapping to
/// the middle and to other elements.
@Riverpod(keepAlive: true)
class ScreenDragNotifier extends _$ScreenDragNotifier {
  @override
  ScreenGuides? build() => null;

  String? _id;
  double _x = 0;
  double _y = 0;

  DocumentNotifier get _document => ref.read(documentProvider.notifier);

  void begin(String id) {
    final element = ref.read(documentProvider).document.screenElement(id);
    if (element == null) return;
    ref.read(selectedScreenElementProvider.notifier).select(id);
    _id = id;
    _x = element.x;
    _y = element.y;
    _document.beginTransaction('Move element');
    state = (x: null, y: null);
  }

  /// Moves by ([dx], [dy]), as fractions of the screen.
  void update(double dx, double dy) {
    final id = _id;
    if (id == null) return;
    _x += dx;
    _y += dy;
    final doc = ref.read(documentProvider).document;
    final others = [
      for (final e in doc.screenWithElement(id)!.elements)
        if (e.id != id) e,
    ];
    final snapped = snapScreenPoint(_x, _y, others: others);
    _document.apply(
      'Move element',
      (d) => d.moveScreenElement(id, snapped.x, snapped.y),
    );
    state = (x: snapped.guideX, y: snapped.guideY);
  }

  void end() {
    if (_id == null) return;
    _id = null;
    state = null;
    _document.commit();
  }
}

/// Whether the designer plays the answer screen (from when the answers
/// appear, with the preview's settings) instead of showing it still.
/// Editor-only.
@Riverpod(keepAlive: true)
class DesignerPlayback extends _$DesignerPlayback {
  @override
  bool build() => false;

  void toggle() => state = !state;

  void stop() => state = false;
}

/// Makes the player the designer's playback plays the preview node's video
/// with; it returns `null` for none (tests, which have no native video).
@Riverpod(keepAlive: true)
PreviewPlayer? Function() playbackPlayerFactory(Ref ref) =>
    MediaKitPreviewPlayer.new;

/// Where the designer's playback gets gamepad actions from (tests, which
/// have no gamepad plugin, give none).
@Riverpod(keepAlive: true)
Stream<ScreenInputAction> Function() gamepadInput(Ref ref) => gamepadActions;
