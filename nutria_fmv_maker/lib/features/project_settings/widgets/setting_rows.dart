// The editor's setting rows, used by every panel: a choice among values, a
// yes/no, a number, and one picked from a searchable list.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/features/project/providers/graph_editor.dart';
import 'package:nutria_fmv_maker/features/shell/providers/overlay_provider.dart';
import 'package:nutria_fmv_maker/l10n/generated/app_localizations.dart';
import 'package:nutria_fmv_maker/ui/theme/app_theme.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_context_menu.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_number_field.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_search_menu.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_setting_row.dart';

/// Changes a value; typed changes pass the typing session's [mergeKey], so
/// one session is one undo step.
typedef MergedChange<T> = void Function(T value, {Object? mergeKey});

/// A right-click menu of every value, the [current] one checked.
List<NutriaContextMenuItem> optionsMenu<T>(
  List<T> values,
  T current,
  String Function(T value) name,
  void Function(T value) onPicked,
) => [
  for (final value in values)
    NutriaContextMenuItem(
      icon: value == current ? Icons.check : Icons.circle_outlined,
      label: name(value),
      onSelected: () => onPicked(value),
    ),
];

/// A setting with a list of [values]: its arrows step through them (round
/// and round), or with [oneButton] a click goes to the next; right-click
/// lists them all. With [onReset] (an override), it's accented.
class ChoiceRow<T> extends ConsumerWidget {
  const ChoiceRow({
    super.key,
    required this.label,
    required this.values,
    required this.current,
    required this.name,
    required this.onPicked,
    this.onStep,
    this.oneButton = false,
    this.onReset,
  });

  final String label;
  final List<T> values;
  final T current;
  final String Function(T value) name;
  final void Function(T value) onPicked;

  /// Steps some other way than round and round.
  final ValueChanged<int>? onStep;
  final bool oneButton;
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void step(int direction) {
      if (onStep case final onStep?) return onStep(direction);
      onPicked(values[(values.indexOf(current) + direction) % values.length]);
    }

    return NutriaSettingRow(
      label: label,
      value: name(current),
      isAccented: onReset != null,
      onReset: onReset,
      resetTooltip: AppLocalizations.of(context).tooltipResetOverride,
      onTap: oneButton ? () => step(1) : null,
      onPrevious: oneButton ? null : () => step(-1),
      onNext: oneButton ? null : () => step(1),
      options: optionsMenu(values, current, name, onPicked),
      onOptionsOpenChanged: ref
          .read(overlayProvider.notifier)
          .setContextMenuOpen,
    );
  }
}

/// A yes/no setting: a click flips it.
class SwitchRow extends StatelessWidget {
  const SwitchRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.onReset,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return ChoiceRow<bool>(
      label: label,
      values: const [true, false],
      current: value,
      name: (v) => v ? t.essentialsYes : t.essentialsNo,
      onPicked: (v) {
        if (v != value) onChanged(v);
      },
      oneButton: true,
      onReset: onReset,
    );
  }
}

/// A number setting: typed ([onTyped], one undo step per typing session),
/// stepped with the arrows or dragged (one undo step per drag).
class NumberRow extends ConsumerStatefulWidget {
  const NumberRow({
    super.key,
    required this.label,
    required this.text,
    required this.onStep,
    required this.onTyped,
    this.decimals = false,
    this.options,
    this.onReset,
  });

  final String label;

  /// The number as the field shows it.
  final String text;
  final ValueChanged<int> onStep;
  final MergedChange<double> onTyped;
  final bool decimals;

  /// Values offered on right-click.
  final List<NutriaContextMenuItem>? options;
  final VoidCallback? onReset;

  @override
  ConsumerState<NumberRow> createState() => _NumberRowState();
}

class _NumberRowState extends ConsumerState<NumberRow> {
  Object _typing = Object();

  @override
  Widget build(BuildContext context) {
    final editor = ref.read(graphEditorProvider);
    return NutriaSettingRow(
      label: widget.label,
      value: '',
      isAccented: widget.onReset != null,
      onReset: widget.onReset,
      resetTooltip: AppLocalizations.of(context).tooltipResetOverride,
      field: NutriaNumberField(
        text: widget.text,
        decimals: widget.decimals,
        isAccented: widget.onReset != null,
        onStep: widget.onStep,
        onDragStart: editor.beginValueDrag,
        onDragEnd: editor.endValueDrag,
        onFocusChanged: (focused) {
          if (focused) _typing = Object();
        },
        onChanged: (text) {
          if (NutriaNumberField.parse(text) case final value?) {
            widget.onTyped(value, mergeKey: _typing);
          }
        },
      ),
      options: widget.options,
      onOptionsOpenChanged: ref
          .read(overlayProvider.notifier)
          .setContextMenuOpen,
    );
  }
}

/// A setting picked from a searchable list of [options]; [text] is what it
/// shows.
class SearchRow extends ConsumerWidget {
  const SearchRow({
    super.key,
    required this.label,
    required this.text,
    required this.options,
    required this.onSelected,
    this.isPlaceholder = false,
    this.isError = false,
    this.isAccented = false,
    this.emptyText,
    this.onReset,
    this.resetTooltip,
    this.menu,
  });

  final String label;
  final String text;
  final List<String> options;
  final ValueChanged<int> onSelected;
  final bool isPlaceholder;
  final bool isError;
  final bool isAccented;

  /// Shown in the list when there's nothing to pick.
  final String? emptyText;
  final VoidCallback? onReset;
  final String? resetTooltip;

  /// Other things to do with it, on right-click.
  final List<NutriaContextMenuItem>? menu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final menuOpen = ref.read(overlayProvider.notifier).setContextMenuOpen;
    return NutriaSettingRow(
      label: label,
      value: '',
      isAccented: isAccented,
      onReset: onReset,
      resetTooltip: resetTooltip ?? t.tooltipResetOverride,
      field: NutriaSearchMenu(
        label: text,
        isPlaceholder: isPlaceholder,
        isError: isError,
        isAccented: isAccented,
        options: options,
        searchHint: t.logicSearchVariables,
        emptyText: emptyText,
        onSelected: onSelected,
        onOpenChanged: menuOpen,
      ),
      options: menu,
      onOptionsOpenChanged: menuOpen,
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
