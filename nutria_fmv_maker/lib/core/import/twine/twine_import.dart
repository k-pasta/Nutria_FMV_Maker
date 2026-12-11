// A Twine story as story-graph nodes: each passage a video node (with its
// prose in a comment), its links answers, its variable changes Math
// nodes, its conditional jumps Compare nodes; laid out left to right from
// the start.
import 'dart:math' as math;

import 'package:nutria_fmv_maker/core/document/edge.dart';
import 'package:nutria_fmv_maker/core/document/node.dart';
import 'package:nutria_fmv_maker/core/document/position.dart';
import 'package:nutria_fmv_maker/core/document/project_document.dart';
import 'package:nutria_fmv_maker/core/document/variable.dart';
import 'package:nutria_fmv_maker/core/graph/condition_rows.dart';
import 'package:nutria_fmv_maker/core/graph/ports.dart';
import 'package:nutria_fmv_maker/core/import/twine/twine_script.dart';
import 'package:nutria_fmv_maker/core/import/twine/twine_story.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';

/// The words an import writes into the comments, in the editor's language.
typedef TwineImportText = ({
  String notImported,
  String Function(String passage) missingPassage,
});

/// What importing a story adds to a project; positions start at (0, 0).
class TwineImport {
  const TwineImport({
    required this.title,
    required this.format,
    required this.nodes,
    required this.edges,
    required this.variables,
    required this.start,
    required this.passages,
    required this.notes,
  });

  final String title;
  final TwineFormat format;
  final List<Node> nodes;
  final List<Edge> edges;
  final List<Variable> variables;

  /// The node the story starts at (the start passage's first node).
  final String? start;

  /// How many passages became nodes, and how many things need a look
  /// (written in the comments).
  final int passages;
  final int notes;
}

/// SugarCube's special passages: not story places.
const _sugarCubeSpecial = {
  'StoryInit',
  'StoryCaption',
  'StoryMenu',
  'StoryBanner',
  'StorySubtitle',
  'StoryAuthor',
  'StoryInterface',
  'StoryShare',
  'StoryDisplayTitle',
  'PassageReady',
  'PassageDone',
  'PassageHeader',
  'PassageFooter',
};

const _skippedTags = {
  'widget',
  'script',
  'stylesheet',
  'Twine.private',
  'annotation',
  'header',
  'footer',
  'debug-header',
  'debug-footer',
  'debug-startup',
};

/// Turns [story] into nodes, ids from [newId].
TwineImport importTwineStory(
  TwineStory story, {
  required String Function() newId,
  required TwineImportText text,
}) {
  final format = story.format;
  bool isStartUp(TwinePassage p) =>
      p.name == 'StoryInit' || p.tags.contains('startup');
  final places = [
    for (final p in story.passages)
      if (!isStartUp(p) &&
          !_sugarCubeSpecial.contains(p.name) &&
          !p.tags.any(_skippedTags.contains))
        p,
  ];
  final scripts = {
    for (final p in places) p.name: readPassageScript(p.text, format),
  };
  final startUp = [
    for (final p in story.passages)
      if (isStartUp(p)) readPassageScript(p.text, format),
  ];

  // ---- variables: their kinds, starting values and ids
  final kinds = <String, TwineValueKind>{};
  final initials = <String, Object>{};
  void learn(TwineSet set) {
    final kind = set.kind;
    if (kind == TwineValueKind.list || !kinds.containsKey(set.variable)) {
      if (kind != null) kinds[set.variable] = kind;
    }
    kinds.putIfAbsent(set.variable, () => TwineValueKind.number);
  }

  for (final s in startUp) {
    for (final set in s.sets) {
      learn(set);
      final initial = set.initial;
      if (initial != null) initials[set.variable] = initial;
    }
  }
  for (final s in scripts.values) {
    for (final set in [...s.sets, for (final e in s.exits) ...e.sets]) {
      learn(set);
    }
  }
  FmvValueType typeOf(TwineValueKind kind) => switch (kind) {
    TwineValueKind.number => FmvValueType.number,
    TwineValueKind.boolean => FmvValueType.boolean,
    TwineValueKind.text => FmvValueType.text,
    TwineValueKind.list => FmvValueType.list,
  };
  Map<String, FmvValueType> types() => {
    for (final MapEntry(:key, :value) in kinds.entries) key: typeOf(value),
  };

  /// Variables an expression reads but nothing sets: true/false when that
  /// makes it valid, else numbers.
  void discover(String? expression, FmvValueType expected) {
    if (expression == null) return;
    for (var tries = 0; tries < 20; tries++) {
      final e = FmvExpression.parse(expression, types());
      final error = e.error;
      if (error?.problem != FmvExpressionProblem.unknownVariable) return;
      final name = error!.detail!;
      kinds[name] = TwineValueKind.boolean;
      final asBool = FmvExpression.parse(expression, types());
      if (asBool.error?.problem == FmvExpressionProblem.unknownVariable ||
          (asBool.isValid && asBool.type == expected)) {
        continue;
      }
      kinds[name] = TwineValueKind.number;
    }
  }

  for (final s in scripts.values) {
    for (final e in s.exits) {
      discover(e.condition, FmvValueType.boolean);
    }
  }
  final variableIds = {for (final name in kinds.keys) name: newId()};
  final variables = [
    for (final MapEntry(key: name, value: kind) in kinds.entries)
      switch (kind) {
        TwineValueKind.number => Variable.number(
          id: variableIds[name]!,
          name: name,
          initial: (initials[name] as num?)?.toDouble() ?? 0,
        ),
        TwineValueKind.boolean => Variable.boolean(
          id: variableIds[name]!,
          name: name,
          initial: initials[name] == true,
        ),
        TwineValueKind.text => Variable.string(
          id: variableIds[name]!,
          name: name,
          initial: initials[name] as String? ?? '',
        ),
        TwineValueKind.list => Variable.list(
          id: variableIds[name]!,
          name: name,
          initial: [...?initials[name] as List<String>?],
        ),
      },
  ];

  // ---- nodes
  final nodes = <String, Node>{};
  final edges = <Edge>[];
  final entries = <String, String>{};
  final videoIds = {for (final p in places) p.name: newId()};
  // Outputs to connect once every passage has its way in: (from, passage,
  // the video node whose comment notes a missing one).
  final pending = <(PortRef, String, String)>[];
  final comments = <String, List<String>>{};
  // Passage nodes nothing leads out of but tested jumps (see `otherwise`).
  final routers = <String>{};
  var notes = 0;

  /// Math nodes for [sets], one after the other: (first, last), or `null`.
  (String, String)? changes(List<TwineSet> sets) {
    String? first;
    String? last;
    for (final set in sets) {
      final id = newId();
      nodes[id] = ChangeVariableNode(
        id: id,
        position: Position.zero,
        variableId: variableIds[set.variable],
        operation: set.operation,
        value: set.value,
      );
      if (last != null) {
        edges.add(
          Edge(
            from: PortRef(nodeId: last, port: kNextPortKey),
            to: PortRef.input(id),
          ),
        );
      }
      first ??= id;
      last = id;
    }
    return first == null ? null : (first, last!);
  }

  /// [from] (of passage node [host]) leads to [target] (through Math
  /// nodes for [sets]).
  void lead(PortRef from, String target, List<TwineSet> sets, String host) {
    final chain = changes(sets);
    if (chain == null) {
      pending.add((from, target, host));
      return;
    }
    edges.add(Edge(from: from, to: PortRef.input(chain.$1)));
    pending.add((PortRef(nodeId: chain.$2, port: kNextPortKey), target, host));
  }

  for (final place in places) {
    final script = scripts[place.name]!;
    final id = videoIds[place.name]!;
    final notesHere = [...script.notes];
    // A jump without a condition is where the passage goes; jumps with
    // one are tested first; links are its answers.
    final jumps = script.exits.where((e) => e.isJump).toList();
    final direct = jumps.where((e) => e.condition == null).firstOrNull;
    final tested = [
      for (final j in jumps)
        if (j.condition != null && j != direct) j,
    ];
    // An <<else>> jump after the others: the last test's False leads
    // there, so the passage itself is only a way through.
    TwineExit? otherwise;
    if (direct == null &&
        tested.length > 1 &&
        tested.last.condition ==
            twineOtherwise([
              for (final j in tested.take(tested.length - 1)) j.condition!,
            ])) {
      otherwise = tested.removeLast();
    }
    final links = direct == null
        ? script.exits.where((e) => !e.isJump).toList()
        : const <TwineExit>[];

    // The way in: its changes, then its tested jumps.
    final chain = changes(script.sets);
    String? previous = chain?.$2;
    var lastPort = PortRef(nodeId: previous ?? '', port: kNextPortKey);
    String? entry = chain?.$1;
    for (final jump in tested) {
      final compare = newId();
      nodes[compare] = compareNodeFor(
        id: compare,
        position: Position.zero,
        expression: jump.condition!,
        idsByName: variableIds,
      );
      if (entry == null) {
        entry = compare;
      } else {
        edges.add(Edge(from: lastPort, to: PortRef.input(compare)));
      }
      pending.add((
        PortRef(nodeId: compare, port: kTruePortKey),
        jump.target,
        id,
      ));
      lastPort = PortRef(nodeId: compare, port: kFalsePortKey);
      previous = compare;
    }
    if (otherwise != null) {
      pending.add((lastPort, otherwise.target, id));
      if (links.isEmpty) routers.add(id);
    } else if (previous != null) {
      edges.add(Edge(from: lastPort, to: PortRef.input(id)));
    }
    entries[place.name] = entry ?? id;

    if (links.length > 1 || links.any((l) => l.condition != null)) {
      final choices = [
        for (final link in links)
          Choice(id: newId(), text: link.text!, condition: link.condition),
      ];
      nodes[id] = BranchedVideoNode(
        id: id,
        position: Position.zero,
        name: place.name,
        choices: choices,
      );
      for (final (i, link) in links.indexed) {
        lead(
          PortRef(nodeId: id, port: choices[i].id),
          link.target,
          link.sets,
          id,
        );
      }
    } else {
      nodes[id] = SimpleVideoNode(
        id: id,
        position: Position.zero,
        name: place.name,
      );
      final only = direct ?? links.firstOrNull;
      if (only != null) {
        lead(
          PortRef(nodeId: id, port: kNextPortKey),
          only.target,
          only.sets,
          id,
        );
      }
    }
    comments[id] = notesHere;
    notes += notesHere.length;
  }

  // ---- connections, now that every passage has its way in
  for (final (from, target, host) in pending) {
    final to = entries[target];
    if (to == null) {
      comments[host]?.add(text.missingPassage(target));
      notes++;
      continue;
    }
    // A passage leading straight back to itself: Twine shows it again;
    // here the line would loop on one node.
    if (to == from.nodeId) continue;
    edges.add(Edge(from: from, to: PortRef.input(to)));
  }

  // ---- passages that only send elsewhere, with nothing to show: no node
  for (final place in places) {
    final id = videoIds[place.name]!;
    if (routers.contains(id) &&
        scripts[place.name]!.prose.toString().trim().isEmpty &&
        (comments[id]?.isEmpty ?? true) &&
        !edges.any((e) => e.to.nodeId == id)) {
      nodes.remove(id);
      comments.remove(id);
    }
  }

  // ---- comments: the prose, then what wasn't imported
  for (final place in places) {
    final id = videoIds[place.name]!;
    if (!nodes.containsKey(id)) continue;
    final prose = scripts[place.name]!.prose
        .toString()
        .replaceAll(RegExp(r'[ \t]+\n'), '\n')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
    final left = comments[id] ?? const [];
    final body = [
      if (prose.isNotEmpty) prose,
      if (left.isNotEmpty)
        '**${text.notImported}**\n${left.map((n) => '- $n').join('\n')}',
    ].join('\n\n');
    if (body.isEmpty) continue;
    final comment = newId();
    nodes[comment] = CommentNode(
      id: comment,
      position: Position.zero,
      text: body,
      attachedTo: id,
    );
  }

  final start = entries[story.start] ?? entries[places.firstOrNull?.name];
  return TwineImport(
    title: story.title,
    format: format,
    nodes: _laidOut(nodes, edges, start),
    edges: edges,
    variables: variables,
    start: start,
    passages: places.length,
    notes: notes,
  );
}

/// Columns by distance from [start] (what can't be reached comes last),
/// each node under the one before in its column. A column is stacked in
/// the order its nodes are reached (answer by answer), so lines seldom
/// cross.
List<Node> _laidOut(Map<String, Node> nodes, List<Edge> edges, String? start) {
  const columnWidth = 420.0;
  final depth = <String, int>{};
  final reached = <String>[?start];
  if (start != null) depth[start] = 0;
  for (var i = 0; i < reached.length; i++) {
    final id = reached[i];
    for (final e in edges) {
      if (e.from.nodeId != id || depth.containsKey(e.to.nodeId)) continue;
      depth[e.to.nodeId] = depth[id]! + 1;
      reached.add(e.to.nodeId);
    }
  }
  // What isn't reached keeps its place, after the rest.
  final order = {
    for (final (i, id) in reached.indexed) id: i,
    for (final (i, id) in nodes.keys.indexed)
      if (!depth.containsKey(id)) id: reached.length + i,
  };
  final stacked = nodes.values.toList()
    ..sort((a, b) => order[a.id]!.compareTo(order[b.id]!));
  final last = depth.values.fold(0, math.max) + 1;
  final columns = <int, double>{};
  final hasComment = {
    for (final n in nodes.values)
      if (n is CommentNode) ?n.attachedTo,
  };
  return [
    for (final node in stacked)
      if (node is CommentNode)
        node
      else
        () {
          final column = depth[node.id] ?? last;
          // Room above for the comment on it.
          final top =
              (columns[column] ?? 0) + (hasComment.contains(node.id) ? 140 : 0);
          final height = switch (node) {
            BranchedVideoNode(:final choices) => 300 + 46.0 * choices.length,
            CompareNode() => 230.0,
            ChangeVariableNode() => 190.0,
            _ => 300.0,
          };
          columns[column] = top + height + 60;
          return node.copyWith(position: Position(column * columnWidth, top));
        }(),
  ];
}

/// This project with [import] added: its variables (one of the same name
/// already here is used instead), its nodes beside the origin in an empty
/// project or below the rest, and the origin leading to its start when it
/// leads nowhere yet. An empty project also takes the story's title.
ProjectDocument withTwineImport(ProjectDocument doc, TwineImport import) {
  final byName = {for (final v in doc.variables) v.name: v.id};
  final renamed = <String, String>{};
  final added = <Variable>[];
  for (final v in import.variables) {
    final existing = byName[v.name];
    if (existing != null) {
      renamed[v.id] = existing;
    } else {
      added.add(v);
    }
  }
  final empty = doc.nodes.length == 1;
  final origin = doc.origin;
  final Position at;
  if (empty) {
    at = Position(origin.position.x + 400, origin.position.y);
  } else {
    final others = doc.nodes.values.map((n) => n.position);
    at = Position(
      others.map((p) => p.x).reduce(math.min),
      others.map((p) => p.y).reduce(math.max) + 600,
    );
  }
  final nodes = {
    ...doc.nodes,
    for (final node in import.nodes)
      node.id:
          switch (node) {
            final ChangeVariableNode n when renamed.containsKey(n.variableId) =>
              n.copyWith(variableId: renamed[n.variableId]),
            final CompareNode n => n.copyWith(
              rows: [
                for (final row in n.rows)
                  row.copyWith(
                    variableId: renamed[row.variableId] ?? row.variableId,
                  ),
              ],
            ),
            _ => node,
          }.copyWith(
            position: Position(node.position.x + at.x, node.position.y + at.y),
          ),
  };
  final originLeads = doc.edges.any((e) => e.from.nodeId == origin.id);
  return doc.copyWith(
    nodes: nodes,
    edges: [
      ...doc.edges,
      ...import.edges,
      if (!originLeads && import.start != null)
        Edge(
          from: PortRef(nodeId: origin.id, port: kNextPortKey),
          to: PortRef.input(import.start!),
        ),
    ],
    variables: [...doc.variables, ...added],
    info: empty && (doc.info.title ?? '').isEmpty && import.title.isNotEmpty
        ? doc.info.copyWith(title: import.title)
        : doc.info,
  );
}
