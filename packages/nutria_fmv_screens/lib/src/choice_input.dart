// Picking an answer without the mouse: arrows move a highlight the way the
// answers are laid out, Enter or Space picks it, 1 to 9 pick directly.
// Shared by the Player and the Maker's preview, so answering feels the same
// in both.
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';

/// What a viewer does, from any input: the keys, or a gamepad's stick and
/// buttons (see [gamepadActions] and [ChoiceInput.actions]). Answer screens
/// use the directions and [confirm]; [back] and [menu] are the app's (close,
/// pause).
enum ScreenInputAction { up, down, left, right, confirm, back, menu }

/// The answer the highlight moves to from [current] (`null`: none yet) on
/// [action], for [count] answers laid out by [layout]; `null` when it
/// doesn't move (the action means nothing in that layout, or it's at the
/// end). [rotation] and [aspect] are kept for layouts that place answers
/// by direction.
int? choiceStep(
  FmvChoiceLayout layout,
  int count,
  int? current,
  ScreenInputAction action, {
  double rotation = 0,
  double aspect = 16 / 9,
}) {
  if (count <= 0 ||
      action == ScreenInputAction.confirm ||
      action == ScreenInputAction.back ||
      action == ScreenInputAction.menu) {
    return null;
  }
  if (layout == FmvChoiceLayout.radial) {
    return _radialStep(count, current, action);
  }
  // Lists step along their direction.
  final along = switch (layout) {
    FmvChoiceLayout.vertical ||
    FmvChoiceLayout.rows => (ScreenInputAction.up, ScreenInputAction.down),
    _ => (ScreenInputAction.left, ScreenInputAction.right),
  };
  final int by;
  if (action == along.$1) {
    by = -1;
  } else if (action == along.$2) {
    by = 1;
  } else {
    return null;
  }
  if (current == null) return by > 0 ? 0 : count - 1;
  final next = current + by;
  return next < 0 || next >= count ? null : next;
}

/// A pie: right and down go clockwise, left and up counter-clockwise,
/// round and round.
int _radialStep(int count, int? current, ScreenInputAction action) {
  final clockwise =
      action == ScreenInputAction.right || action == ScreenInputAction.down;
  if (current == null) return clockwise ? 0 : count - 1;
  return (current + (clockwise ? 1 : -1)) % count;
}

/// What [ChoiceInput.builder] draws the answers with: the highlighted
/// answer, the one held down, and highlighting one (the mouse hovering it).
typedef ChoiceHighlight = ({
  int? focused,
  int? pressed,
  ValueChanged<int> focus,
});

/// Takes the keys on an answer screen and keeps which answer is
/// highlighted ("focused") and held down ("pressed"); [builder] draws the
/// screen with them (see `ScreenContent.focused`, `.pressed` and
/// `.onFocus`).
///
/// The mouse and the keys share one highlight: the last answer hovered or
/// stepped to stays highlighted (none at first), and the arrows go on from
/// it.
///
/// - Arrows move the highlight the way the answers are laid out
///   ([choiceStep]);
/// - Enter or Space picks the highlighted answer (on release, so the
///   press shows);
/// - 1 to 9 pick that answer.
///
/// Keys it doesn't use (or Space and Enter with nothing highlighted) go on
/// to the app's own shortcuts.
class ChoiceInput extends StatefulWidget {
  const ChoiceInput({
    super.key,
    required this.count,
    required this.layout,
    required this.onPick,
    required this.builder,
    this.rotation = 0,
    this.aspect = 16 / 9,
    this.enabled = true,
    this.autofocus = true,
    this.actions,
  });

  final int count;
  final FmvChoiceLayout layout;
  final double rotation;
  final double aspect;

  /// Answer [index] was picked.
  final ValueChanged<int> onPick;

  /// Whether answers can be picked (not once one is).
  final bool enabled;

  /// Whether it takes the keys when it appears (from whatever had them).
  final bool autofocus;

  /// Actions from other inputs (a gamepad), handled like the keys.
  final Stream<ScreenInputAction>? actions;

  final Widget Function(BuildContext context, ChoiceHighlight highlight)
  builder;

  @override
  State<ChoiceInput> createState() => _ChoiceInputState();
}

class _ChoiceInputState extends State<ChoiceInput> {
  int? _focused;
  int? _pressed;
  StreamSubscription<ScreenInputAction>? _subscription;
  final _focusNode = FocusNode(debugLabel: 'ChoiceInput');

  @override
  void initState() {
    super.initState();
    _subscription = widget.actions?.listen(_onAction);
    if (widget.autofocus) {
      // `Focus.autofocus` gives way to a focus the app already has.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focusNode.requestFocus();
      });
    }
  }

  @override
  void didUpdateWidget(ChoiceInput old) {
    super.didUpdateWidget(old);
    if (old.actions != widget.actions) {
      unawaited(_subscription?.cancel());
      _subscription = widget.actions?.listen(_onAction);
    }
    if ((_focused ?? 0) >= widget.count) _focused = null;
    if (!widget.enabled) _pressed = null;
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    _focusNode.dispose();
    super.dispose();
  }

  void _onAction(ScreenInputAction action) {
    if (!widget.enabled) return;
    switch (action) {
      case ScreenInputAction.confirm:
        if (_focused case final i?) widget.onPick(i);
      case ScreenInputAction.back || ScreenInputAction.menu:
        break;
      default:
        _move(action);
    }
  }

  /// The mouse hovers answer [index].
  void _highlight(int index) {
    if (!widget.enabled || index == _focused) return;
    setState(() => _focused = index);
  }

  bool _move(ScreenInputAction action) {
    final next = choiceStep(
      widget.layout,
      widget.count,
      _focused,
      action,
      rotation: widget.rotation,
      aspect: widget.aspect,
    );
    if (next == null) return false;
    setState(() => _focused = next);
    return true;
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (!widget.enabled || widget.count == 0) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final confirm =
        key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.space;
    if (confirm) {
      final focused = _focused;
      if (focused == null) return KeyEventResult.ignored;
      if (event is KeyDownEvent) {
        setState(() => _pressed = focused);
      } else if (event is KeyUpEvent && _pressed == focused) {
        setState(() => _pressed = null);
        widget.onPick(focused);
      }
      return KeyEventResult.handled;
    }
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final digit = _digit(key);
    if (digit != null && digit < widget.count) {
      if (event is KeyDownEvent) widget.onPick(digit);
      return KeyEventResult.handled;
    }
    final action = switch (key) {
      LogicalKeyboardKey.arrowUp => ScreenInputAction.up,
      LogicalKeyboardKey.arrowDown => ScreenInputAction.down,
      LogicalKeyboardKey.arrowLeft => ScreenInputAction.left,
      LogicalKeyboardKey.arrowRight => ScreenInputAction.right,
      _ => null,
    };
    if (action == null) return KeyEventResult.ignored;
    // Arrows the layout doesn't use stay with the app (e.g. volume).
    return _move(action) ||
            choiceStep(
                  widget.layout,
                  widget.count,
                  null,
                  action,
                  rotation: widget.rotation,
                  aspect: widget.aspect,
                ) !=
                null
        ? KeyEventResult.handled
        : KeyEventResult.ignored;
  }

  /// 0 for the 1 key (and numpad 1), up to 8 for 9.
  static int? _digit(LogicalKeyboardKey key) {
    for (var i = 1; i <= 9; i++) {
      if (key == LogicalKeyboardKey(0x30 + i)) return i - 1;
    }
    const numpad = [
      LogicalKeyboardKey.numpad1,
      LogicalKeyboardKey.numpad2,
      LogicalKeyboardKey.numpad3,
      LogicalKeyboardKey.numpad4,
      LogicalKeyboardKey.numpad5,
      LogicalKeyboardKey.numpad6,
      LogicalKeyboardKey.numpad7,
      LogicalKeyboardKey.numpad8,
      LogicalKeyboardKey.numpad9,
    ];
    final i = numpad.indexOf(key);
    return i < 0 ? null : i;
  }

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: _focusNode,
    onKeyEvent: _onKey,
    child: widget.builder(context, (
      focused: _focused,
      pressed: _pressed,
      focus: _highlight,
    )),
  );
}
