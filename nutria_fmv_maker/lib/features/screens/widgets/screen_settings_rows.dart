// The designed screen's own settings, in the Design section: its
// background and music, and for answer screens how they come and go (fades,
// entrance, effects).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/core/document/media.dart';
import 'package:nutria_fmv_maker/core/document/screen.dart';
import 'package:nutria_fmv_maker/features/nodes/widgets/music_rows.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_selectors.dart';
import 'package:nutria_fmv_maker/features/project_settings/widgets/setting_rows.dart';
import 'package:nutria_fmv_maker/features/screens/providers/screen_editor.dart';
import 'package:nutria_fmv_maker/features/screens/providers/screens_provider.dart';
import 'package:nutria_fmv_maker/features/screens/widgets/designer_content.dart';
import 'package:nutria_fmv_maker/features/screens/widgets/screen_rows.dart';
import 'package:nutria_fmv_maker/features/screens/widgets/screens_side_panel.dart';
import 'package:nutria_fmv_maker/features/shell/providers/overlay_provider.dart';
import 'package:nutria_fmv_maker/l10n/generated/app_localizations.dart';
import 'package:nutria_fmv_maker/ui/theme/app_theme.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_button.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_context_menu.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_search_menu.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_text.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';

/// The designed screen's settings, under a header that collapses them.
class ScreenSettingsRows extends ConsumerWidget {
  const ScreenSettingsRows({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final t = AppLocalizations.of(context);
    final screenEditor = ref.read(screenEditorProvider);
    final doc = ref.watch(projectDocumentProvider);
    final menuOpen = ref.read(overlayProvider.notifier).setContextMenuOpen;
    final screen = ref.watch(designedScreenProvider);
    final open = !ref.watch(
      collapsedDesignGroupsProvider.select((c) => c.contains('screen')),
    );
    final backgrounds = [
      for (final m in doc.media)
        if (m.isVideo || m.kind == MediaKind.image) m,
    ];
    Widget note(String text) => NutriaText(
      text: text,
      state: NutriaTextState.inactive,
      maxLines: 3,
      sizeMultiplier: 0.85,
    );
    return SpacedRows(
      rows: [
        DesignGroupHeader(groupKey: 'screen', text: screenLabel(screen, t)),
        if (open) ...[
          NutriaText(text: t.screenBackground, state: NutriaTextState.inactive),
          Row(
            children: [
              Expanded(
                child: NutriaSearchMenu(
                  label:
                      doc.mediaById(screen.backgroundId)?.fileName ??
                      t.screenNoBackground,
                  isPlaceholder: screen.backgroundId == null,
                  options: [for (final m in backgrounds) m.fileName],
                  searchHint: t.logicSearchVariables,
                  onSelected: (i) =>
                      screenEditor.setBackground(backgrounds[i].id),
                  onOpenChanged: menuOpen,
                ),
              ),
              if (screen.backgroundId != null) ...[
                SizedBox(width: theme.dPanelPadding),
                NutriaButton.icon(
                  icon: Icons.close,
                  tooltip: t.screenRemoveBackground,
                  onTap: () => screenEditor.setBackground(null),
                ),
              ],
            ],
          ),
          // Music while it shows (on answer screens, while choosing).
          if (screen.kind == ScreenKind.menu ||
              screen.kind == ScreenKind.pause ||
              screen.kind == ScreenKind.choice)
            ScreenMusicRows(screenId: screen.id),
          // How answers come and go over the video.
          if (screen.kind == ScreenKind.choice) ...[
            note(t.screenOverlayNote),
            SecondsRow(
              label: t.screenFadeIn,
              ms: screen.fadeInMs,
              onChanged: (ms, {mergeKey}) => screenEditor.editMotion(
                (s) => s.copyWith(fadeInMs: ms),
                mergeKey: mergeKey,
              ),
            ),
            note(t.screenFadeInNote),
            SecondsRow(
              label: t.screenFadeOut,
              ms: screen.fadeOutMs,
              onChanged: (ms, {mergeKey}) => screenEditor.editMotion(
                (s) => s.copyWith(fadeOutMs: ms),
                mergeKey: mergeKey,
              ),
            ),
            ChoiceRow(
              label: t.screenEntrance,
              values: FmvScreenEntrance.values,
              current: screen.entrance,
              name: (e) => entranceLabel(e, t),
              onPicked: (e) =>
                  screenEditor.editMotion((s) => s.copyWith(entrance: e)),
            ),
            // The effects: one of each, each with its strength (and speed),
            // switched off or removed on its own. They're drawn in a fixed
            // order, the one they're listed in.
            NutriaText(text: t.screenEffects, state: NutriaTextState.inactive),
            for (final type in kFmvEffectOrder)
              if (screen.effects.where((e) => e.type == type).firstOrNull
                  case final effect?)
                _EffectCard(effect: effect),
            _AddEffectButton(screen: screen),
          ],
        ],
      ],
    );
  }
}

/// Adds an effect the screen doesn't have yet, from a menu below it.
class _AddEffectButton extends ConsumerWidget {
  const _AddEffectButton({required this.screen});

  final ScreenDesign screen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final screenEditor = ref.read(screenEditorProvider);
    return NutriaButton(
      onTap: () {
        final box = context.findRenderObject()! as RenderBox;
        showNutriaMenu(
          context,
          box.localToGlobal(Offset(0, box.size.height)),
          [
            for (final type in kFmvEffectOrder)
              if (!screen.effects.any((e) => e.type == type))
                NutriaContextMenuItem(
                  icon: Icons.add,
                  label: effectLabel(type, t),
                  onSelected: () => screenEditor.addEffect(type),
                ),
          ],
          onOpenChanged: ref.read(overlayProvider.notifier).setContextMenuOpen,
        );
      },
      child: NutriaText(text: '+ ${t.screenAddEffect}'),
    );
  }
}

/// One effect: its name with buttons to switch it off and remove it, then
/// its strength (and throb and speed, where it has them).
class _EffectCard extends ConsumerWidget {
  const _EffectCard({required this.effect});

  final ScreenEffect effect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final t = AppLocalizations.of(context);
    final screenEditor = ref.read(screenEditorProvider);
    final type = effect.type;
    Widget button(IconData icon, String tooltip, VoidCallback onTap) =>
        NutriaButton.icon(icon: icon, tooltip: tooltip, onTap: onTap);
    final rows = [
      FractionRow(
        label: t.screenEffectAmount,
        value: effect.amount,
        step: 0.05,
        min: 0,
        max: 1,
        onChanged: (v, {mergeKey}) => screenEditor.editEffect(
          effect.id,
          (e) => e.copyWith(amount: v),
          mergeKey: mergeKey,
        ),
      ),
      if (type == FmvScreenEffect.vignette)
        FractionRow(
          label: t.screenEffectThrob,
          value: effect.throb,
          step: 0.05,
          min: 0,
          max: 1,
          onChanged: (v, {mergeKey}) => screenEditor.editEffect(
            effect.id,
            (e) => e.copyWith(throb: v),
            mergeKey: mergeKey,
          ),
        ),
      if (type.hasSpeed &&
          (type != FmvScreenEffect.vignette || effect.throb > 0))
        EffectSpeedRow(effect: effect),
    ];
    return Container(
      padding: EdgeInsets.all(theme.dPanelPadding),
      decoration: BoxDecoration(
        border: Border.all(color: theme.cDivider),
        borderRadius: BorderRadius.circular(theme.dPanelBorderRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              button(
                effect.enabled ? Icons.visibility : Icons.visibility_off,
                t.screenEffectToggle,
                () => screenEditor.editEffect(
                  effect.id,
                  (e) => e.copyWith(enabled: !e.enabled),
                ),
              ),
              SizedBox(width: theme.dPanelPadding),
              Expanded(
                child: NutriaText(
                  text: effectLabel(type, t),
                  state: effect.enabled
                      ? NutriaTextState.accented
                      : NutriaTextState.inactive,
                ),
              ),
              button(
                Icons.delete,
                t.screenEffectRemove,
                () => screenEditor.removeEffect(effect.id),
              ),
            ],
          ),
          for (final row in rows) ...[
            SizedBox(height: theme.dPanelPadding),
            row,
          ],
        ],
      ),
    );
  }
}
