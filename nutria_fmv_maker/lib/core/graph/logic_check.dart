// What is wrong with a logic node, if anything: shown on the node and
// reported when exporting.
import 'package:nutria_fmv_maker/core/document/node.dart';
import 'package:nutria_fmv_maker/core/document/project_document.dart';
import 'package:nutria_fmv_maker/core/document/variable.dart';
import 'package:nutria_fmv_maker/core/graph/condition_rows.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';

/// Why a logic node can't do its job.
enum LogicProblemType {
  /// No variable picked.
  noVariable,

  /// The picked variable was deleted.
  unknownVariable,

  /// The operation doesn't fit the variable's type (e.g. add to true/false).
  wrongOperation,

  /// A value or expression can't be read; see [LogicProblem.error].
  invalidExpression,

  /// A compare node with nothing to test.
  noConditions,

  /// A Simple row's value is more than one value.
  oneValue,
}

/// A problem, and the expression error behind it, if any.
typedef LogicProblem = ({LogicProblemType type, FmvExpressionError? error});

/// The type of each variable, by name, for parsing expressions.
Map<String, FmvValueType> variableTypes(ProjectDocument doc) => {
  for (final v in doc.variables) v.name: valueTypeOf(v),
};

/// The kind of value [variable] holds, in expressions.
FmvValueType valueTypeOf(Variable variable) => switch (variable) {
  BoolVariable() => FmvValueType.boolean,
  NumberVariable() => FmvValueType.number,
  TextVariable() => FmvValueType.text,
  ListVariable() => FmvValueType.list,
};

/// The operations that work on [variable]: text is only set, lists have
/// their own.
bool operationFits(FmvChangeOperation operation, Variable variable) =>
    switch (variable) {
      BoolVariable() => operation.isForBooleans,
      NumberVariable() => operation.isForNumbers,
      TextVariable() => operation == FmvChangeOperation.set,
      ListVariable() => operation.isForLists,
    };

/// The nodes `visited("…")` can name, by name: video and logic nodes with
/// a name no other node has (a name two nodes share names neither).
Map<String, String> visitableNodes(ProjectDocument doc) {
  final byName = <String, String?>{};
  for (final node in doc.nodes.values) {
    if (node is OriginNode || node is CommentNode) continue;
    final name = node.name?.trim() ?? '';
    if (name.isEmpty) continue;
    byName[name] = byName.containsKey(name) ? null : node.id;
  }
  return {for (final MapEntry(:key, :value) in byName.entries) key: ?value};
}

Variable? _variable(ProjectDocument doc, String? id) =>
    doc.variables.where((v) => v.id == id).firstOrNull;

/// Parses [source] and checks that it gives [type].
LogicProblem? _checkExpression(
  String source,
  FmvValueType type,
  Map<String, FmvValueType> types, {
  Set<String>? nodes,
}) {
  final e = FmvExpression.parse(source, types, nodes: nodes);
  final error = e.error;
  if (error != null) {
    return (type: LogicProblemType.invalidExpression, error: error);
  }
  if (e.type != type) {
    return (
      type: LogicProblemType.invalidExpression,
      error: FmvExpressionError(
        FmvExpressionProblem.wrongType,
        0,
        source.length,
      ),
    );
  }
  return null;
}

/// The first thing wrong with logic node [node], or `null`.
LogicProblem? logicProblem(ProjectDocument doc, Node node) {
  final types = variableTypes(doc);
  final nodes = visitableNodes(doc).keys.toSet();
  switch (node) {
    case ChangeVariableNode(:final variableId, :final operation, :final value):
      if (variableId == null) {
        return (type: LogicProblemType.noVariable, error: null);
      }
      final variable = _variable(doc, variableId);
      if (variable == null) {
        return (type: LogicProblemType.unknownVariable, error: null);
      }
      if (!operationFits(operation, variable)) {
        return (type: LogicProblemType.wrongOperation, error: null);
      }
      if (!operation.takesValue) return null;
      // Texts and list items are any text (showing variables with
      // `$name`), unless they are a valid text expression: never wrong.
      if (variable is TextVariable || variable is ListVariable) return null;
      return _checkExpression(
        value,
        valueTypeOf(variable),
        types,
        nodes: nodes,
      );
    case CompareNode(mode: CompareMode.simple, :final rows):
      if (rows.every(compareRowIsEmpty)) {
        return (type: LogicProblemType.noConditions, error: null);
      }
      for (final row in rows) {
        if (compareRowProblem(doc, row) case final problem?) return problem;
      }
      return _checkExpression(
        compareExpressionOf(doc, node),
        FmvValueType.boolean,
        types,
        nodes: nodes,
      );
    case CompareNode(:final expression):
      if (expression.trim().isEmpty) {
        return (type: LogicProblemType.noConditions, error: null);
      }
      return _checkExpression(
        expression,
        FmvValueType.boolean,
        types,
        nodes: nodes,
      );
    default:
      return null;
  }
}

/// What is wrong with Simple row [row], or `null`: no variable, a deleted
/// one, no value, more than one value, or a comparison that doesn't work
/// (`coins = "a"`).
LogicProblem? compareRowProblem(ProjectDocument doc, CompareRow row) {
  if (row.variableId == null) {
    return (type: LogicProblemType.noVariable, error: null);
  }
  if (_variable(doc, row.variableId) == null) {
    return (type: LogicProblemType.unknownVariable, error: null);
  }
  final value = row.value.trim();
  if (value.isEmpty) {
    return (
      type: LogicProblemType.invalidExpression,
      error: const FmvExpressionError(FmvExpressionProblem.empty, 0, 0),
    );
  }
  if (!isSingleValue(value)) {
    return (type: LogicProblemType.oneValue, error: null);
  }
  return _checkExpression(
    compareRowText(row, doc),
    FmvValueType.boolean,
    variableTypes(doc),
  );
}

/// What is wrong with condition [expression] (it must be true or false),
/// or `null`.
LogicProblem? expressionProblem(ProjectDocument doc, String expression) =>
    _checkExpression(
      expression,
      FmvValueType.boolean,
      variableTypes(doc),
      nodes: visitableNodes(doc).keys.toSet(),
    );

/// What is wrong with [choice]'s condition (an expression that must be true
/// or false, possibly naming nodes in `visited("…")`), or `null` (also when
/// it has none).
LogicProblem? choiceConditionProblem(ProjectDocument doc, Choice choice) {
  final condition = choice.condition;
  if (condition == null) return null;
  return _checkExpression(
    condition,
    FmvValueType.boolean,
    variableTypes(doc),
    nodes: visitableNodes(doc).keys.toSet(),
  );
}
