// An answer's condition on the canvas: a small card of one line, held at a
// fixed distance to the left of its branched node, level with the answer,
// joined to it by a dashed line; a click opens its editor.
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/core/document/edge.dart';
import 'package:nutria_fmv_maker/core/document/node.dart';
import 'package:nutria_fmv_maker/core/graph/logic_check.dart';
import 'package:nutria_fmv_maker/features/canvas/noodles.dart';
import 'package:nutria_fmv_maker/features/canvas/providers/canvas_view_provider.dart';
import 'package:nutria_fmv_maker/features/nodes/node_layout.dart';
import 'package:nutria_fmv_maker/features/nodes/providers/condition_panel_provider.dart';
import 'package:nutria_fmv_maker/features/nodes/providers/node_gesture_provider.dart';
import 'package:nutria_fmv_maker/features/nodes/widgets/condition_editor.dart';
import 'package:nutria_fmv_maker/features/nodes/widgets/logic_node_views.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_selectors.dart';
import 'package:nutria_fmv_maker/features/project/providers/graph_editor.dart';
import 'package:nutria_fmv_maker/features/shell/providers/overlay_provider.dart';
import 'package:nutria_fmv_maker/l10n/generated/app_localizations.dart';
import 'package:nutria_fmv_maker/ui/text/expression_text.dart';
import 'package:nutria_fmv_maker/ui/theme/app_theme.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_context_menu.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_tab_area.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_text.dart';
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

/// The card: the condition as one line of colored text (red with what's
/// wrong). A click opens its editor in a floating panel; right-click takes
/// the condition away.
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
  OverlayEntry? _panel;
  late final OpenConditionNotifier _open = ref.read(
    openConditionProvider.notifier,
  );

  bool _isMine((String, String)? open) =>
      open == (widget.nodeId, widget.choice.id);

  @override
  void initState() {
    super.initState();
    // Also when it was opened before this card was built (a new condition).
    ref.listenManual(openConditionProvider, (_, open) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _isMine(open) ? _show() : _hide();
      });
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _panel?.remove();
    HardwareKeyboard.instance.removeHandler(_onKey);
    if (_panel != null) {
      // Not while the tree is being torn down.
      final open = _open;
      Future.microtask(open.close);
    }
    super.dispose();
  }

  /// Escape closes the panel, wherever the focus is.
  bool _onKey(KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape) {
      return false;
    }
    _open.close();
    return true;
  }

  void _show() {
    if (_panel != null) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.attached) return;
    final anchor = box.localToGlobal(Offset.zero) & box.size;
    _panel = OverlayEntry(
      builder: (_) => _ConditionPanel(
        anchor: anchor,
        nodeId: widget.nodeId,
        choiceId: widget.choice.id,
        swatch: widget.swatch,
        onClose: _open.close,
      ),
    );
    Overlay.of(context).insert(_panel!);
    HardwareKeyboard.instance.addHandler(_onKey);
    ref.read(overlayProvider.notifier).setContextMenuOpen(true);
  }

  void _hide() {
    final panel = _panel;
    if (panel == null) return;
    panel.remove();
    _panel = null;
    HardwareKeyboard.instance.removeHandler(_onKey);
    ref.read(overlayProvider.notifier).setContextMenuOpen(false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final t = AppLocalizations.of(context);
    final doc = ref.watch(projectDocumentProvider);
    final editor = ref.read(graphEditorProvider);
    final choice = widget.choice;
    final condition = choice.condition ?? '';
    final problem = choiceConditionProblem(doc, choice);
    return NutriaContextMenuArea(
      behavior: HitTestBehavior.opaque,
      itemsAt: (_) => [
        NutriaContextMenuItem(
          icon: Icons.edit,
          label: t.choiceConditionEdit,
          onSelected: () => _open.open(widget.nodeId, choice.id),
        ),
        NutriaContextMenuItem(
          icon: Icons.remove_circle_outline,
          label: t.nodeRemoveCondition,
          onSelected: () =>
              editor.removeChoiceCondition(widget.nodeId, choice.id),
        ),
      ],
      child: GestureDetector(
        onTap: () => _open.open(widget.nodeId, choice.id),
        child: Container(
          padding: EdgeInsets.all(theme.dPanelPadding),
          decoration: BoxDecoration(
            color: theme.cCard,
            borderRadius: BorderRadius.circular(theme.dNodeBorderRadius),
            border: Border(
              left: BorderSide(
                color: widget.swatch,
                width: theme.dPanelPadding,
              ),
            ),
          ),
          child: NutriaTooltip(
            message: problem == null || condition.trim().isEmpty
                ? t.choiceConditionTooltip
                : logicProblemText(problem, t),
            child: Container(
              height: theme.dButtonHeight,
              alignment: Alignment.centerLeft,
              padding: EdgeInsets.symmetric(
                horizontal: theme.dTextfieldPadding,
              ),
              decoration: BoxDecoration(
                color: theme.cTextField,
                borderRadius: BorderRadius.circular(theme.dButtonBorderRadius),
                border: problem != null && condition.trim().isNotEmpty
                    ? Border.all(color: theme.cAccent)
                    : null,
              ),
              child: condition.trim().isEmpty
                  ? NutriaText(
                      text: t.choiceConditionHint,
                      state: NutriaTextState.inactive,
                    )
                  : NutriaText(
                      text: condition,
                      spans: expressionSpans(
                        theme,
                        condition,
                        types: variableTypes(doc),
                        nodes: visitableNodes(doc).keys.toSet(),
                        underline: false,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The floating editor of an answer's condition, under its card (above it
/// near the window's bottom), drawn at the window's scale whatever the
/// zoom. Escape or a click outside closes it.
class _ConditionPanel extends ConsumerWidget {
  const _ConditionPanel({
    required this.anchor,
    required this.nodeId,
    required this.choiceId,
    required this.swatch,
    required this.onClose,
  });

  /// The card, in window coordinates.
  final Rect anchor;
  final String nodeId;
  final String choiceId;
  final Color swatch;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final node = ref.watch(nodeProvider(nodeId));
    final condition = node is BranchedVideoNode
        ? node.choices.where((c) => c.id == choiceId).firstOrNull?.condition
        : null;
    if (condition == null) {
      // Taken away (undone, or the node deleted): nothing left to edit.
      WidgetsBinding.instance.addPostFrameCallback((_) => onClose());
      return const SizedBox.shrink();
    }
    final editor = ref.read(graphEditorProvider);
    return Stack(
      children: [
        Positioned.fill(
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: (_) => onClose(),
          ),
        ),
        CustomSingleChildLayout(
          delegate: _BelowOrAbove(anchor, theme.dPanelPadding),
          child: SizedBox(
            width: math.max(anchor.width, kConditionPanelWidth),
            // Escape in its fields closes it too (not "dismiss" in nowhere).
            child: Actions(
              actions: {
                DismissIntent: CallbackAction<DismissIntent>(
                  onInvoke: (_) => onClose(),
                ),
              },
              child: NutriaTabArea(
                child: Container(
                  clipBehavior: Clip.antiAlias,
                  padding: EdgeInsets.all(theme.dPanelPadding),
                  decoration: BoxDecoration(
                    color: theme.cCard,
                    borderRadius: BorderRadius.circular(
                      theme.dNodeBorderRadius,
                    ),
                    border: Border(
                      left: BorderSide(
                        color: swatch,
                        width: theme.dPanelPadding,
                      ),
                    ),
                    boxShadow: theme.cardShadow(lifted: true),
                  ),
                  // Text fields need a Material above them.
                  child: Material(
                    type: MaterialType.transparency,
                    child: ConditionEditor(
                      expression: condition,
                      onChanged: (text, {mergeKey}) =>
                          editor.setChoiceCondition(
                            nodeId,
                            choiceId,
                            text,
                            mergeKey: mergeKey,
                          ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Width of the floating condition editor (wider if its card is).
const kConditionPanelWidth = 320.0;

/// Places a panel under [anchor] (over it if there's no room below), kept
/// inside the window.
class _BelowOrAbove extends SingleChildLayoutDelegate {
  const _BelowOrAbove(this.anchor, this.gap);

  final Rect anchor;
  final double gap;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size child) {
    final below = anchor.bottom + gap;
    final top = below + child.height <= size.height
        ? below
        : math.max(0.0, anchor.top - gap - child.height);
    final double left = anchor.left.clamp(
      0.0,
      math.max(0.0, size.width - child.width),
    );
    return Offset(left, top);
  }

  @override
  bool shouldRelayout(_BelowOrAbove old) =>
      old.anchor != anchor || old.gap != gap;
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
