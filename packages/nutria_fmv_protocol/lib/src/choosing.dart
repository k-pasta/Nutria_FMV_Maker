// The answer taken when the viewer doesn't pick one in time: shared so the
// Player and the Maker's preview choose alike.
import 'dart:math' as math;

import 'package:nutria_fmv_protocol/src/enums.dart';

/// The answer (0 to [count] - 1) [selection] takes when time runs out.
/// [lastPicked] is the answer index the viewer picked last, anywhere;
/// [random] picks for [FmvDefaultSelection.random]. "Specified" takes the
/// first answer until answers can be marked.
int fmvDefaultChoice(
  FmvDefaultSelection selection,
  int count, {
  int lastPicked = 0,
  math.Random? random,
}) {
  if (count <= 1) return 0;
  return switch (selection) {
    FmvDefaultSelection.first || FmvDefaultSelection.specified => 0,
    FmvDefaultSelection.last => count - 1,
    FmvDefaultSelection.lastSelected => lastPicked.clamp(0, count - 1),
    FmvDefaultSelection.random => (random ?? math.Random()).nextInt(count),
  };
}
