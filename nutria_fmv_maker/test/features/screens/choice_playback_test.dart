// The designer's playback of an answer screen: its timeline, and picking
// with the keys (shared with the Player) or by the timer.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutria_fmv_maker/features/screens/providers/screens_provider.dart';
import 'package:nutria_fmv_maker/features/screens/widgets/choice_playback.dart';
import 'package:nutria_fmv_maker/features/shell/providers/panel_layout_provider.dart';
import 'package:nutria_fmv_screens/nutria_fmv_screens.dart';

import '../app_tester.dart';

void main() {
  group('playbackFrame', () {
    PlaybackFrame at(
      int t, {
      int? pickedAt,
      bool byDefault = false,
      bool pauseOnEnd = false,
      int selectionMs = 4000,
    }) => playbackFrame(
      t: t,
      selectionMs: selectionMs,
      pauseOnEnd: pauseOnEnd,
      showTimer: true,
      fadeInMs: 500,
      fadeOutMs: 400,
      pickedAt: pickedAt,
      byDefault: byDefault,
    );

    test('the answers fade in while the timer runs down', () {
      expect(at(250).visibility, 0.5);
      expect(at(1000).visibility, 1);
      expect(at(1000).timeLeft, 0.75);
    });

    test('a pick fades the screen out at once; the playback starts again '
        'once the video has ended', () {
      expect(at(1200, pickedAt: 1000).visibility, closeTo(0.5, 0.01));
      expect(at(1200, pickedAt: 1000).timeLeft, isNull);
      expect(at(1400, pickedAt: 1000).visibility, 0);
      expect(at(3000 + kPlaybackRestartMs, pickedAt: 1000).done, isFalse);
      expect(at(4000 + kPlaybackRestartMs, pickedAt: 1000).done, isTrue);
    });

    test('a pick by the timer is shown before the screen goes', () {
      expect(at(4500, pickedAt: 4000, byDefault: true).visibility, 1);
      expect(
        at(
          4000 + kDefaultPickShownMs + 200,
          pickedAt: 4000,
          byDefault: true,
        ).visibility,
        closeTo(0.5, 0.01),
      );
    });

    test('a video that waits keeps the answers, without a timer', () {
      final frame = at(9000, pauseOnEnd: true);
      expect(frame.waiting, isTrue);
      expect(frame.visibility, 1);
      expect(frame.timeLeft, isNull);
      // No choosing time: the answers come the fade-in before the end.
      expect(videoEndOf(selectionMs: 0, pauseOnEnd: true, fadeInMs: 500), 500);
    });
  });

  Future<void> openPlayback(WidgetTester tester) async {
    final c = await pumpApp(tester);
    c.read(editorViewProvider.notifier).show(EditorView.screens);
    c.read(panelLayoutProvider.notifier).showSection(LeftPanelSection.screen);
    c.read(selectedScreenProvider.notifier).select('choice');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(RegExp('^Play the answers')));
    // The playback runs on: pump, don't settle.
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(ChoicePlayback), findsOneWidget);
  }

  Iterable<ScreenBox> boxes(WidgetTester tester) =>
      tester.widgetList<ScreenBox>(
        find.descendant(
          of: find.byType(ChoicePlayback),
          matching: find.byType(ScreenBox),
        ),
      );

  testWidgets('the keys highlight and pick an answer', (tester) async {
    await openPlayback(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(boxes(tester).where((b) => b.focused), hasLength(1));
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    final picked = boxes(tester).where((b) => b.highlighted).toList();
    expect(picked, hasLength(1));
    expect(picked.single.byDefault, isFalse);
    // Stop: the stage is still again.
    await tester.tap(find.byTooltip('Stop playing'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(ChoicePlayback), findsNothing);
  });

  testWidgets('without a pick, the timer picks the default answer', (
    tester,
  ) async {
    await openPlayback(tester);
    expect(boxes(tester).where((b) => b.highlighted), isEmpty);
    // The default choosing time is 6 seconds.
    await tester.pump(const Duration(seconds: 6));
    await tester.pump(const Duration(milliseconds: 100));
    final picked = boxes(tester).where((b) => b.highlighted).toList();
    expect(picked, hasLength(1));
    expect(picked.single.byDefault, isTrue);
    await tester.tap(find.byTooltip('Stop playing'));
    await tester.pump(const Duration(seconds: 1));
  });
}
