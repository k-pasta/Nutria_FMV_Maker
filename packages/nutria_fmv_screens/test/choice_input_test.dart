// Picking answers with the keys, the same in the Player and the Maker.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';
import 'package:nutria_fmv_screens/nutria_fmv_screens.dart';

void main() {
  group('choiceStep', () {
    const down = ScreenInputAction.down;
    const up = ScreenInputAction.up;
    const left = ScreenInputAction.left;
    const right = ScreenInputAction.right;

    test('a vertical list steps up and down, and stops at the ends', () {
      const v = FmvChoiceLayout.vertical;
      expect(choiceStep(v, 3, null, down), 0);
      expect(choiceStep(v, 3, null, up), 2);
      expect(choiceStep(v, 3, 0, down), 1);
      expect(choiceStep(v, 3, 2, down), isNull);
      expect(choiceStep(v, 3, 1, right), isNull);
    });

    test('side by side and columns step left and right', () {
      for (final layout in [
        FmvChoiceLayout.horizontal,
        FmvChoiceLayout.columns,
      ]) {
        expect(choiceStep(layout, 3, 0, right), 1);
        expect(choiceStep(layout, 3, 1, left), 0);
        expect(choiceStep(layout, 3, 1, down), isNull);
      }
      expect(choiceStep(FmvChoiceLayout.rows, 3, 0, down), 1);
    });

    test('in a pie, right and down go clockwise, left and up back, round '
        'and round', () {
      const r = FmvChoiceLayout.radial;
      expect(choiceStep(r, 4, null, right), 0);
      expect(choiceStep(r, 4, null, left), 3);
      expect(choiceStep(r, 4, 0, down), 1);
      expect(choiceStep(r, 4, 3, right), 0);
      expect(choiceStep(r, 4, 0, up), 3);
    });
  });

  group('ChoiceInput', () {
    Future<List<int>> pump(
      WidgetTester tester, {
      FmvChoiceLayout layout = FmvChoiceLayout.vertical,
      void Function(int? focused, int? pressed)? seen,
    }) async {
      final picks = <int>[];
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: ChoiceInput(
            count: 3,
            layout: layout,
            onPick: picks.add,
            builder: (context, highlight) {
              seen?.call(highlight.focused, highlight.pressed);
              return const SizedBox();
            },
          ),
        ),
      );
      return picks;
    }

    testWidgets('arrows highlight, Enter picks on release', (tester) async {
      int? focused;
      int? pressed;
      final picks = await pump(
        tester,
        seen: (f, p) {
          focused = f;
          pressed = p;
        },
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(focused, 1);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(pressed, 1);
      expect(picks, isEmpty);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(pressed, isNull);
      expect(picks, [1]);
    });

    testWidgets('digits pick directly; unused keys go on', (tester) async {
      final picks = await pump(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.digit3);
      expect(picks, [2]);
      // Nothing highlighted: Space is the app's (pausing).
      expect(await tester.sendKeyEvent(LogicalKeyboardKey.space), isFalse);
      // A vertical list doesn't use left and right.
      expect(await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft), isFalse);
      expect(await tester.sendKeyEvent(LogicalKeyboardKey.digit9), isFalse);
    });
  });

  testWidgets('hovering highlights an answer, which stays; the arrows go on '
      'from it', (tester) async {
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ChoiceInput(
          count: 3,
          layout: FmvChoiceLayout.vertical,
          onPick: (_) {},
          builder: (context, h) => ScreenView(
            screen: const FmvMenuScreen(
              elements: [
                FmvScreenElement(
                  kind: 'choices',
                  x: 0.5,
                  y: 0.5,
                  width: 0.5,
                  style: FmvScreenStyle(fontSize: 0.05, padding: 0.015),
                ),
              ],
            ),
            content: ScreenContent(
              answers: const ['A', 'B', 'C'],
              focused: h.focused,
              pressed: h.pressed,
              onFocus: h.focus,
              onAnswer: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    List<bool> focused() => [
      for (final b in tester.widgetList<ScreenBox>(find.byType(ScreenBox)))
        b.focused,
    ];
    expect(focused(), [false, false, false], reason: 'none at first');
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.byType(ScreenBox).at(1)));
    await tester.pump();
    expect(focused(), [false, true, false]);
    // The mouse leaves: the highlight stays.
    await mouse.moveTo(Offset.zero);
    await tester.pump();
    expect(focused(), [false, true, false]);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(focused(), [false, false, true]);
  });
}
