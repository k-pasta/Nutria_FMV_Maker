// Draws a designed screen: elements at fractions of the screen, sized by
// its height, in their styles. The Maker's designer and the Player both use
// it, so what the author designs is what the viewer sees.
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';
import 'package:nutria_fmv_screens/src/effects.dart';
import 'package:nutria_fmv_screens/src/element_view.dart';
import 'package:nutria_fmv_screens/src/fonts.dart';
import 'package:nutria_fmv_screens/src/screen_content.dart';

/// Wraps the drawing of element [index] ([element]) of a screen, e.g. to
/// select and drag it in the designer.
typedef ScreenElementDecorator =
    Widget Function(int index, FmvScreenElement element, Widget child);

/// [screen] filling the space it's given (the Player's window, or the
/// designer's stage).
class ScreenView extends StatelessWidget {
  const ScreenView({
    super.key,
    required this.screen,
    required this.content,
    this.background,
    this.fontFamilyOf,
    this.imageOf,
    this.decorate,
    this.visibility = 1,
    this.animate = true,
  });

  final FmvMenuScreen screen;
  final ScreenContent content;

  /// Drawn behind everything (the screen's image or video); `null` for
  /// nothing.
  final Widget? background;

  /// The family a font file (a style's `font`) is loaded under, or `null`
  /// while it isn't (the text then uses the style's built-in font).
  final String? Function(String path)? fontFamilyOf;

  /// The picture of an "image" element (its `image` path), filling the
  /// width it's given at its own proportions; `null` draws none.
  final Widget Function(String path)? imageOf;

  /// See [ScreenElementDecorator].
  final ScreenElementDecorator? decorate;

  /// How far the screen has come in, 0 (not at all) to 1: drives its
  /// entrance (and, backwards, its fade-out) and the strength of its effect.
  final double visibility;

  /// Whether lasting animations (the pulse effect) run; the designer's
  /// stage draws them still.
  final bool animate;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final size = constraints.biggest;
      final h = size.height;
      final v = visibility.clamp(0.0, 1.0);
      final blur = screen.effect(FmvScreenEffect.blur);
      final darken = screen.effect(FmvScreenEffect.darken);
      final vignette = screen.effect(FmvScreenEffect.vignette);
      final glitch = screen.effect(FmvScreenEffect.glitch);
      final pulse = screen.effect(FmvScreenEffect.pulse);
      final wiggle = animate ? screen.effect(FmvScreenEffect.wiggle) : null;
      // The effects on what's behind (the video, under answers), in a fixed
      // order: blur, darken, vignette, glitch (see kFmvEffectOrder). At an
      // amount of 0.5 each looks as it did when a screen had one effect.
      final layers = <Widget>[
        if (blur != null)
          Positioned.fill(
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(
                sigmaX: 0.024 * h * blur.amount * v,
                sigmaY: 0.024 * h * blur.amount * v,
              ),
              child: const SizedBox.expand(),
            ),
          ),
        if (darken != null)
          Positioned.fill(
            child: ColoredBox(
              color: Color.fromRGBO(0, 0, 0, 0.9 * darken.amount * v),
            ),
          ),
        if (vignette != null)
          Positioned.fill(
            child: VignetteEffect(
              effect: vignette,
              visibility: v,
              animate: animate,
            ),
          ),
        if (glitch != null && animate && v > 0)
          Positioned.fill(child: GlitchEffect(amount: glitch.amount)),
        if (background case final background?)
          Positioned.fill(
            child: Opacity(opacity: v, child: background),
          ),
      ];
      final children = <Widget>[];
      // Answers that fill the screen go first, behind the question and the
      // rest, which stay readable (and clickable) on top of them.
      bool fills(FmvScreenElement e) =>
          e.kind == 'choices' && e.layout.fillsScreen;
      final ordered = [
        for (final (i, e) in screen.elements.indexed)
          if (fills(e)) (i, e),
        for (final (i, e) in screen.elements.indexed)
          if (!fills(e)) (i, e),
      ];
      for (final (i, element) in ordered) {
        if (!_shows(element)) continue;
        Widget decorated(Widget child) =>
            decorate == null ? child : decorate!(i, element, child);
        final view = ElementView(
          element: element,
          screen: size,
          content: content,
          fontFamilyOf: fontFamilyOf,
          imageOf: imageOf,
          wiggle: wiggle,
        );
        if (element.kind == 'choices' && element.layout.fillsScreen) {
          children.add(Positioned.fill(child: decorated(view)));
        } else {
          children.add(
            Positioned(
              left: element.x * size.width,
              top: element.y * h,
              child: FractionalTranslation(
                translation: const Offset(-0.5, -0.5),
                child: decorated(view),
              ),
            ),
          );
        }
      }
      Widget elements = Stack(children: children);
      if (pulse != null && animate) {
        elements = BreatheEffect(effect: pulse, child: elements);
      }
      // The entrance: fading, and rising or growing, as the screen comes in.
      elements = Opacity(
        opacity: v,
        child: switch (screen.entrance) {
          FmvScreenEntrance.fade => elements,
          FmvScreenEntrance.slideUp => Transform.translate(
            offset: Offset(0, (1 - v) * 0.04 * h),
            child: elements,
          ),
          FmvScreenEntrance.zoom => Transform.scale(
            scale: 0.94 + 0.06 * v,
            child: elements,
          ),
        },
      );
      // A plain default text style: drawn outside a Material (a preview
      // window), text would otherwise get Flutter's "no style" underline.
      return DefaultTextStyle(
        style: const TextStyle(),
        child: ClipRect(
          child: Stack(
            children: [
              ...layers,
              Positioned.fill(child: elements),
            ],
          ),
        ),
      );
    },
  );

  bool _shows(FmvScreenElement element) {
    if (content.showEmpty) return true;
    return switch (element.kind) {
      'question' => content.question?.trim().isNotEmpty ?? false,
      'choices' => content.answers.isNotEmpty,
      'timer' => content.timeLeft != null,
      'title' => content.title?.trim().isNotEmpty ?? false,
      'description' => content.description?.trim().isNotEmpty ?? false,
      'volume' => content.volume != null,
      'subtitles' => content.subtitles != null,
      'fullScreen' => content.fullScreen != null,
      'saves' => true,
      'text' => element.text?.trim().isNotEmpty ?? false,
      'image' => element.image != null && imageOf != null,
      'caption' => content.caption?.trim().isNotEmpty ?? false,
      final kind => kScreenButtonKinds.contains(kind),
    };
  }
}

/// The text style of [style] on a screen [h] high.
TextStyle screenTextStyle(
  FmvScreenStyle style,
  double h, {
  String? Function(String path)? fontFamilyOf,
}) {
  final base = TextStyle(
    fontSize: style.fontSize * h,
    fontWeight: style.bold ? FontWeight.bold : FontWeight.normal,
    color: Color(style.textColor),
    height: 1.2,
  );
  final file = switch (style.font) {
    final path? => fontFamilyOf?.call(path),
    null => null,
  };
  if (file != null) return base.copyWith(fontFamily: file);
  if (style.fontFamily case final name?) return builtInFontStyle(name, base);
  return base;
}
