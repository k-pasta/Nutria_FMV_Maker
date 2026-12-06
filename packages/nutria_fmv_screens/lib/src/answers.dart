// The answers of an answer screen: a list (vertical, horizontal, columns,
// rows) or regions filling the screen (radial).
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';
import 'package:nutria_fmv_screens/src/effects.dart';
import 'package:nutria_fmv_screens/src/screen_box.dart';
import 'package:nutria_fmv_screens/src/screen_content.dart';

/// The answers one under the other (more columns when they don't fit the
/// screen's height) or side by side (more rows when each would get
/// narrower than [kMinAnswerWidth]). A block bigger than the screen is
/// scaled down to fit.
class AnswerList extends StatelessWidget {
  const AnswerList({
    super.key,
    required this.element,
    required this.content,
    required this.screen,
    required this.text,
    this.wiggle,
  });

  final FmvEffect? wiggle;

  final FmvScreenElement element;
  final ScreenContent content;
  final Size screen;
  final Widget Function(String value, {TextStyle? style}) text;

  @override
  Widget build(BuildContext context) {
    final h = screen.height;
    final gap = (element.gap ?? 0.015) * h;
    final answers = content.answers;
    final vertical = element.layout == FmvChoiceLayout.vertical;
    final width = element.width * screen.width;
    final itemWidth = vertical
        ? width
        : math.max(
            kMinAnswerWidth * screen.width,
            (width - (answers.length - 1) * gap) / answers.length,
          );
    Widget drift(int i, Widget child) => switch (wiggle) {
      final w? => WiggleEffect(
        effect: w,
        seed: i,
        screenHeight: h,
        child: child,
      ),
      null => child,
    };
    final items = [
      for (final (i, answer) in answers.indexed)
        drift(
          i,
          SizedBox(
            width: math.min(itemWidth, width),
            child: ScreenBox(
              style: element.style,
              screenHeight: h,
              highlighted: content.picked == i,
              byDefault: content.pickedByDefault,
              focused: content.focused == i && content.picked == null,
              pressed: content.pressed == i,
              onHover: content.onFocus == null || content.picked != null
                  ? null
                  : () => content.onFocus!(i),
              dimmed: _dimmed(content, i),
              onTap: content.onAnswer == null || !_canPick(content, i)
                  ? null
                  : () => content.onAnswer!(i),
              child: _withVotes(
                content,
                i,
                text(answer),
                color: Color(element.style.textColor),
                screenHeight: h,
                label: (value) => text(
                  value,
                  style: TextStyle(
                    fontSize: element.style.fontSize * h * 0.6,
                    color: Color(element.style.textColor),
                    height: 1.2,
                  ),
                ),
              ),
            ),
          ),
        ),
    ];
    final Widget block = vertical
        // Wraps into another column at 90% of the screen's height.
        ? ConstrainedBox(
            constraints: BoxConstraints(maxHeight: h * 0.9),
            child: Wrap(
              direction: Axis.vertical,
              spacing: gap,
              runSpacing: gap,
              children: items,
            ),
          )
        : SizedBox(
            width: width,
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: gap,
              runSpacing: gap,
              children: items,
            ),
          );
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: screen.width * kMaxAnswerBlock,
        maxHeight: h * kMaxAnswerBlock,
      ),
      child: FittedBox(fit: BoxFit.scaleDown, child: block),
    );
  }
}

/// Answers that split the whole screen: columns, rows or a pie. The whole
/// part of an answer is clickable, and lights up under the mouse.
class FullScreenAnswers extends StatefulWidget {
  const FullScreenAnswers({
    super.key,
    required this.element,
    required this.content,
    required this.screen,
    required this.textStyle,
    this.wiggle,
  });

  final FmvScreenElement element;
  final ScreenContent content;
  final Size screen;
  final TextStyle textStyle;

  /// Makes each label drift on its own, or `null`.
  final FmvEffect? wiggle;

  @override
  State<FullScreenAnswers> createState() => _FullScreenAnswersState();
}

class _FullScreenAnswersState extends State<FullScreenAnswers> {
  int? _hovered;
  int? _held;

  int? _indexAt(Offset local, List<FmvChoiceRegion> regions) {
    final size = widget.screen;
    final x = local.dx / size.width;
    final y = local.dy / size.height;
    if (widget.element.layout == FmvChoiceLayout.radial) {
      return fmvRadialIndexAt(
        x,
        y,
        regions.length,
        aspect: size.width / size.height,
        rotation: widget.element.rotation,
      );
    }
    for (final (i, r) in regions.indexed) {
      if (x >= r.left &&
          x <= r.left + r.width &&
          y >= r.top &&
          y <= r.top + r.height) {
        return i;
      }
    }
    return null;
  }

  Widget _drift(int i, Widget child) => switch (widget.wiggle) {
    final w? => WiggleEffect(
      effect: w,
      seed: i,
      screenHeight: widget.screen.height,
      child: child,
    ),
    null => child,
  };

  @override
  Widget build(BuildContext context) {
    final element = widget.element;
    final content = widget.content;
    final size = widget.screen;
    final style = element.style;
    final h = size.height;
    final answers = content.answers;
    final regions = fmvChoiceRegions(
      element.layout,
      answers.length,
      aspect: size.width / size.height,
      rotation: element.rotation,
    );
    final sharedFocus = content.onFocus;
    final lit =
        content.picked ??
        content.pressed ??
        _held ??
        content.focused ??
        (sharedFocus == null ? _hovered : null);
    final pressed = content.picked == null ? content.pressed ?? _held : null;
    final onAnswer = content.onAnswer;
    final labelWidth = switch (element.layout) {
      FmvChoiceLayout.columns => size.width / answers.length * 0.85,
      FmvChoiceLayout.rows => size.width * element.width,
      _ => size.width * math.min(element.width, 0.3),
    };
    Widget painted = CustomPaint(
      size: size,
      painter: _RegionsPainter(
        regions: regions,
        radial: element.layout == FmvChoiceLayout.radial,
        fill: Color(style.backgroundColor),
        opacity: style.backgroundOpacity,
        lit: lit,
        boost: pressed != null ? 0.4 : 0.25,
        outline: content.picked == null ? content.focused : null,
        line: Color(style.textColor).withValues(alpha: 0.35),
      ),
    );
    if (content.picked != null && content.pickedByDefault) {
      painted = Blink(child: painted);
    }
    if (style.blur > 0) {
      painted = BackdropFilter(
        filter: ui.ImageFilter.blur(
          sigmaX: style.blur * h,
          sigmaY: style.blur * h,
        ),
        child: painted,
      );
    }
    final stack = Stack(
      children: [
        Positioned.fill(child: painted),
        for (final (i, r) in regions.indexed)
          Positioned(
            left: r.labelX * size.width - labelWidth / 2,
            width: labelWidth,
            top: r.labelY * h,
            child: FractionalTranslation(
              translation: const Offset(0, -0.5),
              child: IgnorePointer(
                child: _drift(
                  i,
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 150),
                    opacity: _dimmed(content, i) ? 0.45 : 1,
                    child: Padding(
                      padding: EdgeInsets.all(style.padding * h),
                      child: _withVotes(
                        content,
                        i,
                        Text.rich(
                          markdownSpan(
                            content.show(answers[i]),
                            widget.textStyle,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        color: Color(style.textColor),
                        screenHeight: h,
                        label: (value) => Text(
                          value,
                          style: widget.textStyle.copyWith(
                            fontSize: (widget.textStyle.fontSize ?? 16) * 0.6,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
    if (onAnswer == null) return stack;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onHover: (e) {
        final i = _indexAt(e.localPosition, regions);
        if (sharedFocus != null) {
          if (i != null && content.picked == null) sharedFocus(i);
        } else if (i != _hovered) {
          setState(() => _hovered = i);
        }
      },
      onExit: (_) => setState(() => _hovered = null),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (d) =>
            setState(() => _held = _indexAt(d.localPosition, regions)),
        onTapCancel: () => setState(() => _held = null),
        onTapUp: (d) {
          setState(() => _held = null);
          if (_indexAt(d.localPosition, regions) case final i?
              when _canPick(content, i)) {
            onAnswer(i);
          }
        },
        child: stack,
      ),
    );
  }
}

/// Whether answer [index] is drawn faded: another one is picked, or it
/// isn't among the tied answers left to pick from.
bool _dimmed(ScreenContent content, int index) =>
    (content.picked != null && content.picked != index) ||
    (content.picked == null && !_canPick(content, index));

bool _canPick(ScreenContent content, int index) =>
    content.votable?.contains(index) ?? true;

/// [answer] with its share of the audience's votes under it, if they vote.
Widget _withVotes(
  ScreenContent content,
  int index,
  Widget answer, {
  required Color color,
  required double screenHeight,
  required Widget Function(String value) label,
}) {
  final share = content.voteShare(index);
  if (share == null) return answer;
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      answer,
      SizedBox(height: screenHeight * 0.008),
      VoteMeter(
        share: share,
        count: content.votes![index],
        color: color,
        height: screenHeight * 0.008,
        label: label,
      ),
    ],
  );
}

/// An answer's share of the votes: a bar that grows as votes come in, and
/// its percentage.
class VoteMeter extends StatelessWidget {
  const VoteMeter({
    super.key,
    required this.share,
    required this.count,
    required this.color,
    required this.height,
    required this.label,
  });

  /// 0 to 1.
  final double share;
  final int count;
  final Color color;
  final double height;
  final Widget Function(String value) label;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(height / 2);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: height * 18,
          height: height,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.25),
              borderRadius: radius,
            ),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: share.clamp(0.0, 1.0)),
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
              builder: (context, value, _) => FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: value,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: color, borderRadius: radius),
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: height * 1.5),
        label('${(share * 100).round()}%'),
      ],
    );
  }
}

class _RegionsPainter extends CustomPainter {
  const _RegionsPainter({
    required this.regions,
    required this.radial,
    required this.fill,
    required this.opacity,
    required this.lit,
    required this.line,
    this.boost = 0.25,
    this.outline,
  });

  final List<FmvChoiceRegion> regions;
  final bool radial;
  final Color fill;
  final double opacity;
  final int? lit;
  final Color line;

  /// How much more opaque the lit part is.
  final double boost;

  /// The part outlined (highlighted by the keys).
  final int? outline;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = line
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, size.height / 400);
    final center = size.center(Offset.zero);
    // Far enough to reach every corner.
    final reach = size.longestSide;
    for (final (i, r) in regions.indexed) {
      final paint = Paint()
        ..color = fill.withValues(
          alpha: (opacity + (i == lit ? boost : 0)).clamp(0.0, 1.0),
        );
      final edge = Paint()
        ..color = line.withValues(alpha: 1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(2, size.height / 200);
      if (radial) {
        final path = Path()..moveTo(center.dx, center.dy);
        if (regions.length == 1) {
          path.addRect(Offset.zero & size);
        } else {
          // Angles are clockwise from straight up; Flutter's from the right.
          path.arcTo(
            Rect.fromCircle(center: center, radius: reach),
            r.startAngle! - math.pi / 2,
            r.sweepAngle!,
            false,
          );
          path.close();
        }
        canvas.save();
        canvas.clipRect(Offset.zero & size);
        canvas.drawPath(path, paint);
        if (i == outline) canvas.drawPath(path, edge);
        if (regions.length > 1) {
          final a = r.startAngle! - math.pi / 2;
          canvas.drawLine(
            center,
            center + Offset(math.cos(a), math.sin(a)) * reach,
            stroke,
          );
        }
        canvas.restore();
      } else {
        final rect = Rect.fromLTWH(
          r.left * size.width,
          r.top * size.height,
          r.width * size.width,
          r.height * size.height,
        );
        canvas.drawRect(rect, paint);
        if (i == outline) {
          canvas.drawRect(rect.deflate(edge.strokeWidth / 2), edge);
        }
        if (i > 0) {
          if (r.top == 0) {
            canvas.drawLine(rect.topLeft, rect.bottomLeft, stroke);
          } else {
            canvas.drawLine(rect.topLeft, rect.topRight, stroke);
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(_RegionsPainter old) =>
      old.regions != regions ||
      old.lit != lit ||
      old.boost != boost ||
      old.outline != outline ||
      old.fill != fill ||
      old.opacity != opacity ||
      old.line != line ||
      old.radial != radial;
}
