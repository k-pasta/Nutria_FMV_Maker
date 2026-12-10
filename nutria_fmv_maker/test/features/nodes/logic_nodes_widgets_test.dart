import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Icon, TextField;
import 'package:nutria_fmv_maker/core/document/edge.dart';
import 'package:nutria_fmv_maker/core/document/node.dart';
import 'package:nutria_fmv_maker/core/document/position.dart';
import 'package:nutria_fmv_maker/core/document/variable.dart';
import 'package:nutria_fmv_maker/core/graph/ports.dart';
import 'package:nutria_fmv_maker/features/nodes/widgets/knot.dart';
import 'package:nutria_fmv_maker/features/nodes/widgets/logic_node_views.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_provider.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_selectors.dart';
import 'package:nutria_fmv_maker/features/project/providers/graph_editor.dart';

import '../app_tester.dart';

void main() {
  testWidgets('the canvas menu adds a Math node; its variable is '
      'picked by searching', (tester) async {
    final c = await pumpApp(tester);
    c
        .read(documentProvider.notifier)
        .apply(
          'variables',
          (d) => d.copyWith(
            variables: const [
              Variable.number(id: 'c', name: 'coins'),
              Variable.boolean(id: 'k', name: 'has_key'),
            ],
          ),
        );
    await rightClickAt(tester, kCanvasPoint);
    await tester.tap(find.text('Math'));
    await tester.pumpAndSettle();
    expect(find.text('Set Variable'), findsOneWidget, reason: 'its title');
    final caution = find.byType(LogicIssueMark);
    expect(
      find.descendant(of: caution, matching: find.byType(Icon)),
      findsOneWidget,
      reason: 'no variable yet: a caution sign on the strip',
    );

    await tester.tap(find.text('Pick a Variable…'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'key');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    final node = c
        .read(projectDocumentProvider)
        .nodes
        .values
        .whereType<ChangeVariableNode>()
        .single;
    expect(node.variableId, 'k');
    expect(node.value, 'true', reason: 'a true/false variable starts true');
    expect(find.text('has_key'), findsOneWidget);
    expect(
      find.descendant(of: caution, matching: find.byType(Icon)),
      findsNothing,
    );
  });

  testWidgets('a compare node keeps its True and False knots level with '
      'their rows', (tester) async {
    final c = await pumpApp(tester);
    final editor = c.read(graphEditorProvider);
    final id = editor.addCompareNode(const Position(-100, -250));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add a condition'));
    await tester.pumpAndSettle();
    CompareNode node() =>
        c.read(projectDocumentProvider).nodes[id]! as CompareNode;
    expect(node().expression, ' and ', reason: 'two empty rows');

    void checkKnots() {
      for (final (port, label) in [
        (kTruePortKey, 'True'),
        (kFalsePortKey, 'False'),
      ]) {
        final knot = find.byWidgetPredicate(
          (w) => w is Knot && w.port == PortRef(nodeId: id, port: port),
        );
        expect(
          tester.getCenter(knot).dy,
          moreOrLessEquals(tester.getCenter(find.text(label)).dy, epsilon: 1),
          reason: label,
        );
      }
    }

    checkKnots();
    // Two rows: All/Any can be switched.
    await tester.tap(find.text('All Must Hold'));
    await tester.pumpAndSettle();
    expect(node().expression, ' or ');

    // As text: one row.
    editor.setCompareExpression(id, 'coins > 1 and (coins < 5 or coins = 9)');
    await tester.pumpAndSettle();
    expect(find.text('Add a condition'), findsNothing);
    checkKnots();
  });

  testWidgets('a compare row: the variable picked by searching, its sign '
      'stepped, its value typed, with its x after the value', (tester) async {
    final c = await pumpApp(tester);
    c
        .read(documentProvider.notifier)
        .apply(
          'variables',
          (d) => d.copyWith(
            variables: const [
              Variable.number(id: 'c', name: 'coins'),
              Variable.string(id: 'n', name: 'hero'),
            ],
          ),
        );
    final editor = c.read(graphEditorProvider);
    final id = editor.addCompareNode(const Position(-100, -250));
    editor.setCompareExpression(id, ' and ');
    await tester.pumpAndSettle();
    String expression() =>
        (c.read(projectDocumentProvider).nodes[id]! as CompareNode).expression;

    final remove = find.byTooltip('Remove this condition');
    expect(remove, findsNWidgets(2));
    final value = find.text('Value…');
    expect(
      tester.getCenter(remove.first).dy,
      moreOrLessEquals(tester.getCenter(value.first).dy, epsilon: 4),
      reason: 'the x is on the value row (text sits a little lower)',
    );

    await tester.tap(find.text('Pick a Variable…').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'coins');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.ancestor(of: value.first, matching: find.byType(TextField)),
      '3',
    );
    await tester.pumpAndSettle();
    expect(expression(), 'coins = 3 and ');

    await tester.tap(find.text('Pick a Variable…'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'hero');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(expression(), 'coins = 3 and hero =');
    await tester.enterText(
      find
          .ancestor(of: find.text('Value…'), matching: find.byType(TextField))
          // The first field keeps its (hidden) hint.
          .last,
      'Ada',
    );
    await tester.pumpAndSettle();
    expect(
      expression(),
      'coins = 3 and hero = "Ada"',
      reason: 'text is written in quotes',
    );

    await tester.tap(remove.last);
    await tester.pumpAndSettle();
    expect(expression(), 'coins = 3');
  });

  testWidgets('making an answer conditional opens its editor beside the '
      'node; Escape closes it, the card shows the condition', (tester) async {
    final c = await pumpApp(tester);
    c
        .read(documentProvider.notifier)
        .apply(
          'variables',
          (d) => d.copyWith(
            variables: const [Variable.boolean(id: 'k', name: 'has_key')],
          ),
        );
    final editor = c.read(graphEditorProvider);
    final id = editor.addVideoNode(const Position(100, -200));
    editor.setChoiceText(id, 0, 'Open the door');
    await tester.pumpAndSettle();
    final node =
        c.read(projectDocumentProvider).nodes[id]! as BranchedVideoNode;
    editor.makeChoiceConditional(id, node.choices.first.id);
    await tester.pumpAndSettle();
    expect(find.text('Edit as Text'), findsOneWidget, reason: 'it is open');

    await tester.tap(find.text('Pick a Variable…'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'key');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    String? condition() =>
        (c.read(projectDocumentProvider).nodes[id]! as BranchedVideoNode)
            .choices
            .first
            .condition;
    expect(condition(), 'has_key = true');

    await tester.tap(find.text('Edit as Text'));
    await tester.pumpAndSettle();
    expect(find.text('Edit as Rows'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Edit as Rows'), findsNothing, reason: 'closed');
    expect(find.text('has_key = true'), findsOneWidget, reason: 'the card');
  });
}
