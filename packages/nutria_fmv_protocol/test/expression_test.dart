import 'dart:math';

import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';
import 'package:test/test.dart';

const _types = {
  'coins': FmvValueType.number,
  'lives-left': FmvValueType.number,
  'has_key': FmvValueType.boolean,
};

Object eval(String source, [Map<String, Object> values = const {}]) {
  final expression = FmvExpression.parse(source, _types);
  expect(expression.error, isNull, reason: source);
  return expression.evaluate({
    'coins': 10,
    'lives-left': 3,
    'has_key': true,
    ...values,
  });
}

FmvExpressionProblem? problem(String source) =>
    FmvExpression.parse(source, _types).error?.problem;

void main() {
  test('arithmetic follows the usual precedence', () {
    expect(eval('1 + 2 * 3'), 7);
    expect(eval('(1 + 2) * 3'), 9);
    expect(eval('2 ^ 3 ^ 2'), 512, reason: 'power is right-associative');
    expect(eval('-2 ^ 2'), -4);
    expect(eval('7 / 2'), 3.5);
    expect(eval('coins * 2 - lives-left'), 17);
    expect(eval('3 × 4 ÷ 2 − 1'), 5, reason: 'the display symbols work too');
  });

  test('names with a dash are read as names only when they exist', () {
    expect(eval('lives-left'), 3);
    expect(eval('coins-1'), 9, reason: 'no variable is called coins-1');
  });

  test('comparisons and boolean logic', () {
    expect(eval('coins > 5 and has_key'), true);
    expect(eval('coins >= 11 || !has_key'), false);
    expect(eval('coins = 10'), true, reason: '= compares');
    expect(eval('not (coins != 10) && true'), true);
    expect(eval('has_key == false'), false);
  });

  test('mistakes are found, with where they are', () {
    expect(problem(''), FmvExpressionProblem.empty);
    expect(problem('coins +'), FmvExpressionProblem.missingValue);
    expect(problem('(coins + 1'), FmvExpressionProblem.unclosedParen);
    expect(problem('gold + 1'), FmvExpressionProblem.unknownVariable);
    expect(problem('coins + has_key'), FmvExpressionProblem.wrongType);
    expect(problem('has_key and 3'), FmvExpressionProblem.wrongType);
    expect(problem('1 2'), FmvExpressionProblem.unexpected);
    final error = FmvExpression.parse('coins + gold', _types).error!;
    expect((error.start, error.end, error.detail), (8, 12, 'gold'));
  });

  test('types, used variables and possible fractions', () {
    final e = FmvExpression.parse('coins / 2 + lives-left', _types);
    expect(e.type, FmvValueType.number);
    expect(e.variables, ['coins', 'lives-left']);
    expect(e.mayBeFractional, isTrue);
    expect(FmvExpression.parse('coins + 1', _types).mayBeFractional, isFalse);
    expect(FmvExpression.parse('coins > 1', _types).type, FmvValueType.boolean);
  });

  test('division by zero is an evaluation error', () {
    final e = FmvExpression.parse('coins / (lives-left - 3)', _types);
    expect(
      () => e.evaluate({'coins': 1, 'lives-left': 3}),
      throwsA(isA<FmvEvaluationError>()),
    );
  });

  test('whole numbers round half away from zero', () {
    expect(fmvRound(2.5), 3);
    expect(fmvRound(-2.5), -3);
    expect(fmvRound(2.4), 2);
    expect(fmvRound(-0.4), 0);
  });

  test('visited("node"): whether the story went through it', () {
    final e = FmvExpression.parse(
      'visited("Cellar door") and not visited(“Attic”)',
      _types,
      nodes: {'Cellar door', 'Attic'},
    );
    expect(e.error, isNull);
    expect(e.type, FmvValueType.boolean);
    expect(e.visitedNodes, ['Cellar door', 'Attic']);
    expect(e.evaluate(const {}, visited: {'Cellar door'}), isTrue);
    expect(e.evaluate(const {}, visited: {'Cellar door', 'Attic'}), isFalse);
    expect(e.evaluate(const {}), isFalse);

    expect(
      FmvExpression.parse('visited("Nowhere")', _types, nodes: {'Attic'})
          .error
          ?.problem,
      FmvExpressionProblem.unknownNode,
    );
    expect(problem('visited()'), FmvExpressionProblem.wrongArgumentCount);
    expect(problem('"Attic"'), isNull, reason: 'a text value');
    expect(problem('visited("Attic") + 1'), FmvExpressionProblem.wrongType);
  });

  test('node names in visited() are renamed (to the .fmv ids)', () {
    expect(
      fmvRenameVisited(
        'coins > 2 or visited("Cellar door")',
        (name) => name == 'Cellar door' ? '003' : null,
      ),
      'coins > 2 or visited("003")',
    );
  });

  group('Twine-style syntax', () {
    test(r'$name is the same as name', () {
      expect(eval(r'$coins + 1'), 11);
      expect(eval(r'$has_key and $coins > 3'), true);
      final e = FmvExpression.parse(r'$coins', _types);
      expect(e.variables, ['coins']);
      expect((e.tokens.single.start, e.tokens.single.end), (0, 6));
    });

    test('the signs nodes show can be typed', () {
      expect(eval('coins ≥ 10'), true);
      expect(eval('coins ≤ 9'), false);
      expect(eval('coins ≠ 3'), true);
      expect(eval('coins <> 10'), false);
    });

    test("SugarCube's and Harlowe's words", () {
      expect(eval('coins is 10'), true);
      expect(eval('coins is not 10'), false);
      expect(eval('coins isnot 3'), true);
      expect(eval('coins eq 10 and coins neq 3'), true);
      expect(eval('coins gt 9 and coins gte 10 and coins lt 11'), true);
      expect(eval('coins lte 9'), false);
    });

    test('% is the remainder, with the sign of the left side', () {
      expect(eval('coins % 3'), 1);
      expect(eval('-7 % 3'), -1);
      expect(eval('coins % 2 = 0'), true);
      expect(eval('2 + 7 % 4 * 2'), 8, reason: '% binds like * and /');
    });
  });

  group('functions', () {
    test('rounding and limits', () {
      expect(eval('round(2.5)'), 3);
      expect(eval('round(-2.5)'), -3, reason: 'half away from zero');
      expect(eval('floor(2.7) + ceil(2.1)'), 5);
      expect(eval('abs(3 - coins)'), 7);
      expect(eval('min(coins + 5, 12)'), 12);
      expect(eval('max(1, 7, 3)'), 7);
      expect(eval('min(4)'), 4);
    });

    test('random gives whole numbers from a to b; either picks one', () {
      final e = FmvExpression.parse('random(1, 6)', _types);
      final seen = <Object>{};
      for (var i = 0; i < 200; i++) {
        seen.add(e.evaluate(const {}, history: FmvHistory(random: Random(i))));
      }
      expect(seen, {1, 2, 3, 4, 5, 6});
      final pick = FmvExpression.parse('either("red", "blue")', _types);
      expect(pick.type, FmvValueType.text);
      expect(
        {
          for (var i = 0; i < 50; i++)
            pick.evaluate(const {}, history: FmvHistory(random: Random(i))),
        },
        {'red', 'blue'},
      );
    });

    test('visits counts; visited is whether at all', () {
      const history = FmvHistory(visits: {'cave': 2});
      Object run(String source) => FmvExpression.parse(source, _types).evaluate(
            const {},
            visited: {'cave'},
            history: history,
          );
      expect(run('visits("cave")'), 2);
      expect(run('visits("hall")'), 0);
      expect(run('visited("cave") and visits("cave") > 1'), true);
    });

    test('mistakes in calls', () {
      expect(problem('rnd(1)'), FmvExpressionProblem.unknownFunction);
      expect(problem('round(1, 2)'), FmvExpressionProblem.wrongArgumentCount);
      expect(problem('random(1)'), FmvExpressionProblem.wrongArgumentCount);
      expect(problem('round(has_key)'), FmvExpressionProblem.wrongType);
      expect(problem('either(1, "a")'), FmvExpressionProblem.wrongType);
      expect(problem('round(1'), FmvExpressionProblem.unclosedParen);
      final error = FmvExpression.parse('rnd(1)', _types).error!;
      expect((error.start, error.end, error.detail), (0, 3, 'rnd'));
    });

    test('a variable may share a name with a function', () {
      final e =
          FmvExpression.parse('round + 1', {'round': FmvValueType.number});
      expect(e.error, isNull);
      expect(e.evaluate({'round': 2}), 3);
    });

    test('not (…) is still not', () {
      expect(eval('not (coins > 3)'), false);
    });
  });

  group('text and lists', () {
    const types = {
      'name': FmvValueType.text,
      'inventory': FmvValueType.list,
      'coins': FmvValueType.number,
    };
    Object run(String source) {
      final e = FmvExpression.parse(source, types);
      expect(e.error, isNull, reason: source);
      return e.evaluate({
        'name': 'Ada',
        'inventory': const ['key', 'lamp'],
        'coins': 3,
      });
    }

    test('texts compare, and contain', () {
      expect(run('name = "Ada"'), true);
      expect(run(r'$name is not "Bob"'), true);
      expect(run('name contains "d"'), true);
      expect(run('“Ada” = name'), true, reason: 'curly quotes too');
    });

    test('lists contain items and count them', () {
      expect(run('inventory contains "key"'), true);
      expect(run('inventory contains "map"'), false);
      expect(run('count(inventory) = 2'), true);
      expect(run('not (inventory contains "map") and coins > 2'), true);
    });

    test('what lists and texts can\'t do', () {
      FmvExpressionProblem? p(String s) =>
          FmvExpression.parse(s, types).error?.problem;
      expect(p('name + 1'), FmvExpressionProblem.wrongType);
      expect(p('inventory = inventory'), FmvExpressionProblem.wrongType);
      expect(p('coins contains "a"'), FmvExpressionProblem.wrongType);
      expect(p('count(name)'), FmvExpressionProblem.wrongType);
      expect(p('name = 3'), FmvExpressionProblem.wrongType);
    });
  });
}
