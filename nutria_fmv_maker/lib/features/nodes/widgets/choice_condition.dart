// An answer's condition on the canvas: a small card of one row, held at a
// fixed distance to the left of its branched node, level with the answer,
// joined to it by a dashed line.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/core/document/edge.dart';
import 'package:nutria_fmv_maker/core/document/node.dart';
import 'package:nutria_fmv_maker/core/graph/logic_check.dart';
import 'package:nutria_fmv_maker/features/canvas/noodles.dart';
import 'package:nutria_fmv_maker/features/canvas/providers/canvas_view_provider.dart';
import 'package:nutria_fmv_maker/features/nodes/node_layout.dart';
import 'package:nutria_fmv_maker/features/nodes/providers/node_gesture_provider.dart';
import 'package:nutria_fmv_maker/features/nodes/widgets/logic_node_views.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_selectors.dart';
import 'package:nutria_fmv_maker/features/project/providers/graph_editor.dart';
import 'package:nutria_fmv_maker/l10n/generated/app_localizations.dart';
import 'package:nutria_fmv_maker/ui/theme/app_theme.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_context_menu.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_tab_area.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_text_field.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_tooltip.dart';

/// Width of a condition card.
const kConditionWidth = 220.0;

/// Gap between a condition card and its node (the dashed line's length).
const kConditionGap = 28.0;

/// Every answer with a condition, as `(node id, choice id)`, in a form that
/// compares by value (so the node layer rebuilds only when one comes or
/// goes).
String conditionKeysOf(Iterable<Node> nodes) => [
  for (final node in nodes)
    if (node is BranchedVideoNode)
      for (final c in node.choices)
        if (c.condition != null) '${node.id}/${c.id}',
].join('|');

/// The condition card of answer [choiceId] of node [nodeId], placed on the
/// canvas (it goes in the node layer's [Stack]).
class ChoiceConditionView extends ConsumerWidget {
  const ChoiceConditionView({
    super.key,
    required this.nodeId,
    required this.choiceId,
  });

  final String nodeId;
  final String choiceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final doc = ref.watch(projectDocumentProvider);
    final node = doc.nodes[nodeId];
    if (node is! BranchedVideoNode) return const SizedBox.shrink();
    final choice = node.choices.where((c) => c.id == choiceId).firstOrNull;
    final knot = knotPosition(
      doc,
      NodeMetrics.of(context),
      PortRef(nodeId: nodeId, port: choiceId),
    );
    if (choice?.condition == null || knot == null) {
      return const SizedBox.shrink();
    }
    final theme = context.appTheme;
    final height = theme.dButtonHeight + theme.dPanelPadding * 2;
    final nodeLeft = node.position.x + kNodePadding;
    return Positioned(
      left: kCanvasCenter.dx + nodeLeft - kConditionGap - kConditionWidth,
      top: kCanvasCenter.dy + knot.dy - height / 2,
      width: kConditionWidth + kConditionGap,
      height: height,
      child: Row(
        children: [
          SizedBox(
            width: kConditionWidth,
            child: NutriaTabArea(
              child: _ConditionCard(
                nodeId: nodeId,
                choice: choice!,
                swatch: theme.swatch(kLogicNodeSwatch),
              ),
            ),
          ),
          Expanded(
            child: CustomPaint(
              painter: _DashedLine(color: theme.swatch(kLogicNodeSwatch)),
              child: const SizedBox.expand(),
            ),
          ),
        ],
      ),
    );
  }
}

/// The card: the condition's field, red with what's wrong; right-click to
/// take the condition away.
class _ConditionCard extends ConsumerStatefulWidget {
  const _ConditionCard({
    required this.nodeId,
    required this.choice,
    required this.swatch,
  });

  final String nodeId;
  final Choice choice;
  final Color swatch;

  @override
  ConsumerState<_ConditionCard> createState() => _ConditionCardState();
}

class _ConditionCardState extends ConsumerState<_ConditionCard> {
  Object _session = Object();

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final t = AppLocalizations.of(context);
    final doc = ref.watch(projectDocumentProvider);
    final editor = ref.read(graphEditorProvider);
    final choice = widget.choice;
    final problem = choiceConditionProblem(doc, choice);
    final remove = NutriaContextMenuItem(
      icon: Icons.remove_circle_outline,
      label: t.nodeRemoveCondition,
      onSelected: () => editor.removeChoiceCondition(widget.nodeId, choice.id),
    );
    return NutriaContextMenuArea(
      behavior: HitTestBehavior.opaque,
      itemsAt: (_) => [remove],
      child: Container(
        padding: EdgeInsets.all(theme.dPanelPadding),
        decoration: BoxDecoration(
          color: theme.cCard,
          borderRadius: BorderRadius.circular(theme.dNodeBorderRadius),
          border: Border(
            left: BorderSide(color: widget.swatch, width: theme.dPanelPadding),
          ),
        ),
        child: NutriaTooltip(
          stable: true,
          message: problem == null
              ? t.choiceConditionTooltip
              : logicProblemText(problem, t),
          child: NutriaTextField(
            text: choice.condition ?? '',
            hint: t.choiceConditionHint,
            isError: problem != null && (choice.condition ?? '').isNotEmpty,
            expressionTypes: variableTypes(doc),
            expressionNodes: visitableNodes(doc).keys.toSet(),
            menu: [remove],
            onFocusChanged: (focused) {
              if (focused) _session = Object();
            },
            onChanged: (text) => editor.setChoiceCondition(
              widget.nodeId,
              choice.id,
              text,
              mergeKey: _session,
            ),
          ),
        ),
      ),
    );
  }
}

/// A horizontal dashed line through the middle.
class _DashedLine extends CustomPainter {
  const _DashedLine({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2;
    const dash = 5.0;
    final y = size.height / 2;
    for (var x = 0.0; x < size.width; x += dash * 2) {
      canvas.drawLine(
        Offset(x, y),
        Offset((x + dash).clamp(0, size.width), y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedLine oldDelegate) => oldDelegate.color != color;
}
