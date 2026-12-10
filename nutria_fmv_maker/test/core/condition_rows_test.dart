// Conditions as rows and back, and older compare nodes' rows becoming one
// expression.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:nutria_fmv_maker/core/document/node.dart';
import 'package:nutria_fmv_maker/core/document/variable.dart';
import 'package:nutria_fmv_maker/core/graph/condition_rows.dart';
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
    const row = ConditionRow(sign: ConditionSign.greater);
    expect(
      conditionRowWith(row, const Variable.boolean(id: 'k', name: 'key')),
      const ConditionRow(variable: 'key', value: 'true'),
    );
    expect(
      conditionRowWith(row, const Variable.list(id: 'b', name: 'bag')).sign,
      ConditionSign.contains,
    );
    expect(
      conditionRowWith(row, const Variable.number(id: 'c', name: 'coins')),
      const ConditionRow(variable: 'coins', sign: ConditionSign.greater),
    );
  });

  test('texts in rows are quoted', () {
    expect(quoteConditionText('Ada "the" great'), '"Ada the great"');
    expect(conditionTextOf(' "Ada" '), 'Ada');
    expect(conditionTextOf('name'), isNull);
  });

  test('older compare nodes: their rows become one expression', () {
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
    final nodes = NfmvCodec.decode(jsonEncode(saved)).nodes;
    expect(
      (nodes['rows']! as CompareNode).expression,
      'coins ≥ 20 or key = true or hero ≠ "Al"',
    );
    expect(
      nodes['text'],
      isA<CompareNode>().having((n) => n.asText, 'as text', isTrue),
    );
    expect((nodes['empty']! as CompareNode).expression, '');
  });
}
