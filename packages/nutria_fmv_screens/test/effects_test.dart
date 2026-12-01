// Every effect draws, moving, without errors; the still stage draws them
// at rest.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';
import 'package:nutria_fmv_screens/nutria_fmv_screens.dart';

void main() {
  const screen = FmvMenuScreen(
    effects: [
      FmvEffect(FmvScreenEffect.blur),
      FmvEffect(FmvScreenEffect.darken),
      FmvEffect(FmvScreenEffect.vignette, throb: 1, bpm: 120),
      FmvEffect(FmvScreenEffect.glitch, amount: 1),
      FmvEffect(FmvScreenEffect.pulse),
      FmvEffect(FmvScreenEffect.wiggle, amount: 1),
    ],
    elements: [FmvScreenElement(kind: 'choices', x: 0.5, y: 0.5, width: 0.5)],
  );

  Future<void> pump(WidgetTester tester, {required bool animate}) =>
      tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: ScreenView(
            screen: screen,
            animate: animate,
            content: const ScreenContent(answers: ['A', 'B']),
          ),
        ),
      );

  testWidgets('moving effects run', (tester) async {
    await pump(tester, animate: true);
    expect(find.byType(WiggleEffect), findsNWidgets(2));
    expect(find.byType(BreatheEffect), findsOneWidget);
    expect(find.byType(GlitchEffect), findsOneWidget);
    // Answers drift apart from where they were.
    final before = tester.getCenter(find.byType(ScreenBox).first);
    var glitched = false;
    for (var i = 0; i < 300; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      glitched |= find
          .descendant(
            of: find.byType(GlitchEffect),
            matching: find.byType(BackdropFilter),
          )
          .evaluate()
          .isNotEmpty;
    }
    expect(tester.getCenter(find.byType(ScreenBox).first), isNot(before));
    expect(glitched, isTrue, reason: 'a burst within six seconds');
    expect(tester.takeException(), isNull);
  });

  testWidgets('the still stage has no moving effects', (tester) async {
    await pump(tester, animate: false);
    expect(find.byType(WiggleEffect), findsNothing);
    expect(find.byType(GlitchEffect), findsNothing);
    expect(find.byType(VignetteEffect), findsOneWidget);
  });
}
