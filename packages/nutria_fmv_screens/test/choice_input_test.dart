// Picking answers with the keys, the same in the Player and the Maker.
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

    test('a pie goes to the slice in the arrow\'s direction', () {
      // Four slices from straight up, clockwise: top-right, bottom-right,
      // bottom-left, top-left. Arrows pick a slice near their side.
      const r = FmvChoiceLayout.radial;
      final picked = {
        for (final a in [up, right, down, left]) a: choiceStep(r, 4, null, a),
      };
      expect(picked.values, everyElement(isNotNull));
      expect(picked[up], isNot(picked[down]));
      expect(picked[left], isNot(picked[right]));
      // Pressing the same way again stays.
      expect(choiceStep(r, 4, picked[right], right), isNull);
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
            builder: (context, focused, pressed) {
              seen?.call(focused, pressed);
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
}
