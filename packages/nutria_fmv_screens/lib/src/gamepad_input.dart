// Gamepads as one more input for the screens: the d-pad and left stick
// step, A picks, B goes back, Start opens the menu. Shared by the Player and
// the Maker's preview, through the `gamepads` plugin (MIT, built from
// source; it reads controllers with the system's own APIs).
import 'dart:async';

import 'package:gamepads/gamepads.dart';
import 'package:nutria_fmv_screens/src/choice_input.dart';

/// How far a stick goes before it counts as a step, and how far back it
/// must come before the next one.
const kStickPress = 0.6;
const kStickRelease = 0.3;

/// Turns gamepad events into [ScreenInputAction]s: one action per press
/// (a stick held over stays one step until it comes back).
class GamepadActionMapper {
  /// The stick's direction held now, per gamepad and axis.
  final _held = <(String, GamepadAxis), ScreenInputAction?>{};

  /// The action [event] makes, or `null` for none.
  ScreenInputAction? map(NormalizedGamepadEvent event) {
    if (event.button case final button?) {
      // Buttons act as they go down.
      if (event.value < 0.5) return null;
      return switch (button) {
        GamepadButton.dpadUp => ScreenInputAction.up,
        GamepadButton.dpadDown => ScreenInputAction.down,
        GamepadButton.dpadLeft => ScreenInputAction.left,
        GamepadButton.dpadRight => ScreenInputAction.right,
        GamepadButton.a => ScreenInputAction.confirm,
        GamepadButton.b => ScreenInputAction.back,
        GamepadButton.start => ScreenInputAction.menu,
        _ => null,
      };
    }
    final axis = event.axis;
    if (axis != GamepadAxis.leftStickX && axis != GamepadAxis.leftStickY) {
      return null;
    }
    final key = (event.gamepadId, axis!);
    final value = event.value;
    if (value.abs() < kStickRelease) {
      _held[key] = null;
      return null;
    }
    if (value.abs() < kStickPress || _held[key] != null) return null;
    // Up is +1 on a stick, the way a screen's up is.
    final action = axis == GamepadAxis.leftStickX
        ? (value > 0 ? ScreenInputAction.right : ScreenInputAction.left)
        : (value > 0 ? ScreenInputAction.up : ScreenInputAction.down);
    _held[key] = action;
    return action;
  }
}

Stream<ScreenInputAction>? _actions;

/// Every connected gamepad's actions, shared by all listeners. Without
/// gamepad support (tests, an unsupported platform) it just stays quiet.
Stream<ScreenInputAction> gamepadActions() {
  final mapper = GamepadActionMapper();
  return _actions ??= Gamepads.normalizedEvents
      .handleError((Object _) {})
      .map(mapper.map)
      .where((a) => a != null)
      .cast<ScreenInputAction>()
      .asBroadcastStream();
}
