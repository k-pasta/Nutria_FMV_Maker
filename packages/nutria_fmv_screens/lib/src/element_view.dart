// One element of a screen: a title, a text, a picture, a button, a value
// row, the answers or the timer, in its style.
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';
import 'package:nutria_fmv_screens/src/answers.dart';
import 'package:nutria_fmv_screens/src/screen_box.dart';
import 'package:nutria_fmv_screens/src/screen_content.dart';
import 'package:nutria_fmv_screens/src/screen_view.dart';

/// One element in its style.
class ElementView extends StatelessWidget {
  const ElementView({
    super.key,
    required this.element,
    required this.screen,
    required this.content,
    required this.fontFamilyOf,
    this.imageOf,
    this.wiggle,
  });

  final FmvScreenElement element;
  final Size screen;
  final ScreenContent content;
  final String? Function(String path)? fontFamilyOf;

  /// See [ScreenView.imageOf].
  final Widget Function(String path)? imageOf;

  /// Makes each answer drift on its own, or `null`.
  final FmvEffect? wiggle;

  @override
  Widget build(BuildContext context) {
    final style = element.style;
    final h = screen.height;
    final textStyle = screenTextStyle(style, h, fontFamilyOf: fontFamilyOf);
    final width = element.width * screen.width;

    Widget text(String value, {TextStyle? style}) => Text.rich(
      markdownSpan(content.show(value), style ?? textStyle),
      textAlign: TextAlign.center,
    );
    Widget box(Widget child, {VoidCallback? onTap, bool dimmed = false}) =>
        SizedBox(
          width: width,
          child: ScreenBox(
            style: style,
            screenHeight: h,
            dimmed: dimmed,
            onTap: onTap,
            child: child,
          ),
        );
    // An element with nothing to show, in the designer: its name, faint.
    Widget placeholder(String name) =>
        Opacity(opacity: 0.35, child: box(text(name)));

    switch (element.kind) {
      case 'choices':
        final answers = content.answers;
        if (answers.isEmpty) return placeholder(content.text('choices'));
        if (element.layout.fillsScreen) {
          return FullScreenAnswers(
            element: element,
            content: content,
            screen: screen,
            textStyle: textStyle,
            wiggle: wiggle,
          );
        }
        return AnswerList(
          element: element,
          content: content,
          screen: screen,
          text: text,
          wiggle: wiggle,
        );
      case 'timer':
        final left = content.timeLeft;
        if (left == null) {
          return content.showEmpty
              ? Opacity(opacity: 0.35, child: _timer(0.6))
              : const SizedBox.shrink();
        }
        return _timer(left);
      case 'image':
        final path = element.image;
        if (path == null || imageOf == null) {
          return placeholder(content.text('image'));
        }
        return SizedBox(width: width, child: imageOf!(path));
      case 'caption':
        final value = content.caption;
        if (value == null || value.trim().isEmpty) {
          return placeholder(content.text('caption'));
        }
        return box(text(value));
      case 'text':
        final value = element.text;
        if (value == null || value.trim().isEmpty) {
          return placeholder(content.text('text'));
        }
        return box(text(value));
      case 'title' || 'description' || 'question':
        final value =
            element.text ??
            switch (element.kind) {
              'title' => content.title,
              'description' => content.description,
              _ => content.question,
            };
        if (value == null || value.trim().isEmpty) {
          return placeholder(content.text(element.kind));
        }
        return box(text(value));
      case 'volume':
        final volume = content.volume ?? 70;
        return box(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              text(element.text ?? content.text('volume')),
              SizedBox(height: style.padding * h),
              _ValueBar(
                value: volume / 100,
                color: Color(style.textColor),
                height: math.max(4, style.fontSize * h * 0.3),
                onChanged: content.onVolume == null
                    ? null
                    : (v) => content.onVolume!((v * 100).roundToDouble()),
              ),
            ],
          ),
        );
      case 'subtitles':
        final value = content.subtitles ?? content.text('off');
        final step = content.onSubtitles;
        return box(
          Row(
            children: [
              _Arrow(
                left: true,
                style: textStyle,
                onTap: step == null ? null : () => step(-1),
              ),
              Expanded(
                child: text(
                  '${element.text ?? content.text('subtitles')}: $value',
                ),
              ),
              _Arrow(
                left: false,
                style: textStyle,
                onTap: step == null ? null : () => step(1),
              ),
            ],
          ),
        );
      case 'fullScreen':
        final on = content.fullScreen ?? false;
        return box(
          text(
            '${element.text ?? content.text('fullScreen')}: '
            '${content.text(on ? 'on' : 'off')}',
          ),
          onTap: content.onFullScreen,
        );
      case 'saves':
        final saves = content.saves;
        if (saves.isEmpty) {
          return box(text(content.text('noSaves')), dimmed: true);
        }
        return SizedBox(
          width: width,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, label) in saves.indexed) ...[
                if (i > 0) SizedBox(height: (element.gap ?? 0.015) * h),
                ScreenBox(
                  style: style,
                  screenHeight: h,
                  onTap: content.onSaveSlot == null
                      ? null
                      : () => content.onSaveSlot!(i),
                  child: text(label),
                ),
              ],
            ],
          ),
        );
      default:
        final kind = element.kind;
        final disabled = content.disabled.contains(kind);
        return box(
          text(element.text ?? content.text(kind)),
          dimmed: disabled,
          onTap: disabled || content.onButton == null
              ? null
              : () => content.onButton!(kind),
        );
    }
  }

  /// The timer: a track in the background color, the time left in the
  /// text color, running down by the element's mode.
  Widget _timer(double left) {
    final style = element.style;
    final h = screen.height;
    final thickness = (element.thickness ?? style.fontSize * 0.4) * h;
    final bar = Container(
      height: thickness,
      decoration: BoxDecoration(
        color: Color(style.textColor),
        borderRadius: BorderRadius.circular(style.radius * h),
      ),
    );
    final Widget run = switch (element.timerMode) {
      FmvTimerMode.toStart => Align(
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(widthFactor: left, child: bar),
      ),
      FmvTimerMode.toMiddle => Center(
        child: FractionallySizedBox(widthFactor: left, child: bar),
      ),
      // Two halves, each shrinking towards its own end.
      FmvTimerMode.fromMiddle => Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(widthFactor: left, child: bar),
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: FractionallySizedBox(widthFactor: left, child: bar),
            ),
          ),
        ],
      ),
    };
    return SizedBox(
      width: element.width * screen.width,
      child: ScreenBox(
        style: style,
        screenHeight: h,
        child: SizedBox(height: thickness, child: run),
      ),
    );
  }
}

/// A bar filled to [value] (0 to 1); clicking or dragging on it sets it.
class _ValueBar extends StatelessWidget {
  const _ValueBar({
    required this.value,
    required this.color,
    required this.height,
    this.onChanged,
  });

  final double value;
  final Color color;
  final double height;
  final ValueChanged<double>? onChanged;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      void set(Offset local) =>
          onChanged?.call((local.dx / constraints.maxWidth).clamp(0.0, 1.0));
      final radius = BorderRadius.circular(height / 2);
      final bar = Container(
        height: height,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.3),
          borderRadius: radius,
        ),
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: value.clamp(0.0, 1.0),
          child: Container(
            decoration: BoxDecoration(color: color, borderRadius: radius),
          ),
        ),
      );
      if (onChanged == null) return bar;
      return MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          dragStartBehavior: DragStartBehavior.down,
          onTapDown: (d) => set(d.localPosition),
          onHorizontalDragUpdate: (d) => set(d.localPosition),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: height),
            child: bar,
          ),
        ),
      );
    },
  );
}

/// ◀ or ▶ beside a value that steps.
class _Arrow extends StatelessWidget {
  const _Arrow({required this.left, required this.style, this.onTap});

  final bool left;
  final TextStyle style;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final arrow = Text(left ? '◀' : '▶', style: style);
    if (onTap == null) return arrow;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(onTap: onTap, child: arrow),
    );
  }
}
