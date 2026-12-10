// The left (library/settings) and right (video preview, or the screen
// designer's lists) panels around the canvas.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/app/app_info.dart';
import 'package:nutria_fmv_maker/features/screens/providers/screens_provider.dart';
import 'package:nutria_fmv_maker/features/screens/widgets/screen_panel.dart';
import 'package:nutria_fmv_maker/features/shell/providers/panel_layout_provider.dart';
import 'package:nutria_fmv_maker/features/shell/widgets/docs_area.dart';
import 'package:nutria_fmv_maker/features/shell/widgets/left_panel.dart';
import 'package:nutria_fmv_maker/features/video_preview/widgets/video_preview_panel.dart';
import 'package:nutria_fmv_maker/l10n/generated/app_localizations.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_split_view.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_tab_area.dart';

PanelSide _side(SplitSide side) =>
    side == SplitSide.left ? PanelSide.left : PanelSide.right;

/// The canvas between the resizable left and right panels.
class SidePanels extends ConsumerWidget {
  const SidePanels({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final layout = ref.watch(panelLayoutProvider);
    final panels = ref.read(panelLayoutProvider.notifier);
    return NutriaSplitView(
      leftWidth: layout.left,
      rightWidth: layout.right,
      leftOpen: !layout.leftClosed,
      rightOpen: !layout.rightClosed,
      handleWidth: kPanelHandleWidth,
      leftOpenTooltip: AppLocalizations.of(context).tooltipShowLeftPanel,
      rightOpenTooltip: AppLocalizations.of(context).tooltipShowRightPanel,
      onDividerDrag: (side, dx, total) => panels.drag(_side(side), dx, total),
      onDividerDragEnd: (side) => panels.dragEnd(_side(side)),
      onOpenRequested: (side, total) => panels.toggle(_side(side), total),
      onWindowResized: panels.windowResized,
      // Tab stays in a panel, or in the node it's in on the canvas.
      left: const NutriaTabArea(child: LeftPanel()),
      // The screen designer's inspector: the selected element or style.
      right: NutriaTabArea(
        child: ref.watch(editorViewProvider) == EditorView.screens
            ? const DocsArea(
                page: DocPage.designerInspector,
                child: ScreenPanel(inspector: true),
              )
            : const DocsArea(
                page: DocPage.graphInspector,
                child: VideoPreviewPanel(),
              ),
      ),
    );
  }
}
