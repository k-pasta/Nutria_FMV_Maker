// The keyboard shortcut table. Menus show the same activators.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:nutria_fmv_maker/app/app_commands.dart';
import 'package:nutria_fmv_maker/features/screens/providers/screens_provider.dart';
import 'package:nutria_fmv_maker/features/shell/providers/panel_layout_provider.dart';

const kShortcutNew = SingleActivator(LogicalKeyboardKey.keyN, control: true);
const kShortcutOpen = SingleActivator(LogicalKeyboardKey.keyO, control: true);
const kShortcutSave = SingleActivator(LogicalKeyboardKey.keyS, control: true);
const kShortcutSaveAs = SingleActivator(
  LogicalKeyboardKey.keyS,
  control: true,
  shift: true,
);
const kShortcutExport = SingleActivator(LogicalKeyboardKey.keyE, control: true);
const kShortcutExit = SingleActivator(LogicalKeyboardKey.keyQ, control: true);
const kShortcutUndo = SingleActivator(LogicalKeyboardKey.keyZ, control: true);
const kShortcutRedo = SingleActivator(LogicalKeyboardKey.keyY, control: true);
const kShortcutRedoAlt = SingleActivator(
  LogicalKeyboardKey.keyZ,
  control: true,
  shift: true,
);
const kShortcutDelete = SingleActivator(LogicalKeyboardKey.delete);
const kShortcutDisconnect = SingleActivator(
  LogicalKeyboardKey.delete,
  control: true,
);
const kShortcutRename = SingleActivator(LogicalKeyboardKey.f2);
const kShortcutCopy = SingleActivator(LogicalKeyboardKey.keyC, control: true);
const kShortcutCut = SingleActivator(LogicalKeyboardKey.keyX, control: true);
const kShortcutPaste = SingleActivator(LogicalKeyboardKey.keyV, control: true);
const kShortcutDuplicate = SingleActivator(
  LogicalKeyboardKey.keyD,
  control: true,
);
const kShortcutSelectAll = SingleActivator(
  LogicalKeyboardKey.keyA,
  control: true,
);
const kShortcutGridSnapping = SingleActivator(
  LogicalKeyboardKey.keyG,
  control: true,
);

/// Previewed video: play/pause, seek, volume.
const kShortcutPlayPause = SingleActivator(LogicalKeyboardKey.space);
const kShortcutSeekBack = SingleActivator(
  LogicalKeyboardKey.arrowLeft,
  control: true,
);
const kShortcutSeekForward = SingleActivator(
  LogicalKeyboardKey.arrowRight,
  control: true,
);
const kShortcutVolumeUp = SingleActivator(
  LogicalKeyboardKey.arrowUp,
  control: true,
);
const kShortcutVolumeDown = SingleActivator(
  LogicalKeyboardKey.arrowDown,
  control: true,
);

/// How far Ctrl+arrows seek and change the volume.
const kSeekStep = Duration(seconds: 5);
const kVolumeStep = 10.0;

/// Single-key shortcuts. `NutriaTextField` blocks these while typing.
const kShortcutLeftPanel = SingleActivator(LogicalKeyboardKey.keyT);
const kShortcutRightPanel = SingleActivator(LogicalKeyboardKey.keyN);
const kShortcutFrameSelected = SingleActivator(LogicalKeyboardKey.keyF);
const kShortcutFrameAll = SingleActivator(LogicalKeyboardKey.home);
const kShortcutGraphView = SingleActivator(
  LogicalKeyboardKey.digit1,
  control: true,
);
const kShortcutScreensView = SingleActivator(
  LogicalKeyboardKey.digit2,
  control: true,
);
const kShortcutZoomIn = [
  SingleActivator(LogicalKeyboardKey.add),
  SingleActivator(LogicalKeyboardKey.numpadAdd),
  // "+" shares the "=" key on most layouts.
  SingleActivator(LogicalKeyboardKey.equal),
];
const kShortcutZoomOut = [
  SingleActivator(LogicalKeyboardKey.minus),
  SingleActivator(LogicalKeyboardKey.numpadSubtract),
];

/// Arrow keys pan the canvas, except while typing in a text field.
const kPanKeys = [
  (
    key: SingleActivator(LogicalKeyboardKey.arrowLeft),
    direction: Offset(-1, 0),
  ),
  (
    key: SingleActivator(LogicalKeyboardKey.arrowRight),
    direction: Offset(1, 0),
  ),
  (key: SingleActivator(LogicalKeyboardKey.arrowUp), direction: Offset(0, -1)),
  (key: SingleActivator(LogicalKeyboardKey.arrowDown), direction: Offset(0, 1)),
];

/// Key bindings for [commands].
Map<ShortcutActivator, VoidCallback> appShortcuts(AppCommands commands) => {
  kShortcutNew: commands.newProject,
  kShortcutOpen: commands.open,
  kShortcutSave: commands.save,
  kShortcutSaveAs: commands.saveAs,
  kShortcutExport: commands.export,
  kShortcutExit: commands.exitApp,
  kShortcutUndo: commands.undo,
  kShortcutRedo: commands.redo,
  kShortcutRedoAlt: commands.redo,
  kShortcutDelete: commands.deleteSelection,
  kShortcutDisconnect: commands.disconnectSelection,
  kShortcutRename: commands.renameSelected,
  kShortcutGraphView: () => commands.showView(EditorView.graph),
  kShortcutScreensView: () => commands.showView(EditorView.screens),
  kShortcutCopy: commands.copy,
  kShortcutCut: commands.cut,
  kShortcutPaste: commands.paste,
  kShortcutDuplicate: commands.duplicate,
  kShortcutSelectAll: commands.selectAll,
  kShortcutGridSnapping: commands.toggleGridSnapping,
  kShortcutLeftPanel: () => commands.togglePanel(PanelSide.left),
  kShortcutRightPanel: () => commands.togglePanel(PanelSide.right),
  kShortcutFrameSelected: commands.frameSelected,
  kShortcutFrameAll: commands.frameAll,
  kShortcutPlayPause: commands.playPause,
  kShortcutSeekBack: _notTyping(() => commands.seekBy(-kSeekStep)),
  kShortcutSeekForward: _notTyping(() => commands.seekBy(kSeekStep)),
  kShortcutVolumeUp: _notTyping(() => commands.changeVolume(kVolumeStep)),
  kShortcutVolumeDown: _notTyping(() => commands.changeVolume(-kVolumeStep)),
  for (final key in kShortcutZoomIn)
    key: () => commands.zoomCanvas(zoomIn: true),
  for (final key in kShortcutZoomOut)
    key: () => commands.zoomCanvas(zoomIn: false),
  for (final (:key, :direction) in kPanKeys)
    key: _notTyping(() => commands.panCanvas(direction)),
};

/// Whether the keyboard focus is in a text field.
bool isTyping() {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return false;
  // The focused node belongs to the field's inner Focus, below EditableText.
  return context.widget is EditableText ||
      context.findAncestorWidgetOfExactType<EditableText>() != null;
}

/// [action], except while typing: arrow keys a text field leaves unused
/// (Up in a one-line field, Left at its start) must not move the canvas or
/// the video.
VoidCallback _notTyping(VoidCallback action) => () {
  if (!isTyping()) action();
};
