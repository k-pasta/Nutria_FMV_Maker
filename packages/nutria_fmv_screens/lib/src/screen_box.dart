// A box in a screen's style (background, roundness, blur, padding) that
// shows hover, focus, press and pick; and the blink of a picked answer.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';

/// A box in [style]: its background (blurring what's behind, if the style
/// says so), rounded corners and padding. Clickable boxes brighten under the
/// mouse; [highlighted] ones (the picked answer) are outlined, and blink
/// when picked [byDefault]. A [focused] box (highlighted by the keys) gets a
/// thin outline; a [pressed] one (or one held down by the mouse) brightens
/// more and shrinks a little. These looks are fixed, not part of the style.
class ScreenBox extends StatefulWidget {
  const ScreenBox({
    super.key,
    required this.style,
    required this.screenHeight,
    required this.child,
    this.onTap,
    this.highlighted = false,
    this.byDefault = false,
    this.focused = false,
    this.pressed = false,
    this.dimmed = false,
    this.onHover,
  });

  final FmvScreenStyle style;
  final double screenHeight;
  final Widget child;
  final VoidCallback? onTap;
  final bool highlighted;
  final bool byDefault;
  final bool focused;
  final bool pressed;
  final bool dimmed;

  /// The mouse came over the box. Given, the box doesn't light up by
  /// itself: the caller highlights it ([focused]), so the mouse and the
  /// keys share one highlight.
  final VoidCallback? onHover;

  @override
  State<ScreenBox> createState() => _ScreenBoxState();
}

class _ScreenBoxState extends State<ScreenBox> {
  bool _hovered = false;
  bool _held = false;

  @override
  Widget build(BuildContext context) {
    final style = widget.style;
    final h = widget.screenHeight;
    final clickable = widget.onTap != null;
    final pressed = widget.pressed || (_held && clickable);
    final lit =
        widget.highlighted ||
        widget.focused ||
        pressed ||
        (_hovered && clickable && widget.onHover == null);
    final opacity =
        (style.backgroundOpacity + (pressed ? 0.4 : (lit ? 0.25 : 0))).clamp(
          0.0,
          1.0,
        );
    final text = Color(style.textColor);
    final radius = BorderRadius.circular(style.radius * h);
    Widget box = AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      padding: EdgeInsets.all(style.padding * h),
      decoration: BoxDecoration(
        color: Color(style.backgroundColor).withValues(alpha: opacity),
        borderRadius: radius,
        border: widget.highlighted
            ? Border.all(color: text, width: 2)
            : widget.focused
            ? Border.all(color: text.withValues(alpha: 0.6))
            : null,
      ),
      child: widget.child,
    );
    if (style.blur > 0) {
      box = ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(
            sigmaX: style.blur * h,
            sigmaY: style.blur * h,
          ),
          child: box,
        ),
      );
    }
    if (widget.highlighted && widget.byDefault) box = Blink(child: box);
    box = AnimatedScale(
      duration: const Duration(milliseconds: 80),
      scale: pressed ? 0.96 : 1,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: widget.dimmed ? 0.45 : 1,
        child: box,
      ),
    );
    if (!clickable) return box;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) {
        widget.onHover?.call();
        setState(() => _hovered = true);
      },
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _held = true),
        onTapCancel: () => setState(() => _held = false),
        onTapUp: (_) => setState(() => _held = false),
        onTap: widget.onTap,
        child: box,
      ),
    );
  }
}

/// Blinks [child] twice: an answer the story picked for the viewer.
class Blink extends StatelessWidget {
  const Blink({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: const Duration(milliseconds: 700),
    builder: (context, t, child) => Opacity(
      // Two dips to half, then steady.
      opacity: 0.75 + 0.25 * math.cos(t * 4 * math.pi),
      child: child,
    ),
    child: child,
  );
}
