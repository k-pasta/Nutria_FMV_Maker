import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show EditableText;
import 'package:nutria_fmv_maker/features/canvas/providers/canvas_view_provider.dart';
import 'package:nutria_fmv_maker/features/media_library/widgets/media_library_panel.dart';
import 'package:nutria_fmv_maker/features/screens/providers/screens_provider.dart';
import 'package:nutria_fmv_maker/features/shell/providers/panel_layout_provider.dart';
import 'package:nutria_fmv_maker/services/project_file_service.dart';

import 'app_tester.dart';
import 'harness.dart';

void main() {
  testWidgets('arrow keys in a text field move the caret, not the canvas', (
    tester,
  ) async {
    final c = await pumpApp(tester);
    final view = c.read(canvasViewProvider).value.clone();
    await tester.showKeyboard(find.byType(EditableText).first);
    await tester.enterText(find.byType(EditableText).first, 'ab');
    for (final key in [
      LogicalKeyboardKey.arrowLeft,
      LogicalKeyboardKey.arrowLeft,
      LogicalKeyboardKey.arrowLeft,
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.arrowUp,
      LogicalKeyboardKey.arrowDown,
    ]) {
      await tester.sendKeyEvent(key);
      await tester.pump();
    }
    expect(c.read(canvasViewProvider).value, view);
    // The caret really moved: Left twice from the end puts it at the start.
    final field = tester.widget<EditableText>(find.byType(EditableText).first);
    field.controller.selection = const TextSelection.collapsed(offset: 2);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    expect(field.controller.selection.baseOffset, 0);
  });

  testWidgets('Space plays the preview only in the node graph', (tester) async {
    final c = await pumpApp(tester);
    // In the graph, Space is the preview's (handled).
    expect(await tester.sendKeyEvent(LogicalKeyboardKey.space), isTrue);
    c.read(editorViewProvider.notifier).show(EditorView.screens);
    await tester.pumpAndSettle();
    expect(await tester.sendKeyEvent(LogicalKeyboardKey.space), isFalse);
  });

  testWidgets('the import dialog offers one file type at a time, starting '
      'on supported files', (tester) async {
    final files = MemoryProjectFiles();
    final c = await pumpApp(
      tester,
      overrides: [projectFileServiceProvider.overrideWithValue(files)],
    );
    c.read(panelLayoutProvider.notifier).showSection(LeftPanelSection.media);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Import media'));
    await tester.pumpAndSettle();
    final names = [for (final f in files.lastFilters!) f.name];
    expect(names, [
      'All files',
      'Supported files',
      'Video files',
      'Audio files',
      'Image files',
      'Subtitle files',
      'Font files',
    ]);
    expect(files.lastFilters![kSupportedFilesFilter].name, 'Supported files');
    expect(files.lastFilters!.first.extensions, isEmpty, reason: 'every file');
  });
}
