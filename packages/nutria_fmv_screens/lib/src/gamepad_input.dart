// Gamepads as one more input for the screens: the d-pad and left stick
// step, A picks, B goes back, Start opens the menu. Shared by the Player and
// the Maker's preview, through the `gamepads` plugin (MIT, built from
// source). On Windows the apps pin its winmm version (winmm is part of
// Windows; later versions need Microsoft's GameInput SDK, which isn't free
// software), whose raw events [GamepadActionMapper.mapWinmm] reads.
import 'dart:async';

import 'package:flutter/foundation.dart';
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
  final _held = <(String, Object), ScreenInputAction?>{};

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
    return _stick(
      event.gamepadId,
      axis!,
      event.value,
      horizontal: axis == GamepadAxis.leftStickX,
    );
  }

  /// A stick axis at [value] (-1 to 1; up and right positive): one step
  /// when it goes far enough, none until it comes back.
  ScreenInputAction? _stick(
    String pad,
    Object axis,
    double value, {
    required bool horizontal,
  }) {
    final key = (pad, axis);
    if (value.abs() < kStickRelease) {
      _held[key] = null;
      return null;
    }
    if (value.abs() < kStickPress || _held[key] != null) return null;
    final action = horizontal
        ? (value > 0 ? ScreenInputAction.right : ScreenInputAction.left)
        : (value > 0 ? ScreenInputAction.up : ScreenInputAction.down);
    _held[key] = action;
    return action;
  }

  /// The action of a raw Windows (winmm) event, or `null`: the left stick
  /// is "dwXpos"/"dwYpos" (0 to 65535, down growing), the d-pad "pov"
  /// (hundredths of a degree clockwise from up, 65535 at rest), and an
  /// Xbox-style pad's A, B and Start "button-0", "button-1" and
  /// "button-7".
  ScreenInputAction? mapWinmm(GamepadEvent event) {
    final value = event.value;
    switch (event.key) {
      case 'button-0' when value >= 0.5:
        return ScreenInputAction.confirm;
      case 'button-1' when value >= 0.5:
        return ScreenInputAction.back;
      case 'button-7' when value >= 0.5:
        return ScreenInputAction.menu;
      case 'dwXpos':
        return _stick(
          event.gamepadId,
          'x',
          value / 32767.5 - 1,
          horizontal: true,
        );
      case 'dwYpos':
        return _stick(
          event.gamepadId,
          'y',
          1 - value / 32767.5,
          horizontal: false,
        );
      case 'pov':
        if (value >= 36000) return null;
        // The nearest of the four directions.
        return const [
          ScreenInputAction.up,
          ScreenInputAction.right,
          ScreenInputAction.down,
          ScreenInputAction.left,
        ][((value + 4500) ~/ 9000) % 4];
    }
    return null;
  }
}

Stream<ScreenInputAction>? _actions;

/// Every connected gamepad's actions, shared by all listeners. Without
/// gamepad support (tests, an unsupported platform) it just stays quiet.
Stream<ScreenInputAction> gamepadActions() {
  final mapper = GamepadActionMapper();
  final Stream<ScreenInputAction?> actions =
      defaultTargetPlatform == TargetPlatform.windows
      ? Gamepads.events.map(mapper.mapWinmm)
      : Gamepads.normalizedEvents.map(mapper.map);
  return _actions ??= actions
      .handleError((Object _) {})
      .where((a) => a != null)
      .cast<ScreenInputAction>()
      .asBroadcastStream();
}
