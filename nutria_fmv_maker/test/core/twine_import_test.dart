// Importing Twine stories: Twee and published HTML, SugarCube and Harlowe,
// into nodes, answers, conditions, Math and Compare nodes and variables.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nutria_fmv_maker/core/document/edge.dart';
import 'package:nutria_fmv_maker/core/document/node.dart';
import 'package:nutria_fmv_maker/core/document/project_document.dart';
import 'package:nutria_fmv_maker/core/document/variable.dart';
import 'package:nutria_fmv_maker/core/graph/logic_check.dart';
import 'package:nutria_fmv_maker/core/graph/ports.dart';
import 'package:nutria_fmv_maker/core/import/twine/twine_import.dart';
import 'package:nutria_fmv_maker/core/import/twine/twine_script.dart';
import 'package:nutria_fmv_maker/core/import/twine/twine_story.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';

import 'fixtures.dart';

void main() {
  const text = (notImported: 'Not imported', missingPassage: _missing);

  ProjectDocument imported(String file) {
    final story = readTwineStory(
      File('test/core/twine/$file').readAsStringSync(),
    )!;
    return withTwineImport(
      ProjectDocument.empty(),
      importTwineStory(story, newId: sequentialIds(), text: text),
    );
  }

  Node named(ProjectDocument doc, String name) =>
      doc.nodes.values.firstWhere((n) => n.name == name);

  /// Where output [port] of [id] leads.
  Node? next(ProjectDocument doc, String id, String port) {
    final edge = doc.edges
        .where((e) => e.from == PortRef(nodeId: id, port: port))
        .firstOrNull;
    return edge == null ? null : doc.nodes[edge.to.nodeId];
  }

  String? commentOn(ProjectDocument doc, String id) => doc.nodes.values
      .whereType<CommentNode>()
      .where((c) => c.attachedTo == id)
      .firstOrNull
      ?.text;

  test('Twee: the title, the format and the start are read', () {
    final story = readTwineStory(
      File('test/core/twine/sugarcube.twee').readAsStringSync(),
    )!;
    expect(story.title, 'The Cellar');
    expect(story.format, TwineFormat.sugarCube);
    expect(story.start, 'Start');
    expect(story.passages.map((p) => p.name), [
      'StoryInit',
      'Start',
      'Cellar',
      'Door',
    ]);
    expect(story.passages[1].tags, ['intro']);
  });

  test('SugarCube: passages, answers, conditions, changes and jumps', () {
    final doc = imported('sugarcube.twee');
    expect(doc.info.title, 'The Cellar');

    // Variables, with StoryInit's starting values.
    final variables = {for (final v in doc.variables) v.name: v};
    expect(variables['coins'], isA<NumberVariable>());
    expect((variables['coins']! as NumberVariable).initial, 3);
    expect(variables['hasKey'], isA<BoolVariable>());
    expect((variables['name']! as TextVariable).initial, 'Ada');
    expect(variables['inventory'], isA<ListVariable>());

    // The origin goes to Start through its change ($visits += 1).
    final first = next(doc, kOriginNodeId, kNextPortKey)!;
    expect(first, isA<ChangeVariableNode>());
    expect((first as ChangeVariableNode).operation, FmvChangeOperation.add);
    final start = named(doc, 'Start') as BranchedVideoNode;
    expect(next(doc, first.id, kNextPortKey), start);

    expect(start.choices.map((c) => c.text), [
      'Look around',
      'Take the key',
      'Bribe the guard',
      'Wait',
    ]);
    expect(start.choices[2].condition, 'coins gte 5');
    expect(start.choices[3].condition, 'not (coins gte 5)');
    for (final c in start.choices) {
      expect(choiceConditionProblem(doc, c), isNull, reason: c.text);
    }
    // A setter link: the answer sets the key, then opens the Door.
    final take = next(doc, start.id, start.choices[1].id)!;
    expect(take, isA<ChangeVariableNode>());
    expect((take as ChangeVariableNode).value, 'true');
    expect(next(doc, take.id, kNextPortKey), named(doc, 'Door'));
    // Freedom doesn't exist: said in the comment, nothing connected.
    expect(next(doc, start.id, start.choices[2].id), isNull);
    expect(commentOn(doc, start.id), contains('Freedom'));
    expect(commentOn(doc, start.id), contains('You wake up'));

    // Cellar: a conditional jump becomes a Compare node in front.
    final cellar = named(doc, 'Cellar') as BranchedVideoNode;
    final look = next(doc, start.id, start.choices[0].id)!;
    expect(look, isA<CompareNode>());
    final compare = look as CompareNode;
    expect(compare.expression, 'hasKey and not (inventory contains "lamp")');
    expect(logicProblem(doc, compare), isNull);
    expect(next(doc, compare.id, kTruePortKey), named(doc, 'Door'));
    expect(next(doc, compare.id, kFalsePortKey), cellar);
    final match = next(doc, cellar.id, cellar.choices.first.id)!;
    expect((match as ChangeVariableNode).operation, FmvChangeOperation.addItem);
    expect(match.value, 'lamp');
    expect(commentOn(doc, cellar.id), contains('<<audio'));

    // Door: one link to a missing passage, so a simple node, noted.
    expect(named(doc, 'Door'), isA<SimpleVideoNode>());
  });

  test('Harlowe (published HTML): hooks, else, links that set and go', () {
    final doc = imported('harlowe.html');
    expect(doc.info.title, 'The Tower');
    final variables = {for (final v in doc.variables) v.name: v};
    expect(variables['bag'], isA<ListVariable>());
    expect(variables['won'], isA<BoolVariable>());
    expect(variables['hp'], isA<NumberVariable>());

    final gate = named(doc, 'Gate') as BranchedVideoNode;
    expect(gate.choices.map((c) => c.text), [
      'Climb',
      'Rest',
      'Drink',
      'Leave',
    ]);
    expect(gate.choices[0].condition, 'hp > 5');
    expect(gate.choices[1].condition, 'not (hp > 5)');
    final drink = next(doc, gate.id, gate.choices[2].id)!;
    expect((drink as ChangeVariableNode).operation, FmvChangeOperation.add);
    expect(drink.value, '2');

    final top = named(doc, 'Top') as BranchedVideoNode;
    expect(top.choices.first.condition, 'bag contains "rope"');
    expect(choiceConditionProblem(doc, top.choices.first), isNull);

    // Rest: hp + 5, then back to the Gate (through its changes).
    final rest = named(doc, 'Rest');
    expect(rest, isA<SimpleVideoNode>());
    final back = next(doc, rest.id, kNextPortKey)!;
    expect(back, isA<ChangeVariableNode>(), reason: "the Gate's (set:)s");
    expect(commentOn(doc, named(doc, 'Leave').id), contains('(print:'));
  });

  test('expressions are turned into our language', () {
    String? sc(String s) => convertTwineExpression(s, TwineFormat.sugarCube);
    String? h(String s) => convertTwineExpression(s, TwineFormat.harlowe);
    expect(sc(r'$a === 1 && !$b'), 'a = 1 and not b');
    expect(
      sc(r"Math.round($x / 2) >= 3 || $s == 'hi'"),
      'round(x / 2) >= 3 or s = "hi"',
    );
    expect(sc(r'$inv.length > 2'), 'count(inv) > 2');
    expect(sc(r'visited("Cave") > 0'), 'visits("Cave") > 0');
    expect(
      sc(r'visited("Cave") && !visited("Pit")'),
      'visited("Cave") and not visited("Pit")',
      reason: 'a count tested alone is true when it isn\'t 0',
    );
    expect(sc(r'$inv.includes("key")'), 'inv contains "key"');
    expect(sc(r'_tmp is 2'), 'temp_tmp is 2');
    expect(h(r"$inv's length is 3"), 'count(inv) is 3');
    expect(h(r'(history:) contains "Cave"'), 'visited("Cave")');
    expect(h(r'(random: 1, 6) > 3'), 'random(1, 6) > 3');
    expect(h(r'(datamap: "a", 1)'), isNull, reason: 'no equivalent');
    expect(twineVariableName('is'), 'is_');
  });

  test('<<if>><<goto>><<else>><<goto>>: one Compare node, and no empty '
      'video node for the passage', () {
    final story = readTwineStory(r'''
:: StoryData
{"format": "SugarCube", "start": "Door"}

:: Door
[[Knock|Gate]]

:: Gate
<<if $key>><<goto "Inside">><<else>><<goto "Outside">><</if>>

:: Inside
In.

:: Outside
Out.
''')!;
    final import = importTwineStory(story, newId: sequentialIds(), text: text);
    final compares = import.nodes.whereType<CompareNode>().toList();
    expect(compares, hasLength(1));
    expect(compares.single.expression, 'key');
    String targetOf(String port) => import.edges
        .singleWhere(
          (e) => e.from == PortRef(nodeId: compares.single.id, port: port),
        )
        .to
        .nodeId;
    expect(
      import.nodes.firstWhere((n) => n.id == targetOf(kTruePortKey)).name,
      'Inside',
    );
    expect(
      import.nodes.firstWhere((n) => n.id == targetOf(kFalsePortKey)).name,
      'Outside',
    );
    expect(import.nodes.where((n) => n.name == 'Gate'), isEmpty);
  });

  test('an import into a project with nodes goes below them, and keeps '
      'the variables it already has', () {
    final doc = storyFixture().copyWith(
      variables: const [Variable.number(id: 'mine', name: 'coins')],
    );
    final story = readTwineStory(
      File('test/core/twine/sugarcube.twee').readAsStringSync(),
    )!;
    final import = importTwineStory(story, newId: sequentialIds(), text: text);
    final result = withTwineImport(doc, import);
    expect(result.variables.where((v) => v.name == 'coins'), hasLength(1));
    final lowest = doc.nodes.values
        .map((n) => n.position.y)
        .reduce((a, b) => a > b ? a : b);
    expect(
      import.nodes.every((n) => result.nodes[n.id]!.position.y > lowest),
      isTrue,
    );
    expect(
      result.edges.where((e) => e.from.nodeId == kOriginNodeId),
      doc.edges.where((e) => e.from.nodeId == kOriginNodeId),
      reason: 'the origin already leads somewhere',
    );
  });
}

String _missing(String passage) => 'Link to the missing passage “$passage”';
