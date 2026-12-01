// The default answer, shared by the Player and the Maker's preview.
import 'dart:math' as math;

import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';
import 'package:test/test.dart';

void main() {
  test('each default selection picks its answer', () {
    expect(fmvDefaultChoice(FmvDefaultSelection.first, 3), 0);
    expect(fmvDefaultChoice(FmvDefaultSelection.specified, 3), 0);
    expect(fmvDefaultChoice(FmvDefaultSelection.last, 3), 2);
    expect(
      fmvDefaultChoice(FmvDefaultSelection.lastSelected, 3, lastPicked: 1),
      1,
    );
    expect(
      fmvDefaultChoice(FmvDefaultSelection.lastSelected, 2, lastPicked: 5),
      1,
    );
    final random = fmvDefaultChoice(
      FmvDefaultSelection.random,
      4,
      random: math.Random(1),
    );
    expect(random, inInclusiveRange(0, 3));
  });

  test('one answer or none is always the first', () {
    expect(fmvDefaultChoice(FmvDefaultSelection.last, 1), 0);
    expect(fmvDefaultChoice(FmvDefaultSelection.last, 0), 0);
  });
}
