// One way to edit every condition (a compare node's, an answer's): rows of
// variable · sign · value, all or any of them, or the expression as text.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/core/document/project_document.dart';
import 'package:nutria_fmv_maker/core/document/variable.dart';
import 'package:nutria_fmv_maker/core/graph/condition_rows.dart';
import 'package:nutria_fmv_maker/core/graph/logic_check.dart';
import 'package:nutria_fmv_maker/features/nodes/widgets/logic_fields.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_selectors.dart';
import 'package:nutria_fmv_maker/l10n/generated/app_localizations.dart';
import 'package:nutria_fmv_maker/ui/theme/app_theme.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_button.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_text.dart';

/// Called with the new expression; typing passes one [mergeKey] per
/// session, so it is one undo step.
typedef ConditionChanged = void Function(String expression, {Object? mergeKey});

/// The lines of [rows], each with whether a wider gap (a new row) comes
/// before it: three per row (variable, sign, value with its ×), then "+"
/// and All/Any. `NodeLayout.compareTestRows` counts them the same way.
List<(Widget, bool)> conditionLines({
  required BuildContext context,
  required ProjectDocument doc,
  required ConditionRows rows,
  required ConditionChanged onChanged,
}) {
  final theme = context.appTheme;
  final t = AppLocalizations.of(context);
  void write(List<ConditionRow> next, {bool? any, Object? mergeKey}) =>
      onChanged(
        conditionExpressionOf(next, any: any ?? rows.any),
        mergeKey: mergeKey,
      );
  void replace(int i, ConditionRow row, {Object? mergeKey}) => write([
    for (final (j, r) in rows.rows.indexed) j == i ? row : r,
  ], mergeKey: mergeKey);

  final lines = <(Widget, bool)>[];
  for (final (i, row) in rows.rows.indexed) {
    final variable = doc.variables
        .where((v) => v.name == row.variable)
        .firstOrNull;
    final problem = row.variable.isEmpty || row.value.trim().isEmpty
        ? null
        : expressionProblem(doc, row.text);
    final kind = conditionValueKind(row, variable);
    lines.add((
      LogicRow(
        child: VariablePicker(
          picked: variable,
          missing: row.variable.isEmpty ? null : row.variable,
          onPicked: (v) => replace(i, conditionRowWith(row, v)),
        ),
      ),
      i > 0,
    ));
    lines.add((
      LogicRow(
        child: LogicStepper<ConditionSign>(
          values: signsFor(
            isBool: variable is BoolVariable,
            isText: variable is TextVariable,
            isList: variable is ListVariable,
          ),
          current: row.sign,
          label: (s) => s.symbol,
          symbol: (s) => s.symbol,
          onChanged: (s) => replace(i, row.copyWith(sign: s)),
        ),
      ),
      false,
    ));
    lines.add((
      LogicRow(
        child: Row(
          children: [
            Expanded(
              child: LogicValueField(
                // A new field when its kind changes, so its text matches.
                key: ValueKey(('value', i, kind)),
                text: kind == LogicValueKind.text
                    ? conditionTextOf(row.value) ?? ''
                    : row.value,
                kind: kind,
                isError: problem?.type == LogicProblemType.invalidExpression,
                hint: t.logicValueHint,
                tooltip: problem == null ? null : logicProblemText(problem, t),
                onChanged: (text, {mergeKey}) => replace(
                  i,
                  row.copyWith(
                    value: kind == LogicValueKind.text
                        ? quoteConditionText(text)
                        : text,
                  ),
                  mergeKey: mergeKey,
                ),
              ),
            ),
            if (rows.rows.length > 1) ...[
              SizedBox(width: theme.dPanelPadding),
              NutriaButton.icon(
                icon: Icons.close,
                tooltip: t.logicRemoveCondition,
                onTap: () => write([
                  for (final (j, r) in rows.rows.indexed)
                    if (j != i) r,
                ]),
              ),
            ],
          ],
        ),
      ),
      false,
    ));
  }
  lines.add((
    LogicRow(
      child: Row(
        children: [
          NutriaButton.icon(
            icon: Icons.add,
            tooltip: t.logicAddCondition,
            onTap: () => write([...rows.rows, const ConditionRow()]),
          ),
          SizedBox(width: theme.dPanelPadding),
          if (rows.rows.length > 1)
            Expanded(
              child: NutriaButton(
                onTap: () => write(rows.rows, any: !rows.any),
                child: NutriaText(
                  text: rows.any ? t.logicMatchAny : t.logicMatchAll,
                ),
              ),
            ),
        ],
      ),
    ),
    true,
  ));
  return lines;
}

/// How a row's value is edited: true/false as a button, a text (or list
/// item) as plain text written in quotes, anything else as an expression.
LogicValueKind conditionValueKind(ConditionRow row, Variable? variable) {
  final value = row.value.trim();
  return switch (variable) {
    BoolVariable() when const {'', 'true', 'false'}.contains(value) =>
      LogicValueKind.boolean,
    TextVariable() || ListVariable()
        when value.isEmpty || conditionTextOf(value) != null =>
      LogicValueKind.text,
    _ => LogicValueKind.expression,
  };
}

/// [lines] one under the other, with the panel's gap between them and a
/// double one before a new row.
Widget conditionColumn(BuildContext context, List<(Widget, bool)> lines) {
  final gap = SizedBox(height: context.appTheme.dPanelPadding);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, (line, wide)) in lines.indexed) ...[
        if (i > 0) gap,
        if (wide) gap,
        line,
      ],
    ],
  );
}

/// A condition on its own (an answer's): its rows, or its text, with a
/// button to switch while the text can be shown as rows.
class ConditionEditor extends ConsumerStatefulWidget {
  const ConditionEditor({
    super.key,
    required this.expression,
    required this.onChanged,
  });

  final String expression;
  final ConditionChanged onChanged;

  @override
  ConsumerState<ConditionEditor> createState() => _ConditionEditorState();
}

class _ConditionEditorState extends ConsumerState<ConditionEditor> {
  /// Edited as text by choice (otherwise only while rows can't show it).
  bool _asText = false;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final doc = ref.watch(projectDocumentProvider);
    final rows = conditionRowsOf(widget.expression);
    final asText = _asText || rows == null;
    final problem = expressionProblem(doc, widget.expression);
    return conditionColumn(context, [
      if (asText)
        (
          LogicRow(
            child: LogicValueField(
              text: widget.expression,
              kind: LogicValueKind.expression,
              isError:
                  problem != null && widget.expression.trim().isNotEmpty,
              hint: t.logicExpressionHint,
              tooltip: problem == null ? null : logicProblemText(problem, t),
              onChanged: widget.onChanged,
            ),
          ),
          false,
        )
      else
        ...conditionLines(
          context: context,
          doc: doc,
          rows: rows,
          onChanged: widget.onChanged,
        ),
      (
        LogicRow(
          child: NutriaButton(
            onTap: () {
              if (rows != null) setState(() => _asText = !asText);
            },
            child: NutriaText(
              text: asText ? t.logicEditAsRows : t.logicEditAsText,
              state: asText && rows == null
                  ? NutriaTextState.inactive
                  : NutriaTextState.normal,
            ),
          ),
        ),
        true,
      ),
    ]);
  }
}
