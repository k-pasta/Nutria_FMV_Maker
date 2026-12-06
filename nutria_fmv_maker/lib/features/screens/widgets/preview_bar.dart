// The bar below the designer's stage: playback, the preview's answers,
// what's behind, where its settings come from, and the full-screen
// previews.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/core/document/screen.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_selectors.dart';
import 'package:nutria_fmv_maker/features/project_info/story_problems.dart';
import 'package:nutria_fmv_maker/features/screens/providers/screens_provider.dart';
import 'package:nutria_fmv_maker/features/screens/widgets/screen_preview.dart';
import 'package:nutria_fmv_maker/l10n/generated/app_localizations.dart';
import 'package:nutria_fmv_maker/ui/theme/app_theme.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_button.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_number_field.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_text.dart';

/// Below the stage, in one row (wrapping in a narrow window), each group
/// under its caption: play; the answers (how many, short or long, with a
/// question or not); what's behind; where the preview's settings come
/// from; and, at the right, the full-screen previews.
class PreviewBar extends ConsumerWidget {
  const PreviewBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final t = AppLocalizations.of(context);
    final screen = ref.watch(designedScreenProvider);
    final answering = screen.kind == ScreenKind.choice;
    final scenario = ref.watch(choiceScenarioProvider);
    final notifier = ref.read(choiceScenarioProvider.notifier);
    final setup = ref.watch(previewSetupProvider);
    final playing = ref.watch(designerPlaybackProvider);
    final votingAllowed = ref.watch(
      projectDocumentProvider.select((d) => d.voting.enabled),
    );
    final usesNodeAnswers =
        setup.node?.choices.any((c) => c.text.trim().isNotEmpty) ?? false;
    final gap = SizedBox(width: theme.dPanelPadding / 2);
    // A button whose text says what it shows now (Short / Long, …).
    Widget flip(String text, VoidCallback onTap) => NutriaButton(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: theme.dTextfieldPadding),
        child: NutriaText(text: text),
      ),
    );
    // A group of controls under its caption.
    Widget group(String caption, List<Widget> children) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NutriaText(
          text: caption,
          state: NutriaTextState.inactive,
          sizeMultiplier: 0.85,
        ),
        SizedBox(height: theme.dPanelPadding / 2),
        Wrap(
          spacing: theme.dPanelPadding / 2,
          runSpacing: theme.dPanelPadding / 2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: children,
        ),
      ],
    );
    final previews = Wrap(
      spacing: theme.dPanelPadding / 2,
      runSpacing: theme.dPanelPadding / 2,
      children: [
        NutriaButton.icon(
          icon: Icons.fit_screen,
          tooltip: t.screenFullScreenPreview,
          onTap: () => showScreenPreview(context, ref),
        ),
        NutriaButton.icon(
          icon: Icons.fullscreen,
          tooltip: t.screenRealFullScreenPreview,
          onTap: () => showScreenPreview(context, ref, realFullScreen: true),
        ),
      ],
    );
    return Container(
      padding: EdgeInsets.all(theme.dPanelPadding),
      decoration: BoxDecoration(
        color: theme.cPanel,
        borderRadius: BorderRadius.circular(theme.dPanelBorderRadius),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Narrow: the previews go in with the rest.
          final narrow = constraints.maxWidth < 500;
          final settings = Wrap(
            spacing: theme.dSectionPadding * 2,
            runSpacing: theme.dPanelPadding,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              if (answering) ...[
                NutriaButton.icon(
                  icon: playing ? Icons.stop : Icons.play_arrow,
                  isAccented: playing,
                  tooltip: playing ? t.screenStopPlayback : t.screenPlayback,
                  onTap: ref.read(designerPlaybackProvider.notifier).toggle,
                ),
                group(t.screenPreviewAnswers, [
                  if (!usesNodeAnswers) ...[
                    SizedBox(
                      width: theme.dButtonHeight * 2.4,
                      child: NutriaNumberField(
                        text: '${scenario.answers}',
                        onStep: (d) =>
                            notifier.setAnswers(scenario.answers + d),
                        onChanged: (text) {
                          if (int.tryParse(text) case final n?) {
                            notifier.setAnswers(n);
                          }
                        },
                      ),
                    ),
                    flip(
                      scenario.longText
                          ? t.screenAnswersLong
                          : t.screenAnswersShort,
                      notifier.toggleLongText,
                    ),
                  ],
                  flip(
                    scenario.question
                        ? t.screenWithQuestion
                        : t.screenNoQuestion,
                    notifier.toggleQuestion,
                  ),
                  if (votingAllowed)
                    flip(
                      scenario.votes ? t.screenWithVotes : t.screenNoVotes,
                      notifier.toggleVotes,
                    ),
                ]),
                group(t.screenBackdrop, const [_BackdropPicker()]),
                group(t.screenPreviewSettings, const [_SettingsSourcePicker()]),
              ],
              if (narrow) previews,
            ],
          );
          if (narrow) return settings;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(child: settings),
              gap,
              previews,
            ],
          );
        },
      ),
    );
  }
}

/// Picks the preview background, as three icon buttons: nothing, the video
/// player's frame, or the preview node's video. One that isn't there yet
/// says how to get it.
class _BackdropPicker extends ConsumerWidget {
  const _BackdropPicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final t = AppLocalizations.of(context);
    final backdrop = ref.watch(designerBackdropProvider);
    final notifier = ref.read(designerBackdropProvider.notifier);
    final hasNode = ref.watch(previewSetupProvider).node != null;
    // What's shown: the picked one, or nothing while it isn't there.
    final shown = switch (backdrop.kind) {
      DesignerBackdrop.frame when backdrop.frame == null =>
        DesignerBackdrop.none,
      DesignerBackdrop.node when !hasNode => DesignerBackdrop.none,
      final kind => kind,
    };
    Widget option(
      DesignerBackdrop kind,
      IconData icon,
      String tooltip, {
      bool available = true,
      String? missing,
    }) => Padding(
      padding: EdgeInsets.only(right: theme.dPanelPadding / 2),
      child: NutriaButton.icon(
        icon: icon,
        isAccented: shown == kind,
        tooltip: available ? tooltip : '$tooltip: $missing',
        onTap: available ? () => notifier.show(kind) : () {},
      ),
    );
    return Wrap(
      runSpacing: theme.dPanelPadding / 2,
      children: [
        option(DesignerBackdrop.none, Icons.block, t.screenBackdropNone),
        option(
          DesignerBackdrop.frame,
          Icons.image_outlined,
          t.screenBackdropFrame,
          available: backdrop.frame != null,
          missing: t.screenBackdropFrameMissing,
        ),
        option(
          DesignerBackdrop.node,
          Icons.movie_outlined,
          t.screenBackdropNode,
          available: hasNode,
          missing: t.screenBackdropNodeMissing,
        ),
      ],
    );
  }
}

/// Picks where the preview's settings come from: a square per Defaults
/// group (in its color), and the preview node (the last branched node
/// selected), whose settings, question and answers are then used.
class _SettingsSourcePicker extends ConsumerWidget {
  const _SettingsSourcePicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final t = AppLocalizations.of(context);
    final doc = ref.watch(projectDocumentProvider);
    final source = ref.watch(previewSettingsSourceProvider);
    final notifier = ref.read(previewSettingsSourceProvider.notifier);
    final node = doc.nodes[ref.watch(previewNodeProvider)];
    final swatches = [0, ...doc.colorDefaults.keys.toList()..sort()];
    final usingNode = source.useNode && node != null;
    final current = swatches.contains(source.swatch) ? source.swatch : 0;
    final size = theme.dButtonHeight;
    return Wrap(
      spacing: theme.dPanelPadding / 2,
      runSpacing: theme.dPanelPadding / 2,
      children: [
        for (final swatch in swatches)
          Tooltip(
            message: swatch == 0
                ? t.defaultsFirstColor
                : t.defaultsColor(swatch + 1),
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () => notifier.useDefaults(swatch),
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: theme.swatch(swatch),
                    borderRadius: BorderRadius.circular(
                      theme.dButtonBorderRadius,
                    ),
                    border: Border.all(
                      color: !usingNode && swatch == current
                          ? theme.cText
                          : theme.cDivider,
                      width: !usingNode && swatch == current ? 2 : 1,
                    ),
                  ),
                ),
              ),
            ),
          ),
        NutriaButton.icon(
          icon: Icons.account_tree_outlined,
          isAccented: usingNode,
          tooltip: node == null
              ? '${t.screenBackdropNode}: ${t.screenBackdropNodeMissing}'
              : nodeLabel(doc, node, t),
          onTap: node == null ? () {} : notifier.useNode,
        ),
      ],
    );
  }
}
