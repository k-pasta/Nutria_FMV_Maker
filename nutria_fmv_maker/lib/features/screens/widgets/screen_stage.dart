// The designer's stage: the screen being designed, its elements to select
// and drag (with snapping guides), and what's behind it.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/core/document/media.dart';
import 'package:nutria_fmv_maker/core/document/project_document.dart';
import 'package:nutria_fmv_maker/core/document/screen.dart';
import 'package:nutria_fmv_maker/core/protocol/fmv_exporter.dart';
import 'package:nutria_fmv_maker/features/media_library/providers/media_library_providers.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_selectors.dart';
import 'package:nutria_fmv_maker/features/screens/providers/screen_editor.dart';
import 'package:nutria_fmv_maker/features/screens/providers/screens_provider.dart';
import 'package:nutria_fmv_maker/features/screens/widgets/choice_playback.dart';
import 'package:nutria_fmv_maker/features/screens/widgets/designer_content.dart';
import 'package:nutria_fmv_maker/l10n/generated/app_localizations.dart';
import 'package:nutria_fmv_maker/ui/theme/app_theme.dart';
import 'package:nutria_fmv_screens/nutria_fmv_screens.dart';

/// The designer's backdrop behind an answer screen, filling the stage: the
/// video player's frame, or a still of the preview node's video.
class StageBackdrop extends ConsumerWidget {
  const StageBackdrop({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final backdrop = ref.watch(designerBackdropProvider);
    switch (ref.watch(shownBackdropProvider)) {
      case DesignerBackdrop.frame:
        final frame = backdrop.frame;
        if (frame == null) return const SizedBox.shrink();
        return Image.memory(frame, fit: BoxFit.cover, gaplessPlayback: true);
      case DesignerBackdrop.node:
        final videoId = ref.watch(backdropVideoProvider);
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
class ScreenStage extends ConsumerWidget {
  const ScreenStage({super.key});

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
    final screenEditor = ref.read(screenEditorProvider);
    final drag = ref.read(screenDragProvider.notifier);
    final select = ref.read(selectedScreenElementProvider.notifier).select;
    if (screen.kind == ScreenKind.choice &&
        ref.watch(designerPlaybackProvider)) {
      return Container(
        decoration: BoxDecoration(
          color: theme.cScreenStage,
          border: Border.all(
            color: theme.cDivider,
            width: theme.dSelectionWidth,
          ),
        ),
        child: const ClipRect(child: ChoicePlayback(backdrop: StageBackdrop())),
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
                screenEditor.setBackground(m.id);
              case final ScreenElementKind element:
                final box = context.findRenderObject()! as RenderBox;
                final at = box.globalToLocal(d.offset);
                screenEditor.addElement(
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
                      const Positioned.fill(child: StageBackdrop()),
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
                        imageOf: screenImage,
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

/// The picture of an image element, from its file (nothing if it can't be
/// read).
Widget screenImage(String path) => Image.file(
  File(path),
  fit: BoxFit.contain,
  errorBuilder: (_, _, _) => const SizedBox.shrink(),
);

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
