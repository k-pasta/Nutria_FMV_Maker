// The pieces logic nodes and conditions are built of: a row as high as a
// button, the variable field, a value field, and a stepper of signs.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/core/document/variable.dart';
import 'package:nutria_fmv_maker/core/graph/logic_check.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_selectors.dart';
import 'package:nutria_fmv_maker/features/shell/providers/overlay_provider.dart';
import 'package:nutria_fmv_maker/l10n/generated/app_localizations.dart';
import 'package:nutria_fmv_maker/ui/text/expression_text.dart';
import 'package:nutria_fmv_maker/ui/theme/app_theme.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_button.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_context_menu.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_text.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_text_field.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_tooltip.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';

/// How much larger than text a one-character sign is drawn.
const kLogicSymbolScale = 1.6;

/// Explains [problem] in a sentence.
String logicProblemText(LogicProblem problem, AppLocalizations t) =>
    switch (problem.type) {
      LogicProblemType.noVariable => t.logicProblemNoVariable,
      LogicProblemType.unknownVariable => t.logicProblemUnknownVariable,
      LogicProblemType.wrongOperation => t.logicProblemWrongOperation,
      LogicProblemType.noConditions => t.logicProblemNoConditions,
      LogicProblemType.oneValue => t.logicOneValue,
      LogicProblemType.invalidExpression => switch (problem.error?.problem) {
        FmvExpressionProblem.unknownVariable => t.logicProblemUnknownName(
          problem.error?.detail ?? '',
        ),
        FmvExpressionProblem.empty => t.logicProblemEmpty,
        FmvExpressionProblem.unknownNode => t.logicProblemUnknownNode(
          problem.error?.detail ?? '',
        ),
        FmvExpressionProblem.unknownFunction => t.logicProblemUnknownFunction(
          problem.error?.detail ?? '',
        ),
        FmvExpressionProblem.wrongArgumentCount => t.logicProblemArguments(
          problem.error?.detail ?? '',
        ),
        _ => t.logicProblemExpression,
      },
    };

/// One row of a logic node or condition, as high as a button.
class LogicRow extends StatelessWidget {
  const LogicRow({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      SizedBox(height: context.appTheme.dButtonHeight, child: child);
}

/// A value type in words ("Number", "Text", …), as the Variables section
/// names it.
String valueTypeName(FmvValueType type, AppLocalizations t) => switch (type) {
  FmvValueType.boolean => t.variableTypeBool,
  FmvValueType.number => t.variableTypeNumber,
  FmvValueType.text => t.variableTypeText,
  FmvValueType.list => t.variableTypeList,
};

/// Completes variables' names after a `$` in story texts (answers,
/// questions, screen texts), each with its type.
Completer dollarCompleter(List<Variable> variables, AppLocalizations t) {
  final types = {for (final v in variables) v.name: valueTypeOf(v)};
  return (text, cursor) => dollarCompletionsAt(
    text,
    cursor,
    types: types,
    typeName: (type) => valueTypeName(type, t),
  );
}

/// A field holding one variable's name, typed like an expression: it
/// completes only variables (with their types), and [onPicked] gets the one
/// whose name is typed in full. Anything else is shown as a mistake and
/// never kept: leaving the field puts [picked]'s name back. Without
/// [picked], it shows [missing] (a deleted variable, in red) or a hint.
class VariableField extends ConsumerStatefulWidget {
  const VariableField({
    super.key,
    required this.picked,
    required this.onPicked,
    this.missing,
  });

  final Variable? picked;

  /// What was picked but is gone (a deleted variable's name, or "Deleted
  /// Variable"); `null` when nothing was picked.
  final String? missing;
  final ValueChanged<Variable> onPicked;

  @override
  ConsumerState<VariableField> createState() => _VariableFieldState();
}

class _VariableFieldState extends ConsumerState<VariableField> {
  /// What is typed while it isn't a variable's name (`null`: it is, or the
  /// field isn't being edited).
  String? _typed;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final variables = ref.watch(variablesProvider);
    final types = {for (final v in variables) v.name: valueTypeOf(v)};
    final typed = _typed;
    final missing = widget.picked == null && widget.missing != null;
    return NutriaTooltip(
      stable: true,
      message: typed != null
          ? t.logicOnlyVariable
          : missing
          ? t.logicProblemUnknownVariable
          : null,
      child: NutriaTextField(
        text: widget.picked?.name ?? widget.missing ?? '',
        hint: t.logicPickVariable,
        isError: typed != null || missing,
        expressionTypes: types,
        selectAllOnFocus: true,
        doneOnComplete: true,
        completer: (text, cursor) => variableNameCompletionsAt(
          text,
          cursor,
          types: types,
          typeName: (type) => valueTypeName(type, t),
        ),
        onFocusChanged: (focused) {
          if (!focused && _typed != null) setState(() => _typed = null);
        },
        onChanged: (text) {
          final name = text.trim().replaceFirst(r'$', '');
          final variable = variables.where((v) => v.name == name).firstOrNull;
          setState(() => _typed = variable == null ? text : null);
          if (variable != null && variable.id != widget.picked?.id) {
            widget.onPicked(variable);
          }
        },
      ),
    );
  }
}

/// A value: an expression, colored, with completion, growing to as many
/// lines as it needs with [wrap]. A [textValue] (a text or list variable's)
/// that isn't a text expression is shown as the plain text the Player
/// takes it for.
class LogicValueField extends ConsumerStatefulWidget {
  const LogicValueField({
    super.key,
    required this.text,
    required this.isError,
    required this.hint,
    required this.onChanged,
    this.textValue = false,
    this.bareWordText = false,
    this.wrap = false,
    this.tooltip,
    this.focusNode,
    this.onFocusChanged,
  });

  final String text;
  final bool isError;
  final String hint;
  final void Function(String text, {Object? mergeKey}) onChanged;
  final bool textValue;

  /// One word that isn't a variable is a text (see `isBareWordText`).
  final bool bareWordText;
  final bool wrap;
  final String? tooltip;

  /// The field's focus, to give it focus from outside (its owner disposes
  /// it).
  final FocusNode? focusNode;
  final ValueChanged<bool>? onFocusChanged;

  @override
  ConsumerState<LogicValueField> createState() => _LogicValueFieldState();
}

class _LogicValueFieldState extends ConsumerState<LogicValueField> {
  Object _session = Object();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final doc = ref.watch(projectDocumentProvider);
    final types = variableTypes(doc);
    final plain =
        widget.textValue &&
        widget.text.trim().isNotEmpty &&
        !fmvTextExpression(widget.text, types);
    return NutriaTooltip(
      stable: true,
      message: widget.tooltip ?? (plain ? t.logicPlainTextTip : null),
      child: NutriaTextField(
        text: widget.text,
        hint: widget.hint,
        isError: widget.isError,
        maxLines: widget.wrap ? null : 1,
        expressionTypes: types,
        expressionNodes: visitableNodes(doc).keys.toSet(),
        textValue: widget.textValue,
        bareWordText: widget.bareWordText,
        typeName: (type) => valueTypeName(type, t),
        focusNode: widget.focusNode,
        onFocusChanged: (focused) {
          if (focused) _session = Object();
          widget.onFocusChanged?.call(focused);
        },
        onChanged: (text) => widget.onChanged(text, mergeKey: _session),
      ),
    );
  }
}

/// A stepper over [values] showing [label], with those and [more] on
/// right-click. With [symbol], it shows the value's sign large, before its
/// [name] (if any), instead of [label].
class LogicStepper<T> extends ConsumerWidget {
  const LogicStepper({
    super.key,
    required this.values,
    required this.current,
    required this.label,
    required this.onChanged,
    this.more = const [],
    this.symbol,
    this.name,
  });

  final List<T> values;

  /// Offered only on right-click (rarely needed).
  final List<T> more;
  final T current;
  final String Function(T) label;
  final ValueChanged<T> onChanged;
  final String? Function(T)? symbol;
  final String? Function(T)? name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The current value is stepped from even when it's one of [more].
    final stepped = values.contains(current) ? values : [...values, current];
    T step(int direction) {
      final i = stepped.indexOf(current);
      final next = (i + direction) % stepped.length;
      return stepped[next < 0 ? next + stepped.length : next];
    }

    return NutriaContextMenuArea(
      onOpenChanged: ref.read(overlayProvider.notifier).setContextMenuOpen,
      itemsAt: (_) => [
        for (final value in [
          ...values,
          ...more.where((m) => !values.contains(m)),
        ])
          NutriaContextMenuItem(
            icon: value == current ? Icons.check : Icons.circle_outlined,
            label: label(value),
            onSelected: () => onChanged(value),
          ),
      ],
      child: NutriaButton.leftRight(
        onTapLeft: () => onChanged(step(-1)),
        onTapRight: () => onChanged(step(1)),
        child: switch (symbol?.call(current)) {
          final sign? => SignLabel(sign: sign, name: name?.call(current)),
          null => NutriaText(text: label(current)),
        },
      ),
    );
  }
}

/// An operation or comparison sign, with an optional name after it: a
/// one-character sign (`=`, `+`, `≥`) large, a word (`contains`) as text.
class SignLabel extends StatelessWidget {
  const SignLabel({super.key, required this.sign, this.name});

  final String sign;
  final String? name;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final name = this.name;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        NutriaText(
          text: sign,
          state: NutriaTextState.accented,
          textStyle: NutriaTextStyle.bold,
          sizeMultiplier: sign.characters.length == 1 ? kLogicSymbolScale : 1,
        ),
        if (name != null) ...[
          SizedBox(width: theme.dPanelPadding),
          Flexible(child: NutriaText(text: name)),
        ],
      ],
    );
  }
}
