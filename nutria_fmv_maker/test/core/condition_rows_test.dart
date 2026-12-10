// Conditions as rows and back, and older compare nodes' rows becoming one
// expression.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:nutria_fmv_maker/core/document/node.dart';
import 'package:nutria_fmv_maker/core/document/position.dart';
import 'package:nutria_fmv_maker/core/document/variable.dart';
import 'package:nutria_fmv_maker/core/graph/condition_rows.dart';
import 'package:nutria_fmv_maker/core/graph/logic_check.dart';
import 'package:nutria_fmv_maker/core/serialization/nfmv_codec.dart';

import 'fixtures.dart';

void main() {
  test('a flat "and" or "or" of comparisons reads as rows', () {
    final rows = conditionRowsOf(r'coins ≥ 3 and $has_key = true')!;
    expect(rows.any, isFalse);
    expect(rows.rows, const [
      ConditionRow(
        variable: 'coins',
        sign: ConditionSign.greaterOrEqual,
        value: '3',
      ),
      ConditionRow(variable: 'has_key', value: 'true'),
    ]);
    final any = conditionRowsOf('hp <= 0 or bag contains "potion"')!;
    expect(any.any, isTrue);
    expect(any.rows.last.sign, ConditionSign.contains);
    expect(any.rows.first.sign, ConditionSign.lessOrEqual);
  });

  test('what rows can\'t show is edited as text', () {
    for (final text in [
      'a = 1 and b = 2 or c = 3',
      'not has_key',
      'has_key',
      'coins + 1 > 3',
      '(a = 1)',
      'visited("Cave")',
      'a = 1 && b = 2',
    ]) {
      expect(conditionRowsOf(text), isNull, reason: text);
    }
  });

  test('rows write back what they read; rows being filled in stay rows', () {
    for (final text in [
      'coins ≥ 3 and has_key = true',
      'hp ≤ 0 or name = "and or"',
      'coins = max(a, b) and x ≠ 2',
      'coins ≥ 3 and ',
      '≠',
      '',
    ]) {
      final rows = conditionRowsOf(text)!;
      expect(
        conditionExpressionOf(rows.rows, any: rows.any),
        text,
        reason: text,
      );
    }
    expect(conditionRowsOf('')!.rows, const [ConditionRow()]);
    expect(
      conditionExpressionOf(const [ConditionRow(), ConditionRow()]),
      ' and ',
    );
  });

  test('picking a variable fits the sign and value to its kind', () {
    const row = CompareRow(sign: ConditionSign.greater);
    expect(
      compareRowWith(row, const Variable.boolean(id: 'k', name: 'key')),
      const CompareRow(variableId: 'k', value: 'true'),
    );
    expect(
      compareRowWith(row, const Variable.list(id: 'b', name: 'bag')).sign,
      ConditionSign.contains,
    );
    expect(
      compareRowWith(row, const Variable.number(id: 'c', name: 'coins')),
      const CompareRow(variableId: 'c', sign: ConditionSign.greater),
    );
  });

  test('a Simple row takes one value; a word of a text row is a text', () {
    for (final one in ['3', '-2.5', 'true', 'coins', r'$coins', '"a b"']) {
      expect(isSingleValue(one), isTrue, reason: one);
    }
    for (final more in ['3 + 1', 'a b', 'round(3)', '', '>', '"a" "b"']) {
      expect(isSingleValue(more), isFalse, reason: more);
    }
    final doc = storyFixture().copyWith(
      variables: const [
        Variable.list(id: 'bag', name: 'bag'),
        Variable.string(id: 'hero', name: 'hero'),
        Variable.number(id: 'coins', name: 'coins'),
      ],
    );
    String text(String id, ConditionSign sign, String value) => compareRowText(
      CompareRow(variableId: id, sign: sign, value: value),
      doc,
    );
    expect(text('bag', ConditionSign.contains, 'key'), 'bag contains "key"');
    expect(text('hero', ConditionSign.equal, 'hero'), 'hero = hero');
    expect(text('hero', ConditionSign.equal, '"Ada"'), 'hero = "Ada"');
    expect(text('coins', ConditionSign.greater, 'three'), 'coins > three');
    final node = const CompareNode(
      id: 'c',
      position: Position.zero,
      rows: [
        CompareRow(variableId: 'coins', sign: ConditionSign.less, value: '3'),
        CompareRow(
          variableId: 'bag',
          sign: ConditionSign.contains,
          value: 'map',
        ),
      ],
      matchAny: true,
      expression: 'unused',
    );
    expect(compareExpressionOf(doc, node), 'coins < 3 or bag contains "map"');
    expect(
      compareExpressionOf(doc, node.copyWith(mode: CompareMode.script)),
      'unused',
    );
    expect(logicProblem(doc, node), isNull);
    expect(
      logicProblem(
        doc,
        node.copyWith(
          rows: const [CompareRow(variableId: 'coins', value: '1 + 2')],
        ),
      )?.type,
      LogicProblemType.oneValue,
    );
  });

  test('texts in rows are quoted', () {
    expect(quoteConditionText('Ada "the" great'), '"Ada the great"');
  });

  test('older compare nodes: rows become Simple rows, the rest Script', () {
    final saved =
        jsonDecode(NfmvCodec.encode(storyFixture())) as Map<String, dynamic>;
    saved['formatVersion'] = 8;
    saved['variables'] = [
      {'type': 'integer', 'id': 'c', 'name': 'coins'},
      {'type': 'boolean', 'id': 'k', 'name': 'key'},
      {'type': 'string', 'id': 'n', 'name': 'hero'},
    ];
    Map<String, dynamic> compare(String id, Map<String, dynamic> fields) => {
      'type': 'compare',
      'id': id,
      'position': {'x': 0, 'y': 0},
      ...fields,
    };
    (saved['nodes'] as Map<String, dynamic>)
      ..['rows'] = compare('rows', {
        'matchAny': true,
        'conditions': [
          {
            'id': '1',
            'variableId': 'c',
            'comparison': 'greaterOrEqual',
            'value': '20',
          },
          {'id': '2', 'variableId': 'k', 'value': ''},
          {
            'id': '3',
            'variableId': 'n',
            'comparison': 'notEqual',
            'value': 'Al',
          },
        ],
      })
      ..['text'] = compare('text', {'expression': 'coins > 1'})
      ..['empty'] = compare('empty', {
        'conditions': [
          {'id': '4'},
        ],
      });
    final doc = NfmvCodec.decode(jsonEncode(saved));
    final rows = doc.nodes['rows']! as CompareNode;
    expect(rows.mode, CompareMode.simple);
    expect(rows.matchAny, isTrue);
    expect(rows.rows, const [
      CompareRow(
        variableId: 'c',
        sign: ConditionSign.greaterOrEqual,
        value: '20',
      ),
      CompareRow(variableId: 'k', value: 'true'),
      CompareRow(variableId: 'n', sign: ConditionSign.notEqual, value: '"Al"'),
    ]);
    expect(
      compareExpressionOf(doc, rows),
      'coins ≥ 20 or key = true or hero ≠ "Al"',
    );
    final text = doc.nodes['text']! as CompareNode;
    expect(text.mode, CompareMode.script);
    expect(text.expression, 'coins > 1');
    final empty = doc.nodes['empty']! as CompareNode;
    expect(empty.mode, CompareMode.simple);
    expect(empty.rows, const [CompareRow()]);
  });

  test(
    'version 9: an expression that reads as rows becomes rows, unless it was edited as text',
    () {
      final saved =
          jsonDecode(NfmvCodec.encode(storyFixture())) as Map<String, dynamic>;
      saved['formatVersion'] = 9;
      saved['variables'] = [
        {'type': 'number', 'id': 'c', 'name': 'coins'},
      ];
      Map<String, dynamic> compare(String expression, {bool asText = false}) =>
          {
            'type': 'compare',
            'id': expression,
            'position': {'x': 0, 'y': 0},
            'expression': expression,
            'asText': asText,
          };
      (saved['nodes'] as Map<String, dynamic>)
        ..['a'] = compare(r'$coins > 2 and coins < 9')
        ..['b'] = compare('coins > 2', asText: true)
        ..['c'] = compare('coins + 1 > 2')
        ..['d'] = compare('ghost > 2');
      final nodes = NfmvCodec.decode(jsonEncode(saved)).nodes;
      final a = nodes['a']! as CompareNode;
      expect(a.mode, CompareMode.simple);
      expect(a.rows.map((r) => (r.variableId, r.value)), [
        ('c', '2'),
        ('c', '9'),
      ]);
      for (final id in ['b', 'c', 'd']) {
        expect(
          (nodes[id]! as CompareNode).mode,
          CompareMode.script,
          reason: id,
        );
      }
    },
  );
}
