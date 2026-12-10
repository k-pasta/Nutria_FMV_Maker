import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/core/document/node.dart';
import 'package:nutria_fmv_maker/core/document/position.dart';
import 'package:nutria_fmv_maker/core/document/variable.dart';
import 'package:nutria_fmv_maker/features/nodes/widgets/logic_fields.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_provider.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_selectors.dart';
import 'package:nutria_fmv_maker/features/project/providers/graph_editor.dart';
import 'package:nutria_fmv_maker/ui/text/expression_text.dart';
import 'package:nutria_fmv_maker/ui/widgets/completion_list.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';

import '../app_tester.dart';

void main() {
  test('completions: variables (shortest first), functions and words '
      'starting with the word at the cursor, anywhere in the text', () {
    const types = {
      'coins': FmvValueType.number,
      'coin_bonus': FmvValueType.number,
      'has_key': FmvValueType.boolean,
      'round_no': FmvValueType.number,
    };
    List<String>? labels(String text, int cursor, {Set<String>? nodes}) =>
        completionsAt(
          text,
          cursor,
          types: types,
          nodes: nodes,
        )?.items.map((c) => c.label).toList();

    expect(labels('1 + co', 6), ['coins', 'coin_bonus', 'count', 'contains']);
    expect(labels('1 + Has', 7), ['has_key']);
    expect(labels('coins', 5), isNull, reason: 'already whole');
    expect(labels('1 + 2', 5), isNull);
    expect(labels('', 0), isNull);
    expect(labels('rou', 3), ['round_no', 'round']);
    final mid = completionsAt('co + 1', 1, types: types)!;
    expect((mid.start, mid.end), (0, 2), reason: 'the whole word is replaced');
    expect(
      completionsAt('ro', 2, types: types)!.items.last.insert,
      'round(',
      reason: 'a function comes with its bracket',
    );
    expect(
      completionsAt('vis', 3)!.items.first.insert,
      'visited("',
      reason: 'and a node name in quotes',
    );
    expect(labels('visited("Ca', 11, nodes: {'Cave', 'Castle', 'Hall'}), [
      'Castle',
      'Cave',
    ]);
    expect(
      completionsAt('visited("Ca', 11, nodes: {'Cave'})!.items.single.insert,
      'Cave")',
      reason: 'closing what is open',
    );
  });

  testWidgets('Tab completes a variable in a value; the text is coloured', (
    tester,
  ) async {
    final c = await pumpApp(tester);
    c
        .read(documentProvider.notifier)
        .apply(
          'variables',
          (d) => d.copyWith(
            variables: const [Variable.number(id: 'c', name: 'coins')],
          ),
        );
    final editor = c.read(graphEditorProvider);
    final id = editor.addChangeNode(const Position(-100, -100));
    editor.setChangeVariable(id, 'c');
    await tester.pumpAndSettle();

    final field = find.ancestor(
      of: find.text('New value…'),
      matching: find.byType(TextField),
    );
    await tester.enterText(field, 'coi');
    await tester.pumpAndSettle();
    final editable = tester.widget<EditableText>(
      find.descendant(of: field, matching: find.byType(EditableText)),
    );
    final controller = editable.controller as ExpressionTextEditingController;
    // The completion is shown faintly after the cursor.
    final span = controller.buildTextSpan(
      context: tester.element(field),
      withComposing: false,
    );
    expect(span.toPlainText(), 'coins');

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final node =
        c.read(projectDocumentProvider).nodes[id] as ChangeVariableNode;
    expect(node.value, 'coins');

    // With nothing left to complete, Tab moves on to the node's next
    // field (its variable's, as Tab stays in the node).
    expect(editable.focusNode.hasFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(editable.focusNode.hasFocus, isFalse);
    final focused = FocusManager.instance.primaryFocus!.context!;
    expect(
      focused.findAncestorWidgetOfExactType<VariableField>(),
      isNotNull,
      reason: 'the variable field',
    );
    expect(
      (c.read(projectDocumentProvider).nodes[id] as ChangeVariableNode).value,
      'coins',
    );
  });

  testWidgets('the completion list: arrows pick, Enter puts it in, also in '
      'the middle of the text; Escape closes it', (tester) async {
    final c = await pumpApp(tester);
    c
        .read(documentProvider.notifier)
        .apply(
          'variables',
          (d) => d.copyWith(
            variables: const [
              Variable.number(id: 'c', name: 'coins'),
              Variable.number(id: 'b', name: 'coin_bonus'),
            ],
          ),
        );
    final editor = c.read(graphEditorProvider);
    final id = editor.addChangeNode(const Position(-100, -100));
    editor.setChangeVariable(id, 'c');
    await tester.pumpAndSettle();
    String value() =>
        (c.read(projectDocumentProvider).nodes[id] as ChangeVariableNode).value;

    final field = find.ancestor(
      of: find.text('New value…'),
      matching: find.byType(TextField),
    );
    await tester.enterText(field, 'co');
    await tester.pumpAndSettle();
    expect(find.byType(CompletionList), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(CompletionList),
        matching: find.text('coin_bonus'),
      ),
      findsOneWidget,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(value(), 'coin_bonus');
    expect(find.byType(CompletionList), findsNothing);

    // In the middle: "co|ins + 1" offers coin_bonus for the whole word.
    final editable = tester.widget<EditableText>(
      find.descendant(of: field, matching: find.byType(EditableText)),
    );
    editable.controller.value = const TextEditingValue(
      text: 'cox + 1',
      selection: TextSelection.collapsed(offset: 2),
    );
    await tester.pumpAndSettle();
    expect(editable.focusNode.hasFocus, isTrue);
    expect(find.byType(CompletionList), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(value(), 'coins + 1');

    editable.controller.value = const TextEditingValue(
      text: 'coins + co',
      selection: TextSelection.collapsed(offset: 10),
    );
    await tester.pumpAndSettle();
    expect(find.byType(CompletionList), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(CompletionList), findsNothing);
  });
}
