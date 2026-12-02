// The designer's setting rows, shared by the screen settings and the
// element and style inspectors: percentages, seconds, a choice among
// values, an effect's speed, and the labels of the protocol's enums.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/core/document/screen.dart';
import 'package:nutria_fmv_maker/features/project/providers/graph_editor.dart';
import 'package:nutria_fmv_maker/features/screens/providers/screen_editor.dart';
import 'package:nutria_fmv_maker/features/shell/providers/overlay_provider.dart';
import 'package:nutria_fmv_maker/l10n/generated/app_localizations.dart';
import 'package:nutria_fmv_maker/ui/theme/app_theme.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_context_menu.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_number_field.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_setting_row.dart';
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

/// Changes a value; typed changes pass the typing session's [mergeKey], so
/// one session is one undo step.
typedef MergedChange<T> = void Function(T value, {Object? mergeKey});

/// A number setting shown as a percentage ([value] is a fraction of the
/// screen's height or width, or an opacity): typed, stepped by [step] with
/// the arrows, or dragged (one undo step per drag), kept within [min] and
/// [max].
class FractionRow extends ConsumerStatefulWidget {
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
  ConsumerState<FractionRow> createState() => _FractionRowState();
}

class _FractionRowState extends ConsumerState<FractionRow> {
  Object _typing = Object();

  double _clamp(double v) => v.clamp(widget.min, widget.max).toDouble();

  @override
  Widget build(BuildContext context) {
    final editor = ref.read(graphEditorProvider);
    return NutriaSettingRow(
      label: widget.label,
      value: '',
      field: NutriaNumberField(
        text: _percent(widget.value),
        decimals: true,
        onStep: (d) => widget.onChanged(_clamp(widget.value + d * widget.step)),
        onDragStart: editor.beginValueDrag,
        onDragEnd: editor.endValueDrag,
        onFocusChanged: (f) {
          if (f) _typing = Object();
        },
        onChanged: (text) {
          final typed = NutriaNumberField.parse(text);
          if (typed != null) {
            widget.onChanged(_clamp(typed / 100), mergeKey: _typing);
          }
        },
      ),
    );
  }
}

/// A duration in seconds ([ms] in milliseconds, up to ten seconds): typed,
/// stepped a tenth of a second, or dragged.
class SecondsRow extends ConsumerStatefulWidget {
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
  ConsumerState<SecondsRow> createState() => _SecondsRowState();
}

class _SecondsRowState extends ConsumerState<SecondsRow> {
  Object _typing = Object();

  static int _clamp(num v) => v.round().clamp(0, 10000);

  @override
  Widget build(BuildContext context) {
    final editor = ref.read(graphEditorProvider);
    return NutriaSettingRow(
      label: widget.label,
      value: '',
      field: NutriaNumberField(
        text: (widget.ms / 1000).toStringAsFixed(1),
        decimals: true,
        onStep: (d) => widget.onChanged(_clamp(widget.ms + d * 100)),
        onDragStart: editor.beginValueDrag,
        onDragEnd: editor.endValueDrag,
        onFocusChanged: (f) {
          if (f) _typing = Object();
        },
        onChanged: (text) {
          final seconds = NutriaNumberField.parse(text);
          if (seconds != null) {
            widget.onChanged(_clamp(seconds * 1000), mergeKey: _typing);
          }
        },
      ),
    );
  }
}

/// A row stepping through [values] with its arrows, with all of them on
/// right-click.
class ChoiceRow<T> extends ConsumerWidget {
  const ChoiceRow({
    super.key,
    required this.label,
    required this.values,
    required this.current,
    required this.name,
    required this.onPicked,
  });

  final String label;
  final List<T> values;
  final T current;
  final String Function(T value) name;
  final ValueChanged<T> onPicked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    T step(int d) => values[(values.indexOf(current) + d) % values.length];
    return NutriaSettingRow(
      label: label,
      value: name(current),
      onPrevious: () => onPicked(step(-1)),
      onNext: () => onPicked(step(1)),
      options: [
        for (final v in values)
          NutriaContextMenuItem(
            icon: v == current ? Icons.check : Icons.circle_outlined,
            label: name(v),
            onSelected: () => onPicked(v),
          ),
      ],
      onOptionsOpenChanged: ref
          .read(overlayProvider.notifier)
          .setContextMenuOpen,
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

/// [rows] one under the other, a panel padding apart.
class SpacedRows extends StatelessWidget {
  const SpacedRows({super.key, required this.rows});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final gap = SizedBox(height: context.appTheme.dPanelPadding);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, row) in rows.indexed) ...[if (i > 0) gap, row],
      ],
    );
  }
}
