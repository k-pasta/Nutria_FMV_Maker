// The Credits button opens a video or a credits screen; opening nothing is
// an export problem.
import 'package:flutter_test/flutter_test.dart';
import 'package:nutria_fmv_maker/core/document/media.dart';
import 'package:nutria_fmv_maker/core/document/project_document.dart';
import 'package:nutria_fmv_maker/core/document/screen.dart';
import 'package:nutria_fmv_maker/core/graph/graph_ops.dart';
import 'package:nutria_fmv_maker/core/graph/screen_ops.dart';
import 'package:nutria_fmv_maker/core/protocol/fmv_exporter.dart';

void main() {
  ProjectDocument withCredits() => ProjectDocument.empty().addScreenElement(
    'menu',
    'cred',
    ScreenElementKind.credits,
  );

  test('an unlinked Credits button is an export problem', () {
    final export = exportFmv(withCredits());
    expect(
      export.issues.where((i) => i.type == ExportIssueType.creditsUnlinked),
      [(type: ExportIssueType.creditsUnlinked, nodeId: 'cred')],
    );
  });

  test('linked to a credits screen: the screen is exported, with its Back '
      'button', () {
    var n = 0;
    final doc = withCredits()
        .addScreen(ScreenKind.credits, 'roll', 'Roll', () => 'e${n++}')
        .setScreenElementLink('cred', 'roll');
    final export = exportFmv(doc);
    expect(
      export.issues.where((i) => i.type == ExportIssueType.creditsUnlinked),
      isEmpty,
    );
    final button = export.project.menuScreen.elements.firstWhere(
      (e) => e.kind == 'credits',
    );
    expect(button.screen, 'roll');
    expect(
      export.project.screens['roll']!.elements.map((e) => e.kind),
      contains('back'),
    );
  });

  test('linked to a video: its path', () {
    final (imported, videoId) = withCredits().importMedia(
      const MediaAsset(id: 'v', path: 'C:/films/credits.mp4'),
    );
    final doc = imported.setScreenElementLink('cred', videoId);
    final button = exportFmv(
      doc,
    ).project.menuScreen.elements.firstWhere((e) => e.kind == 'credits');
    expect(button.video, 'C:/films/credits.mp4');
    // The video removed: nothing again.
    expect(
      exportFmv(doc.copyWith(media: const [])).issues.map((i) => i.type),
      contains(ExportIssueType.creditsUnlinked),
    );
  });
}
