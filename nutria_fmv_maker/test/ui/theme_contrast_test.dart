// Keeps the themes readable: surfaces that sit on each other must be told
// apart, and text must be legible on all of them (WCAG contrast ratios).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/ui/theme/app_theme.dart';
import 'package:nutria_fmv_maker/ui/theme/app_theme_presets.dart';

/// WCAG contrast ratio of [a] and [b] (1 to 21). Translucent colors are
/// first composited onto [over].
double contrast(Color a, Color b, {Color? over}) {
  Color flat(Color c) =>
      over == null || c.a == 1 ? c : Color.alphaBlend(c, over);
  final la = flat(a).computeLuminance();
  final lb = flat(b).computeLuminance();
  final (hi, lo) = la > lb ? (la, lb) : (lb, la);
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  const themes = {'dark': kDarkTheme, 'light': kLightTheme};

  for (final MapEntry(key: name, value: t) in themes.entries) {
    group('$name theme', () {
      // Themes with elevation separate buttons and fields from what they sit
      // on with a shadow, so their fills may be closer.
      final controls = t.dElevation > 0 ? 1.05 : 1.3;
      // Nodes in those themes are raised by a shadow too.
      final nodes = t.dElevation > 0 ? 1.25 : 1.5;
      // (what, foreground, background, minimum)
      final pairs = <(String, Color, Color, double)>[
        ('nodes on the canvas', t.cCard, t.cBackground, nodes),
        ('panels next to the canvas', t.cPanel, t.cBackground, 1.2),
        ('buttons on nodes', t.cButton, t.cCard, controls),
        ('buttons on lit nodes', t.cButton, t.cCardHovered, controls),
        ('buttons on panels', t.cButton, t.cPanel, controls),
        ('text fields on nodes', t.cTextField, t.cCard, controls),
        ('grid dots', t.cBackgroundDots, t.cBackground, 1.2),
        for (final (surface, color) in [
          ('canvas', t.cBackground),
          ('panel', t.cPanel),
          ('node', t.cCard),
          ('button', t.cButton),
          ('text field', t.cTextField),
        ]) ...[
          ('text on $surface', t.cText, color, 4.5),
          ('emphasized text on $surface', t.cTextActive, color, 4.5),
          ('placeholder text on $surface', t.cTextInactive, color, 3.0),
        ],
        // Expressions are read in fields and on answer condition cards.
        for (final (kind, color) in [
          ('variables', t.cCodeVariable),
          ('signs', t.cCodeOperator),
          ('numbers', t.cCodeNumber),
          ('texts', t.cCodeText),
          ('functions', t.cCodeFunction),
        ]) ...[
          ('$kind in an expression field', color, t.cTextField, 4.5),
          (
            '$kind in a focused expression field',
            color,
            t.cTextFieldActive,
            4.5,
          ),
          ('$kind on a condition card', color, t.cCard, 4.5),
        ],
        for (final (i, swatch) in t.cSwatches.indexed)
          (
            'node color $i on the canvas (knots, lines)',
            swatch,
            t.cBackground,
            3.0,
          ),
      ];
      for (final (what, fg, bg, minimum) in pairs) {
        test('$what: at least $minimum:1', () {
          expect(contrast(fg, bg, over: bg), greaterThanOrEqualTo(minimum));
        });
      }
    });
  }

  // The grid helps placing nodes but must not distract from them.
  for (final MapEntry(key: name, value: t) in themes.entries) {
    test('$name theme: grid dots stay faint (under 1.6:1)', () {
      expect(contrast(t.cBackgroundDots, t.cBackground), lessThan(1.6));
    });
  }

  test('the dark theme has no black node color', () {
    for (final swatch in kDarkTheme.cSwatches) {
      expect(swatch.computeLuminance(), greaterThan(0.05));
    }
  });

  test('a node color index wraps around the theme\'s colors', () {
    const theme = AppTheme(cSwatches: [Color(0xff000001), Color(0xff000002)]);
    expect(theme.swatch(3), const Color(0xff000002));
  });
}
