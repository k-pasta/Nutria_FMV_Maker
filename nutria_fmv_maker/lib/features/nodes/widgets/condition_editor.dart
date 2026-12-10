// A Simple compare node's rows: variable · sign · one value each, then "+"
// and All/Any.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/core/document/node.dart';
import 'package:nutria_fmv_maker/core/document/project_document.dart';
import 'package:nutria_fmv_maker/core/document/variable.dart';
import 'package:nutria_fmv_maker/core/graph/condition_rows.dart';
import 'package:nutria_fmv_maker/core/graph/logic_check.dart';
import 'package:nutria_fmv_maker/features/nodes/widgets/logic_fields.dart';
import 'package:nutria_fmv_maker/features/project/providers/graph_editor.dart';
import 'package:nutria_fmv_maker/l10n/generated/app_localizations.dart';
import 'package:nutria_fmv_maker/ui/theme/app_theme.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_button.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_text.dart';

/// The lines of compare node [node]'s rows, each with whether a wider gap
/// (a new row) comes before it: three per row (variable, sign, value with
/// its ×), then "+" and All/Any. `NodeLayout.compareTestHeight` counts
/// them the same way.
List<(Widget, bool)> compareRowLines({
  required BuildContext context,
  required WidgetRef ref,
  required ProjectDocument doc,
  required CompareNode node,
}) {
  final theme = context.appTheme;
  final t = AppLocalizations.of(context);
  final editor = ref.read(graphEditorProvider);
  final rows = node.rows;
  void write(List<CompareRow> next, {Object? mergeKey}) =>
      editor.setCompareRows(node.id, next, mergeKey: mergeKey);
  void replace(int i, CompareRow row, {Object? mergeKey}) => write([
    for (final (j, r) in rows.indexed) j == i ? row : r,
  ], mergeKey: mergeKey);

  final lines = <(Widget, bool)>[];
  for (final (i, row) in rows.indexed) {
    final variable = doc.variables
        .where((v) => v.id == row.variableId)
        .firstOrNull;
    final problem = compareRowIsEmpty(row) || row.value.trim().isEmpty
        ? null
        : compareRowProblem(doc, row);
    final valueProblem =
        problem?.type == LogicProblemType.invalidExpression ||
        problem?.type == LogicProblemType.oneValue;
    lines.add((
      LogicRow(
        child: VariableField(
          picked: variable,
          missing: row.variableId == null ? null : t.logicMissingVariable,
          onPicked: (v) => replace(i, compareRowWith(row, v)),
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
                text: row.value,
                bareWordText:
                    variable is TextVariable || variable is ListVariable,
                isError: valueProblem,
                hint: t.logicValueHint,
                tooltip: valueProblem ? logicProblemText(problem!, t) : null,
                onChanged: (text, {mergeKey}) =>
                    replace(i, row.copyWith(value: text), mergeKey: mergeKey),
              ),
            ),
            if (rows.length > 1) ...[
              SizedBox(width: theme.dPanelPadding),
              NutriaButton.icon(
                icon: Icons.close,
                tooltip: t.logicRemoveCondition,
                onTap: () => write([
                  for (final (j, r) in rows.indexed)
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
            onTap: () => write([...rows, const CompareRow()]),
          ),
          SizedBox(width: theme.dPanelPadding),
          if (rows.length > 1)
            Expanded(
              child: NutriaButton(
                onTap: () => editor.setCompareMatchAny(node.id, !node.matchAny),
                child: NutriaText(
                  text: node.matchAny ? t.logicMatchAny : t.logicMatchAll,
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
