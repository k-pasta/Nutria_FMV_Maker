// The bodies of logic nodes: Math (changes a variable) and Compare.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/core/document/node.dart';
import 'package:nutria_fmv_maker/core/document/variable.dart';
import 'package:nutria_fmv_maker/core/graph/condition_rows.dart';
import 'package:nutria_fmv_maker/core/graph/logic_check.dart';
import 'package:nutria_fmv_maker/features/nodes/widgets/condition_editor.dart';
import 'package:nutria_fmv_maker/features/nodes/widgets/logic_fields.dart';
import 'package:nutria_fmv_maker/features/nodes/widgets/video_node_views.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_selectors.dart';
import 'package:nutria_fmv_maker/features/project/providers/graph_editor.dart';
import 'package:nutria_fmv_maker/features/project_settings/widgets/setting_rows.dart';
import 'package:nutria_fmv_maker/l10n/generated/app_localizations.dart';
import 'package:nutria_fmv_maker/ui/theme/app_theme.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_text.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_tooltip.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';

export 'package:nutria_fmv_maker/features/nodes/widgets/logic_fields.dart'
    show kLogicSymbolScale, logicProblemText;

/// The title a logic node shows in its strip when it has no name of its
/// own, after what it does ("Increment" for adding 1, "Toggle", …).
String logicNodeTitle(Node node, AppLocalizations t) => switch (node) {
  ChangeVariableNode(:final operation, :final value) => switch (operation) {
    FmvChangeOperation.set => t.logicTitleSet,
    FmvChangeOperation.add when value.trim() == '1' => t.logicTitleIncrement,
    FmvChangeOperation.subtract when value.trim() == '1' =>
      t.logicTitleDecrement,
    FmvChangeOperation.toggle => t.logicTitleToggle,
    FmvChangeOperation.absolute => t.logicTitleAbsolute,
    _ => t.logicTitleChange,
  },
  CompareNode() => t.logicTitleCompare,
  _ => '',
};

/// The caution sign at the right of a logic node's strip while the node has
/// a problem; its tooltip says what it is (like the faulty field's).
class LogicIssueMark extends ConsumerWidget {
  const LogicIssueMark({super.key, required this.node});

  final Node node;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final t = AppLocalizations.of(context);
    final doc = ref.watch(projectDocumentProvider);
    final problem = logicProblem(doc, node);
    if (problem == null) return const SizedBox.shrink();
    return NutriaTooltip(
      message: logicProblemText(problem, t),
      child: Icon(
        Icons.warning_amber_rounded,
        size: theme.dTextHeight * 1.2,
        color: theme.swatchTextStyle.color,
      ),
    );
  }
}

/// The symbol of an operation, shown large on its stepper; `null` for the
/// ones that only have a name.
String? operationSymbol(FmvChangeOperation op) => switch (op) {
  FmvChangeOperation.set => '=',
  FmvChangeOperation.add => '+',
  FmvChangeOperation.subtract => '−',
  FmvChangeOperation.multiply => '×',
  FmvChangeOperation.divide => '÷',
  FmvChangeOperation.power => '^',
  FmvChangeOperation.absolute => '|x|',
  FmvChangeOperation.addItem => '+',
  FmvChangeOperation.removeItem => '−',
  FmvChangeOperation.clear ||
  FmvChangeOperation.toggle ||
  FmvChangeOperation.and ||
  FmvChangeOperation.or ||
  FmvChangeOperation.xor => null,
};

/// The name of an operation.
String operationName(FmvChangeOperation op, AppLocalizations t) => switch (op) {
  FmvChangeOperation.set => t.logicOpSet,
  FmvChangeOperation.add => t.logicOpAdd,
  FmvChangeOperation.subtract => t.logicOpSubtract,
  FmvChangeOperation.multiply => t.logicOpMultiply,
  FmvChangeOperation.divide => t.logicOpDivide,
  FmvChangeOperation.power => t.logicOpPower,
  FmvChangeOperation.absolute => t.logicOpAbsolute,
  FmvChangeOperation.toggle => t.logicOpToggle,
  FmvChangeOperation.and => t.logicOpAnd,
  FmvChangeOperation.or => t.logicOpOr,
  FmvChangeOperation.xor => t.logicOpXor,
  FmvChangeOperation.addItem => t.logicOpAddItem,
  FmvChangeOperation.removeItem => t.logicOpRemoveItem,
  FmvChangeOperation.clear => t.logicOpClear,
};

/// An operation as one line of text (symbol and name), for menus.
String operationLabel(FmvChangeOperation op, AppLocalizations t) =>
    [?operationSymbol(op), operationName(op, t)].join(' ');

/// The operations a variable's stepper goes through (`null`: none picked
/// yet, as for a number), and the rarely needed ones it offers only on
/// right-click.
({List<FmvChangeOperation> main, List<FmvChangeOperation> more}) operationsFor(
  Variable? variable,
) => switch (variable) {
  BoolVariable() => (
    main: const [FmvChangeOperation.set, FmvChangeOperation.toggle],
    more: const [
      FmvChangeOperation.and,
      FmvChangeOperation.or,
      FmvChangeOperation.xor,
    ],
  ),
  TextVariable() => (main: const [FmvChangeOperation.set], more: const []),
  ListVariable() => (
    main: const [
      FmvChangeOperation.addItem,
      FmvChangeOperation.removeItem,
      FmvChangeOperation.clear,
    ],
    more: const [],
  ),
  NumberVariable() || null => (
    main: const [
      FmvChangeOperation.set,
      FmvChangeOperation.add,
      FmvChangeOperation.subtract,
      FmvChangeOperation.multiply,
      FmvChangeOperation.divide,
    ],
    more: const [FmvChangeOperation.power, FmvChangeOperation.absolute],
  ),
};

/// Math: the variable, the operation and (if it takes one) the value.
class ChangeVariableNodeBody extends ConsumerWidget {
  const ChangeVariableNodeBody({super.key, required this.node});

  final ChangeVariableNode node;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final t = AppLocalizations.of(context);
    final editor = ref.read(graphEditorProvider);
    final doc = ref.watch(projectDocumentProvider);
    final variable = doc.variables
        .where((v) => v.id == node.variableId)
        .firstOrNull;
    final isBool = variable is BoolVariable;
    final isText = variable is TextVariable || variable is ListVariable;
    final problem = logicProblem(doc, node);
    final ops = operationsFor(variable);
    final gap = SizedBox(height: theme.dPanelPadding);
    return Padding(
      padding: EdgeInsets.all(theme.dPanelPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LogicRow(
            child: VariablePicker(
              picked: variable,
              missing: node.variableId == null ? null : t.logicMissingVariable,
              onPicked: (v) => editor.setChangeVariable(node.id, v.id),
            ),
          ),
          gap,
          LogicRow(
            child: LogicStepper<FmvChangeOperation>(
              values: ops.main,
              more: ops.more,
              current: node.operation,
              label: (op) => operationLabel(op, t),
              symbol: operationSymbol,
              name: (op) => operationName(op, t),
              onChanged: (op) => editor.setChangeOperation(node.id, op),
            ),
          ),
          if (node.operation.takesValue) ...[
            gap,
            LogicRow(
              child: LogicValueField(
                key: ValueKey(isText),
                text: node.value,
                kind: isText
                    ? LogicValueKind.text
                    : isBool &&
                          const {
                            '',
                            'true',
                            'false',
                          }.contains(node.value.trim().toLowerCase()) &&
                          node.operation == FmvChangeOperation.set
                    ? LogicValueKind.boolean
                    : LogicValueKind.expression,
                isError: problem?.type == LogicProblemType.invalidExpression,
                hint: isText
                    ? t.logicTextHint
                    : node.operation == FmvChangeOperation.set
                    ? t.logicNewValueHint
                    : t.logicByValueHint,
                tooltip: problem == null ? null : logicProblemText(problem, t),
                onChanged: (text, {mergeKey}) =>
                    editor.setChangeValue(node.id, text, mergeKey: mergeKey),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Compare: the condition's rows (or its text), then the True and False
/// outputs.
class CompareNodeBody extends ConsumerWidget {
  const CompareNodeBody({super.key, required this.node});

  final CompareNode node;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final t = AppLocalizations.of(context);
    final editor = ref.read(graphEditorProvider);
    final doc = ref.watch(projectDocumentProvider);
    final problem = logicProblem(doc, node);
    void onChanged(String text, {Object? mergeKey}) =>
        editor.setCompareExpression(node.id, text, mergeKey: mergeKey);
    final rows = compareRows(node);
    final lines = <(Widget, bool)>[
      if (rows != null)
        ...conditionLines(
          context: context,
          doc: doc,
          rows: rows,
          onChanged: onChanged,
        )
      else
        (
          LogicRow(
            child: LogicValueField(
              text: node.expression,
              kind: LogicValueKind.expression,
              isError: problem != null,
              hint: t.logicExpressionHint,
              tooltip: problem == null ? null : logicProblemText(problem, t),
              onChanged: onChanged,
            ),
          ),
          false,
        ),
      for (final label in [t.logicTrue, t.logicFalse])
        (
          LogicRow(
            child: Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: EdgeInsets.only(right: theme.dTextfieldPadding),
                child: NutriaText(text: label),
              ),
            ),
          ),
          false,
        ),
    ];
    // NodeLayout.compareExtraGaps counts the wider gaps, so the True and
    // False knots stay level with their rows.
    return Padding(
      padding: EdgeInsets.all(theme.dPanelPadding),
      child: conditionColumn(context, lines),
    );
  }
}

/// The settings under an expanded logic node: (for Compare) editing the
/// condition as text, and the color.
class LogicNodeExpansion extends ConsumerWidget {
  const LogicNodeExpansion({super.key, required this.node});

  final Node node;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final t = AppLocalizations.of(context);
    final editor = ref.read(graphEditorProvider);
    final node = this.node;
    final children = <Widget>[
      if (node is CompareNode)
        SwitchRow(
          label: t.logicEditAsText,
          value: compareRows(node) == null,
          onChanged: (on) => editor.setCompareAsText(node.id, on),
        ),
      SwatchPicker(
        selected: node.swatch,
        onSelected: (swatch) => editor.setSwatch(node.id, swatch),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, child) in children.indexed) ...[
          if (i > 0) SizedBox(height: theme.dPanelPadding),
          child,
        ],
      ],
    );
  }
}
