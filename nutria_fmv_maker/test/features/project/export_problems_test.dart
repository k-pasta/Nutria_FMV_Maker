import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutria_fmv_maker/core/document/edge.dart';
import 'package:nutria_fmv_maker/core/document/position.dart';
import 'package:nutria_fmv_maker/core/graph/graph_ops.dart';
import 'package:nutria_fmv_maker/core/graph/ports.dart';
import 'package:nutria_fmv_maker/core/protocol/export_plan.dart';
import 'package:nutria_fmv_maker/features/media_library/providers/media_editor.dart';
import 'package:nutria_fmv_maker/features/preferences/providers/preferences_provider.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_provider.dart';
import 'package:nutria_fmv_maker/features/project/providers/graph_editor.dart';
import 'package:nutria_fmv_maker/features/selection/providers/selection_provider.dart';
import 'package:nutria_fmv_maker/features/shell/providers/panel_layout_provider.dart';
import 'package:nutria_fmv_maker/services/project_file_service.dart';

import '../app_tester.dart';
import '../harness.dart';

void main() {
  testWidgets('problems in the main branch: listed in the Project section, '
      'and a warning before exporting', (tester) async {
    final files = MemoryProjectFiles()..nextSavePath = 'story.fmv';
    final c = await pumpApp(
      tester,
      overrides: [projectFileServiceProvider.overrideWithValue(files)],
    );
    final editor = c.read(graphEditorProvider);
    final id = editor.addVideoNode(
      const Position(-100, -300),
      type: DefaultNodeType.simpleVideo,
    );
    c
        .read(documentProvider.notifier)
        .apply(
          'Connect',
          (d) => d.connect(
            PortRef(nodeId: d.origin.id, port: kNextPortKey),
            PortRef.input(id),
          ),
        );
    // One more, not reached from the origin: not a problem, but counted.
    final stray = editor.addVideoNode(const Position(300, 300));
    c.read(panelLayoutProvider.notifier).showSection(LeftPanelSection.project);
    await tester.pumpAndSettle();
    expect(find.text('Untitled node: No video'), findsOneWidget);
    expect(
      find.text('2 (1 in the main branch, 1 not reached)'),
      findsOneWidget,
    );

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyE);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(find.text('Export Anyway'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(files.lastExportStory, isNull, reason: 'cancelled');

    c.read(graphEditorProvider).selectOutsideMainBranch();
    expect(c.read(selectionProvider).selected, {stray});
  });

  testWidgets('export asks how; a bundle gets the story with media paths '
      'inside it', (tester) async {
    final files = MemoryProjectFiles()..nextSavePath = 'story.fmvpack';
    final c = await pumpApp(
      tester,
      overrides: [projectFileServiceProvider.overrideWithValue(files)],
    );
    final editor = c.read(graphEditorProvider);
    final mediaEditor = c.read(mediaEditorProvider);
    mediaEditor.importFiles([r'C:ilms\intro.mp4']);
    final id = editor.addVideoNode(const Position(-100, -300));
    final videoId = c.read(documentProvider).document.media.single.id;
    editor.setVideo(id, videoId);
    c
        .read(documentProvider.notifier)
        .apply(
          'Connect',
          (d) => d.connect(
            PortRef(nodeId: d.origin.id, port: kNextPortKey),
            PortRef.input(id),
          ),
        );
    await tester.pumpAndSettle();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyE);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    // A click beside the dialog closes it, exporting nothing.
    expect(find.text('.fmvpack'), findsOneWidget);
    await tester.tapAt(const Offset(20, 450));
    await tester.pumpAndSettle();
    expect(find.text('.fmvpack'), findsNothing);
    expect(files.lastExportStory, isNull);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyE);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    await tester.tap(find.text('.fmvpack'));
    await tester.pumpAndSettle();
    expect(files.lastExportMode, ExportMode.bundle);
    expect(files.lastExportStory, contains('"media/intro.mp4"'));
    expect(files.lastExportStory, isNot(contains('films')));
    expect(files.lastExportCopies.single.from, r'C:ilms\intro.mp4');
    // The notification goes away by itself.
    await tester.pump(const Duration(seconds: 30));
  });
}
