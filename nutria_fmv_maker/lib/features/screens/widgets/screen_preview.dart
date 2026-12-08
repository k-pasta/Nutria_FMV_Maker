// The designer's full-screen preview: the screen as the viewer sees it,
// over its backdrop, in the window or in real full screen.
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/core/document/screen.dart';
import 'package:nutria_fmv_maker/core/protocol/fmv_exporter.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_selectors.dart';
import 'package:nutria_fmv_maker/features/screens/providers/screens_provider.dart';
import 'package:nutria_fmv_maker/features/screens/widgets/choice_playback.dart';
import 'package:nutria_fmv_maker/features/screens/widgets/designer_content.dart';
import 'package:nutria_fmv_maker/features/screens/widgets/screen_stage.dart';
import 'package:nutria_fmv_maker/l10n/generated/app_localizations.dart';
import 'package:nutria_fmv_maker/services/window_service.dart';
import 'package:nutria_fmv_screens/nutria_fmv_screens.dart';

/// Shows the screen being designed filling the window, as the viewer sees
/// it (answers light up under the mouse), with the bar's preview choices.
/// With [realFullScreen], the window fills the whole screen meanwhile.
/// Escape or a click closes it.
///
/// While the window changes size, Windows stretches the last frame drawn:
/// so the (black) preview is shown before going full screen, and stays
/// until the window is back to its size, and no part of the editor
/// flashes by.
Future<void> showScreenPreview(
  BuildContext context,
  WidgetRef ref, {
  bool realFullScreen = false,
}) async {
  final window = ref.read(windowControlsProvider);
  var closing = false;
  await Navigator.of(context, rootNavigator: true).push(
    PageRouteBuilder<void>(
      opaque: true,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
      pageBuilder: (context, _, _) {
        Future<void> close() async {
          if (closing) return;
          closing = true;
          if (realFullScreen) {
            await window.setFullScreen(false);
            // A few frames for the window to settle at its size.
            await Future<void>.delayed(const Duration(milliseconds: 150));
          }
          if (context.mounted) Navigator.of(context).pop();
        }

        return _PreviewPage(
          onShown: realFullScreen ? () => window.setFullScreen(true) : null,
          onClose: close,
        );
      },
    ),
  );
}

/// The preview page: black around a 16:9 [_LivePreview]; [onShown] runs
/// once it has been drawn, [onClose] on Escape or a click.
class _PreviewPage extends StatefulWidget {
  const _PreviewPage({required this.onClose, this.onShown});

  final Future<void> Function() onClose;
  final Future<void> Function()? onShown;

  @override
  State<_PreviewPage> createState() => _PreviewPageState();
}

class _PreviewPageState extends State<_PreviewPage> {
  @override
  void initState() {
    super.initState();
    if (widget.onShown case final shown?) {
      WidgetsBinding.instance.addPostFrameCallback((_) => shown());
    }
  }

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {
      const SingleActivator(LogicalKeyboardKey.escape): widget.onClose,
    },
    child: Focus(
      autofocus: true,
      child: ColoredBox(
        color: const Color(0xFF000000),
        child: Center(
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: GestureDetector(
              onTap: widget.onClose,
              child: const _LivePreview(),
            ),
          ),
        ),
      ),
    ),
  );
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
      return const ChoicePlayback(backdrop: StageBackdrop());
    }
    return Stack(
      children: [
        if (screen.kind.overVideo)
          const Positioned.fill(child: StageBackdrop()),
        Positioned.fill(
          child: ScreenView(
            screen: fmvScreenOf(doc, screen),
            background: ScreenBackground.of(doc, screen),
            fontFamilyOf: (path) => fonts[path],
            imageOf: screenImage,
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
              resolve: content.resolve,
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
