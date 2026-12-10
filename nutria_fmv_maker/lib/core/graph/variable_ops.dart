// Editing the project's variables.
import 'package:nutria_fmv_maker/core/document/node.dart';
import 'package:nutria_fmv_maker/core/document/project_document.dart';
import 'package:nutria_fmv_maker/core/document/variable.dart';
import 'package:nutria_fmv_maker/core/graph/logic_check.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';

/// Variable edits. Each returns a new document; unknown ids change nothing.
extension VariableOps on ProjectDocument {
  /// A name like "variable_3" that no variable has yet.
  String freeVariableName(String base) {
    final taken = {for (final v in variables) v.name};
    var n = variables.length + 1;
    while (taken.contains('${base}_$n')) {
      n++;
    }
    return '${base}_$n';
  }

  ProjectDocument addVariable(Variable variable) =>
      copyWith(variables: [...variables, variable]);

  ProjectDocument removeVariable(String id) => copyWith(
    variables: [
      for (final v in variables)
        if (v.id != id) v,
    ],
  );

  /// Replaces variable [id] with [update] of it.
  ProjectDocument updateVariable(
    String id,
    Variable Function(Variable variable) update,
  ) => copyWith(
    variables: [for (final v in variables) v.id == id ? update(v) : v],
  );

  ProjectDocument renameVariable(String id, String name) =>
      updateVariable(id, (v) => v.copyWith(name: name));

  /// Whether [name] can stand for one variable in expressions: a valid
  /// name, not a reserved word, that only one variable has.
  bool isUsableVariableName(String name) =>
      Variable.isValidName(name) &&
      !fmvReservedWords.contains(name.toLowerCase()) &&
      variables.where((v) => v.name == name).length == 1;

  /// Every use of the variable named [from] written as [to]: in
  /// expressions (answer conditions, compare and change nodes) and as
  /// `$from` in story texts (answers, questions, screen texts, plain text
  /// values). Names of other variables, texts in quotes and node names are
  /// left alone.
  ProjectDocument withVariableUsesRenamed(String from, String to) {
    if (from == to) return this;
    final types = {...variableTypes(this), from: FmvValueType.number};
    final names = {...types.keys}.toList()
      ..sort((a, b) => b.length.compareTo(a.length));
    String expression(String text) =>
        _renameInExpression(text, from, to, types);
    String template(String text) => _renameInTemplate(text, from, to, names);
    String value(String text, String? variableId) {
      final variable = variables.where((v) => v.id == variableId).firstOrNull;
      final isText = variable is TextVariable || variable is ListVariable;
      return isText && !fmvTextExpression(text, types)
          ? template(text)
          : expression(text);
    }

    return copyWith(
      nodes: {
        for (final MapEntry(:key, value: node) in nodes.entries)
          key: switch (node) {
            BranchedVideoNode() => node.copyWith(
              question: template(node.question),
              choices: [
                for (final c in node.choices)
                  c.copyWith(
                    text: template(c.text),
                    condition: switch (c.condition) {
                      final condition? => expression(condition),
                      null => null,
                    },
                  ),
              ],
            ),
            ChangeVariableNode() => node.copyWith(
              value: value(node.value, node.variableId),
            ),
            CompareNode() => node.copyWith(
              expression: expression(node.expression),
              rows: [
                for (final r in node.rows)
                  r.copyWith(value: expression(r.value)),
              ],
            ),
            _ => node,
          },
      },
      screens: [
        for (final screen in screens)
          screen.copyWith(
            elements: [
              for (final e in screen.elements)
                e.text == null ? e : e.copyWith(text: template(e.text!)),
            ],
          ),
      ],
    );
  }

  ProjectDocument setVariableType(
    String id,
    VariableType type, {
    VariableMemory memory = kNoVariableMemory,
  }) => updateVariable(id, (v) => v.withType(type, memory: memory));

  /// Names shown as errors: used by more than one variable, or not a valid
  /// name (see [Variable.namePattern]; e.g. empty, or from an older project).
  Set<String> get invalidVariableNames {
    final seen = <String>{};
    final invalid = <String>{};
    for (final v in variables) {
      // A word expressions use ("and", "is", "gte"…) can't be a name.
      if (!Variable.isValidName(v.name) ||
          fmvReservedWords.contains(v.name.toLowerCase()) ||
          !seen.add(v.name)) {
        invalid.add(v.name);
      }
    }
    return invalid;
  }

  /// Sets the minimum ([isMin]) or maximum of variable [id] from typed
  /// [text] (empty: no limit). Text that isn't a number changes nothing.
  ProjectDocument setVariableLimit(
    String id, {
    required bool isMin,
    required String text,
  }) =>
      updateVariable(id, (v) => v.withLimitText(isMin: isMin, text: text) ?? v);
}

/// [text] (an expression) with each use of variable [from] written as
/// [to], keeping a `$` written before it.
String _renameInExpression(
  String text,
  String from,
  String to,
  Map<String, FmvValueType> types,
) {
  if (!text.contains(from)) return text;
  final tokens = FmvExpression.parse(text, types).tokens;
  final out = StringBuffer();
  var at = 0;
  for (final token in tokens) {
    if (token.kind != FmvTokenKind.variable || token.text != from) continue;
    final start = text.startsWith(r'$', token.start)
        ? token.start + 1
        : token.start;
    out
      ..write(text.substring(at, start))
      ..write(to);
    at = token.end;
  }
  return at == 0 ? text : (out..write(text.substring(at))).toString();
}

/// [text] (a story text) with each `$from` written as `$to`: where the
/// longest variable name ([names], longest first) after a `$` is [from],
/// as the Player reads it. `$$` (a written `$`) is left alone.
String _renameInTemplate(
  String text,
  String from,
  String to,
  List<String> names,
) {
  if (!text.contains('\$$from')) return text;
  final out = StringBuffer();
  var i = 0;
  while (i < text.length) {
    if (text[i] == r'$' && i + 1 < text.length && text[i + 1] == r'$') {
      out.write(r'$$');
      i += 2;
      continue;
    }
    if (text[i] == r'$') {
      final name = names.where((n) => text.startsWith(n, i + 1)).firstOrNull;
      if (name == from) {
        out.write('\$$to');
        i += 1 + from.length;
        continue;
      }
    }
    out.write(text[i]);
    i++;
  }
  return out.toString();
}
