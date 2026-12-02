// The screen designer: a 16:9 stage with the selected screen drawn as the
// Player draws it (nutria_fmv_screens), a tray of the elements it can have,
// and the preview bar below.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/core/document/screen.dart';
import 'package:nutria_fmv_maker/core/graph/screen_ops.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_selectors.dart';
import 'package:nutria_fmv_maker/features/screens/providers/screen_editor.dart';
import 'package:nutria_fmv_maker/features/screens/providers/screens_provider.dart';
import 'package:nutria_fmv_maker/features/screens/widgets/designer_content.dart';
import 'package:nutria_fmv_maker/features/screens/widgets/preview_bar.dart';
import 'package:nutria_fmv_maker/features/screens/widgets/screen_stage.dart';
import 'package:nutria_fmv_maker/features/shell/providers/panel_layout_provider.dart';
import 'package:nutria_fmv_maker/l10n/generated/app_localizations.dart';
import 'package:nutria_fmv_maker/ui/theme/app_theme.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_button.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_text.dart';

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
    final screenEditor = ref.read(screenEditorProvider);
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
                                onTap: () => screenEditor.addElement(kind),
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
                  child: AspectRatio(aspectRatio: 16 / 9, child: ScreenStage()),
                ),
              ),
              SizedBox(height: theme.dPanelPadding),
              // Like the tray: in a small window it scrolls rather than
              // squeezing the stage.
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: constraints.maxHeight * 0.25,
                ),
                child: const SingleChildScrollView(child: PreviewBar()),
              ),
            ],
          ),
        ),
      ),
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
