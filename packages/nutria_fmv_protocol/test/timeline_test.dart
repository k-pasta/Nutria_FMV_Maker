import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';
import 'package:test/test.dart';

void main() {
  test('answers appear the choosing time before the end', () {
    expect(
      fmvAnswersLeadMs(selectionTimeMs: 5000, pauseOnEnd: true, fadeInMs: 300),
      5000,
    );
    expect(
      fmvAnswersLeadMs(selectionTimeMs: 0, pauseOnEnd: true, fadeInMs: 300),
      300,
      reason: 'a video that waits with no choosing time: the fade-in',
    );
    expect(
      fmvAnswersLeadMs(selectionTimeMs: 0, pauseOnEnd: false, fadeInMs: 300),
      0,
    );
  });

  test('the timer runs from 1 to 0, and hides when it has no meaning', () {
    double? left(int remaining, {bool picked = false, int selection = 4000}) =>
        fmvTimeLeft(
          showTimer: true,
          selectionTimeMs: selection,
          remainingMs: remaining,
          picked: picked,
          waiting: false,
        );
    expect(left(4000), 1);
    expect(left(1000), 0.25);
    expect(left(-50), 0);
    expect(left(1000, picked: true), isNull);
    expect(left(1000, selection: 0), isNull);
  });
}
