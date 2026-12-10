// Single-style text in the app's font, sized and colored from the theme.
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/ui/theme/app_theme.dart';

/// Which theme color the text uses.
enum NutriaTextState {
  normal,
  accented,
  inactive,

  /// On an accent-filled button.
  onAccent,

  /// In the accent color, for something wrong (e.g. a missing file).
  error,

  /// In the accent color, for a changed value (e.g. a node's override).
  highlighted,
}

/// Weight of regular [NutriaText]: Light, a little thicker than the font's
/// thinnest so labels and menus stay easy to read, without looking bold.
const double kNormalTextWeight = 300;

/// Weight and slant of a [NutriaText].
enum NutriaTextStyle { normal, bold, italic, boldItalic }

/// Text in the app's font, colored from the theme. Ellipsizes past [maxLines].
class NutriaText extends StatelessWidget {
  const NutriaText({
    required this.text,
    this.state = NutriaTextState.normal,
    this.textStyle = NutriaTextStyle.normal,
    this.maxLines = 1,
    this.textAlign = TextAlign.left,
    this.sizeMultiplier = 1.0,
    this.spans,
    super.key,
  });

  final String text;

  /// [text] in pieces of their own color (e.g. an expression's); the rest
  /// of the style is the same.
  final List<InlineSpan>? spans;
  final NutriaTextState state;
  final NutriaTextStyle textStyle;
  final int maxLines;
  final TextAlign textAlign;

  /// Scales the theme's base text size.
  final double sizeMultiplier;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final bold =
        textStyle == NutriaTextStyle.bold ||
        textStyle == NutriaTextStyle.boldItalic;
    final italic =
        textStyle == NutriaTextStyle.italic ||
        textStyle == NutriaTextStyle.boldItalic;
    final spans = this.spans;
    return Text.rich(
      spans == null ? TextSpan(text: text) : TextSpan(children: spans),
      textAlign: textAlign,
      softWrap: false,
      overflow: TextOverflow.ellipsis,
      maxLines: maxLines,
      style: TextStyle(
        height: 1.0,
        color: switch (state) {
          NutriaTextState.accented => theme.cTextActive,
          NutriaTextState.inactive => theme.cTextInactive,
          NutriaTextState.error || NutriaTextState.highlighted => theme.cAccent,
          NutriaTextState.normal => theme.cText,
          NutriaTextState.onAccent => theme.cOnAccent,
        },
        fontSize: theme.dTextHeight * sizeMultiplier,
        fontFamily: 'SourceSans',
        fontVariations: [FontVariation('wght', bold ? 700 : kNormalTextWeight)],
        fontStyle: italic ? FontStyle.italic : FontStyle.normal,
      ),
    );
  }
}
