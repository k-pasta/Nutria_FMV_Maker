// Text variables: their type, the only things logic does with them (set,
// = and ≠), and how they're exported and shown in texts.
import 'package:flutter_test/flutter_test.dart';
import 'package:nutria_fmv_maker/core/document/node.dart';
import 'package:nutria_fmv_maker/core/document/position.dart';
import 'package:nutria_fmv_maker/core/document/project_document.dart';
import 'package:nutria_fmv_maker/core/document/variable.dart';
import 'package:nutria_fmv_maker/core/graph/logic_check.dart';
import 'package:nutria_fmv_maker/core/graph/variable_ops.dart';
import 'package:nutria_fmv_maker/core/protocol/fmv_exporter.dart';
import 'package:nutria_fmv_maker/features/screens/widgets/designer_content.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';

void main() {
  final doc = ProjectDocument.empty()
      .addVariable(const Variable.string(id: 'n', name: 'hero', initial: 'Ann'))
      .addVariable(const Variable.integer(id: 'c', name: 'coins', initial: 2));

  test('a number becoming text starts as "Value"; text that is a number '
      'becomes that number', () {
    final asText = doc.setVariableType('c', VariableType.string);
    expect(
      (asText.variables.last as TextVariable).initial,
      kDefaultVariableText,
      reason: 'not the number, which read as "2.0" for decimals',
    );
    final typed = asText.updateVariable(
      'c',
      (v) => v.withInitialText('2') ?? v,
    );
    final back = typed.setVariableType('c', VariableType.integer);
    expect((back.variables.last as IntVariable).initial, 2);
  });

  test('text is only set, and only compared with = and ≠', () {
    ChangeVariableNode change(FmvChangeOperation op) => ChangeVariableNode(
      id: 'x',
      position: Position.zero,
      variableId: 'n',
      operation: op,
      value: r'Sir $hero',
    );
    expect(logicProblem(doc, change(FmvChangeOperation.set)), isNull);
    expect(
      logicProblem(doc, change(FmvChangeOperation.add))?.type,
      LogicProblemType.wrongOperation,
    );
    CompareNode compare(FmvComparison cmp) => CompareNode(
      id: 'y',
      position: Position.zero,
      conditions: [
        LogicCondition(id: 'k', variableId: 'n', comparison: cmp, value: 'Ann'),
      ],
    );
    expect(logicProblem(doc, compare(FmvComparison.equal)), isNull);
    expect(
      logicProblem(doc, compare(FmvComparison.less))?.type,
      LogicProblemType.wrongOperation,
    );
  });

  test(r'exported as text; the designer shows $name with starting values', () {
    final exported = exportFmv(doc).project.variables['hero']!;
    expect(exported.type, FmvVariableType.string);
    expect(exported.initial, 'Ann');
    expect(
      fmvInterpolate(r'Hello $hero ($coins)', startingValues(doc)),
      'Hello Ann (2)',
    );
  });
}
