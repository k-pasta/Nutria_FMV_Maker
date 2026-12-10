import 'package:flutter_test/flutter_test.dart';
import 'package:nutria_fmv_maker/core/document/compare.dart';
import 'package:nutria_fmv_maker/core/document/edge.dart';
import 'package:nutria_fmv_maker/core/document/node.dart';
import 'package:nutria_fmv_maker/core/document/position.dart';
import 'package:nutria_fmv_maker/core/document/project_document.dart';
import 'package:nutria_fmv_maker/core/document/variable.dart';
import 'package:nutria_fmv_maker/core/graph/graph_ops.dart';
import 'package:nutria_fmv_maker/core/graph/logic_check.dart';
import 'package:nutria_fmv_maker/core/graph/ports.dart';
import 'package:nutria_fmv_maker/core/protocol/fmv_exporter.dart';
import 'package:nutria_fmv_maker/core/serialization/nfmv_codec.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';

void main() {
  final base = ProjectDocument.empty().copyWith(
    variables: const [
      Variable.number(id: 'c', name: 'coins', initial: 2, min: 0),
      Variable.list(id: 'b', name: 'bag'),
      Variable.boolean(id: 'k', name: 'has_key', initial: false),
    ],
  );

  LogicProblemType? problem(Node node) => logicProblem(base, node)?.type;

  test('change nodes need a variable, a fitting operation and a value', () {
    const node = ChangeVariableNode(id: 'n', position: Position.zero);
    expect(problem(node), LogicProblemType.noVariable);
    expect(
      problem(node.copyWith(variableId: 'gone')),
      LogicProblemType.unknownVariable,
    );
    expect(
      problem(
        node.copyWith(
          variableId: 'k',
          operation: FmvChangeOperation.add,
          value: '1',
        ),
      ),
      LogicProblemType.wrongOperation,
    );
    expect(
      problem(node.copyWith(variableId: 'c', value: 'coins +')),
      LogicProblemType.invalidExpression,
    );
    expect(
      problem(node.copyWith(variableId: 'c', value: 'has_key')),
      LogicProblemType.invalidExpression,
      reason: 'wrong type',
    );
    expect(problem(node.copyWith(variableId: 'c', value: 'coins * 2')), isNull);
    expect(
      problem(node.copyWith(variableId: 'c', value: 'round(coins / 3)')),
      isNull,
    );
    expect(
      problem(
        node.copyWith(variableId: 'k', operation: FmvChangeOperation.toggle),
      ),
      isNull,
      reason: 'toggle takes no value',
    );
  });

  test('lists take items; their operations fit only them', () {
    const node = ChangeVariableNode(
      id: 'n',
      position: Position.zero,
      variableId: 'b',
      operation: FmvChangeOperation.addItem,
      value: 'key',
    );
    expect(problem(node), isNull);
    expect(problem(node.copyWith(operation: FmvChangeOperation.clear)), isNull);
    expect(
      problem(node.copyWith(operation: FmvChangeOperation.add)),
      LogicProblemType.wrongOperation,
    );
    expect(
      problem(node.copyWith(variableId: 'c')),
      LogicProblemType.wrongOperation,
    );
  });

  test('a compare node needs a condition that is true or false', () {
    const node = CompareNode(
      id: 'm',
      position: Position.zero,
      mode: CompareMode.script,
    );
    expect(problem(node), LogicProblemType.noConditions);
    expect(problem(node.copyWith(expression: 'coins ≥ 3')), isNull);
    expect(problem(node.copyWith(expression: r'$coins gte 3')), isNull);
    expect(problem(node.copyWith(expression: 'bag contains "key"')), isNull);
    expect(
      problem(node.copyWith(expression: 'coins + 1')),
      LogicProblemType.invalidExpression,
    );
    expect(
      problem(node.copyWith(expression: 'coins ≥ ')),
      LogicProblemType.invalidExpression,
    );
  });

  test('logic nodes and variables are exported by name; saved and loaded', () {
    final doc = base
        .putNode(
          const ChangeVariableNode(
            id: 'n',
            position: Position.zero,
            variableId: 'c',
            operation: FmvChangeOperation.add,
            value: '1',
          ),
        )
        .putNode(
          const CompareNode(
            id: 'm',
            position: Position(300, 0),
            mode: CompareMode.script,
            expression: 'coins ≥ 3',
          ),
        )
        .connect(
          const PortRef(nodeId: kOriginNodeId, port: kNextPortKey),
          PortRef.input('n'),
        )
        .connect(
          const PortRef(nodeId: 'n', port: kNextPortKey),
          PortRef.input('m'),
        )
        .connect(
          const PortRef(nodeId: 'm', port: kTruePortKey),
          PortRef.input('n'),
        );
    final export = exportFmv(doc);
    expect(export.issues, isEmpty);
    final project = export.project;
    expect(project.nodes['001']!.type, FmvNodeType.change);
    expect(project.nodes['001']!.variable, 'coins');
    expect(project.nodes['001']!.target, '002');
    expect(project.nodes['002']!.expression, 'coins ≥ 3');
    expect(project.nodes['002']!.whenTrue, '001');
    expect(project.nodes['002']!.whenFalse, isNull);
    expect(project.variables['coins']!.min, 0);
    expect(project.variables['has_key']!.type, FmvVariableType.boolean);
    expect(
      project.variables['coins']!.type,
      FmvVariableType.decimal,
      reason: 'the one number type, as every Player reads it',
    );
    expect(project.variables['bag']!.type, FmvVariableType.list);

    // A broken node is reported but still exported.
    final broken = doc.updateChange('n', (n) => n.copyWith(value: 'gold'));
    expect(exportFmv(broken).issues.single.type, ExportIssueType.invalidLogic);

    expect(NfmvCodec.decode(NfmvCodec.encode(doc)), doc);
  });
}
