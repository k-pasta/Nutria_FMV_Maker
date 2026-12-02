// When an answer screen shows and how its timer runs, as both apps play it
// (the Player for real, the Maker's designer in its preview).

/// How long before the end of a video its answers appear, in milliseconds:
/// the choosing time, or, for a video that waits at its end with no
/// choosing time, the answer screen's fade-in (so the screen is in when
/// the video stops).
int fmvAnswersLeadMs({
  required int selectionTimeMs,
  required bool pauseOnEnd,
  required int fadeInMs,
}) =>
    pauseOnEnd && selectionTimeMs == 0 ? fadeInMs : selectionTimeMs;

/// The timer's share left (1 when the answers appear, 0 at the video's
/// end), [remainingMs] before the end; `null` when no timer shows: it's
/// off, there's no choosing time, an answer is picked, or the video waits
/// at its end.
double? fmvTimeLeft({
  required bool showTimer,
  required int selectionTimeMs,
  required int remainingMs,
  required bool picked,
  required bool waiting,
}) {
  if (!showTimer || selectionTimeMs <= 0 || picked || waiting) return null;
  return (remainingMs / selectionTimeMs).clamp(0.0, 1.0).toDouble();
}
