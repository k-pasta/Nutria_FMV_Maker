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

/// Play mode: the project from its start, or from the selected node.
const kShortcutPlayFromStart = SingleActivator(LogicalKeyboardKey.f5);
const kShortcutPlayFromSelected = SingleActivator(
  LogicalKeyboardKey.f5,
  shift: true,
);
const kShortcutStopPlaying = SingleActivator(LogicalKeyboardKey.escape);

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

/// What a shortcut does: returns whether it applied. One that doesn't
/// (typing in a field, another view) lets the key go on, so the focused
/// widget (a text field's cursor keys) still gets it.
typedef AppShortcut = bool Function();

/// Key bindings for [commands].
Map<ShortcutActivator, AppShortcut> appShortcuts(
  AppCommands commands,
  bool Function() inGraphView,
) {
  AppShortcut always(VoidCallback action) => () {
    action();
    return true;
  };
  // The canvas and the previewed video: only in the node graph, and not
  // while typing (a field uses arrows and Space itself).
  AppShortcut inGraph(VoidCallback action) => () {
    if (!inGraphView() || isTyping()) return false;
    action();
    return true;
  };
  return {
    kShortcutNew: always(commands.newProject),
    kShortcutOpen: always(commands.open),
    kShortcutSave: always(commands.save),
    kShortcutSaveAs: always(commands.saveAs),
    kShortcutExport: always(commands.export),
    kShortcutExit: always(commands.exitApp),
    kShortcutPlayFromStart: always(commands.playFromStart),
    kShortcutPlayFromSelected: always(commands.playFromSelected),
    kShortcutUndo: always(commands.undo),
    kShortcutRedo: always(commands.redo),
    kShortcutRedoAlt: always(commands.redo),
    kShortcutDelete: always(commands.deleteSelection),
    kShortcutDisconnect: always(commands.disconnectSelection),
    kShortcutRename: always(commands.renameSelected),
    kShortcutGraphView: always(() => commands.showView(EditorView.graph)),
    kShortcutScreensView: always(() => commands.showView(EditorView.screens)),
    kShortcutCopy: always(commands.copy),
    kShortcutCut: always(commands.cut),
    kShortcutPaste: always(commands.paste),
    kShortcutDuplicate: always(commands.duplicate),
    kShortcutSelectAll: always(commands.selectAll),
    kShortcutGridSnapping: always(commands.toggleGridSnapping),
    kShortcutLeftPanel: always(() => commands.togglePanel(PanelSide.left)),
    kShortcutRightPanel: always(() => commands.togglePanel(PanelSide.right)),
    kShortcutFrameSelected: always(commands.frameSelected),
    kShortcutFrameAll: always(commands.frameAll),
    kShortcutPlayPause: inGraph(commands.playPause),
    kShortcutSeekBack: inGraph(() => commands.seekBy(-kSeekStep)),
    kShortcutSeekForward: inGraph(() => commands.seekBy(kSeekStep)),
    kShortcutVolumeUp: inGraph(() => commands.changeVolume(kVolumeStep)),
    kShortcutVolumeDown: inGraph(() => commands.changeVolume(-kVolumeStep)),
    for (final key in kShortcutZoomIn)
      key: always(() => commands.zoomCanvas(zoomIn: true)),
    for (final key in kShortcutZoomOut)
      key: always(() => commands.zoomCanvas(zoomIn: false)),
    for (final (:key, :direction) in kPanKeys)
      key: inGraph(() => commands.panCanvas(direction)),
  };
}

/// The app's keys while a story plays in Play mode: the story has the
/// others (see `PlayerKeys`), and no edit happens unseen.
Map<ShortcutActivator, AppShortcut> playShortcuts(AppCommands commands) {
  AppShortcut always(VoidCallback action) => () {
    action();
    return true;
  };
  return {
    kShortcutPlayFromStart: always(commands.playFromStart),
    kShortcutPlayFromSelected: always(commands.playFromSelected),
    kShortcutStopPlaying: always(commands.stopPlaying),
    kShortcutExit: always(commands.exitApp),
  };
}

/// Whether the keyboard focus is in a text field.
bool isTyping() {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return false;
  // The focused node belongs to the field's inner Focus, below EditableText.
  return context.widget is EditableText ||
      context.findAncestorWidgetOfExactType<EditableText>() != null;
}

/// Runs [bindings] for the keys that reach it. Unlike `CallbackShortcuts`,
/// a binding that doesn't apply leaves the key unhandled, so it goes on to
/// the text editing shortcuts above (a field's cursor keys).
class AppShortcuts extends StatelessWidget {
  const AppShortcuts({super.key, required this.bindings, required this.child});

  final Map<ShortcutActivator, AppShortcut> bindings;
  final Widget child;

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onKeyEvent: (node, event) {
      if (event is KeyUpEvent) return KeyEventResult.ignored;
      for (final MapEntry(key: activator, value: run) in bindings.entries) {
        if (activator.accepts(event, HardwareKeyboard.instance)) {
          return run() ? KeyEventResult.handled : KeyEventResult.ignored;
        }
      }
      return KeyEventResult.ignored;
    },
    child: child,
  );
}
