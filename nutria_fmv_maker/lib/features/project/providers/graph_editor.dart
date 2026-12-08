// Named, undoable editing commands for the node graph and the project
// (the screens, media and variables have editors of their own).
import 'package:flutter/painting.dart';
import 'package:nutria_fmv_maker/core/document/node.dart';
import 'package:nutria_fmv_maker/core/document/position.dart';
import 'package:nutria_fmv_maker/core/document/variable.dart';
import 'package:nutria_fmv_maker/core/document/video_settings.dart';
import 'package:nutria_fmv_maker/core/document/voting.dart';
import 'package:nutria_fmv_maker/core/graph/fragment.dart';
import 'package:nutria_fmv_maker/core/graph/graph_ops.dart';
import 'package:nutria_fmv_maker/core/graph/story_stats.dart';
import 'package:nutria_fmv_maker/features/media_library/providers/media_editor.dart';
import 'package:nutria_fmv_maker/features/nodes/node_bounds.dart';
import 'package:nutria_fmv_maker/features/nodes/providers/node_gesture_provider.dart';
import 'package:nutria_fmv_maker/features/preferences/providers/preferences_provider.dart';
import 'package:nutria_fmv_maker/features/project/providers/clipboard_provider.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_editor.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_provider.dart';
import 'package:nutria_fmv_maker/features/selection/providers/selection_provider.dart';
import 'package:nutria_fmv_maker/services/clipboard_service.dart';
import 'package:nutria_fmv_maker/services/project_file_service.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'graph_editor.g.dart';

/// One method per user command. Each is a single undo step whose label is
/// shown in the Edit menu. Continuous gestures (move, resize, connect) live in
/// their own notifiers because they need gesture state.
class GraphEditor extends DocumentEditor {
  GraphEditor(super.ref);

  // ------------------------------------------------------------------ nodes

  /// Adds a video node at [position] and returns its id. The node is of
  /// [type], or of the type chosen in the preferences.
  String addVideoNode(
    Position position, {
    String? videoId,
    DefaultNodeType? type,
  }) {
    final id = newId();
    final node = switch (type ??
        ref.read(preferencesProvider).defaultNodeType) {
      DefaultNodeType.simpleVideo => SimpleVideoNode(
        id: id,
        position: position,
        videoId: videoId,
      ),
      DefaultNodeType.branchedVideo => newBranchedVideoNode(
        id: id,
        position: position,
        videoId: videoId,
        newId: newId,
      ),
    };
    document.apply('Add node', (d) => d.putNode(node));
    return id;
  }

  /// A number field is being dragged: the steps until [endValueDrag] are
  /// one undo step.
  void beginValueDrag() => document.beginTransaction('Change value');

  /// Ends the drag started with [beginValueDrag].
  void endValueDrag() => document.commit();

  // ------------------------------------------------------------ logic

  /// Adds a Change Variable node at [position] and returns its id.
  String addChangeNode(Position position) {
    final id = newId();
    document.apply(
      'Add node',
      (d) => d.putNode(ChangeVariableNode(id: id, position: position)),
    );
    return id;
  }

  /// Adds a Compare node with one empty condition at [position] and
  /// returns its id.
  String addCompareNode(Position position) {
    final id = newId();
    document.apply(
      'Add node',
      (d) => d.putNode(
        CompareNode(
          id: id,
          position: position,
          conditions: [LogicCondition(id: newId())],
        ),
      ),
    );
    return id;
  }

  /// Picks the variable change node [id] changes. An operation that
  /// doesn't fit the variable's kind becomes "set".
  void setChangeVariable(String id, String variableId) => document.apply(
    'Change variable',
    (d) {
      final variable = d.variables.where((v) => v.id == variableId).firstOrNull;
      final isBool = variable is BoolVariable;
      return d.updateChange(id, (n) {
        // Text is only set.
        final fits = variable is TextVariable
            ? n.operation == FmvChangeOperation.set
            : isBool
            ? n.operation.isForBooleans
            : n.operation.isForNumbers;
        return n.copyWith(
          variableId: variableId,
          operation: fits ? n.operation : FmvChangeOperation.set,
          value: isBool && n.value.trim().isEmpty ? 'true' : n.value,
        );
      });
    },
  );

  void setChangeOperation(String id, FmvChangeOperation operation) =>
      document.apply(
        'Change operation',
        (d) => d.updateChange(id, (n) => n.copyWith(operation: operation)),
      );

  void setChangeValue(String id, String value, {Object? mergeKey}) =>
      document.apply(
        'Change value',
        (d) => d.updateChange(id, (n) => n.copyWith(value: value)),
        mergeKey: mergeKey,
      );

  void setConditionVariable(String id, String conditionId, String variableId) =>
      document.apply('Change condition', (d) {
        final variable = d.variables
            .where((v) => v.id == variableId)
            .firstOrNull;
        final isBool = variable is BoolVariable;
        // True/false and text are only compared with = and ≠.
        final equalOnly = isBool || variable is TextVariable;
        return d.updateCondition(
          id,
          conditionId,
          (c) => c.copyWith(
            variableId: variableId,
            comparison: equalOnly && !c.comparison.isForBooleans
                ? FmvComparison.equal
                : c.comparison,
            value: isBool && c.value.trim().isEmpty ? 'true' : c.value,
          ),
        );
      });

  void setConditionComparison(
    String id,
    String conditionId,
    FmvComparison comparison,
  ) => document.apply(
    'Change condition',
    (d) => d.updateCondition(
      id,
      conditionId,
      (c) => c.copyWith(comparison: comparison),
    ),
  );

  void setConditionValue(
    String id,
    String conditionId,
    String value, {
    Object? mergeKey,
  }) => document.apply(
    'Change condition',
    (d) => d.updateCondition(id, conditionId, (c) => c.copyWith(value: value)),
    mergeKey: mergeKey,
  );

  void addCondition(String id) => document.apply(
    'Add condition',
    (d) => d.updateCompare(
      id,
      (n) => n.copyWith(
        conditions: [
          ...n.conditions,
          LogicCondition(id: newId()),
        ],
      ),
    ),
  );

  void removeCondition(String id, String conditionId) => document.apply(
    'Remove condition',
    (d) => d.updateCompare(
      id,
      (n) => n.copyWith(
        conditions: [
          for (final c in n.conditions)
            if (c.id != conditionId) c,
        ],
      ),
    ),
  );

  void setMatchAny(String id, bool any) => document.apply(
    'Change condition',
    (d) => d.updateCompare(id, (n) => n.copyWith(matchAny: any)),
  );

  /// Sets compare node [id]'s expression; `null` goes back to conditions.
  void setCompareExpression(
    String id,
    String? expression, {
    Object? mergeKey,
  }) => document.apply(
    'Change expression',
    (d) => d.updateCompare(id, (n) => n.copyWith(expression: expression)),
    mergeKey: mergeKey,
  );

  /// Adds an empty comment at [position], or on top of node [attachTo], and
  /// returns its id.
  String addComment(Position position, {String? attachTo}) {
    final id = newId();
    document.apply('Add comment', (d) {
      final doc = d.putNode(CommentNode(id: id, position: position));
      return attachTo == null ? doc : doc.attachComment(id, attachTo);
    });
    ref.read(selectionProvider.notifier).selectOnly(id);
    return id;
  }

  /// Sets comment [id]'s text. Pass the same [mergeKey] for every keystroke
  /// of one editing session.
  void setCommentText(String id, String text, {Object? mergeKey}) =>
      document.apply(
        'Edit comment',
        (d) => d.setCommentText(id, text),
        mergeKey: mergeKey,
      );

  /// Takes comment [id] off its node; it stays where it is.
  void detachComment(String id) {
    final doc = ref.read(documentProvider).document;
    final comment = doc.nodes[id];
    final host = comment == null ? null : doc.hostOf(comment);
    if (host == null) return;
    final rect = ref.read(nodeBoundsProvider).rectOf(comment!, host: host);
    document.apply(
      'Detach comment',
      (d) => d.detachComment(
        id,
        Position(rect.left - kNodePadding, rect.top - kNodePadding),
        host.width,
      ),
    );
  }

  /// Deletes the selected nodes (except the origin) and their connections.
  void removeSelection() {
    final ids = ref.read(selectionProvider).selected;
    document.apply('Delete nodes', (d) => d.removeNodes(ids));
    ref.read(selectionProvider.notifier).clear();
  }

  /// Deletes node [id] from its context menu: the whole selection if [id]
  /// is part of it, otherwise just [id].
  void removeNodeOrSelection(String id) {
    final selection = ref.read(selectionProvider.notifier);
    if (!ref.read(selectionProvider).selected.contains(id)) {
      selection.selectOnly(id);
    }
    removeSelection();
  }

  /// Selects every node.
  void selectAll() => ref
      .read(selectionProvider.notifier)
      .setSelected(current.nodes.keys.toSet());

  /// Selects the nodes the origin can't reach (they aren't exported).
  void selectOutsideMainBranch() => ref
      .read(selectionProvider.notifier)
      .setSelected(nodesOutsideMainBranch(current));

  /// Closes the settings of every node.
  void collapseAll() => document.apply('Collapse all', (d) => d.collapseAll());

  // -------------------------------------------------------------- clipboard

  /// Puts the selected nodes (not the origin) on the clipboard, with their
  /// connections among each other and their videos.
  Future<void> copySelection() async {
    final fragment = current.copyFragment(ref.read(selectionProvider).selected);
    if (fragment.isEmpty) return;
    if (await ref.read(clipboardServiceProvider).write(fragment.encode())) {
      ref.read(clipboardHasNodesProvider.notifier).copied();
    }
  }

  /// Copies the selected nodes (see [copySelection]) and deletes them, once
  /// they are on the clipboard. The origin is neither copied nor deleted.
  Future<void> cutSelection() async {
    final ids = ref.read(selectionProvider).selected;
    final fragment = current.copyFragment(ids);
    if (fragment.isEmpty) return;
    if (!await ref.read(clipboardServiceProvider).write(fragment.encode())) {
      return;
    }
    ref.read(clipboardHasNodesProvider.notifier).copied();
    document.apply('Cut nodes', (d) => d.removeNodes(ids));
    ref.read(selectionProvider.notifier).clear();
  }

  /// Pastes copied nodes centered on [at] (node coordinates) and selects
  /// them. Clipboard text that isn't copied nodes is ignored.
  Future<void> paste(Offset at) async {
    final fragment = NodeFragment.decode(
      await ref.read(clipboardServiceProvider).read(),
    );
    if (fragment == null || fragment.isEmpty) return;
    final center = fragment.center;
    _insert(
      'Paste nodes',
      fragment,
      Position(at.dx - center.x, at.dy - center.y),
    );
  }

  /// Copies the selected nodes in place, one grid step down and right, and
  /// selects the copies. Doesn't touch the clipboard.
  void duplicateSelection() {
    final fragment = current.copyFragment(ref.read(selectionProvider).selected);
    if (fragment.isEmpty) return;
    final step = ref.read(preferencesProvider).gridSize;
    _insert('Duplicate nodes', fragment, Position(step, step));
  }

  void _insert(String label, NodeFragment fragment, Position offset) {
    var pasted = const <String>[];
    document.apply(label, (d) {
      final (doc, ids) = d.pasteFragment(
        fragment,
        offset: offset,
        newId: newId,
      );
      pasted = ids;
      return doc;
    });
    final selection = ref.read(selectionProvider.notifier)
      ..setSelected(pasted.toSet());
    for (final id in pasted) {
      selection.raise(id);
    }
  }

  /// Removes every connection into or out of the selected nodes.
  void disconnectSelection() => document.apply(
    'Disconnect nodes',
    (d) => d.disconnectNodes(ref.read(selectionProvider).selected),
  );

  /// From node [id]'s menu: disconnects the whole selection if [id] is part
  /// of it, otherwise just [id].
  void disconnectNodeOrSelection(String id) {
    final selected = ref.read(selectionProvider).selected;
    document.apply(
      'Disconnect nodes',
      (d) => d.disconnectNodes(selected.contains(id) ? selected : {id}),
    );
  }

  /// Turns the question of branched node [id] on or off.
  void setQuestionEnabled(String id, bool enabled) => _updateOverrides(
    'Show question',
    id,
    (o) => o.copyWith(showQuestion: enabled),
  );

  /// Pass the same [mergeKey] for every keystroke of one typing session.
  void setQuestion(String id, String text, {Object? mergeKey}) =>
      document.apply(
        'Edit question',
        (d) => d.setQuestion(id, text),
        mergeKey: mergeKey,
      );

  /// Switches a video node between simple and branched.
  void convertNode(String id) => document.apply(
    'Convert node',
    (d) => d.convertVideoNode(id, newId: newId),
  );

  void setSwatch(String id, int swatch) =>
      document.apply('Change color', (d) => d.setSwatch(id, swatch));

  void toggleExpanded(String id) =>
      document.apply('Toggle settings', (d) => d.toggleExpanded(id));

  /// Sets the video a node plays.
  void setVideo(String nodeId, String videoId) =>
      document.apply('Set video', (d) => d.setVideo(nodeId, videoId));

  /// Sets the text of choice [index]; typing just past the last choice adds
  /// one. Pass the same [mergeKey] for every keystroke of one editing session.
  /// Gives answer [choiceId] of node [nodeId] an empty condition, to be
  /// written in the field that appears beside it.
  void makeChoiceConditional(String nodeId, String choiceId) =>
      document.apply('Make answer conditional', (d) {
        return d.setChoiceCondition(nodeId, choiceId, '');
      });

  /// Sets the condition of answer [choiceId] as it's typed (one undo step
  /// per [mergeKey]).
  void setChoiceCondition(
    String nodeId,
    String choiceId,
    String condition, {
    Object? mergeKey,
  }) => document.apply(
    'Edit answer condition',
    (d) => d.setChoiceCondition(nodeId, choiceId, condition),
    mergeKey: mergeKey,
  );

  /// The answer is offered always again.
  void removeChoiceCondition(String nodeId, String choiceId) => document.apply(
    'Remove answer condition',
    (d) => d.setChoiceCondition(nodeId, choiceId, null),
  );

  void setChoiceText(
    String nodeId,
    int index,
    String text, {
    Object? mergeKey,
  }) => document.apply(
    'Edit choice',
    (d) => d.setChoiceText(nodeId, index, text, newId: newId),
    mergeKey: mergeKey,
  );

  // -------------------------------------------------------------- overrides

  /// Starts overriding [type] on a node, starting from the project value.
  void enableOverride(String nodeId, VideoSettingType type) => _updateOverrides(
    'Override setting',
    nodeId,
    (o) => o.enable(type, current.settings),
  );

  /// Stops overriding [type] on a node.
  void disableOverride(String nodeId, VideoSettingType type) =>
      _updateOverrides('Remove override', nodeId, (o) => o.disable(type));

  /// Changes override values, e.g. `(o) => o.copyWith(showTimer: false)`.
  void editOverrides(
    String nodeId,
    VideoSettingsOverride Function(VideoSettingsOverride o) edit, {
    Object? mergeKey,
  }) => _updateOverrides('Change setting', nodeId, edit, mergeKey: mergeKey);

  void clearOverrides(String nodeId) => _updateOverrides(
    'Remove overrides',
    nodeId,
    (_) => const VideoSettingsOverride(),
  );

  void _updateOverrides(
    String label,
    String nodeId,
    VideoSettingsOverride Function(VideoSettingsOverride o) edit, {
    Object? mergeKey,
  }) {
    document.apply(label, (d) {
      final current = d.node(nodeId).overridesOrNull;
      if (current == null) return d;
      return d.setOverrides(nodeId, edit(current));
    }, mergeKey: mergeKey);
  }

  // ---------------------------------------------------------------- project

  void setProjectTitle(String title, {Object? mergeKey}) => document.apply(
    'Edit title',
    (d) => d.copyWith(info: d.info.copyWith(title: title)),
    mergeKey: mergeKey,
  );

  /// The image (a media id) the story's game uses as its icon; `null`:
  /// Nutria's.
  void setProjectIcon(String? mediaId) => document.apply(
    'Game icon',
    (d) => d.copyWith(info: d.info.copyWith(iconId: mediaId)),
  );

  /// How (and whether) an audience votes on the story's answers.
  void setVoting(VotingSettings voting) =>
      document.apply('Audience voting', (d) => d.copyWith(voting: voting));

  /// Adds language [code] to the story (last, or first if it's the only).
  void addLanguage(String code) => document.apply(
    'Add language',
    (d) => d.setLanguages([...d.info.languages, code]),
  );

  void removeLanguage(String code) => document.apply(
    'Remove language',
    (d) => d.setLanguages([
      for (final l in d.info.languages)
        if (l != code) l,
    ]),
  );

  /// Makes [code] the story's main language (the first).
  void makeMainLanguage(String code) => document.apply(
    'Change main language',
    (d) => d.setLanguages([
      code,
      for (final l in d.info.languages)
        if (l != code) l,
    ]),
  );

  void setProjectDescription(String description, {Object? mergeKey}) =>
      document.apply(
        'Edit description',
        (d) => d.copyWith(info: d.info.copyWith(description: description)),
        mergeKey: mergeKey,
      );

  /// Changes project-wide settings, e.g. `(s) => s.copyWith(showTimer: true)`.
  /// Pass the same [mergeKey] for every keystroke of one typing session.
  void editProjectSettings(
    VideoSettings Function(VideoSettings s) edit, {
    Object? mergeKey,
  }) => editDefaults(0, edit, mergeKey: mergeKey);

  /// Edits the defaults of color [swatch] (0, or a color without its own,
  /// edits the first color's).
  void editDefaults(
    int swatch,
    VideoSettings Function(VideoSettings s) edit, {
    Object? mergeKey,
  }) => document.apply(
    'Change defaults',
    (d) => d.editDefaults(swatch, edit),
    mergeKey: mergeKey,
  );

  /// Gives the next color without defaults its own, a copy of the first
  /// color's. Does nothing when every color has them.
  void addColorDefaults() => document.apply('Add color defaults', (d) {
    final swatch = d.nextColorWithoutDefaults;
    return swatch == null ? d : d.addColorDefaults(swatch);
  });

  /// Color [swatch] goes back to the first color's defaults.
  void removeColorDefaults(int swatch) => document.apply(
    'Remove color defaults',
    (d) => d.removeColorDefaults(swatch),
  );

  // ------------------------------------------------------------------ media

  /// Asks for video files, imports them and gives the first one to video
  /// node [nodeId], as one undo step.
  Future<void> pickVideoFor(String nodeId) async {
    final paths = await ref.read(projectFileServiceProvider).pickVideoFiles();
    if (paths.isEmpty) return;
    document.beginTransaction('Set video');
    final ids = ref.read(mediaEditorProvider).importFiles(paths);
    setVideo(nodeId, ids.first);
    document.commit();
  }
}

/// The app's [GraphEditor].
@Riverpod(keepAlive: true)
GraphEditor graphEditor(Ref ref) => GraphEditor(ref);
