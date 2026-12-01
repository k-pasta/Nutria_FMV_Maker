// The screen designer: a 16:9 stage with the selected screen drawn as the
// Player draws it (nutria_fmv_screens), a tray of the elements it can have,
// the preview's scenario, and a full-screen preview.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/core/document/media.dart';
import 'package:nutria_fmv_maker/core/document/node.dart';
import 'package:nutria_fmv_maker/core/document/project_document.dart';
import 'package:nutria_fmv_maker/core/document/screen.dart';
import 'package:nutria_fmv_maker/core/graph/screen_ops.dart';
import 'package:nutria_fmv_maker/core/protocol/fmv_exporter.dart';
import 'package:nutria_fmv_maker/features/media_library/providers/media_library_providers.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_selectors.dart';
import 'package:nutria_fmv_maker/features/project/providers/graph_editor.dart';
import 'package:nutria_fmv_maker/features/project_info/story_problems.dart';
import 'package:nutria_fmv_maker/features/screens/providers/screens_provider.dart';
import 'package:nutria_fmv_maker/features/screens/widgets/choice_playback.dart';
import 'package:nutria_fmv_maker/features/shell/providers/overlay_provider.dart';
import 'package:nutria_fmv_maker/features/shell/providers/panel_layout_provider.dart';
import 'package:nutria_fmv_maker/l10n/generated/app_localizations.dart';
import 'package:nutria_fmv_maker/services/window_service.dart';
import 'package:nutria_fmv_maker/ui/theme/app_theme.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_button.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_number_field.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_search_menu.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_text.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';
import 'package:nutria_fmv_screens/nutria_fmv_screens.dart';

/// What element [kind] says unless it has its own text.
String screenElementLabel(ScreenElementKind kind, AppLocalizations t) =>
    switch (kind) {
      ScreenElementKind.title => t.screenTitle,
      ScreenElementKind.description => t.screenDescription,
      ScreenElementKind.start => t.screenStart,
      ScreenElementKind.load => t.screenLoad,
      ScreenElementKind.settings => t.screenSettings,
      ScreenElementKind.credits => t.screenCredits,
      ScreenElementKind.quit => t.screenQuit,
      ScreenElementKind.question => t.screenQuestion,
      ScreenElementKind.choices => t.screenChoices,
      ScreenElementKind.timer => t.screenTimer,
      ScreenElementKind.resume => t.screenResume,
      ScreenElementKind.save => t.screenSave,
      ScreenElementKind.mainMenu => t.screenMainMenu,
      ScreenElementKind.back => t.screenBack,
      ScreenElementKind.volume => t.screenVolume,
      ScreenElementKind.subtitles => t.screenSubtitles,
      ScreenElementKind.fullScreen => t.screenFullScreen,
      ScreenElementKind.saves => t.screenSaves,
      ScreenElementKind.text => t.screenText,
      ScreenElementKind.caption => t.screenCaption,
    };

/// The name of screen [kind].
String screenKindLabel(ScreenKind kind, AppLocalizations t) => switch (kind) {
  ScreenKind.menu => t.screenKindMenu,
  ScreenKind.choice => t.screenKindChoice,
  ScreenKind.pause => t.screenKindPause,
  ScreenKind.settings => t.screenKindSettings,
  ScreenKind.saves => t.screenKindSaves,
  ScreenKind.subtitles => t.screenKindSubtitles,
  ScreenKind.credits => t.screenKindCredits,
};

/// The name of [screen]: the author's, or its kind's.
String screenLabel(ScreenDesign screen, AppLocalizations t) =>
    screen.name ?? screenKindLabel(screen.kind, t);

/// The texts the Player shows on its own (button names, "On", …), in the
/// editor's language, for drawing screens in the designer.
Map<String, String> screenTexts(AppLocalizations t) => {
  for (final kind in ScreenElementKind.values)
    kind.name: screenElementLabel(kind, t),
  'on': t.screenOn,
  'off': t.screenOff,
  'noSaves': t.screenNoSaves,
};

/// What the designer shows on [screen]: the project's title and
/// description; on answer screens the preview node's question and answers
/// (see [PreviewSetup]) or, without one or where they're empty, samples by
/// [scenario]; sample saves and settings. Elements with nothing to show are
/// still drawn, so they can be placed.
ScreenContent designerContent(
  ProjectDocument doc,
  ScreenDesign screen,
  ChoiceScenario scenario,
  AppLocalizations t, {
  PreviewSetup? setup,
}) {
  final answering = screen.kind == ScreenKind.choice;
  final node = setup?.node;
  final nodeAnswers = [
    for (final c in node?.choices ?? const <Choice>[])
      if (c.text.trim().isNotEmpty) c.text,
  ];
  final nodeQuestion = node != null && setup!.settings.showQuestion
      ? node.question.trim()
      : '';
  return ScreenContent(
    title: doc.info.title,
    description: doc.info.description,
    question: !answering
        ? null
        : nodeQuestion.isNotEmpty
        ? nodeQuestion
        : scenario.question
        ? t.screenSampleQuestion
        : null,
    answers: [
      if (answering)
        if (nodeAnswers.isNotEmpty)
          ...nodeAnswers
        else
          for (var i = 1; i <= scenario.answers; i++)
            scenario.longText
                ? t.screenSampleLongAnswer(i)
                : t.screenSampleAnswer(i),
    ],
    timeLeft: (setup?.settings.showTimer ?? true) ? 0.6 : null,
    volume: 70,
    subtitles: switch (doc.info.languages.firstOrNull) {
      final code? => fmvLanguageLabel(code),
      null => t.screenOff,
    },
    fullScreen: true,
    saves: [t.screenSampleSave],
    caption: t.screenSampleCaption,
    texts: screenTexts(t),
    showEmpty: true,
  );
}

/// The family each imported font of [doc]'s styles is loaded under (while
/// one is still loading, it's missing and the text uses the built-in font).
Map<String, String> loadedFonts(WidgetRef ref, ProjectDocument doc) {
  final fonts = <String, String>{};
  for (final style in doc.styles) {
    final path = doc.mediaById(style.fontId)?.path;
    if (path == null) continue;
    final family = ref.watch(mediaFontFamilyProvider(path)).value;
    if (family != null) fonts[path] = family;
  }
  return fonts;
}

/// The Screens view, in the part of the window between the side panels.
class ScreensView extends ConsumerWidget {
  const ScreensView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final t = AppLocalizations.of(context);
    final panels = ref.watch(panelLayoutProvider);
    final screen = ref.watch(designedScreenProvider);
    final doc = ref.watch(projectDocumentProvider);
    final editor = ref.read(graphEditorProvider);
    final required = kRequiredScreenElements[screen.kind]!;
    return ColoredBox(
      color: theme.cBackground,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          (panels.leftClosed ? 0 : panels.left + kPanelHandleWidth) +
              theme.dSectionPadding * 2,
          theme.dSectionPadding * 2,
          (panels.rightClosed ? 0 : panels.right + kPanelHandleWidth) +
              theme.dSectionPadding * 2,
          theme.dSectionPadding * 2,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) => Column(
            children: [
              // The tray (and the preview's scenario): as tall as it needs,
              // but in a small window it scrolls instead of squeezing the
              // stage.
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: constraints.maxHeight * 0.4,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // One button per kind of element the screen may have
                      // (the ones it must have are always there). Click to
                      // add one; drag one onto the screen to place it.
                      Wrap(
                        spacing: theme.dPanelPadding,
                        runSpacing: theme.dPanelPadding,
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          for (final kind in kScreenElementKinds[screen.kind]!)
                            // One of each (but texts); the required ones
                            // are always there.
                            if (!required.contains(kind) &&
                                doc.canAddScreenElement(screen.id, kind))
                              _TrayButton(
                                label: '+ ${screenElementLabel(kind, t)}',
                                kind: kind,
                                onTap: () => editor.addScreenElement(kind),
                              ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: theme.dSectionPadding),
              const Expanded(
                child: Center(
                  child: AspectRatio(aspectRatio: 16 / 9, child: _Stage()),
                ),
              ),
              SizedBox(height: theme.dPanelPadding),
              // Like the tray: in a small window it scrolls rather than
              // squeezing the stage.
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: constraints.maxHeight * 0.25,
                ),
                child: const SingleChildScrollView(child: _PreviewBar()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shows the screen being designed filling the window, as the viewer sees
/// it (answers light up under the mouse), with the bar's preview choices.
/// With [realFullScreen], the window fills the whole screen meanwhile.
/// Escape or a click closes it.
Future<void> showScreenPreview(
  BuildContext context,
  WidgetRef ref, {
  bool realFullScreen = false,
}) async {
  final window = ref.read(windowControlsProvider);
  if (realFullScreen) await window.setFullScreen(true);
  if (!context.mounted) return;
  await Navigator.of(context).push(
    PageRouteBuilder<void>(
      opaque: true,
      pageBuilder: (context, _, _) {
        void close() => Navigator.of(context).pop();
        return CallbackShortcuts(
          bindings: {const SingleActivator(LogicalKeyboardKey.escape): close},
          child: Focus(
            autofocus: true,
            child: ColoredBox(
              color: const Color(0xFF000000),
              child: Center(
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: GestureDetector(
                    onTap: close,
                    child: const _LivePreview(),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
  if (realFullScreen) await window.setFullScreen(false);
}

/// The screen being designed as the viewer sees it, over the backdrop.
class _LivePreview extends ConsumerWidget {
  const _LivePreview();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final doc = ref.watch(projectDocumentProvider);
    final screen = ref.watch(designedScreenProvider);
    final content = designerContent(
      doc,
      screen,
      ref.watch(choiceScenarioProvider),
      t,
      setup: ref.watch(previewSetupProvider),
    );
    final fonts = loadedFonts(ref, doc);
    if (screen.kind == ScreenKind.choice &&
        ref.watch(designerPlaybackProvider)) {
      return const ChoicePlayback(backdrop: _Backdrop());
    }
    return Stack(
      children: [
        if (screen.kind.overVideo) const Positioned.fill(child: _Backdrop()),
        Positioned.fill(
          child: ScreenView(
            screen: fmvScreenOf(doc, screen),
            background: ScreenBackground.of(doc, screen),
            fontFamilyOf: (path) => fonts[path],
            content: ScreenContent(
              title: content.title,
              description: content.description,
              question: content.question,
              answers: content.answers,
              timeLeft: content.timeLeft,
              volume: content.volume,
              subtitles: content.subtitles,
              fullScreen: content.fullScreen,
              saves: content.saves,
              texts: content.texts,
              // Clickable, so they light up as in the Player.
              onAnswer: (_) {},
              onButton: (_) {},
            ),
          ),
        ),
      ],
    );
  }
}

/// A tray button: a click adds the element, a drag places it.
class _TrayButton extends StatelessWidget {
  const _TrayButton({
    required this.label,
    required this.kind,
    required this.onTap,
  });

  final String label;
  final ScreenElementKind kind;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final button = NutriaButton(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: theme.dTextfieldPadding),
        child: NutriaText(text: label),
      ),
    );
    return Draggable<ScreenElementKind>(
      data: kind,
      feedback: Material(
        type: MaterialType.transparency,
        child: Opacity(
          opacity: 0.8,
          child: SizedBox(height: theme.dButtonHeight, child: button),
        ),
      ),
      child: button,
    );
  }
}

/// Below the stage, in one row (wrapping in a narrow window): play, and
/// what answer screens are previewed with (the number of answers, long
/// answers, the question, what's behind, where the settings come from) on
/// the left; the full-screen previews on the right.
class _PreviewBar extends ConsumerWidget {
  const _PreviewBar();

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
    final usesNodeAnswers =
        setup.node?.choices.any((c) => c.text.trim().isNotEmpty) ?? false;
    final gap = SizedBox(width: theme.dPanelPadding);
    Widget label(String text) => Padding(
      padding: EdgeInsets.only(right: theme.dPanelPadding),
      child: NutriaText(text: text, state: NutriaTextState.inactive),
    );
    Widget toggle(String text, bool on, VoidCallback onTap) => NutriaButton(
      isAccented: on,
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: theme.dTextfieldPadding),
        child: NutriaText(
          text: text,
          state: on ? NutriaTextState.onAccent : NutriaTextState.normal,
        ),
      ),
    );
    // Each group keeps together while it fits, and wraps when it doesn't.
    Widget group(List<Widget> children) => Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: theme.dPanelPadding,
      children: children,
    );
    final previews = group([
      NutriaButton.icon(
        icon: Icons.fit_screen,
        tooltip: t.screenFullScreenPreview,
        onTap: () => showScreenPreview(context, ref),
      ),
      gap,
      NutriaButton.icon(
        icon: Icons.fullscreen,
        tooltip: t.screenRealFullScreenPreview,
        onTap: () => showScreenPreview(context, ref, realFullScreen: true),
      ),
    ]);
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
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (answering) ...[
                NutriaButton.icon(
                  icon: playing ? Icons.stop : Icons.play_arrow,
                  isAccented: playing,
                  tooltip: playing ? t.screenStopPlayback : t.screenPlayback,
                  onTap: ref.read(designerPlaybackProvider.notifier).toggle,
                ),
                group([
                  if (!usesNodeAnswers) ...[
                    label(t.screenPreviewAnswers),
                    SizedBox(
                      width: theme.dButtonHeight * 3,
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
                    gap,
                    toggle(
                      t.screenPreviewLong,
                      scenario.longText,
                      notifier.toggleLongText,
                    ),
                    gap,
                  ],
                  toggle(
                    t.screenPreviewQuestion,
                    scenario.question,
                    notifier.toggleQuestion,
                  ),
                ]),
                group([label(t.screenBackdrop), const _BackdropPicker()]),
                group([
                  label(t.screenPreviewSettings),
                  const SizedBox(width: 200, child: _SettingsSourcePicker()),
                ]),
              ],
              if (narrow) previews,
            ],
          );
          if (narrow) return settings;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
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

/// Picks where the preview's settings come from: the preview node (the
/// last branched node selected), or a Defaults group.
class _SettingsSourcePicker extends ConsumerWidget {
  const _SettingsSourcePicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final doc = ref.watch(projectDocumentProvider);
    final source = ref.watch(previewSettingsSourceProvider);
    final notifier = ref.read(previewSettingsSourceProvider.notifier);
    final node = doc.nodes[ref.watch(previewNodeProvider)];
    final swatches = [0, ...doc.colorDefaults.keys.toList()..sort()];
    String groupName(int swatch) =>
        swatch == 0 ? t.defaultsFirstColor : t.defaultsColor(swatch + 1);
    final options = <(String, VoidCallback)>[
      if (node != null) (nodeLabel(doc, node, t), notifier.useNode),
      for (final swatch in swatches)
        (groupName(swatch), () => notifier.useDefaults(swatch)),
    ];
    final label = source.useNode && node != null
        ? nodeLabel(doc, node, t)
        : groupName(swatches.contains(source.swatch) ? source.swatch : 0);
    return NutriaSearchMenu(
      label: label,
      options: [for (final (name, _) in options) name],
      searchHint: t.logicSearchVariables,
      onSelected: (i) => options[i].$2(),
      onOpenChanged: ref.read(overlayProvider.notifier).setContextMenuOpen,
    );
  }
}

/// The designer's backdrop behind an answer screen, filling the stage: the
/// video player's frame, or a still of the preview node's video.
class _Backdrop extends ConsumerWidget {
  const _Backdrop();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final backdrop = ref.watch(designerBackdropProvider);
    switch (backdrop.kind) {
      case DesignerBackdrop.frame:
        final frame = backdrop.frame;
        if (frame == null) return const SizedBox.shrink();
        return Image.memory(frame, fit: BoxFit.cover, gaplessPlayback: true);
      case DesignerBackdrop.node:
        final videoId = ref.watch(previewSetupProvider).node?.videoId;
        final path = ref.watch(
          mediaAssetProvider(videoId ?? '').select((a) => a?.path),
        );
        if (path == null) return const SizedBox.shrink();
        final bytes = ref.watch(videoThumbnailProvider(path)).value;
        return bytes == null
            ? const SizedBox.shrink()
            : Image.memory(bytes, fit: BoxFit.cover, gaplessPlayback: true);
      case DesignerBackdrop.none:
        return const SizedBox.shrink();
    }
  }
}

/// The screen: the background, the elements and, while dragging, the
/// guides an element snapped to. Images and videos dropped on it become the
/// background, tray buttons dropped on it become elements there; a click
/// on empty space clears the selection.
class _Stage extends ConsumerWidget {
  const _Stage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final t = AppLocalizations.of(context);
    final screen = ref.watch(designedScreenProvider);
    final doc = ref.watch(projectDocumentProvider);
    final scenario = ref.watch(choiceScenarioProvider);
    final fonts = loadedFonts(ref, doc);
    final selected = ref.watch(selectedScreenElementProvider);
    final guides = ref.watch(screenDragProvider);
    final editor = ref.read(graphEditorProvider);
    final drag = ref.read(screenDragProvider.notifier);
    final select = ref.read(selectedScreenElementProvider.notifier).select;
    if (screen.kind == ScreenKind.choice &&
        ref.watch(designerPlaybackProvider)) {
      return Container(
        decoration: BoxDecoration(
          color: theme.cScreenStage,
          border: Border.all(
            color: theme.cAccent,
            width: theme.dSelectionWidth,
          ),
        ),
        child: const ClipRect(child: ChoicePlayback(backdrop: _Backdrop())),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        return DragTarget<Object>(
          onWillAcceptWithDetails: (d) => switch (d.data) {
            final MediaAsset m => m.kind == MediaKind.image || m.isVideo,
            ScreenElementKind() => true,
            _ => false,
          },
          onAcceptWithDetails: (d) {
            switch (d.data) {
              case final MediaAsset m:
                editor.setScreenBackground(m.id);
              case final ScreenElementKind element:
                final box = context.findRenderObject()! as RenderBox;
                final at = box.globalToLocal(d.offset);
                editor.addScreenElement(
                  element,
                  x: at.dx / size.width,
                  y: at.dy / size.height,
                );
            }
          },
          builder: (context, candidates, _) => GestureDetector(
            onTap: () => select(null),
            child: Container(
              decoration: BoxDecoration(
                color: theme.cScreenStage,
                border: Border.all(
                  color: candidates.isNotEmpty ? theme.cAccent : theme.cDivider,
                  width: theme.dSelectionWidth,
                ),
              ),
              child: ClipRect(
                child: Stack(
                  children: [
                    if (screen.kind.overVideo)
                      const Positioned.fill(child: _Backdrop()),
                    if (screen.backgroundId == null)
                      // At the top, where elements rarely are.
                      Align(
                        alignment: Alignment.topCenter,
                        child: Padding(
                          padding: EdgeInsets.all(theme.dPanelPadding),
                          child: Text(
                            screen.kind.overVideo
                                ? t.screenVideoBehind
                                : t.screenDropBackground,
                            style: TextStyle(
                              color: theme.cScreenStageText,
                              fontSize: theme.dTextHeight,
                            ),
                          ),
                        ),
                      ),
                    Positioned.fill(
                      child: ScreenView(
                        screen: fmvScreenOf(doc, screen),
                        background: ScreenBackground.of(doc, screen),
                        content: designerContent(
                          doc,
                          screen,
                          scenario,
                          t,
                          setup: ref.watch(previewSetupProvider),
                        ),
                        fontFamilyOf: (path) => fonts[path],
                        // Still while designing; the preview plays it.
                        animate: false,
                        decorate: (i, element, child) {
                          final e = screen.elements[i];
                          final fills =
                              e.kind == ScreenElementKind.choices &&
                              e.layout.fillsScreen;
                          return MouseRegion(
                            cursor: fills
                                ? SystemMouseCursors.click
                                : SystemMouseCursors.move,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => select(e.id),
                              // Answers that fill the screen have no place to
                              // move to.
                              onPanStart: fills
                                  ? null
                                  : (_) => drag.begin(e.id),
                              onPanUpdate: fills
                                  ? null
                                  : (d) => drag.update(
                                      d.delta.dx / size.width,
                                      d.delta.dy / size.height,
                                    ),
                              onPanEnd: fills ? null : (_) => drag.end(),
                              onPanCancel: fills ? null : drag.end,
                              child: Container(
                                foregroundDecoration: BoxDecoration(
                                  border: selected == e.id
                                      ? Border.all(
                                          color: theme.cAccent,
                                          width: 1.5,
                                        )
                                      : null,
                                ),
                                child: child,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    if (guides?.x case final x?)
                      Positioned(
                        left: x * size.width,
                        top: 0,
                        bottom: 0,
                        child: Container(width: 1, color: theme.cAccent),
                      ),
                    if (guides?.y case final y?)
                      Positioned(
                        top: y * size.height,
                        left: 0,
                        right: 0,
                        child: Container(height: 1, color: theme.cAccent),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A screen's background: an image, or a video's thumbnail.
class ScreenBackground extends ConsumerWidget {
  const ScreenBackground({super.key, required this.asset});

  final MediaAsset asset;

  /// The background of [screen], or `null` without one.
  static Widget? of(ProjectDocument doc, ScreenDesign screen) =>
      switch (doc.mediaById(screen.backgroundId)) {
        final asset? => ScreenBackground(asset: asset),
        null => null,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (asset.kind == MediaKind.image) {
      return Image.file(
        File(asset.path),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      );
    }
    final bytes = ref.watch(videoThumbnailProvider(asset.path)).value;
    return bytes == null
        ? const SizedBox.shrink()
        : Image.memory(bytes, fit: BoxFit.cover, gaplessPlayback: true);
  }
}
