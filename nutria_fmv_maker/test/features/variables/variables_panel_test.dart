import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show EditableText, Rect, TextField;
import 'package:nutria_fmv_maker/core/document/compare.dart';
import 'package:nutria_fmv_maker/core/document/node.dart';
import 'package:nutria_fmv_maker/core/document/position.dart';
import 'package:nutria_fmv_maker/core/document/variable.dart';
import 'package:nutria_fmv_maker/core/graph/graph_ops.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_provider.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_selectors.dart';
import 'package:nutria_fmv_maker/features/shell/providers/notifications_provider.dart';
import 'package:nutria_fmv_maker/features/shell/providers/panel_layout_provider.dart';
import 'package:nutria_fmv_maker/features/variables/providers/variable_editor.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_button.dart';

import '../app_tester.dart';
import '../harness.dart';

void main() {
  testWidgets('add, rename, retype and set a variable; undo steps back', (
    tester,
  ) async {
    final c = await pumpApp(tester);
    c
        .read(panelLayoutProvider.notifier)
        .showSection(LeftPanelSection.variables);
    await tester.pumpAndSettle();
    expect(find.text('No variables yet. Add one with +.'), findsOneWidget);
    List<Variable> variables() => c.read(variablesProvider);

    await tester.tap(find.byTooltip('Add a variable'));
    await tester.pumpAndSettle();
    expect(
      variables().single,
      isA<NumberVariable>().having((v) => v.name, 'name', 'variable_1'),
      reason: 'new variables are numbers',
    );

    final name = find.ancestor(
      of: find.text('variable_1'),
      matching: find.byType(TextField),
    );
    await tester.enterText(name.first, 'score');
    // The type stepper's right half: Number → Text, and back.
    Rect stepper(String type) => tester.getRect(
      find
          .ancestor(of: find.text(type), matching: find.byType(NutriaButton))
          .first,
    );
    await tester.tapAt(stepper('Number').centerRight - const Offset(6, 0));
    await tester.pumpAndSettle();
    expect(
      variables().single,
      Variable.string(
        id: variables().single.id,
        name: 'score',
        initial: 'Value',
      ),
    );
    await tester.tapAt(stepper('Text').centerLeft + const Offset(6, 0));
    await tester.pumpAndSettle();
    expect(
      variables().single,
      Variable.number(id: variables().single.id, name: 'score'),
    );

    final value = find.ancestor(
      of: find.text('0'),
      matching: find.byType(TextField),
    );
    await tester.enterText(value.first, '2,5');
    await tester.pumpAndSettle();
    expect(
      (variables().single as NumberVariable).initial,
      2.5,
      reason: 'a comma works as the decimal point',
    );

    // Done typing (a field being typed in keeps its text), then undo.
    await tester.tapAt(kCanvasPoint);
    await tester.pumpAndSettle();
    c.read(documentProvider.notifier).undo();
    await tester.pumpAndSettle();
    expect((variables().single as NumberVariable).initial, 0);
    expect(find.text('0'), findsOneWidget, reason: 'the field follows undo');
  });

  testWidgets('a repeated name is flagged', (tester) async {
    final c = await pumpApp(tester);
    c
        .read(panelLayoutProvider.notifier)
        .showSection(LeftPanelSection.variables);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add a variable'));
    await tester.tap(find.byTooltip('Add a variable'));
    await tester.pumpAndSettle();
    expect(c.read(invalidVariableNamesProvider), isEmpty);
    await tester.enterText(
      find
          .ancestor(
            of: find.text('variable_2'),
            matching: find.byType(TextField),
          )
          .first,
      'variable_1',
    );
    await tester.pumpAndSettle();
    expect(c.read(invalidVariableNamesProvider), {'variable_1'});
    expect(
      find.byTooltip(
        'Names must be unique, start with a letter, use only letters, numbers, - and _, and not be a word expressions use (and, or, is…)',
      ),
      findsNWidgets(2),
    );
  });

  testWidgets("characters a name can't have are refused, with a notice", (
    tester,
  ) async {
    final c = await pumpApp(tester);
    c
        .read(panelLayoutProvider.notifier)
        .showSection(LeftPanelSection.variables);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add a variable'));
    await tester.pumpAndSettle();
    final name = find
        .ancestor(of: find.text('variable_1'), matching: find.byType(TextField))
        .first;
    await tester.enterText(name, 'my score!');
    await tester.pump();
    expect(
      c.read(variablesProvider).single.name,
      'variable_1',
      reason: 'the text is left as it was',
    );
    expect(c.read(notificationsProvider), contains('start with a letter'));
    await tester.enterText(name, 'score_2');
    await tester.pump(const Duration(seconds: 5));
    expect(c.read(variablesProvider).single.name, 'score_2');
  });

  testWidgets('a variable name keeps focus when it becomes a duplicate', (
    tester,
  ) async {
    final c = await pumpApp(tester);
    c
        .read(panelLayoutProvider.notifier)
        .showSection(LeftPanelSection.variables);
    c.read(variableEditorProvider)
      ..add('variable')
      ..add('variable');
    await tester.pumpAndSettle();
    final names = [for (final v in c.read(variablesProvider)) v.name];
    final second = find
        .ancestor(of: find.text(names[1]), matching: find.byType(TextField))
        .first;
    await tester.tap(second);
    await tester.pumpAndSettle();
    // Typing the first variable's name makes a duplicate (an error).
    await tester.enterText(second, names[0]);
    await tester.pumpAndSettle();
    expect(c.read(invalidVariableNamesProvider), isNotEmpty);
    final focused = tester
        .widgetList<EditableText>(find.byType(EditableText))
        .where((e) => e.focusNode.hasFocus);
    expect(focused.map((e) => e.controller.text), [
      names[0],
    ], reason: 'the error tooltip must not rebuild the field');
  });

  test('renaming a variable a letter at a time renames its uses; an '
      'empty or taken name on the way loses none', () async {
    final h = await Harness.create();
    final c = h.container;
    c
        .read(documentProvider.notifier)
        .apply(
          'setup',
          (d) => d
              .copyWith(
                variables: const [
                  Variable.number(id: 'c', name: 'coins'),
                  Variable.number(id: 'g', name: 'gold'),
                  Variable.string(id: 'n', name: 'hero'),
                ],
              )
              .putNode(
                const Node.branchedVideo(
                  id: 'b',
                  position: Position.zero,
                  question:
                      r'You have $coins coins, $hero; $coinsy and $$coins',
                  choices: [
                    Choice(
                      id: 'x',
                      text: r'Pay $coins',
                      condition:
                          r'$coins > 2 and gold < coins and visited("coins")',
                    ),
                  ],
                ),
              )
              .putNode(
                const Node.changeVariable(
                  id: 'm',
                  position: Position.zero,
                  variableId: 'n',
                  value: r'Rich $coins',
                ),
              )
              .putNode(
                const CompareNode(
                  id: 'k',
                  position: Position.zero,
                  rows: [CompareRow(variableId: 'g', value: 'coins')],
                  expression: 'coins = 1',
                ),
              ),
        );
    final editor = c.read(variableEditorProvider);
    final session = Object();
    for (final name in ['coin', '', 'gold', 'gold2', 'cash']) {
      editor.rename('c', name, mergeKey: session);
    }
    final doc = c.read(projectDocumentProvider);
    final b = doc.nodes['b']! as BranchedVideoNode;
    expect(
      b.question,
      r'You have $cash coins, $hero; $cashy and $$coins',
      reason: r'$coinsy is $coins and "y"; $$ is a written $',
    );
    expect(b.choices.single.text, r'Pay $cash');
    expect(
      b.choices.single.condition,
      r'$cash > 2 and gold < cash and visited("coins")',
      reason: 'the other variable and the node name stay',
    );
    expect((doc.nodes['m']! as ChangeVariableNode).value, r'Rich $cash');
    final k = doc.nodes['k']! as CompareNode;
    expect(k.rows.single.value, 'cash');
    expect(k.expression, 'cash = 1');

    // Undo takes the whole renaming back, uses included.
    c.read(documentProvider.notifier).undo();
    final before = c.read(projectDocumentProvider);
    expect((before.nodes['k']! as CompareNode).expression, 'coins = 1');
  });
}
