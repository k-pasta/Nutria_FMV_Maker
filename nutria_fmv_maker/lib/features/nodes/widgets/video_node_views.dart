// The bodies of the simple and branched video nodes, and their settings.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/core/document/node.dart';
import 'package:nutria_fmv_maker/core/document/video_setting_steps.dart';
import 'package:nutria_fmv_maker/core/graph/logic_check.dart';
import 'package:nutria_fmv_maker/features/nodes/node_layout.dart';
import 'package:nutria_fmv_maker/features/nodes/providers/condition_panel_provider.dart';
import 'package:nutria_fmv_maker/features/nodes/widgets/logic_fields.dart';
import 'package:nutria_fmv_maker/features/nodes/widgets/video_node_parts.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_selectors.dart';
import 'package:nutria_fmv_maker/features/project/providers/graph_editor.dart';
import 'package:nutria_fmv_maker/features/project_settings/widgets/video_setting_rows.dart';
import 'package:nutria_fmv_maker/l10n/generated/app_localizations.dart';
import 'package:nutria_fmv_maker/ui/theme/app_theme.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_button.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_context_menu.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_text.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_text_field.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_tooltip.dart';

/// Thumbnail, file name, and a row with "convert" and the expand button.
/// Its output knot is level with its input, at the bottom of the thumbnail.
class SimpleVideoNodeBody extends ConsumerWidget {
  const SimpleVideoNodeBody({super.key, required this.node});

  final SimpleVideoNode node;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NodeThumbnail(node: node),
        NodeFileName(node: node),
        Padding(
          padding: EdgeInsets.all(theme.dPanelPadding),
          child: NodeRow(
            children: [
              Expanded(
                child: NutriaButton(
                  onTap: () =>
                      ref.read(graphEditorProvider).convertNode(node.id),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: theme.dTextfieldPadding,
                    ),
                    child: NutriaText(
                      text: AppLocalizations.of(context).nodeConvertToBranching,
                    ),
                  ),
                ),
              ),
              SizedBox(width: theme.dPanelPadding),
              NodeExpandButton(node: node),
            ],
          ),
        ),
      ],
    );
  }
}

/// Thumbnail, file name and one text field per choice. Each choice has an
/// output knot; the last row is empty, for typing a new choice.
class BranchedVideoNodeBody extends ConsumerWidget {
  const BranchedVideoNodeBody({super.key, required this.node});

  final BranchedVideoNode node;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    // A setting, like Show Timer: the node's own, or its defaults'.
    final showQuestion = ref.watch(
      effectiveSettingsProvider(node.id).select((s) => s.showQuestion),
    );
    final rows = NodeLayout.choiceRowCount(node);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NodeThumbnail(node: node),
        NodeFileName(node: node),
        Padding(
          padding: EdgeInsets.all(theme.dPanelPadding),
          child: FocusTraversalGroup(
            child: Column(
              children: [
                // The question has no output; NodeLayout gives it the
                // first row, so the choice knots line up below it.
                if (showQuestion) ...[
                  NodeRow(
                    children: [
                      Expanded(
                        child: _QuestionField(
                          key: const ValueKey('question'),
                          nodeId: node.id,
                          text: node.question,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: theme.dPanelPadding),
                ],
                for (var i = 0; i < rows; i++) ...[
                  if (i > 0) SizedBox(height: theme.dPanelPadding),
                  // A condition sits above its answer; NodeLayout.answerTop
                  // counts it, so the answer's knot stays level with it.
                  if (i < node.choices.length &&
                      node.choices[i].condition != null) ...[
                    _ConditionField(
                      key: ValueKey(('condition', node.choices[i].id)),
                      node: node,
                      choice: node.choices[i],
                    ),
                    SizedBox(height: NodeMetrics.of(context).conditionGap),
                  ],
                  NodeRow(
                    children: [
                      Expanded(
                        child: _ChoiceField(
                          key: ValueKey(i),
                          nodeId: node.id,
                          index: i,
                          choice: i < node.choices.length
                              ? node.choices[i]
                              : null,
                        ),
                      ),
                      if (i == rows - 1) ...[
                        SizedBox(width: theme.dPanelPadding),
                        NodeExpandButton(node: node),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// One choice's text. All keystrokes while focused are one undo step.
/// Right-click makes the answer conditional (or not any more).
class _ChoiceField extends ConsumerStatefulWidget {
  const _ChoiceField({
    super.key,
    required this.nodeId,
    required this.index,
    required this.choice,
  });

  final String nodeId;
  final int index;

  /// `null` for the empty row a new answer is typed into.
  final Choice? choice;

  @override
  ConsumerState<_ChoiceField> createState() => _ChoiceFieldState();
}

class _ChoiceFieldState extends ConsumerState<_ChoiceField> {
  Object _editSession = Object();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final editor = ref.read(graphEditorProvider);
    final choice = widget.choice;
    return NutriaTextField(
      markdown: true,
      text: choice?.text ?? '',
      completer: dollarCompleter(ref.watch(variablesProvider), t),
      menu: [
        if (choice != null && choice.condition == null)
          NutriaContextMenuItem(
            icon: Icons.rule,
            label: t.nodeMakeConditional,
            onSelected: () =>
                editor.makeChoiceConditional(widget.nodeId, choice.id),
          ),
        if (choice != null && choice.condition != null)
          NutriaContextMenuItem(
            icon: Icons.remove_circle_outline,
            label: t.nodeRemoveCondition,
            onSelected: () =>
                editor.removeChoiceCondition(widget.nodeId, choice.id),
          ),
      ],
      hint:
          '${t.videoNodeChoice} '
          '${widget.index + 1}',
      onFocusChanged: (focused) {
        if (focused) _editSession = Object();
      },
      onChanged: (text) => ref
          .read(graphEditorProvider)
          .setChoiceText(
            widget.nodeId,
            widget.index,
            text,
            mergeKey: _editSession,
          ),
    );
  }
}

/// An answer's condition, above it: an expression wrapping onto as many
/// lines as it needs. It takes focus when the answer is made conditional,
/// and leaving it empty takes the condition away.
class _ConditionField extends ConsumerStatefulWidget {
  const _ConditionField({super.key, required this.node, required this.choice});

  final BranchedVideoNode node;
  final Choice choice;

  @override
  ConsumerState<_ConditionField> createState() => _ConditionFieldState();
}

class _ConditionFieldState extends ConsumerState<_ConditionField> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    // Also when asked before this field was built (a new condition).
    ref.listenManual(openConditionProvider, (_, open) {
      if (open != (widget.node.id, widget.choice.id)) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _focus.requestFocus();
        ref.read(openConditionProvider.notifier).close();
      });
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final metrics = NodeMetrics.of(context);
    final editor = ref.read(graphEditorProvider);
    final doc = ref.watch(projectDocumentProvider);
    final condition = widget.choice.condition ?? '';
    final problem = choiceConditionProblem(doc, widget.choice);
    final nodeId = widget.node.id;
    final choiceId = widget.choice.id;
    return SizedBox(
      height: metrics.expressionHeight(
        condition,
        metrics.contentWidth(widget.node.width),
      ),
      child: LogicValueField(
        text: condition,
        wrap: true,
        focusNode: _focus,
        isError: problem != null && condition.trim().isNotEmpty,
        hint: t.choiceConditionHint,
        tooltip: problem != null && condition.trim().isNotEmpty
            ? logicProblemText(problem, t)
            : t.choiceConditionTooltip,
        onFocusChanged: (focused) {
          if (focused) return;
          final now = switch (ref.read(nodeProvider(nodeId))) {
            BranchedVideoNode(:final choices) =>
              choices.where((c) => c.id == choiceId).firstOrNull,
            _ => null,
          };
          if (now?.condition?.trim().isEmpty ?? false) {
            editor.removeChoiceCondition(nodeId, choiceId);
          }
        },
        onChanged: (text, {mergeKey}) => editor.setChoiceCondition(
          nodeId,
          choiceId,
          text,
          mergeKey: mergeKey,
        ),
      ),
    );
  }
}

/// The question above a branched node's choices. All keystrokes while
/// focused are one undo step.
class _QuestionField extends ConsumerStatefulWidget {
  const _QuestionField({super.key, required this.nodeId, required this.text});

  final String nodeId;
  final String text;

  @override
  ConsumerState<_QuestionField> createState() => _QuestionFieldState();
}

class _QuestionFieldState extends ConsumerState<_QuestionField> {
  Object _editSession = Object();

  @override
  Widget build(BuildContext context) => NutriaTextField(
    markdown: true,
    text: widget.text,
    completer: dollarCompleter(
      ref.watch(variablesProvider),
      AppLocalizations.of(context),
    ),
    hint: AppLocalizations.of(context).nodeQuestionHint,
    onFocusChanged: (focused) {
      if (focused) _editSession = Object();
    },
    onChanged: (text) => ref
        .read(graphEditorProvider)
        .setQuestion(widget.nodeId, text, mergeKey: _editSession),
  );
}

/// The settings under an expanded video node: per-node overrides of the
/// project settings, conversion (branched nodes) and the node color.
class VideoNodeExpansion extends ConsumerWidget {
  const VideoNodeExpansion({super.key, required this.node});

  final Node node;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final node = this.node;
    final theme = context.appTheme;
    final t = AppLocalizations.of(context);
    final editor = ref.read(graphEditorProvider);
    final settings = ref.watch(effectiveSettingsProvider(node.id));
    final overridden = node.overridesOrNull?.activeTypes ?? const [];
    final types = node is BranchedVideoNode
        ? kBranchedNodeSettings
        : kSimpleNodeSettings;
    final children = <Widget>[
      if (node is BranchedVideoNode) ...[
        NutriaButton(
          onTap: () => editor.convertNode(node.id),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: theme.dTextfieldPadding),
            child: NutriaText(text: t.nodeConvertToSimple),
          ),
        ),
      ],
      VideoSettingRows(
        types: types,
        settings: settings,
        overridden: overridden,
        onChanged: (type, edit, {mergeKey}) => editor.editOverrides(
          node.id,
          (o) => o.enable(type, edit(settings)),
          mergeKey: mergeKey,
        ),
        onReset: (type) => editor.disableOverride(node.id, type),
      ),
      SwatchPicker(
        selected: node.swatch,
        withDefaults: ref.watch(colorDefaultsProvider).keys.toSet(),
        onSelected: (swatch) => editor.setSwatch(node.id, swatch),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) SizedBox(height: theme.dPanelPadding),
          children[i],
        ],
      ],
    );
  }
}

/// One square per theme swatch; the node's current color is outlined, and
/// colors with their own defaults show a faint "…". The first color holds
/// the project's defaults, so it's marked too as soon as any other color has
/// its own.
class SwatchPicker extends StatelessWidget {
  const SwatchPicker({
    super.key,
    required this.selected,
    required this.onSelected,
    this.withDefaults = const {},
  });

  final int selected;
  final ValueChanged<int> onSelected;

  /// The colors that have their own defaults.
  final Set<int> withDefaults;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final swatches = theme.cSwatches;
    final marked = withDefaults.isEmpty ? const <int>{} : {0, ...withDefaults};
    return SizedBox(
      height: theme.dButtonHeight * 2 / 3,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < swatches.length; i++) ...[
            if (i > 0) SizedBox(width: theme.dPanelPadding),
            Expanded(
              child: NutriaTooltip(
                message: AppLocalizations.of(context).tooltipNodeColor(i + 1),
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () => onSelected(i),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: swatches[i],
                        borderRadius: BorderRadius.circular(
                          theme.dButtonBorderRadius,
                        ),
                        border: i == selected
                            ? Border.all(
                                color: theme.cTextActive,
                                width: theme.dOutlinesWidth * 2,
                              )
                            : null,
                      ),
                      child: marked.contains(i)
                          ? Icon(
                              Icons.more_horiz,
                              color: theme.cSwatchMark,
                              size: theme.dButtonHeight * 0.5,
                            )
                          : null,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
