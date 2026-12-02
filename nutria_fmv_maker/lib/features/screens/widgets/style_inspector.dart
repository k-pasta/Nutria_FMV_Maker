// The inspector's style settings: the rows that change a style (every
// element using it changes), for a selected element's style or a style
// picked from the list.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/core/document/media.dart';
import 'package:nutria_fmv_maker/core/document/screen.dart';
import 'package:nutria_fmv_maker/core/graph/screen_ops.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_selectors.dart';
import 'package:nutria_fmv_maker/features/project/providers/graph_editor.dart';
import 'package:nutria_fmv_maker/features/screens/providers/screen_editor.dart';
import 'package:nutria_fmv_maker/features/screens/widgets/screen_rows.dart';
import 'package:nutria_fmv_maker/features/shell/providers/overlay_provider.dart';
import 'package:nutria_fmv_maker/l10n/generated/app_localizations.dart';
import 'package:nutria_fmv_maker/ui/theme/app_theme.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_button.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_color_picker.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_search_menu.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_setting_row.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_text.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_text_field.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_tooltip.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';

/// The hues of the colour wheel on the "any colour" square. Fixed colours,
/// not theme colours: they show what the button does.
const _wheel = [
  Color(0xFFFF0000),
  Color(0xFFFFFF00),
  Color(0xFF00FF00),
  Color(0xFF00FFFF),
  Color(0xFF0000FF),
  Color(0xFFFF00FF),
  Color(0xFFFF0000),
];

/// A style picked from the list (no element selected): its name, how many
/// elements use it, and its settings.
class StyleInspector extends ConsumerStatefulWidget {
  const StyleInspector({super.key, required this.style});

  final ScreenStyle style;

  @override
  ConsumerState<StyleInspector> createState() => _StyleInspectorState();
}

class _StyleInspectorState extends ConsumerState<StyleInspector> {
  Object _typing = Object();

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final t = AppLocalizations.of(context);
    final screenEditor = ref.read(screenEditorProvider);
    final doc = ref.watch(projectDocumentProvider);
    final style = widget.style;
    return SpacedRows(
      rows: [
        Row(
          children: [
            Expanded(
              child: NutriaTextField(
                key: ValueKey('style-name-${style.id}'),
                text: style.name,
                hint: t.screenRenameHint,
                onFocusChanged: (f) {
                  if (f) _typing = Object();
                },
                onChanged: (name) =>
                    screenEditor.renameStyle(style.id, name, mergeKey: _typing),
              ),
            ),
            if (!ScreenOps.isBuiltInStyle(style.id)) ...[
              SizedBox(width: theme.dPanelPadding),
              NutriaButton.icon(
                icon: Icons.delete,
                tooltip: t.screenDeleteStyle,
                onTap: () => screenEditor.removeStyle(style.id),
              ),
            ],
          ],
        ),
        NutriaText(
          text: t.screenStyleUses(doc.usesOfStyle(style.id)),
          state: NutriaTextState.inactive,
          sizeMultiplier: 0.85,
        ),
        StyleRows(style: style),
      ],
    );
  }
}

/// The rows that change [style]. For a timer ([forTimer]), text settings
/// are left out and the colours are the bar's.
class StyleRows extends ConsumerStatefulWidget {
  const StyleRows({super.key, required this.style, this.forTimer = false});

  final ScreenStyle style;
  final bool forTimer;

  @override
  ConsumerState<StyleRows> createState() => _StyleRowsState();
}

class _StyleRowsState extends ConsumerState<StyleRows> {
  /// Which color has its full picker open: `'text'`, `'back'` or `null`.
  String? _openPicker;

  /// The palette, then a square that opens the full picker below it.
  Widget _palette(String which, int current, ValueChanged<int> onPicked) {
    final theme = context.appTheme;
    final t = AppLocalizations.of(context);
    final editor = ref.read(graphEditorProvider);
    final open = _openPicker == which;
    final square = theme.dButtonHeight * 0.7;
    final own = !kScreenPalette.contains(current);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: theme.dPanelPadding / 2,
          runSpacing: theme.dPanelPadding / 2,
          children: [
            for (final color in kScreenPalette)
              GestureDetector(
                onTap: () => onPicked(color),
                child: Container(
                  width: square,
                  height: square,
                  decoration: BoxDecoration(
                    color: Color(color),
                    borderRadius: BorderRadius.circular(
                      theme.dButtonBorderRadius,
                    ),
                    border: Border.all(
                      color: color == current ? theme.cAccent : theme.cDivider,
                      width: color == current ? 2 : 1,
                    ),
                  ),
                ),
              ),
            NutriaTooltip(
              message: t.screenPickColor,
              child: GestureDetector(
                onTap: () => setState(() => _openPicker = open ? null : which),
                // A colour wheel ("any colour"), or the own colour once one
                // is picked.
                child: Container(
                  width: square,
                  height: square,
                  decoration: BoxDecoration(
                    color: own ? Color(current) : null,
                    gradient: own ? null : const SweepGradient(colors: _wheel),
                    borderRadius: BorderRadius.circular(
                      theme.dButtonBorderRadius,
                    ),
                    border: Border.all(
                      color: own || open ? theme.cAccent : theme.cDivider,
                      width: own || open ? 2 : 1,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (open) ...[
          SizedBox(height: theme.dPanelPadding),
          NutriaColorPicker(
            color: current,
            onChanged: onPicked,
            onChangeStart: editor.beginValueDrag,
            onChangeEnd: editor.endValueDrag,
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final screenEditor = ref.read(screenEditorProvider);
    final doc = ref.watch(projectDocumentProvider);
    final style = widget.style;
    final forTimer = widget.forTimer;
    void edit(ScreenStyle Function(ScreenStyle s) change) =>
        screenEditor.editStyle(style.id, change);
    void editMerged(
      ScreenStyle Function(ScreenStyle s) change, {
      Object? mergeKey,
    }) => screenEditor.editStyle(style.id, change, mergeKey: mergeKey);

    // The fonts: the Player's, those both apps ship, then imported ones.
    final builtIn = kFmvBuiltInFonts.keys.toList();
    final fonts = [
      for (final m in doc.media)
        if (m.kind == MediaKind.font) m,
    ];
    final fontLabel =
        doc.mediaById(style.fontId)?.fileName ??
        kFmvBuiltInFonts[style.builtInFont] ??
        t.screenDefaultFont;

    return SpacedRows(
      rows: [
        NutriaText(
          text: '${t.screenStyleNote(style.name)} ${t.screenPercentNote}',
          state: NutriaTextState.inactive,
          maxLines: 4,
          sizeMultiplier: 0.85,
        ),
        if (!forTimer) ...[
          FractionRow(
            label: t.screenTextSize,
            value: style.fontSize,
            step: 0.005,
            min: 0.01,
            max: 0.3,
            onChanged: (v, {mergeKey}) =>
                editMerged((s) => s.copyWith(fontSize: v), mergeKey: mergeKey),
          ),
          NutriaSettingRow(
            label: t.screenBold,
            value: style.bold ? t.essentialsYes : t.essentialsNo,
            onTap: () => edit((s) => s.copyWith(bold: !s.bold)),
          ),
          NutriaSettingRow(
            label: t.screenFont,
            value: '',
            field: NutriaSearchMenu(
              label: fontLabel,
              isPlaceholder: style.fontId == null && style.builtInFont == null,
              options: [
                t.screenDefaultFont,
                for (final name in builtIn) kFmvBuiltInFonts[name]!,
                for (final f in fonts) f.fileName,
              ],
              searchHint: t.logicSearchVariables,
              onSelected: (i) => edit(
                (s) => switch (i) {
                  0 => s.copyWith(fontId: null, builtInFont: null),
                  _ when i <= builtIn.length => s.copyWith(
                    fontId: null,
                    builtInFont: builtIn[i - 1],
                  ),
                  _ => s.copyWith(fontId: fonts[i - 1 - builtIn.length].id),
                },
              ),
              onOpenChanged: ref
                  .read(overlayProvider.notifier)
                  .setContextMenuOpen,
            ),
          ),
        ],
        NutriaText(
          text: forTimer ? t.screenBarColor : t.screenTextColor,
          state: NutriaTextState.inactive,
        ),
        _palette(
          'text',
          style.textColor,
          (c) => edit((s) => s.copyWith(textColor: c)),
        ),
        NutriaText(
          text: forTimer ? t.screenTrackColor : t.screenBackColor,
          state: NutriaTextState.inactive,
        ),
        _palette(
          'back',
          style.backgroundColor,
          (c) => edit(
            (s) => s.copyWith(
              backgroundColor: c,
              backgroundOpacity: s.backgroundOpacity == 0
                  ? 0.6
                  : s.backgroundOpacity,
            ),
          ),
        ),
        FractionRow(
          label: t.screenBackOpacity,
          value: style.backgroundOpacity,
          step: 0.05,
          min: 0,
          max: 1,
          onChanged: (v, {mergeKey}) => editMerged(
            (s) => s.copyWith(backgroundOpacity: v),
            mergeKey: mergeKey,
          ),
        ),
        FractionRow(
          label: t.screenRoundness,
          value: style.radius,
          step: 0.005,
          min: 0,
          max: 0.2,
          onChanged: (v, {mergeKey}) =>
              editMerged((s) => s.copyWith(radius: v), mergeKey: mergeKey),
        ),
        FractionRow(
          label: t.screenPadding,
          value: style.padding,
          step: 0.005,
          min: 0,
          max: 0.1,
          onChanged: (v, {mergeKey}) =>
              editMerged((s) => s.copyWith(padding: v), mergeKey: mergeKey),
        ),
        FractionRow(
          label: t.screenBlur,
          value: style.blur,
          step: 0.002,
          min: 0,
          max: 0.05,
          onChanged: (v, {mergeKey}) =>
              editMerged((s) => s.copyWith(blur: v), mergeKey: mergeKey),
        ),
      ],
    );
  }
}
