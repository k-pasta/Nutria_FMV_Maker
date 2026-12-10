// The pieces logic nodes and conditions are built of: a row as high as a
// button, the variable picker, a value field, and a stepper of signs.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/core/document/variable.dart';
import 'package:nutria_fmv_maker/core/graph/logic_check.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_selectors.dart';
import 'package:nutria_fmv_maker/features/shell/providers/overlay_provider.dart';
import 'package:nutria_fmv_maker/l10n/generated/app_localizations.dart';
import 'package:nutria_fmv_maker/ui/theme/app_theme.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_button.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_context_menu.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_search_menu.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_text.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_text_field.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_tooltip.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';

/// How much larger than text an operation or comparison sign is drawn.
const kLogicSymbolScale = 1.6;

/// Explains [problem] in a sentence.
String logicProblemText(LogicProblem problem, AppLocalizations t) =>
    switch (problem.type) {
      LogicProblemType.noVariable => t.logicProblemNoVariable,
      LogicProblemType.unknownVariable => t.logicProblemUnknownVariable,
      LogicProblemType.wrongOperation => t.logicProblemWrongOperation,
      LogicProblemType.noConditions => t.logicProblemNoConditions,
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

/// A button that opens a searchable list of the project's variables. It
/// shows [picked]'s name; without one, [missing] (a name no variable has,
/// in red) or "Pick a Variable…".
class VariablePicker extends ConsumerWidget {
  const VariablePicker({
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
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final variables = ref.watch(variablesProvider);
    final picked = this.picked;
    return NutriaSearchMenu(
      label: picked?.name ?? missing ?? t.logicPickVariable,
      isPlaceholder: picked == null && missing == null,
      isError: picked == null && missing != null,
      options: [for (final v in variables) v.name],
      searchHint: t.logicSearchVariables,
      emptyText: t.logicNoVariables,
      onSelected: (i) => onPicked(variables[i]),
      onOpenChanged: ref.read(overlayProvider.notifier).setContextMenuOpen,
    );
  }
}

/// What a [LogicValueField] edits.
enum LogicValueKind {
  /// An expression, colored, with completion.
  expression,

  /// Plain text (`$name` shows a variable).
  text,

  /// True or false, as a button.
  boolean,
}

/// A value: an expression field, a text field or a true/false button.
class LogicValueField extends ConsumerStatefulWidget {
  const LogicValueField({
    super.key,
    required this.text,
    required this.kind,
    required this.isError,
    required this.hint,
    required this.onChanged,
    this.tooltip,
  });

  final String text;
  final LogicValueKind kind;
  final bool isError;
  final String hint;
  final void Function(String text, {Object? mergeKey}) onChanged;
  final String? tooltip;

  @override
  ConsumerState<LogicValueField> createState() => _LogicValueFieldState();
}

class _LogicValueFieldState extends ConsumerState<LogicValueField> {
  Object _session = Object();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    if (widget.kind == LogicValueKind.boolean) {
      final on = widget.text.trim().toLowerCase() != 'false';
      return NutriaButton(
        onTap: () => widget.onChanged(on ? 'false' : 'true'),
        child: NutriaText(text: on ? t.variableTrue : t.variableFalse),
      );
    }
    final isExpression = widget.kind == LogicValueKind.expression;
    final doc = isExpression ? ref.watch(projectDocumentProvider) : null;
    return NutriaTooltip(
      stable: true,
      message: widget.tooltip,
      child: NutriaTextField(
        text: widget.text,
        hint: widget.hint,
        isError: widget.isError,
        expressionTypes: doc == null ? null : variableTypes(doc),
        expressionNodes: doc == null ? null : visitableNodes(doc).keys.toSet(),
        onFocusChanged: (focused) {
          if (focused) _session = Object();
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

/// A large operation or comparison sign, with an optional name after it.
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
          sizeMultiplier: kLogicSymbolScale,
        ),
        if (name != null) ...[
          SizedBox(width: theme.dPanelPadding),
          Flexible(child: NutriaText(text: name)),
        ],
      ],
    );
  }
}
