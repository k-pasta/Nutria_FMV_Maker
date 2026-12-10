// The lists of the screen designer, in the Design section: which screen to
// design (and new answer screens), the styles, and layout presets for the
// screen, each a group that can be collapsed. Screens and styles are
// renamed here (double-click or right-click).
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/core/document/screen.dart';
import 'package:nutria_fmv_maker/core/graph/screen_ops.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_selectors.dart';
import 'package:nutria_fmv_maker/features/screens/providers/screen_editor.dart';
import 'package:nutria_fmv_maker/features/screens/providers/screens_provider.dart';
import 'package:nutria_fmv_maker/features/screens/widgets/designer_content.dart';
import 'package:nutria_fmv_maker/features/shell/providers/overlay_provider.dart';
import 'package:nutria_fmv_maker/l10n/generated/app_localizations.dart';
import 'package:nutria_fmv_maker/ui/theme/app_theme.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_button.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_confirm_dialog.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_context_menu.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_text.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_text_field.dart';

/// The name of [preset].
String screenPresetLabel(ScreenPreset preset, AppLocalizations t) =>
    switch (preset) {
      ScreenPreset.classicMenu => t.screenPresetClassicMenu,
      ScreenPreset.centeredMenu => t.screenPresetCenteredMenu,
      ScreenPreset.sideMenu => t.screenPresetSideMenu,
      ScreenPreset.bottomChoices => t.screenPresetBottomChoices,
      ScreenPreset.rowChoices => t.screenPresetRowChoices,
      ScreenPreset.sideChoices => t.screenPresetSideChoices,
      ScreenPreset.splitChoices => t.screenPresetSplitChoices,
      ScreenPreset.pieChoices => t.screenPresetPieChoices,
      ScreenPreset.stackedChoices => t.screenPresetStackedChoices,
      ScreenPreset.classicPause => t.screenPresetClassicPause,
      ScreenPreset.cornerPause => t.screenPresetCornerPause,
      ScreenPreset.classicSettings => t.screenPresetClassicSettings,
      ScreenPreset.classicSaves => t.screenPresetClassicSaves,
      ScreenPreset.classicSubtitles => t.screenPresetClassicSubtitles,
      ScreenPreset.classicCredits => t.screenPresetClassicCredits,
    };

/// The screens, styles and layout presets, for the Design section.
class ScreenLists extends ConsumerStatefulWidget {
  const ScreenLists({super.key});

  @override
  ConsumerState<ScreenLists> createState() => _ScreenListsState();
}

class _ScreenListsState extends ConsumerState<ScreenLists> {
  /// What is being renamed: `('screen', id)`, `('style', id)` or `null`.
  (String, String)? _renaming;
  Object _renameSession = Object();

  void _rename(String what, String id) => setState(() {
    _renaming = (what, id);
    _renameSession = Object();
  });

  void _stopRenaming() => setState(() => _renaming = null);

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final t = AppLocalizations.of(context);
    final screenEditor = ref.read(screenEditorProvider);
    final screen = ref.watch(designedScreenProvider);
    final doc = ref.watch(projectDocumentProvider);
    final selectedStyle = ref.watch(selectedScreenStyleProvider);
    final menuOpen = ref.read(overlayProvider.notifier).setContextMenuOpen;
    final elementStyle = switch (ref.watch(selectedScreenElementProvider)) {
      final id? => switch (doc.screenElement(id)) {
        final e? => doc.styleOf(e).id,
        null => null,
      },
      null => null,
    };

    Future<void> apply(ScreenPreset preset) async {
      final ok = await showNutriaChoiceDialog<bool>(
        context,
        message: t.screenReplaceLayout(screenPresetLabel(preset, t)),
        choices: [
          (value: false, label: t.essentialsCancel, isAccented: false),
          (value: true, label: t.screenReplace, isAccented: true),
        ],
      );
      if (ok == true) screenEditor.applyPreset(preset);
    }

    Widget screenEntry(ScreenDesign s) {
      final used = switch (s.kind) {
        ScreenKind.settings => doc.hasSettingsScreen,
        ScreenKind.saves => doc.hasSavesScreen,
        _ => true,
      };
      return _ListEntry(
        label: screenLabel(s, t),
        detail: used ? null : t.screenNotUsed,
        selected: s.id == screen.id,
        renaming: _renaming == ('screen', s.id),
        renameHint: t.screenNameHint,
        onRenamed: (name) =>
            screenEditor.renameScreen(s.id, name, mergeKey: _renameSession),
        onRenameDone: _stopRenaming,
        onTap: () => ref.read(selectedScreenProvider.notifier).select(s.id),
        onDoubleTap: () => _rename('screen', s.id),
        menu: [
          NutriaContextMenuItem(
            icon: Icons.edit,
            label: t.screenRename,
            onSelected: () => _rename('screen', s.id),
          ),
          if (doc.canRemoveScreen(s.id))
            NutriaContextMenuItem(
              icon: Icons.delete,
              label: t.screenDeleteScreen,
              onSelected: () => screenEditor.removeScreen(s.id),
            ),
        ],
        onMenuOpenChanged: menuOpen,
      );
    }

    // The last screen of a kind that can have several, and the last style,
    // share their line with a square + that adds another, like a branched
    // node's last answer.
    Widget withAdd(Widget entry, String tooltip, VoidCallback onAdd) => Row(
      children: [
        Expanded(child: entry),
        SizedBox(width: theme.dPanelPadding / 2),
        NutriaButton.icon(icon: Icons.add, tooltip: tooltip, onTap: onAdd),
      ],
    );
    void addScreen(ScreenKind kind) => screenEditor.addScreen(
      kind,
      t.screenNewScreenName(
        screenKindLabel(kind, t),
        doc.screensOf(kind).length + 1,
      ),
    );
    String? addTooltip(ScreenKind kind) => switch (kind) {
      ScreenKind.choice => t.screenNewChoiceScreen,
      ScreenKind.credits => t.screenNewCreditsScreen,
      _ => null,
    };

    Widget styleEntry(ScreenStyle style) => _ListEntry(
      label: style.name,
      // How many elements of the screen on the stage use it; nothing for
      // none.
      detail: switch (doc.usesOfStyle(style.id, onScreen: screen.id)) {
        0 => null,
        final n => '$n',
      },
      selected: style.id == (elementStyle ?? selectedStyle),
      renaming: _renaming == ('style', style.id),
      renameHint: t.screenRenameHint,
      onRenamed: (name) =>
          screenEditor.renameStyle(style.id, name, mergeKey: _renameSession),
      onRenameDone: _stopRenaming,
      // With an element selected, clicking a style gives it that style;
      // otherwise it picks the style to edit.
      onTap: () {
        final element = ref.read(selectedScreenElementProvider);
        if (element != null) {
          screenEditor.setElementStyle(element, style.id);
        } else {
          ref.read(selectedScreenStyleProvider.notifier).select(style.id);
        }
      },
      onDoubleTap: () => _rename('style', style.id),
      menu: [
        NutriaContextMenuItem(
          icon: Icons.edit,
          label: t.screenRename,
          onSelected: () => _rename('style', style.id),
        ),
        if (!ScreenOps.isBuiltInStyle(style.id))
          NutriaContextMenuItem(
            icon: Icons.delete,
            label: t.screenDeleteStyle,
            onSelected: () => screenEditor.removeStyle(style.id),
          ),
      ],
      onMenuOpenChanged: menuOpen,
    );

    final collapsed = ref.watch(collapsedDesignGroupsProvider);
    final rows = <Widget>[
      DesignGroupHeader(groupKey: 'screens', text: t.screenScreens),
      if (!collapsed.contains('screens'))
        for (final kind in ScreenKind.values)
          for (final (i, s) in doc.screensOf(kind).indexed)
            switch (addTooltip(kind)) {
              final tooltip? when i == doc.screensOf(kind).length - 1 =>
                withAdd(screenEntry(s), tooltip, () => addScreen(kind)),
              _ => screenEntry(s),
            },
      DesignGroupHeader(groupKey: 'styles', text: t.screenStyles),
      if (!collapsed.contains('styles'))
        for (final (i, style) in doc.styles.indexed)
          if (i == doc.styles.length - 1)
            withAdd(
              styleEntry(style),
              t.screenNewStyle,
              () => screenEditor.addStyle(
                t.screenNewStyleName(doc.styles.length + 1),
                fromId: elementStyle ?? selectedStyle ?? 'button',
              ),
            )
          else
            styleEntry(style),
      DesignGroupHeader(groupKey: 'presets', text: t.screenPresets),
      if (!collapsed.contains('presets'))
        for (final preset in ScreenPreset.values)
          if (preset.kind == screen.kind)
            NutriaButton(
              onTap: () => apply(preset),
              child: NutriaText(text: screenPresetLabel(preset, t)),
            ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0)
            SizedBox(
              height: rows[i] is DesignGroupHeader
                  ? theme.dSectionPadding
                  : theme.dPanelPadding,
            ),
          rows[i],
        ],
      ],
    );
  }
}

/// The title of a designer group, with a triangle: clicking it collapses
/// or expands the group ([groupKey] in [collapsedDesignGroupsProvider]).
class DesignGroupHeader extends ConsumerWidget {
  const DesignGroupHeader({
    super.key,
    required this.groupKey,
    required this.text,
  });

  final String groupKey;
  final String text;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final collapsed = ref.watch(
      collapsedDesignGroupsProvider.select((c) => c.contains(groupKey)),
    );
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () =>
            ref.read(collapsedDesignGroupsProvider.notifier).toggle(groupKey),
        child: SizedBox(
          height: theme.dButtonHeight,
          child: Row(
            children: [
              Icon(
                collapsed ? Icons.arrow_right : Icons.arrow_drop_down,
                size: theme.dButtonHeight * 0.75,
                color: theme.cText,
              ),
              Expanded(
                child: NutriaText(text: text, textStyle: NutriaTextStyle.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A row to pick from a list: [label], a faint [detail] at the end, and the
/// list highlight when [selected]. While [renaming], the label is a text
/// field ([onRenamed] per keystroke; Enter or leaving it calls
/// [onRenameDone]). Right-click shows [menu].
class _ListEntry extends StatefulWidget {
  const _ListEntry({
    required this.label,
    required this.detail,
    required this.selected,
    required this.onTap,
    required this.renaming,
    required this.renameHint,
    required this.onRenamed,
    required this.onRenameDone,
    required this.onDoubleTap,
    required this.menu,
    required this.onMenuOpenChanged,
  });

  final String label;

  /// Faint text at the end (none if `null`).
  final String? detail;
  final bool selected;
  final VoidCallback onTap;
  final bool renaming;
  final String renameHint;
  final ValueChanged<String> onRenamed;
  final VoidCallback onRenameDone;
  final VoidCallback onDoubleTap;
  final List<NutriaContextMenuItem> menu;
  final ValueChanged<bool> onMenuOpenChanged;

  @override
  State<_ListEntry> createState() => _ListEntryState();
}

class _ListEntryState extends State<_ListEntry> {
  bool _hovered = false;

  /// When the last click was. A second one soon after is a double-click;
  /// counted here because a double-tap recognizer would hold every single
  /// click back until it knows there's no second one.
  DateTime? _lastTap;

  void _onTap() {
    final now = DateTime.now();
    final last = _lastTap;
    _lastTap = now;
    if (last != null && now.difference(last) < kDoubleTapTimeout) {
      _lastTap = null;
      widget.onDoubleTap();
    } else {
      widget.onTap();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    if (widget.renaming) {
      return NutriaTextField(
        text: widget.label,
        hint: widget.renameHint,
        autofocus: true,
        onChanged: widget.onRenamed,
        onSubmitted: (_) => widget.onRenameDone(),
        onFocusChanged: (focused) {
          if (!focused) widget.onRenameDone();
        },
      );
    }
    return NutriaContextMenuArea(
      itemsAt: (_) => widget.menu,
      onOpenChanged: widget.onMenuOpenChanged,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: _onTap,
          child: Container(
            height: theme.dButtonHeight,
            padding: EdgeInsets.symmetric(horizontal: theme.dTextfieldPadding),
            decoration: BoxDecoration(
              color: widget.selected
                  ? theme.cListSelected
                  : (_hovered ? theme.cButtonHovered : Colors.transparent),
              borderRadius: BorderRadius.circular(theme.dPanelBorderRadius),
              boxShadow: widget.selected && theme.dElevation > 0
                  ? theme.cardShadow()
                  : null,
            ),
            child: Row(
              children: [
                Expanded(
                  child: NutriaText(
                    text: widget.label,
                    state: widget.selected
                        ? NutriaTextState.accented
                        : NutriaTextState.normal,
                  ),
                ),
                if (widget.detail case final detail?)
                  NutriaText(
                    text: detail,
                    state: NutriaTextState.inactive,
                    sizeMultiplier: 0.85,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
