import 'dart:convert';
import 'dart:math';

import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';
import 'package:test/test.dart';

const _variables = {
  'coins':
      FmvVariable(type: FmvVariableType.integer, initial: 5, min: 0, max: 10),
  'speed': FmvVariable(type: FmvVariableType.decimal, initial: 1.5),
  'has_key': FmvVariable(type: FmvVariableType.boolean, initial: false),
};

void main() {
  test('logic nodes and variables are written and read back', () {
    const project = FmvProject(
      nodes: {
        '001': FmvNode(
          type: FmvNodeType.change,
          variable: 'coins',
          operation: FmvChangeOperation.add,
          value: '2',
          target: '002',
        ),
        '002': FmvNode(
          type: FmvNodeType.compare,
          conditions: [
            FmvCondition(
              variable: 'coins',
              comparison: FmvComparison.greaterOrEqual,
              value: '7',
            ),
          ],
          whenTrue: '003',
          whenFalse: '004',
        ),
        '003': FmvNode(type: FmvNodeType.compare, expression: 'has_key'),
        '004': FmvNode(video: 'end.mp4'),
      },
      variables: _variables,
    );
    final json = jsonDecode(project.encode()) as Map<String, Object?>;
    expect((json['Nodes'] as Map)['001'], {
      'type': 'change',
      'variable': 'coins',
      'operation': 'add',
      'value': '2',
      'target': '002',
    });
    expect(((json['Nodes'] as Map)['002'] as Map)['match'], 'all');
    expect(((json['Nodes'] as Map)['004'] as Map).containsKey('type'), isFalse,
        reason: 'video nodes are written as before');
    expect((json['Variables'] as Map)['coins'],
        {'type': 'integer', 'initial': 5, 'min': 0, 'max': 10});

    final read = FmvProject.fromJson(json);
    expect(read.encode(), project.encode());
    expect(read.nodes['002']!.conditions.single.comparison,
        FmvComparison.greaterOrEqual);
    expect(read.variables['speed']!.initial, 1.5);
  });

  test('a file without variables is written without the section', () {
    const project = FmvProject(nodes: {'001': FmvNode(video: 'a.mp4')});
    expect(project.toJson().containsKey('Variables'), isFalse);
  });

  group('playback', () {
    late FmvVariableState state;
    setUp(() => state = FmvVariableState(_variables));

    test('changes round, clamp and use expressions', () {
      expect(state.change('coins', FmvChangeOperation.add, '3'), isNull);
      expect(state.values['coins'], 8);
      state.change('coins', FmvChangeOperation.multiply, 'coins');
      expect(state.values['coins'], 10, reason: 'clamped to the maximum');
      state.change('coins', FmvChangeOperation.divide, '4');
      expect(state.values['coins'], 3, reason: '2.5 rounds away from zero');
      state.change('speed', FmvChangeOperation.set, 'coins / 2');
      expect(state.values['speed'], 1.5);
      state.change('has_key', FmvChangeOperation.toggle, null);
      expect(state.values['has_key'], true);
      state.change('has_key', FmvChangeOperation.and, 'coins > 5');
      expect(state.values['has_key'], false);
      state.change('coins', FmvChangeOperation.subtract, '99');
      expect(state.values['coins'], 0, reason: 'clamped to the minimum');
    });

    test('a division by zero leaves the value unchanged', () {
      final error = state.change('coins', FmvChangeOperation.divide, '0');
      expect(error, isA<FmvEvaluationError>());
      expect(state.values['coins'], 5);
      expect(state.change('gold', FmvChangeOperation.add, '1'), isNotNull);
    });

    test('compare nodes test all, any, or an expression', () {
      const atLeast3 = FmvCondition(
          variable: 'coins',
          comparison: FmvComparison.greaterOrEqual,
          value: '3');
      const hasKey = FmvCondition(
          variable: 'has_key', comparison: FmvComparison.equal, value: 'true');
      expect(state.test(conditions: [atLeast3, hasKey]), isFalse);
      expect(
          state.test(conditions: [atLeast3, hasKey], matchAny: true), isTrue);
      expect(state.test(expression: 'coins = 5 and not has_key'), isTrue);
      expect(state.test(expression: 'coins +'), isFalse,
          reason: 'invalid counts as false');
      expect(state.test(), isFalse);
    });
  });

  test('music: with a video, while choosing and in the menus', () {
    const project = FmvProject(
      info: FmvProjectInfo(
        menuMusic: FmvLoopMusic(track: 'menu.mp3'),
        pauseMenuMusic: FmvLoopMusic(track: 'paused.mp3'),
      ),
      nodes: {
        '001': FmvNode(
          video: 'a.mp4',
          music: FmvMusic(
            track: 'theme.mp3',
            end: FmvMusicEnd.laterNodeChanges,
            loop: true,
            fadeOutMs: 2000,
          ),
          pauseMusic: FmvLoopMusic(track: 'tick.mp3', fadeOutMs: 500),
        ),
      },
    );
    final read = FmvProject.decode(project.encode());
    expect(read.encode(), project.encode());
    expect(read.info.menuMusic!.track, 'menu.mp3');
    expect(read.info.pauseMenuMusic!.track, 'paused.mp3');
    expect(
        const FmvProjectInfo().toJson().containsKey('pauseMenuMusic'), isFalse);
    final node = read.nodes['001']!;
    expect(node.music!.end, FmvMusicEnd.laterNodeChanges);
    expect(node.music!.fadeOutMs, 2000);
    expect(node.pauseMusic!.fadeOutMs, 500);
    expect(
        const FmvNode(video: 'b.mp4').toJson().containsKey('music'), isFalse);
  });

  test('the menu screen is written only when designed', () {
    const project = FmvProject(
      menuScreen: FmvMenuScreen(
        background: 'bg.png',
        elements: [
          FmvScreenElement(
            kind: 'start',
            x: 0.5,
            y: 0.6,
            width: 0.3,
            text: 'Play',
            style: FmvScreenStyle(textColor: 0xFFFF0000, bold: true),
          ),
        ],
      ),
    );
    final json = project.toJson();
    final style =
        ((((json['Screens'] as Map)['menu'] as Map)['elements'] as List).single
            as Map)['style'] as Map;
    expect(style['textColor'], '#FFFF0000');
    final read = FmvProject.decode(project.encode());
    expect(read.encode(), project.encode());
    expect(read.menuScreen.elements.single.style.textColor, 0xFFFF0000);
    expect(const FmvProject().toJson().containsKey('Screens'), isFalse);
  });

  test('copies are separate; restoring keeps only fitting values', () {
    final state = FmvVariableState({
      'coins': const FmvVariable(type: FmvVariableType.integer, initial: 1),
      'key': const FmvVariable(type: FmvVariableType.boolean, initial: false),
    });
    final copy = state.copy()..change('coins', FmvChangeOperation.add, '2');
    expect(copy.values['coins'], 3);
    expect(state.values['coins'], 1);

    state.restore({'coins': 7, 'key': 'yes', 'gone': true});
    expect(state.values, {'coins': 7, 'key': false});
  });

  test('answer conditions: none always holds, a broken one never', () {
    final state = FmvVariableState({
      'gold': const FmvVariable(type: FmvVariableType.integer, initial: 5),
    });
    expect(state.allows(null), isTrue);
    expect(state.allows('gold > 3'), isTrue);
    expect(state.allows('gold > 9'), isFalse);
    expect(state.allows('gold >'), isFalse);
    expect(state.allows('visited("002")'), isFalse);
    state.visited.add('002');
    expect(state.allows('visited("002")'), isTrue);
    expect(state.copy().allows('visited("002")'), isTrue);
  });

  test("an answer's condition is written only when set", () {
    expect(
        const FmvChoice(text: 'A').toJson().containsKey('condition'), isFalse);
    final read = FmvChoice.fromJson(
      const FmvChoice(text: 'A', target: '002', condition: 'gold > 3').toJson(),
    );
    expect(read.condition, 'gold > 3');
  });

  group('lists, texts and the story so far', () {
    FmvVariableState state() => FmvVariableState({
          'inventory': const FmvVariable(
            type: FmvVariableType.list,
            initial: ['key'],
          ),
          'name': const FmvVariable(type: FmvVariableType.string, initial: ''),
          'roll': const FmvVariable(type: FmvVariableType.decimal, initial: 0),
        }, random: Random(1));

    test('items are added once, removed, cleared', () {
      final s = state();
      s.change('inventory', FmvChangeOperation.addItem, 'lamp');
      s.change('inventory', FmvChangeOperation.addItem, '"lamp"');
      expect(s.values['inventory'], ['key', 'lamp']);
      expect(s.test(expression: 'inventory contains "lamp"'), isTrue);
      s.change('inventory', FmvChangeOperation.removeItem, 'key');
      expect(s.values['inventory'], ['lamp']);
      final before = s.copy();
      s.change('inventory', FmvChangeOperation.clear, null);
      expect(s.values['inventory'], isEmpty);
      expect(before.values['inventory'], ['lamp'], reason: 'copies apart');
      expect(
        s.change('inventory', FmvChangeOperation.add, '1'),
        isA<FmvEvaluationError>(),
      );
    });

    test('a text is set as written, or from a text expression', () {
      final s = state();
      s.change('name', FmvChangeOperation.set, r'Sir $roll');
      expect(s.values['name'], 'Sir 0');
      s.change('name', FmvChangeOperation.set, '"Ada"');
      expect(s.values['name'], 'Ada');
      s.change('name', FmvChangeOperation.set, 'either("red", "blue")');
      expect(['red', 'blue'], contains(s.values['name']));
      s.change('name', FmvChangeOperation.set, 'red and blue');
      expect(s.values['name'], 'red and blue', reason: 'not an expression');
    });

    test('numbers from random; visits counted', () {
      final s = state();
      s.change('roll', FmvChangeOperation.set, 'random(1, 6)');
      expect(s.values['roll'], inInclusiveRange(1, 6));
      s
        ..visit('a')
        ..visit('a');
      expect(s.test(expression: 'visits("a") = 2 and visited("a")'), isTrue);
      expect(s.copy().visits, {'a': 2});
    });

    test('lists are written and read back; old number kinds still read', () {
      final json = jsonDecode(jsonEncode({
        'type': 'list',
        'initial': ['a', 'b'],
      })) as Map<String, Object?>;
      expect(FmvVariable.fromJson(json)!.initial, ['a', 'b']);
      final whole = FmvVariable.fromJson({'type': 'integer', 'initial': 2.6})!;
      expect(whole.initial, 3);
      expect(whole.store(7 / 2), 4, reason: 'old whole numbers still round');
      final number = FmvVariable.fromJson({'type': 'decimal', 'initial': 2})!;
      expect(number.store(7 / 2), 3.5);
      final restored = state()
        ..restore({
          'inventory': ['x'],
          'name': 3
        });
      expect(restored.values['inventory'], ['x']);
      expect(restored.values['name'], '', reason: 'a number is no text');
    });

    test('list values show as their items', () {
      expect(fmvValueText(['key', 'lamp']), 'key, lamp');
      expect(
        fmvInterpolate(r'You carry $inventory.', {
          'inventory': const ['key', 'lamp'],
        }),
        'You carry key, lamp.',
      );
    });
  });
}
