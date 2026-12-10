import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show EditableText, GestureDetector, TextInputAction;
import 'package:material_ui/material_ui.dart' show TextField;
import 'package:nutria_fmv_maker/core/document/position.dart';
import 'package:nutria_fmv_maker/features/canvas/providers/canvas_view_provider.dart';
import 'package:nutria_fmv_maker/features/nodes/widgets/node_frame.dart';
import 'package:nutria_fmv_maker/features/preferences/providers/preferences_provider.dart';
import 'package:nutria_fmv_maker/features/project/providers/graph_editor.dart';
import 'package:nutria_fmv_maker/features/shell/providers/panel_layout_provider.dart';
import 'package:nutria_fmv_maker/features/variables/providers/variable_editor.dart';
import 'package:nutria_fmv_maker/ui/widgets/completion_list.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_modal.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_search_menu.dart';

import '../app_tester.dart';

/// Presses T (show or hide the left panel) and checks that it worked: the
/// shortcuts receive keys.
Future<void> expectShortcutsWork(
  WidgetTester tester,
  ProviderContainer c, {
  required String after,
}) async {
  final before = c.read(panelLayoutProvider).leftClosed;
  await tester.sendKeyEvent(LogicalKeyboardKey.keyT);
  await tester.pumpAndSettle();
  expect(
    c.read(panelLayoutProvider).leftClosed,
    !before,
    reason: 'T did nothing after $after',
  );
  // Put the panel back, so the next step finds what it expects.
  await tester.sendKeyEvent(LogicalKeyboardKey.keyT);
  await tester.pumpAndSettle();
}

/// A change node (its variable list) and the Defaults section (the music
/// track and other lists), with one variable to pick.
Future<ProviderContainer> pumpWithSearchLists(WidgetTester tester) async {
  final c = await pumpApp(tester);
  c.read(variableEditorProvider).add('coins');
  final editor = c.read(graphEditorProvider);
  editor.addChangeNode(const Position(200, -200));
  c
      .read(panelLayoutProvider.notifier)
      .showSection(LeftPanelSection.projectSettings);
  await tester.pumpAndSettle();
  return c;
}

void main() {
  testWidgets('shortcuts work again after typing in a node and clicking away', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    container
        .read(graphEditorProvider)
        .addVideoNode(
          const Position(-100, -300),
          type: DefaultNodeType.branchedVideo,
        );
    await tester.pumpAndSettle();

    final field = find.ancestor(
      of: find.text('Option 1'),
      matching: find.byType(TextField),
    );
    await tester.tap(field);
    await tester.enterText(field, 'Go left');
    await tester.pumpAndSettle();

    // Typing "t" in the field must not toggle the panel...
    await tester.sendKeyEvent(LogicalKeyboardKey.keyT);
    await tester.pump();
    expect(container.read(panelLayoutProvider).leftClosed, isFalse);

    // ...but after clicking the canvas, T is a shortcut again.
    await tester.tapAt(const Offset(800, 800));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.keyT);
    await tester.pump();
    expect(container.read(panelLayoutProvider).leftClosed, isTrue);
  });

  testWidgets('shortcuts work after the focused node is deleted', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    final editor = container.read(graphEditorProvider);
    final id = editor.addVideoNode(
      const Position(-100, -300),
      type: DefaultNodeType.branchedVideo,
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.ancestor(
        of: find.text('Option 1'),
        matching: find.byType(TextField),
      ),
    );
    await tester.pumpAndSettle();

    editor.removeNodeOrSelection(id);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.keyT);
    await tester.pump();
    expect(container.read(panelLayoutProvider).leftClosed, isTrue);
  });

  testWidgets('arrow keys in a text field move the caret, not the canvas', (
    tester,
  ) async {
    final c = await pumpApp(tester);
    final view = c.read(canvasViewProvider).value.clone();
    await tester.showKeyboard(find.byType(EditableText).first);
    await tester.enterText(find.byType(EditableText).first, 'ab');
    for (final key in [
      LogicalKeyboardKey.arrowLeft,
      LogicalKeyboardKey.arrowLeft,
      LogicalKeyboardKey.arrowLeft,
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.arrowUp,
      LogicalKeyboardKey.arrowDown,
    ]) {
      await tester.sendKeyEvent(key);
      await tester.pump();
    }
    expect(c.read(canvasViewProvider).value, view);
    // The caret really moved: Left twice from the end puts it at the start.
    final field = tester.widget<EditableText>(find.byType(EditableText).first);
    field.controller.selection = const TextSelection.collapsed(offset: 2);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    expect(field.controller.selection.baseOffset, 0);
  });

  group('shortcuts work again after a search list closes', () {
    final closers = <String, Future<void> Function(WidgetTester)>{
      'Escape': (tester) => tester.sendKeyEvent(LogicalKeyboardKey.escape),
      'a click on the canvas': (tester) => tester.tapAt(const Offset(800, 800)),
      // On the desktop, Enter in a field reaches it as the "done" action.
      'picking with Enter': (tester) =>
          tester.testTextInput.receiveAction(TextInputAction.done),
    };
    for (final MapEntry(key: how, value: close) in closers.entries) {
      testWidgets('closed by $how, for every search list on screen', (
        tester,
      ) async {
        final c = await pumpWithSearchLists(tester);
        final count = find.byType(NutriaSearchMenu).evaluate().length;
        expect(count, greaterThan(0));
        for (var i = 0; i < count; i++) {
          final list = find.byType(NutriaSearchMenu).at(i);
          await tester.ensureVisible(list);
          await tester.pumpAndSettle();
          await tester.tap(list);
          await tester.pumpAndSettle();
          await close(tester);
          await tester.pumpAndSettle();
          await expectShortcutsWork(tester, c, after: 'list $i, $how');
        }
      });
    }

    testWidgets('closed by clicking an option', (tester) async {
      final c = await pumpWithSearchLists(tester);
      final list = find.byType(NutriaSearchMenu).first;
      final label = tester.widget<NutriaSearchMenu>(list).label;
      await tester.tap(list);
      await tester.pumpAndSettle();
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
      await expectShortcutsWork(tester, c, after: 'picking an option');
    });

    // The change node's variable field lists the variables as it's typed in.
    final variableClosers = <String, Future<void> Function(WidgetTester)>{
      'clicking it': (tester) async {
        await tester.tap(
          find
              .descendant(
                of: find.byType(CompletionList),
                matching: find.byType(GestureDetector),
              )
              .first,
        );
      },
      'Enter': (tester) => tester.sendKeyEvent(LogicalKeyboardKey.enter),
      'Escape, then a click on the canvas': (tester) async {
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        await tester.tapAt(const Offset(800, 800));
      },
    };
    for (final MapEntry(key: how, value: close) in variableClosers.entries) {
      testWidgets('the variable list, closed by $how', (tester) async {
        final c = await pumpWithSearchLists(tester);
        await tester.tap(
          find.ancestor(
            of: find.text('Pick a Variable…'),
            matching: find.byType(TextField),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(CompletionList), findsOneWidget);
        await close(tester);
        await tester.pumpAndSettle();
        expect(find.byType(CompletionList), findsNothing);
        await expectShortcutsWork(tester, c, after: 'the variable list');
      });
    }
  });

  testWidgets('shortcuts work after a context menu or the menu bar closes', (
    tester,
  ) async {
    final c = await pumpApp(tester);
    await rightClickAt(tester, const Offset(800, 600));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await expectShortcutsWork(tester, c, after: 'a context menu (Escape)');

    await rightClickAt(tester, const Offset(800, 600));
    await tester.tapAt(const Offset(1200, 800));
    await tester.pumpAndSettle();
    await expectShortcutsWork(tester, c, after: 'a context menu (click)');

    await tester.tap(find.text('File'));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await expectShortcutsWork(tester, c, after: 'the File menu');
  });

  testWidgets('Tab goes round the fields of one node, never out of it', (
    tester,
  ) async {
    final c = await pumpApp(tester);
    final id = c
        .read(graphEditorProvider)
        .addVideoNode(
          const Position(-100, -300),
          type: DefaultNodeType.branchedVideo,
        );
    await tester.pumpAndSettle();
    await tester.tap(
      find.ancestor(
        of: find.text('Option 1'),
        matching: find.byType(TextField),
      ),
    );
    await tester.pumpAndSettle();
    final node = find.byWidgetPredicate(
      (w) => w is NodeFrame && w.node.id == id,
    );
    for (var i = 0; i < 6; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: node,
          matching: find.byWidgetPredicate(
            (w) => w is EditableText && w.focusNode.hasFocus,
          ),
        ),
        findsOneWidget,
        reason: 'Tab $i left the node',
      );
    }
    // Clicking away still gives the keys back to the shortcuts.
    await tester.tapAt(const Offset(800, 800));
    await tester.pumpAndSettle();
    await expectShortcutsWork(tester, c, after: 'tabbing in a node');
  });

  testWidgets('About is a dialog: the menus wait, Escape closes it', (
    tester,
  ) async {
    final c = await pumpApp(tester);
    await tester.tap(find.text('Help'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('About Nutria FMV Maker'));
    await tester.pumpAndSettle();
    expect(find.byType(NutriaModal), findsOneWidget);

    await tester.tap(find.text('File'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('Open Recent'), findsNothing, reason: 'no menu opened');

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(NutriaModal), findsNothing);
    await expectShortcutsWork(tester, c, after: 'closing About');
  });
}
