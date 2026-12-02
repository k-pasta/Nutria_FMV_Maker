// The designer's panels: the Design section of the left panel (the lists
// and the screen's settings), and the inspector on the right (the selected
// element or the picked style).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/core/graph/screen_ops.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_selectors.dart';
import 'package:nutria_fmv_maker/features/project_settings/widgets/setting_rows.dart';
import 'package:nutria_fmv_maker/features/screens/providers/screens_provider.dart';
import 'package:nutria_fmv_maker/features/screens/widgets/designer_content.dart';
import 'package:nutria_fmv_maker/features/screens/widgets/element_inspector.dart';
import 'package:nutria_fmv_maker/features/screens/widgets/screen_settings_rows.dart';
import 'package:nutria_fmv_maker/features/screens/widgets/screens_side_panel.dart';
import 'package:nutria_fmv_maker/features/screens/widgets/style_inspector.dart';
import 'package:nutria_fmv_maker/l10n/generated/app_localizations.dart';
import 'package:nutria_fmv_maker/ui/theme/app_theme.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_scroll_area.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_text.dart';

/// The designer's settings. With [inspector], the right panel: the
/// selected element and its style, or a style picked from the list (a hint
/// while nothing is). Otherwise, for the Design section: the lists
/// ([ScreenLists]) and the screen's own settings ([ScreenSettingsRows]).
class ScreenPanel extends ConsumerWidget {
  const ScreenPanel({super.key, this.inspector = false});

  final bool inspector;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    if (!inspector) {
      return NutriaScrollArea(
        padding: EdgeInsets.symmetric(horizontal: theme.dSectionPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const ScreenLists(),
            SizedBox(height: theme.dSectionPadding),
            const ScreenSettingsRows(),
          ],
        ),
      );
    }
    final t = AppLocalizations.of(context);
    final doc = ref.watch(projectDocumentProvider);
    final screen = ref.watch(designedScreenProvider);
    final selectedId = ref.watch(selectedScreenElementProvider);
    final element = selectedId == null ? null : doc.screenElement(selectedId);
    final pickedStyle = switch (ref.watch(selectedScreenStyleProvider)) {
      final id? => doc.styles.where((s) => s.id == id).firstOrNull,
      null => null,
    };
    return NutriaScrollArea(
      padding: EdgeInsets.all(theme.dSectionPadding),
      child: SpacedRows(
        rows: [
          NutriaText(
            text: screenLabel(screen, t),
            textStyle: NutriaTextStyle.bold,
            sizeMultiplier: 1.2,
          ),
          if (element != null)
            ElementInspector(element: element)
          else if (pickedStyle != null)
            StyleInspector(style: pickedStyle)
          else
            NutriaText(
              text: '${t.screenSelectHint}\n\n${t.screenStyleHint}',
              state: NutriaTextState.inactive,
              maxLines: 4,
            ),
        ],
      ),
    );
  }
}
