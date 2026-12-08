// An area of the window with a page in the documentation: its right-click
// menus end with a link to that page.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/app/app_commands.dart';
import 'package:nutria_fmv_maker/app/app_info.dart';
import 'package:nutria_fmv_maker/features/shell/providers/overlay_provider.dart';
import 'package:nutria_fmv_maker/l10n/generated/app_localizations.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_context_menu.dart';

/// The name of the area [page] is about, as the link to it says.
String docPageName(DocPage page, AppLocalizations t) => switch (page) {
  DocPage.menuBar => t.docsMenuBar,
  DocPage.storyGraph => t.docsStoryGraph,
  DocPage.screenDesigner => t.docsScreenDesigner,
  DocPage.graphInspector || DocPage.designerInspector => t.docsInspector,
  DocPage.importedMedia => t.boardImportedMedia,
  DocPage.variables => t.boardVariables,
  DocPage.music => t.boardMusic,
  DocPage.project => t.boardProject,
  DocPage.defaults => t.boardProjectSettings,
  DocPage.preferences => t.boardPreferences,
  DocPage.design => t.screenDesign,
  DocPage.statusBar => t.docsStatusBar,
  DocPage.exporting => t.docsExporting,
};

/// [child], an area of the window documented on [page]: right-clicking
/// anywhere in it offers "Help: <area>", after the menu of what was
/// clicked, if it has one.
class DocsArea extends ConsumerWidget {
  const DocsArea({super.key, required this.page, required this.child});

  final DocPage page;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    return NutriaMenuExtras(
      onOpenChanged: ref.read(overlayProvider.notifier).setContextMenuOpen,
      items: [
        NutriaContextMenuItem(
          icon: Icons.help_outline,
          label: t.docsHelpOn(docPageName(page, t)),
          onSelected: () => AppCommands(context, ref).openDocs(page),
        ),
      ],
      child: child,
    );
  }
}
