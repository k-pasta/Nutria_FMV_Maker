// The designer's own setting rows (percentages, seconds, an effect's
// speed), and the labels of the protocol's enums.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/core/document/screen.dart';
import 'package:nutria_fmv_maker/features/project_settings/widgets/setting_rows.dart';
import 'package:nutria_fmv_maker/features/screens/providers/screen_editor.dart';
import 'package:nutria_fmv_maker/l10n/generated/app_localizations.dart';
import 'package:nutria_fmv_maker/ui/theme/app_theme.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_slider.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_text.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';

/// Colors offered for text and backgrounds (ARGB).
const kScreenPalette = [
  0xFFFFFFFF,
  0xFFBDBDBD,
  0xFF616161,
  0xFF000000,
  0xFFFF4E6A,
  0xFFFFAE4D,
  0xFF33D56A,
  0xFF4DA5FF,
  0xFFA47BFF,
];

/// The name of answer layout [layout].
String choiceLayoutLabel(FmvChoiceLayout layout, AppLocalizations t) =>
    switch (layout) {
      FmvChoiceLayout.vertical => t.screenLayoutVertical,
      FmvChoiceLayout.horizontal => t.screenLayoutHorizontal,
      FmvChoiceLayout.columns => t.screenLayoutColumns,
      FmvChoiceLayout.rows => t.screenLayoutRows,
      FmvChoiceLayout.radial => t.screenLayoutRadial,
    };

/// The icon of answer layout [layout].
IconData choiceLayoutIcon(FmvChoiceLayout layout) => switch (layout) {
  FmvChoiceLayout.vertical => Icons.view_agenda,
  FmvChoiceLayout.horizontal => Icons.view_week,
  FmvChoiceLayout.columns => Icons.vertical_split,
  FmvChoiceLayout.rows => Icons.horizontal_split,
  FmvChoiceLayout.radial => Icons.pie_chart,
};

/// The name of entrance [e].
String entranceLabel(FmvScreenEntrance e, AppLocalizations t) => switch (e) {
  FmvScreenEntrance.fade => t.screenEntranceFade,
  FmvScreenEntrance.slideUp => t.screenEntranceSlideUp,
  FmvScreenEntrance.zoom => t.screenEntranceZoom,
};

/// The name of effect [e].
String effectLabel(FmvScreenEffect e, AppLocalizations t) => switch (e) {
  FmvScreenEffect.none => t.screenEffectNone,
  FmvScreenEffect.darken => t.screenEffectDarken,
  FmvScreenEffect.blur => t.screenEffectBlur,
  FmvScreenEffect.vignette => t.screenEffectVignette,
  FmvScreenEffect.glitch => t.screenEffectGlitch,
  FmvScreenEffect.pulse => t.screenEffectPulse,
  FmvScreenEffect.wiggle => t.screenEffectWiggle,
};

/// The name of timer mode [mode].
String timerModeLabel(FmvTimerMode mode, AppLocalizations t) => switch (mode) {
  FmvTimerMode.toStart => t.screenTimerToStart,
  FmvTimerMode.toMiddle => t.screenTimerToMiddle,
  FmvTimerMode.fromMiddle => t.screenTimerFromMiddle,
};

/// [v] (a fraction) as a percentage number, with one decimal when it has
/// one ("4.5").
String _percent(double v) {
  final tenths = (v * 1000).round();
  return tenths % 10 == 0 ? '${tenths ~/ 10}' : '${tenths / 10}';
}

/// A number setting shown as a percentage ([value] is a fraction of the
/// screen's height or width, or an opacity), stepped by [step] and kept
/// within [min] and [max].
class FractionRow extends StatelessWidget {
  const FractionRow({
    super.key,
    required this.label,
    required this.value,
    required this.step,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double step;
  final double min;
  final double max;
  final MergedChange<double> onChanged;

  @override
  Widget build(BuildContext context) {
    double clamp(double v) => v.clamp(min, max).toDouble();
    return NumberRow(
      label: label,
      text: _percent(value),
      decimals: true,
      onStep: (d) => onChanged(clamp(value + d * step)),
      onTyped: (v, {mergeKey}) => onChanged(clamp(v / 100), mergeKey: mergeKey),
    );
  }
}

/// A duration in seconds ([ms] in milliseconds, up to ten seconds), stepped
/// a tenth of a second.
class SecondsRow extends StatelessWidget {
  const SecondsRow({
    super.key,
    required this.label,
    required this.ms,
    required this.onChanged,
  });

  final String label;
  final int ms;
  final MergedChange<int> onChanged;

  @override
  Widget build(BuildContext context) {
    int clamp(num v) => v.round().clamp(0, 10000);
    return NumberRow(
      label: label,
      text: (ms / 1000).toStringAsFixed(1),
      decimals: true,
      onStep: (d) => onChanged(clamp(ms + d * 100)),
      onTyped: (v, {mergeKey}) =>
          onChanged(clamp(v * 1000), mergeKey: mergeKey),
    );
  }
}

/// The speed of [effect] (breathing, wiggling, a vignette's beat), in beats
/// per minute, on a slider; a drag is one undo step.
class EffectSpeedRow extends ConsumerStatefulWidget {
  const EffectSpeedRow({super.key, required this.effect});

  final ScreenEffect effect;

  @override
  ConsumerState<EffectSpeedRow> createState() => _EffectSpeedRowState();
}

class _EffectSpeedRowState extends ConsumerState<EffectSpeedRow> {
  /// The drag going on: its changes are one undo step.
  Object? _drag;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final t = AppLocalizations.of(context);
    final screenEditor = ref.read(screenEditorProvider);
    final effect = widget.effect;
    final bpm = (effect.bpm ?? FmvEffect.defaultBpm(effect.type))
        .clamp(FmvEffect.minBpm, FmvEffect.maxBpm)
        .toDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NutriaText(
          text: t.screenEffectSpeed(bpm.round()),
          state: NutriaTextState.inactive,
        ),
        SizedBox(height: theme.dPanelPadding / 2),
        NutriaSlider(
          value: bpm - FmvEffect.minBpm,
          max: FmvEffect.maxBpm - FmvEffect.minBpm,
          onChanged: (v) {
            _drag ??= Object();
            screenEditor.editEffect(
              effect.id,
              (e) => e.copyWith(bpm: (v + FmvEffect.minBpm).roundToDouble()),
              mergeKey: _drag,
            );
          },
          onChangeEnd: (_) => _drag = null,
        ),
      ],
    );
  }
}
