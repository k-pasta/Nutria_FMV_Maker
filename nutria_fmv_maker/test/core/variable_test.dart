import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:nutria_fmv_maker/core/document/project_document.dart';
import 'package:nutria_fmv_maker/core/document/variable.dart';
import 'package:nutria_fmv_maker/core/graph/variable_ops.dart';
import 'package:nutria_fmv_maker/core/serialization/nfmv_codec.dart';

import 'fixtures.dart';

void main() {
  test('changing the type keeps the value as well as it can', () {
    const flag = Variable.boolean(id: 'a', name: 'seen', initial: true);
    expect(
      flag.withType(VariableType.number),
      const Variable.number(id: 'a', name: 'seen'),
      reason: 'true/false makes no number',
    );
    const score = Variable.number(id: 'b', name: 'score', initial: 2.6);
    expect(
      score.withType(VariableType.boolean),
      const Variable.boolean(id: 'b', name: 'score'),
      reason: 'numbers make no true/false: false by default',
    );
    expect(
      score.withType(VariableType.string),
      const Variable.string(id: 'b', name: 'score', initial: 'Value'),
      reason: 'not "2.6"',
    );
    expect(
      const Variable.string(
        id: 'c',
        name: 'n',
        initial: '7',
      ).withType(VariableType.number),
      const Variable.number(id: 'c', name: 'n', initial: 7),
    );
    expect(
      const Variable.list(
        id: 'd',
        name: 'bag',
        initial: ['key', 'map'],
      ).withType(VariableType.string),
      const Variable.string(id: 'd', name: 'bag', initial: 'key, map'),
    );
  });

  test('true/false, text, numbers and lists come back as they were', () {
    var v = const Variable.boolean(id: 'a', name: 'x', initial: true);
    var memory = kNoVariableMemory;
    Variable to(VariableType type) {
      memory = v.remembered(memory);
      return v = v.withType(type, memory: memory);
    }

    expect(to(VariableType.string), isA<TextVariable>());
    v = v.withInitialText('hello')!;
    expect(to(VariableType.number), const Variable.number(id: 'a', name: 'x'));
    v = v.withInitialText('2.5')!;
    expect(to(VariableType.list), const Variable.list(id: 'a', name: 'x'));
    v = v.withInitialText('key, , map ')!;
    expect(
      to(VariableType.boolean),
      const Variable.boolean(id: 'a', name: 'x', initial: true),
    );
    expect(
      to(VariableType.string),
      const Variable.string(id: 'a', name: 'x', initial: 'hello'),
    );
    expect(
      to(VariableType.number),
      const Variable.number(id: 'a', name: 'x', initial: 2.5),
    );
    expect(
      to(VariableType.list),
      const Variable.list(id: 'a', name: 'x', initial: ['key', 'map']),
    );
  });

  test('typed values are read per type; anything else is rejected', () {
    const n = Variable.number(id: 'a', name: 'n');
    expect(
      n.withInitialText(' -12 '),
      const Variable.number(id: 'a', name: 'n', initial: -12),
    );
    expect(n.withInitialText('-'), isNull);
    expect(
      n.withInitialText('-1,75'),
      const Variable.number(id: 'a', name: 'n', initial: -1.75),
      reason: 'a comma is a decimal point too',
    );
    expect(n.initialText, '0', reason: 'not 0.0');
    expect(n.withInitialText('0.25')!.initialText, '0.25');
    expect(n.stepped(1).initialText, '1', reason: 'numbers step by 1');
    expect(
      const Variable.boolean(id: 'c', name: 'f').withInitialText('TRUE'),
      const Variable.boolean(id: 'c', name: 'f', initial: true),
    );
    expect(
      const Variable.list(id: 'd', name: 'l').withInitialText('a,b'),
      const Variable.list(id: 'd', name: 'l', initial: ['a', 'b']),
    );
  });

  test('new names are free; invalid and repeated names are flagged', () {
    var doc = ProjectDocument.empty().addVariable(
      const Variable.boolean(id: 'a', name: 'variable_1'),
    );
    expect(doc.freeVariableName('variable'), 'variable_2');
    doc = doc
        .addVariable(const Variable.number(id: 'b', name: 'variable_1'))
        .addVariable(const Variable.number(id: 'c', name: ''))
        .addVariable(const Variable.number(id: 'd', name: 'old name'));
    expect(doc.invalidVariableNames, {'variable_1', '', 'old name'});
    expect(
      doc
          .addVariable(const Variable.number(id: 'e', name: 'Is'))
          .invalidVariableNames,
      contains('Is'),
      reason: 'a word of expressions',
    );
    doc = doc
        .removeVariable('b')
        .renameVariable('c', 'other')
        .renameVariable('d', 'όνομα-2');
    expect(
      doc.invalidVariableNames,
      isEmpty,
      reason: 'letters of any script are fine',
    );
  });

  test('name rules: a letter first, then letters, digits, - and _', () {
    for (final ok in ['a', 'score_2', 'hp-max', 'Ελένη']) {
      expect(Variable.isValidName(ok), isTrue, reason: ok);
    }
    for (final bad in ['', '2nd', '_x', '-x', 'a b', 'a.b', 'é!']) {
      expect(Variable.isValidName(bad), isFalse, reason: bad);
    }
    expect(
      Variable.typingPattern.hasMatch(''),
      isTrue,
      reason: 'an empty field is allowed while typing',
    );
  });

  test('min and max keep the value inside them', () {
    Variable v = const Variable.number(id: 'a', name: 'hp', initial: 50);
    v = v.withLimitText(isMin: false, text: '10')!;
    expect((v as NumberVariable).initial, 10, reason: 'clamped to the new max');
    expect(v.stepped(1), v, reason: 'stepping stays at the max');
    expect((v.withInitialText('-5')! as NumberVariable).initial, -5);
    v = v.withLimitText(isMin: true, text: '0')!;
    expect((v.withInitialText('-5')! as NumberVariable).initial, 0);
    expect(v.limitText(isMin: true), '0');
    expect(v.withLimitText(isMin: true, text: 'x'), isNull);
    final noMin = v.withLimitText(isMin: true, text: '')!;
    expect(noMin.limits, (null, 10));

    final crossed = v.withLimitText(isMin: true, text: '20')!;
    expect(crossed.hasValidRange, isFalse, reason: 'shown as an error');
    expect(crossed.withType(VariableType.string).limits, (
      null,
      null,
    ), reason: 'changing the type drops the limits');

    final d = const Variable.number(
      id: 'b',
      name: 'x',
    ).withLimitText(isMin: true, text: '0,5')!;
    expect((d as NumberVariable).initial, 0.5);
  });

  test('variables are saved, and files without them still load', () {
    final doc = storyFixture()
        .addVariable(const Variable.boolean(id: 'a', name: 'seen'))
        .addVariable(
          const Variable.number(id: 'b', name: 'score', initial: 1.5),
        )
        .addVariable(
          const Variable.list(id: 'c', name: 'bag', initial: ['key']),
        );
    final saved = NfmvCodec.encode(doc);
    expect(NfmvCodec.decode(saved).variables, doc.variables);

    final old = jsonDecode(saved) as Map<String, dynamic>..remove('variables');
    expect(NfmvCodec.decode(jsonEncode(old)).variables, isEmpty);
  });

  test('older files: whole numbers and decimals load as numbers', () {
    final saved =
        jsonDecode(NfmvCodec.encode(storyFixture())) as Map<String, dynamic>;
    saved['formatVersion'] = 8;
    saved['variables'] = [
      {'type': 'integer', 'id': 'a', 'name': 'coins', 'initial': 3, 'max': 9},
      {'type': 'decimal', 'id': 'b', 'name': 'speed', 'initial': 1.5},
    ];
    expect(NfmvCodec.decode(jsonEncode(saved)).variables, const [
      Variable.number(id: 'a', name: 'coins', initial: 3, max: 9),
      Variable.number(id: 'b', name: 'speed', initial: 1.5),
    ]);
  });
}
