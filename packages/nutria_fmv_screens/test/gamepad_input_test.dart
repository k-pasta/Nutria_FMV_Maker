// Gamepad buttons and the stick as screen actions.
import 'package:flutter_test/flutter_test.dart';
import 'package:gamepads/gamepads.dart';
import 'package:nutria_fmv_screens/nutria_fmv_screens.dart';

NormalizedGamepadEvent _event({
  GamepadButton? button,
  GamepadAxis? axis,
  required double value,
}) => NormalizedGamepadEvent(
  gamepadId: 'pad',
  timestamp: 0,
  button: button,
  axis: axis,
  value: value,
  rawEvent: GamepadEvent(
    gamepadId: 'pad',
    timestamp: 0,
    type: KeyType.button,
    key: 'k',
    value: value,
  ),
);

void main() {
  test('buttons act as they go down', () {
    final mapper = GamepadActionMapper();
    expect(
      mapper.map(_event(button: GamepadButton.a, value: 1)),
      ScreenInputAction.confirm,
    );
    expect(mapper.map(_event(button: GamepadButton.a, value: 0)), isNull);
    expect(
      mapper.map(_event(button: GamepadButton.dpadLeft, value: 1)),
      ScreenInputAction.left,
    );
    expect(
      mapper.map(_event(button: GamepadButton.start, value: 1)),
      ScreenInputAction.menu,
    );
  });

  test('a stick steps once per push', () {
    final mapper = GamepadActionMapper();
    ScreenInputAction? y(double v) =>
        mapper.map(_event(axis: GamepadAxis.leftStickY, value: v));
    expect(y(0.4), isNull, reason: 'not far enough');
    expect(y(0.9), ScreenInputAction.up);
    expect(y(1), isNull, reason: 'held');
    expect(y(0.5), isNull, reason: 'not back yet');
    expect(y(0.1), isNull);
    expect(y(-0.8), ScreenInputAction.down);
    expect(
      mapper.map(_event(axis: GamepadAxis.rightStickX, value: 1)),
      isNull,
      reason: 'only the left stick',
    );
  });

  test('Windows (winmm): buttons, the stick and the d-pad', () {
    final mapper = GamepadActionMapper();
    GamepadEvent raw(String key, double value) => GamepadEvent(
      gamepadId: 'pad',
      timestamp: 0,
      type: key.startsWith('button') ? KeyType.button : KeyType.analog,
      key: key,
      value: value,
    );
    expect(mapper.mapWinmm(raw('button-0', 1)), ScreenInputAction.confirm);
    expect(mapper.mapWinmm(raw('button-0', 0)), isNull);
    expect(mapper.mapWinmm(raw('button-7', 1)), ScreenInputAction.menu);
    expect(mapper.mapWinmm(raw('dwYpos', 32767)), isNull, reason: 'centered');
    expect(mapper.mapWinmm(raw('dwYpos', 0)), ScreenInputAction.up);
    expect(mapper.mapWinmm(raw('dwYpos', 0)), isNull, reason: 'held');
    expect(mapper.mapWinmm(raw('dwYpos', 32767)), isNull);
    expect(mapper.mapWinmm(raw('dwYpos', 65535)), ScreenInputAction.down);
    expect(mapper.mapWinmm(raw('dwXpos', 65535)), ScreenInputAction.right);
    expect(mapper.mapWinmm(raw('pov', 9000)), ScreenInputAction.right);
    expect(mapper.mapWinmm(raw('pov', 27000)), ScreenInputAction.left);
    expect(mapper.mapWinmm(raw('pov', 65535)), isNull, reason: 'at rest');
  });
}
