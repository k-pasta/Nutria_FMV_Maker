// The menu bar contents: File, Edit, View, Play, Help.
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/app/app_commands.dart';
import 'package:nutria_fmv_maker/app/app_shortcuts.dart';
import 'package:nutria_fmv_maker/features/preferences/providers/preferences_provider.dart';
import 'package:nutria_fmv_maker/features/screens/providers/screens_provider.dart';
import 'package:nutria_fmv_maker/features/shell/providers/panel_layout_provider.dart';
import 'package:nutria_fmv_maker/l10n/generated/app_localizations.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_menu_bar.dart';
import 'package:path/path.dart' as p;

/// Builds the menus. [canUndo]/[canRedo] grey out Undo/Redo, [canPlay]
/// Play/Pause (no video loaded), [canCopy] Copy/Duplicate (nothing copyable
/// selected), [canPaste] Paste (no copied nodes); [preferences] marks the
/// current language and theme. [recentProjects] (paths, newest first) fill
/// File > Open Recent.
List<NutriaMenu> buildAppMenus({
  required AppCommands commands,
  required AppLocalizations t,
  required Preferences preferences,
  required bool canUndo,
  required bool canRedo,
  required bool canPlay,
  required bool canCopy,
  required bool canPaste,
  required List<String> recentProjects,
}) => [
  NutriaMenu(
    title: t.menuBarFile,
    entries: [
      NutriaMenuEntry(
        label: t.fileNewProject,
        icon: Icons.create_new_folder,
        shortcut: kShortcutNew,
        onPressed: commands.newProject,
      ),
      NutriaMenuEntry(
        label: t.fileLoadProject,
        icon: Icons.folder_open,
        shortcut: kShortcutOpen,
        onPressed: commands.open,
      ),
      NutriaMenuEntry(
        label: t.fileOpenRecent,
        icon: Icons.history,
        children: [
          if (recentProjects.isEmpty)
            NutriaMenuEntry(label: t.fileNoRecent, onPressed: null)
          else ...[
            for (final (path, label) in _recentLabels(recentProjects))
              NutriaMenuEntry(
                label: label,
                onPressed: () => commands.openRecent(path),
              ),
            NutriaMenuEntry(
              label: t.fileClearRecent,
              icon: Icons.clear_all,
              onPressed: commands.clearRecentProjects,
            ),
          ],
        ],
      ),
      NutriaMenuEntry(
        label: t.fileSaveProject,
        icon: Icons.save,
        shortcut: kShortcutSave,
        onPressed: commands.save,
      ),
      NutriaMenuEntry(
        label: t.fileSaveProjectAs,
        icon: Icons.save,
        shortcut: kShortcutSaveAs,
        onPressed: commands.saveAs,
      ),
      NutriaMenuEntry(
        label: t.fileExportProject,
        icon: Icons.arrow_forward,
        shortcut: kShortcutExport,
        onPressed: commands.export,
      ),
      NutriaMenuEntry(
        label: t.fileImportTwine,
        icon: Icons.account_tree,
        onPressed: commands.importTwine,
      ),
      NutriaMenuEntry(
        label: t.fileLocateMissing,
        icon: Icons.find_in_page,
        onPressed: commands.locateMissingFiles,
      ),
      NutriaMenuEntry(
        label: t.fileExit,
        icon: Icons.close,
        shortcut: kShortcutExit,
        onPressed: commands.exitApp,
      ),
    ],
  ),
  NutriaMenu(
    title: t.menuBarEdit,
    entries: [
      NutriaMenuEntry(
        label: t.editUndo,
        icon: Icons.undo,
        shortcut: kShortcutUndo,
        onPressed: canUndo ? commands.undo : null,
      ),
      NutriaMenuEntry(
        label: t.editRedo,
        icon: Icons.redo,
        shortcut: kShortcutRedo,
        onPressed: canRedo ? commands.redo : null,
      ),
      NutriaMenuEntry(
        label: t.editCut,
        icon: Icons.content_cut,
        shortcut: kShortcutCut,
        onPressed: canCopy ? commands.cut : null,
      ),
      NutriaMenuEntry(
        label: t.editCopy,
        icon: Icons.content_copy,
        shortcut: kShortcutCopy,
        onPressed: canCopy ? commands.copy : null,
      ),
      NutriaMenuEntry(
        label: t.editPaste,
        icon: Icons.content_paste,
        shortcut: kShortcutPaste,
        onPressed: canPaste ? commands.paste : null,
      ),
      NutriaMenuEntry(
        label: t.editDuplicate,
        icon: Icons.copy_all,
        shortcut: kShortcutDuplicate,
        onPressed: canCopy ? commands.duplicate : null,
      ),
      NutriaMenuEntry(
        label: t.editSelectAll,
        icon: Icons.select_all,
        shortcut: kShortcutSelectAll,
        onPressed: commands.selectAll,
      ),
      NutriaMenuEntry(
        label: t.editSelectOutsideMain,
        icon: Icons.highlight_alt,
        onPressed: commands.selectOutsideMainBranch,
      ),
      NutriaMenuEntry(
        label: t.editPlayPause,
        icon: Icons.play_arrow,
        shortcut: kShortcutPlayPause,
        onPressed: canPlay ? commands.playPause : null,
      ),
      NutriaMenuEntry(
        label: t.editCollapseAll,
        icon: Icons.unfold_less,
        onPressed: commands.collapseAll,
      ),
      NutriaMenuEntry(
        label: t.editRenameNode,
        icon: Icons.edit,
        shortcut: kShortcutRename,
        onPressed: commands.renameSelected,
      ),
      NutriaMenuEntry(
        label: t.editDisconnectNodes,
        icon: Icons.link_off,
        shortcut: kShortcutDisconnect,
        onPressed: commands.disconnectSelection,
      ),
      NutriaMenuEntry(
        label: t.editDeleteSelectedNodes,
        icon: Icons.delete_forever,
        shortcut: kShortcutDelete,
        onPressed: commands.deleteSelection,
      ),
      NutriaMenuEntry(
        label: t.editToggleGridSnapping,
        icon: preferences.gridSnapping ? Icons.check : Icons.grid_on_rounded,
        shortcut: kShortcutGridSnapping,
        onPressed: commands.toggleGridSnapping,
      ),
    ],
  ),
  NutriaMenu(
    title: t.menuBarView,
    entries: [
      NutriaMenuEntry(
        label: t.viewLanguage,
        icon: Icons.language,
        children: [
          for (final MapEntry(key: code, value: name) in kLanguageNames.entries)
            NutriaMenuEntry(
              label: name,
              icon: preferences.languageCode == code ? Icons.check : null,
              onPressed: () => commands.setLanguage(code),
            ),
        ],
      ),
      NutriaMenuEntry(
        label: t.viewTheme,
        icon: Icons.brush,
        children: [
          for (final (choice, label, icon) in [
            (ThemeChoice.dark, t.viewDarkTheme, Icons.dark_mode),
            (ThemeChoice.light, t.viewLightTheme, Icons.light_mode),
            (ThemeChoice.custom, t.viewCustomTheme, Icons.question_mark),
          ])
            NutriaMenuEntry(
              label: label,
              icon: preferences.theme == choice ? Icons.check : icon,
              onPressed: () => commands.setTheme(choice),
            ),
        ],
      ),
      NutriaMenuEntry(
        label: t.viewStoryGraph,
        icon: Icons.account_tree,
        shortcut: kShortcutGraphView,
        onPressed: () => commands.showView(EditorView.graph),
      ),
      NutriaMenuEntry(
        label: t.viewScreens,
        icon: Icons.dashboard_customize,
        shortcut: kShortcutScreensView,
        onPressed: () => commands.showView(EditorView.screens),
      ),
      NutriaMenuEntry(
        label: t.viewFrameAll,
        icon: Icons.fit_screen,
        shortcut: kShortcutFrameAll,
        onPressed: commands.frameAll,
      ),
      NutriaMenuEntry(
        label: t.viewFrameSelected,
        icon: Icons.center_focus_strong,
        shortcut: kShortcutFrameSelected,
        onPressed: commands.frameSelected,
      ),
      NutriaMenuEntry(
        label: t.viewProperties,
        icon: Icons.tab,
        shortcut: kShortcutLeftPanel,
        onPressed: () => commands.togglePanel(PanelSide.left),
      ),
      NutriaMenuEntry(
        label: t.viewVideoPlayer,
        icon: Icons.tab,
        shortcut: kShortcutRightPanel,
        onPressed: () => commands.togglePanel(PanelSide.right),
      ),
    ],
  ),
  NutriaMenu(
    title: t.menuBarPlay,
    entries: [
      NutriaMenuEntry(
        label: t.playFromStart,
        icon: Icons.play_arrow,
        shortcut: kShortcutPlayFromStart,
        onPressed: commands.playFromStart,
      ),
      NutriaMenuEntry(
        label: t.playFromSelected,
        icon: Icons.play_circle_outline,
        shortcut: kShortcutPlayFromSelected,
        onPressed: commands.playFromSelected,
      ),
    ],
  ),
  NutriaMenu(
    title: t.menuBarHelp,
    entries: [
      NutriaMenuEntry(
        label: t.helpAbout,
        icon: Icons.info,
        onPressed: commands.showAbout,
      ),
      NutriaMenuEntry(
        label: t.helpDocumentation,
        icon: Icons.link,
        onPressed: commands.openDocumentation,
      ),
      NutriaMenuEntry(
        label: t.helpGithub,
        icon: Icons.link,
        onPressed: commands.openGitHub,
      ),
    ],
  ),
];

/// Each recent project with its label: the file's name, and its folder's
/// too when two have the same name.
List<(String, String)> _recentLabels(List<String> paths) {
  final names = [for (final path in paths) p.basename(path)];
  return [
    for (final (i, path) in paths.indexed)
      (
        path,
        names.where((n) => n.toLowerCase() == names[i].toLowerCase()).length > 1
            ? '${names[i]}  (${p.basename(p.dirname(path))})'
            : names[i],
      ),
  ];
}
