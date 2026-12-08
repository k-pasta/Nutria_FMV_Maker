// Turns a project into the .fmv that Nutria FMV Player plays. The file format
// itself (and reading it) lives in the shared nutria_fmv_protocol package.
import 'package:nutria_fmv_maker/core/document/edge.dart';
import 'package:nutria_fmv_maker/core/document/media.dart';
import 'package:nutria_fmv_maker/core/document/music.dart';
import 'package:nutria_fmv_maker/core/document/node.dart';
import 'package:nutria_fmv_maker/core/document/project_document.dart';
import 'package:nutria_fmv_maker/core/document/screen.dart';
import 'package:nutria_fmv_maker/core/document/variable.dart';
import 'package:nutria_fmv_maker/core/document/video_setting_steps.dart';
import 'package:nutria_fmv_maker/core/document/video_settings.dart';
import 'package:nutria_fmv_maker/core/document/voting.dart';
import 'package:nutria_fmv_maker/core/graph/graph_ops.dart';
import 'package:nutria_fmv_maker/core/graph/logic_check.dart';
import 'package:nutria_fmv_maker/core/graph/ports.dart';
import 'package:nutria_fmv_maker/core/graph/screen_ops.dart';
import 'package:nutria_fmv_maker/core/graph/story_stats.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';

/// A problem found while exporting. Export still succeeds; the editor can
/// show these so the author can fix them.
enum ExportIssueType {
  /// A reachable video node has no video assigned.
  missingVideo,

  /// A choice has text but leads nowhere, so the Player won't offer it.
  unconnectedChoice,

  /// A logic node has no variable, an unknown one, or a value or condition
  /// that isn't a valid expression; the Player would skip what it does. (Or
  /// an answer's condition can't be read: the Player never offers it.)
  invalidLogic,

  /// A branched node offers a single answer ("no-brainer") while that isn't
  /// allowed in the preferences.
  singleChoice,

  /// A menu's Credits button opens nothing: no video or credits screen is
  /// linked, or the linked one is gone. (Its id is the button's.)
  creditsUnlinked,
}

/// One [ExportIssueType] on a specific node (by its editor id; for screen
/// problems, the element's).
typedef ExportIssue = ({ExportIssueType type, String nodeId});

/// The exported project plus any issues found along the way, and the id
/// each exported node got ([ids], by editor id).
typedef FmvExport = ({
  FmvProject project,
  List<ExportIssue> issues,
  Map<String, String> ids,
});

/// Exports [document] for the Player (see [FmvProject] for the format).
///
/// Only nodes reachable from the origin are exported. Nodes get short
/// sequential ids in breadth-first order; the origin is `000` and is itself
/// left out, so playback starts at `001`. Only connected choices are kept;
/// a branched node left with one is an issue unless [allowSingleChoice].
///
/// With [from] (a video or logic node; the Maker's "play from here"), the
/// story starts there instead: it is `001`, and only what it reaches is
/// exported.
FmvExport exportFmv(
  ProjectDocument document, {
  bool allowSingleChoice = false,
  String? from,
}) {
  final start = switch (document.nodes[from]) {
    null || OriginNode() || CommentNode() => null,
    _ => from,
  };
  final order = reachableNodeIds(document, from: start);
  // The origin is left out as 000; a node played from goes first, as 001.
  final first = start == null ? 0 : 1;
  final ids = {
    for (final (index, nodeId) in order.indexed)
      nodeId: (index + first).toString().padLeft(3, '0'),
  };
  final issues = <ExportIssue>[];

  String? targetOf(PortRef port) {
    final edge = document.edgeFrom(port);
    return edge == null ? null : ids[edge.to.nodeId];
  }

  final names = {for (final v in document.variables) v.id: v.name};
  // visited("name") names nodes; the .fmv, their ids. A node not exported
  // (or no node) can't be visited: "" matches none.
  final visitable = visitableNodes(document);
  String withIds(String source) =>
      fmvRenameVisited(source, (name) => ids[visitable[name]] ?? '');
  final nodes = <String, FmvNode>{};
  // Answer screens other than the first, used by the exported nodes.
  final usedScreens = <String>{};
  // A node's answer screen: `null` for the project's choice screen (which
  // older Players know), else its id, written with the other screens.
  String? useScreen(String id) {
    if (id == ScreenKind.choice.defaultId) return null;
    usedScreens.add(id);
    return id;
  }

  // The background tracks the exported nodes pick.
  final usedTracks = <String, FmvMusicTrack>{};
  String? pickMusic(Node node) {
    final id = _settingsOf(document, node).musicTrackId;
    if (id == kKeepMusic) return null;
    if (id == kNoMusicTrack) return kFmvNoMusic;
    final track = document.musicTrackById(id);
    final audio = document.mediaById(track?.audioId);
    // A track that's gone (or has no file) keeps what plays.
    if (track == null || audio == null) return null;
    usedTracks[id] = FmvMusicTrack(
      track: audio.path,
      volume: track.volume,
      loop: track.loop,
      fadeInMs: track.fadeInMs,
      fadeOutMs: track.fadeOutMs,
    );
    return id;
  }

  for (final nodeId in order) {
    final node = document.node(nodeId);
    switch (node) {
      // Comments are for the author; they have no connections anyway.
      case OriginNode() || CommentNode():
        continue;
      case ChangeVariableNode():
        final variable = names[node.variableId];
        if (logicProblem(document, node) != null) {
          issues.add((type: ExportIssueType.invalidLogic, nodeId: nodeId));
        }
        nodes[ids[nodeId]!] = FmvNode(
          type: FmvNodeType.change,
          variable: variable,
          operation: node.operation,
          value: node.operation.takesValue ? withIds(node.value) : null,
          target: targetOf(PortRef(nodeId: nodeId, port: kNextPortKey)),
        );
      case CompareNode():
        if (logicProblem(document, node) != null) {
          issues.add((type: ExportIssueType.invalidLogic, nodeId: nodeId));
        }
        nodes[ids[nodeId]!] = FmvNode(
          type: FmvNodeType.compare,
          expression: switch (node.expression) {
            final e? => withIds(e),
            null => null,
          },
          conditions: [
            if (node.expression == null)
              for (final c in node.conditions)
                if (names[c.variableId] case final name?)
                  FmvCondition(
                    variable: name,
                    comparison: c.comparison,
                    value: withIds(c.value),
                  ),
          ],
          matchAny: node.matchAny,
          whenTrue: targetOf(PortRef(nodeId: nodeId, port: kTruePortKey)),
          whenFalse: targetOf(PortRef(nodeId: nodeId, port: kFalsePortKey)),
        );
      case SimpleVideoNode():
        nodes[ids[nodeId]!] = FmvNode(
          video: _videoPath(document, node, issues),
          subtitles: _subtitlesPath(document, node),
          subtitleTracks: _moreTracks(document, node),
          target: targetOf(PortRef(nodeId: nodeId, port: kNextPortKey)),
          overrides: _overrides(document, node, kSimpleNodeSettings),
          musicTrack: pickMusic(node),
        );
      case BranchedVideoNode():
        final choices = <FmvChoice>[];
        for (final choice in node.choices) {
          final target = targetOf(PortRef(nodeId: nodeId, port: choice.id));
          if (target != null) {
            final issue = (type: ExportIssueType.invalidLogic, nodeId: nodeId);
            if (choiceConditionProblem(document, choice) != null &&
                !issues.contains(issue)) {
              issues.add(issue);
            }
            choices.add(
              FmvChoice(
                text: choice.text,
                target: target,
                condition: switch (choice.condition) {
                  final c? => withIds(c),
                  null => null,
                },
              ),
            );
          } else if (choice.text.isNotEmpty) {
            issues.add((
              type: ExportIssueType.unconnectedChoice,
              nodeId: nodeId,
            ));
          }
        }
        if (choices.length == 1 && !allowSingleChoice) {
          issues.add((type: ExportIssueType.singleChoice, nodeId: nodeId));
        }
        nodes[ids[nodeId]!] = FmvNode(
          video: _videoPath(document, node, issues),
          subtitles: _subtitlesPath(document, node),
          subtitleTracks: _moreTracks(document, node),
          // Only when its setting shows it, and not when it's empty.
          question:
              _settingsOf(document, node).showQuestion &&
                  node.question.trim().isNotEmpty
              ? node.question
              : null,
          choices: choices.isEmpty ? null : choices,
          overrides: _overrides(document, node, kBranchedNodeSettings),
          musicTrack: pickMusic(node),
          screen: useScreen(_choiceScreen(document, node)),
        );
    }
  }

  final settings = document.settings;
  return (
    project: FmvProject(
      info: FmvProjectInfo(
        title: document.info.title,
        description: document.info.description,
        languages: document.info.languages,
      ),
      settings: FmvSettings(
        selectionTimeMs: settings.selectionTimeMs,
        pauseOnEnd: settings.pauseOnEnd,
        showTimer: settings.showTimer,
        videoFit: _videoFit(settings.videoFit),
        defaultSelection: _defaultSelection(settings.defaultSelection),
      ),
      nodes: nodes,
      variables: {for (final v in document.variables) v.name: _variable(v)},
      menuScreen: fmvScreenOf(document, document.screenOf(ScreenKind.menu)),
      choiceScreen: fmvScreenOf(document, document.screenOf(ScreenKind.choice)),
      pauseScreen: fmvScreenOf(document, document.screenOf(ScreenKind.pause)),
      settingsScreen: document.hasSettingsScreen
          ? fmvScreenOf(document, document.screenOf(ScreenKind.settings))
          : const FmvMenuScreen(),
      subtitlesScreen: fmvScreenOf(
        document,
        document.screenOf(ScreenKind.subtitles),
      ),
      savesScreen: document.hasSavesScreen
          ? fmvScreenOf(document, document.screenOf(ScreenKind.saves))
          : const FmvMenuScreen(),
      musicTracks: usedTracks,
      voting: _voting(document.voting),
      screens: {
        for (final id in {...usedScreens, ..._creditsScreens(document, issues)})
          id: fmvScreenOf(document, document.screenById(id)!),
      },
    ),
    issues: issues,
    ids: ids,
  );
}

/// The credits screens the menus' Credits buttons open; a button that opens
/// nothing is an issue.
Set<String> _creditsScreens(
  ProjectDocument document,
  List<ExportIssue> issues,
) {
  final used = <String>{};
  for (final screen in document.screensOf(ScreenKind.menu)) {
    for (final e in screen.elements) {
      if (e.kind != ScreenElementKind.credits) continue;
      switch (creditsTarget(document, e)) {
        case final ScreenDesign s:
          used.add(s.id);
        case MediaAsset():
          break;
        case null:
          issues.add((type: ExportIssueType.creditsUnlinked, nodeId: e.id));
      }
    }
  }
  return used;
}

/// What Credits button [element] opens: a video ([MediaAsset]), a credits
/// screen ([ScreenDesign]), or `null` for nothing (unlinked, or gone).
Object? creditsTarget(ProjectDocument document, ScreenElement element) {
  final id = element.linkId;
  if (id == null) return null;
  if (document.mediaById(id) case final m? when m.isVideo) return m;
  if (document.screenById(id) case final s? when s.kind == ScreenKind.credits) {
    return s;
  }
  return null;
}

/// The settings of video node [node]: its own, else its color's, else the
/// project's.
VideoSettings _settingsOf(ProjectDocument document, Node node) =>
    node.overridesOrNull!.applyTo(document.defaultsFor(node.swatch));

/// The id of the answer screen branched node [node] shows: its setting
/// (its own, its color's or the project's) for a video that waits at its end
/// or for answers over the video, falling back to the first screen of that
/// kind when the one named is gone.
String _choiceScreen(ProjectDocument document, BranchedVideoNode node) {
  final settings = node.overrides.applyTo(document.defaultsFor(node.swatch));
  return document.resolveScreen(settings.choiceScreenId, ScreenKind.choice).id;
}

/// [screen] as the Player reads it, with every element's style written
/// out (also how the designer draws it).
FmvMenuScreen fmvScreenOf(ProjectDocument document, ScreenDesign screen) {
  final answers = screen.kind == ScreenKind.choice;
  return FmvMenuScreen(
    background: document.mediaById(screen.backgroundId)?.path,
    // How answer screens come and go; the other screens just appear.
    fadeInMs: answers ? screen.fadeInMs : 0,
    fadeOutMs: answers ? screen.fadeOutMs : 0,
    entrance: answers ? screen.entrance : FmvScreenEntrance.fade,
    music: switch ((screen.music, document.mediaById(screen.music?.audioId))) {
      (final music?, final audio?) => FmvMusicTrack(
        track: audio.path,
        volume: music.volume,
        loop: music.loop,
        fadeInMs: music.fadeInMs,
        fadeOutMs: music.fadeOutMs,
      ),
      _ => null,
    },
    // One of each type (the first: projects from when effects were a stack
    // may have more), in the order they're drawn.
    effects: [
      if (answers)
        for (final type in kFmvEffectOrder)
          if (screen.effects.where((e) => e.type == type).firstOrNull
              case final e? when e.enabled)
            FmvEffect(e.type, amount: e.amount, bpm: e.bpm, throb: e.throb),
    ],
    elements: [
      for (final e in screen.elements)
        if (document.styleOf(e) case final style)
          FmvScreenElement(
            kind: e.kind.name,
            x: e.x,
            y: e.y,
            width: e.width,
            text: e.text,
            gap:
                e.kind == ScreenElementKind.choices ||
                    e.kind == ScreenElementKind.saves
                ? e.gap
                : null,
            layout: e.kind == ScreenElementKind.choices
                ? e.layout
                : FmvChoiceLayout.vertical,
            timerMode: e.kind == ScreenElementKind.timer
                ? e.timerMode
                : FmvTimerMode.toStart,
            thickness: e.kind == ScreenElementKind.timer ? e.thickness : null,
            rotation:
                e.kind == ScreenElementKind.choices &&
                    e.layout == FmvChoiceLayout.radial
                ? e.rotation
                : 0,
            video: e.kind == ScreenElementKind.credits
                ? switch (creditsTarget(document, e)) {
                    final MediaAsset m => m.path,
                    _ => null,
                  }
                : null,
            screen: e.kind == ScreenElementKind.credits
                ? switch (creditsTarget(document, e)) {
                    final ScreenDesign s => s.id,
                    _ => null,
                  }
                : null,
            image: e.kind == ScreenElementKind.image
                ? document.mediaById(e.imageId)?.path
                : null,
            style: FmvScreenStyle(
              fontSize: style.fontSize,
              bold: style.bold,
              font: document.mediaById(style.fontId)?.path,
              fontFamily: style.builtInFont,
              blur: style.blur,
              textColor: style.textColor,
              backgroundColor: style.backgroundColor,
              backgroundOpacity: style.backgroundOpacity,
              radius: style.radius,
              padding: style.padding,
            ),
          ),
    ],
  );
}

FmvVariable _variable(Variable v) => switch (v) {
  TextVariable(:final initial) => FmvVariable(
    type: FmvVariableType.string,
    initial: initial,
  ),
  BoolVariable(:final initial) => FmvVariable(
    type: FmvVariableType.boolean,
    initial: initial,
  ),
  IntVariable(:final initial, :final min, :final max) => FmvVariable(
    type: FmvVariableType.integer,
    initial: initial,
    min: min,
    max: max,
  ),
  DecimalVariable(:final initial, :final min, :final max) => FmvVariable(
    type: FmvVariableType.decimal,
    initial: initial,
    min: min,
    max: max,
  ),
};

/// [cue] as the Player reads it; `null` without one or if its audio is
/// gone.

/// The paths of the subtitles linked to [node]'s video, by language: only
/// the story's languages (links for a language since removed are kept in
/// the project but not exported).
Map<String, String> _subtitleTracks(ProjectDocument document, Node node) {
  final languages = document.info.languages;
  return {
    for (final MapEntry(:key, :value)
        in document.subtitlesOf(node.videoIdOrNull).entries)
      if (languages.isEmpty || languages.contains(key))
        if (document.mediaById(value) case final file?) key: file.path,
  };
}

/// The path of the subtitles in the main language (or the only ones) of
/// [node]'s video, for Players that know one subtitle file per video.
String? _subtitlesPath(ProjectDocument document, Node node) {
  final tracks = _subtitleTracks(document, node);
  return tracks[document.info.languages.firstOrNull ?? ''] ??
      tracks.values.firstOrNull;
}

/// Every language's subtitles, when there are more than one.
Map<String, String> _moreTracks(ProjectDocument document, Node node) {
  final tracks = _subtitleTracks(document, node);
  return tracks.length > 1 ? tracks : const {};
}

/// The node's own overrides plus its color's defaults, as overrides of the
/// project defaults: the Player knows nothing about colors.
FmvOverrides _overrides(
  ProjectDocument document,
  Node node,
  List<VideoSettingType> types,
) {
  final o = node.overridesOrNull!.layeredOver(
    document.settings,
    document.defaultsFor(node.swatch),
    types.where(kFmvSettingTypes.contains),
  );
  return FmvOverrides(
    selectionTimeMs: o.selectionTimeMs,
    pauseOnEnd: o.pauseOnEnd,
    showTimer: o.showTimer,
    videoFit: o.videoFit == null ? null : _videoFit(o.videoFit!),
    defaultSelection: o.defaultSelection == null
        ? null
        : _defaultSelection(o.defaultSelection!),
  );
}

/// The editor's values all exist in the protocol under the same names.
FmvVideoFit _videoFit(VideoFit fit) => FmvVideoFit.values.byName(fit.name);

FmvDefaultSelection _defaultSelection(DefaultSelectionMethod method) =>
    FmvDefaultSelection.values.byName(method.name);

String? _videoPath(
  ProjectDocument document,
  Node node,
  List<ExportIssue> issues,
) {
  final path = document.mediaById(node.videoIdOrNull)?.path;
  if (path == null) {
    issues.add((type: ExportIssueType.missingVideo, nodeId: node.id));
  }
  return path;
}

/// The story's audience voting, or `null` if it isn't allowed.
FmvVoting? _voting(VotingSettings voting) => voting.enabled
    ? FmvVoting(
        waitForVotes: voting.waitForVotes,
        decision: switch (voting.decision) {
          VoteDecision.everyoneVoted => FmvVoteDecision.everyoneVoted,
          VoteDecision.host => FmvVoteDecision.host,
          VoteDecision.hostEndsVoting => FmvVoteDecision.hostEndsVoting,
        },
        ties: switch (voting.ties) {
          VoteTies.automatic => FmvVoteTies.automatic,
          VoteTies.host => FmvVoteTies.host,
        },
      )
    : null;
