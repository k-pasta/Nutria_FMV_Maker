import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show FocusManager, Icon, TextField;
import 'package:nutria_fmv_maker/core/document/edge.dart';
import 'package:nutria_fmv_maker/core/document/node.dart';
import 'package:nutria_fmv_maker/core/document/position.dart';
import 'package:nutria_fmv_maker/core/document/variable.dart';
import 'package:nutria_fmv_maker/core/graph/condition_rows.dart';
import 'package:nutria_fmv_maker/core/graph/logic_check.dart';
import 'package:nutria_fmv_maker/core/graph/ports.dart';
import 'package:nutria_fmv_maker/features/nodes/widgets/knot.dart';
import 'package:nutria_fmv_maker/features/nodes/widgets/logic_node_views.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_provider.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_selectors.dart';
import 'package:nutria_fmv_maker/features/project/providers/graph_editor.dart';

import '../app_tester.dart';

void main() {
  Finder fieldWith(String hint) =>
      find.ancestor(of: find.text(hint), matching: find.byType(TextField));

  testWidgets('the canvas menu adds an Edit Variable node; its variable is '
      'typed, completed with its type, and only a variable is kept', (
    tester,
  ) async {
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
    await tester.tap(find.text('Edit Variable'));
    await tester.pumpAndSettle();
    expect(find.text('Set Variable'), findsOneWidget, reason: 'its title');
    final caution = find.byType(LogicIssueMark);
    expect(
      find.descendant(of: caution, matching: find.byType(Icon)),
      findsOneWidget,
      reason: 'no variable yet: a caution sign on the strip',
    );
    ChangeVariableNode node() => c
        .read(projectDocumentProvider)
        .nodes
        .values
        .whereType<ChangeVariableNode>()
        .single;

    final field = fieldWith('Pick a Variable…');
    await tester.tap(field);
    await tester.pumpAndSettle();
    expect(find.text('Number'), findsOneWidget, reason: 'listed with types');
    expect(find.text('Bool'), findsOneWidget);
    await tester.enterText(field, 'has key');
    await tester.pumpAndSettle();
    expect(node().variableId, isNull, reason: 'not a variable: not kept');
    expect(find.byTooltip("Only a variable's name here"), findsOneWidget);

    await tester.enterText(field, 'ha');
    await tester.pumpAndSettle();
    expect(find.text('Number'), findsNothing, reason: 'only what fits');
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(node().variableId, 'k');
    expect(node().value, 'true', reason: 'a true/false variable starts true');
    expect(
      find.descendant(of: caution, matching: find.byType(Icon)),
      findsNothing,
    );

    // Set takes an expression for true/false too.
    await tester.enterText(
      find.ancestor(of: find.text('true'), matching: find.byType(TextField)),
      'coins > 3',
    );
    await tester.pumpAndSettle();
    expect(node().value, 'coins > 3');
    expect(
      find.descendant(of: caution, matching: find.byType(Icon)),
      findsNothing,
    );
  });

  testWidgets('a compare node keeps its True and False knots level with '
      'their rows, in both tabs', (tester) async {
    final c = await pumpApp(tester);
    final editor = c.read(graphEditorProvider);
    final id = editor.addCompareNode(const Position(-100, -250));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add a condition'));
    await tester.pumpAndSettle();
    CompareNode node() =>
        c.read(projectDocumentProvider).nodes[id]! as CompareNode;
    expect(node().rows, hasLength(2));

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
    expect(node().matchAny, isTrue);

    // Script: its own expression; the rows are kept for Simple.
    await tester.tap(find.text('Script'));
    await tester.pumpAndSettle();
    expect(node().mode, CompareMode.script);
    expect(find.text('Add a condition'), findsNothing);
    checkKnots();
    final short = tester.getCenter(find.text('True')).dy;
    editor.setCompareExpression(
      id,
      'coins > 1 and (coins < 5 or coins = 9) and not visited("the cave") '
      'and coins ≠ 12',
    );
    await tester.pumpAndSettle();
    expect(
      tester.getCenter(find.text('True')).dy,
      greaterThan(short),
      reason: 'a long expression wraps onto more lines',
    );
    checkKnots();

    await tester.tap(find.text('Simple'));
    await tester.pumpAndSettle();
    expect(node().rows, hasLength(2), reason: 'Simple kept its rows');
    checkKnots();
  });

  testWidgets('a compare row: its variable typed, its sign stepped, one '
      'value typed, with its x after the value', (tester) async {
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
    editor.setCompareRows(id, const [CompareRow(), CompareRow()]);
    await tester.pumpAndSettle();
    String expression() {
      final doc = c.read(projectDocumentProvider);
      return compareExpressionOf(doc, doc.nodes[id]! as CompareNode);
    }

    final remove = find.byTooltip('Remove this condition');
    expect(remove, findsNWidgets(2));
    final value = find.text('Value…');
    expect(
      tester.getCenter(remove.first).dy,
      moreOrLessEquals(tester.getCenter(value.first).dy, epsilon: 4),
      reason: 'the x is on the value row (text sits a little lower)',
    );

    await tester.enterText(fieldWith('Pick a Variable…').first, 'coins');
    await tester.pumpAndSettle();
    await tester.enterText(fieldWith('Value…').first, '3');
    await tester.pumpAndSettle();
    expect(expression(), startsWith('coins = 3 and '));

    // A filled field keeps its (hidden) hint: the empty ones are last.
    await tester.enterText(fieldWith('Pick a Variable…').last, 'hero');
    await tester.pumpAndSettle();
    await tester.enterText(fieldWith('Value…').last, 'Ada');
    await tester.pumpAndSettle();
    expect(
      expression(),
      'coins = 3 and hero = "Ada"',
      reason: 'a word of a text row is a text',
    );
    final doc = c.read(projectDocumentProvider);
    expect(logicProblem(doc, doc.nodes[id]!), isNull);

    await tester.enterText(
      find.ancestor(of: find.text('Ada'), matching: find.byType(TextField)),
      'Ada Lovelace',
    );
    await tester.pumpAndSettle();
    expect(
      find.byTooltip(
        'One value here: a number, a word, "a text" or a variable. For '
        'more, use the Script tab.',
      ),
      findsNWidgets(2),
      reason: 'on the value and on the caution sign',
    );

    await tester.tap(remove.last);
    await tester.pumpAndSettle();
    expect(expression(), 'coins = 3');
  });

  testWidgets('a conditional answer has its condition above it, in the '
      'node; the knot stays level with the answer', (tester) async {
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
    editor.setChoiceText(id, 1, 'Leave');
    await tester.pumpAndSettle();
    final choices =
        (c.read(projectDocumentProvider).nodes[id]! as BranchedVideoNode)
            .choices;
    editor.makeChoiceConditional(id, choices.first.id);
    await tester.pumpAndSettle();
    final field = fieldWith('Offered when… (e.g. coins > 2)');
    expect(field, findsOneWidget);
    expect(
      tester.getCenter(field).dy,
      lessThan(tester.getCenter(find.text('Open the door')).dy),
      reason: 'above its answer',
    );
    expect(
      tester.widget<TextField>(field).focusNode!.hasFocus,
      isTrue,
      reason: 'ready to type',
    );

    await tester.enterText(field, 'has_key');
    await tester.pumpAndSettle();
    String? condition() =>
        (c.read(projectDocumentProvider).nodes[id]! as BranchedVideoNode)
            .choices
            .first
            .condition;
    expect(condition(), 'has_key');
    for (final (choice, text) in [
      (choices.first, 'Open the door'),
      (choices.last, 'Leave'),
    ]) {
      final knot = find.byWidgetPredicate(
        (w) => w is Knot && w.port == PortRef(nodeId: id, port: choice.id),
      );
      final answer = find.ancestor(
        of: find.text(text),
        matching: find.byType(TextField),
      );
      expect(
        tester.getCenter(knot).dy,
        moreOrLessEquals(tester.getCenter(answer).dy, epsilon: 1),
        reason: text,
      );
    }

    // Emptied and left: the answer is offered always again.
    await tester.enterText(
      find.ancestor(of: find.text('has_key'), matching: find.byType(TextField)),
      '',
    );
    await tester.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    expect(condition(), isNull);
  });
}
