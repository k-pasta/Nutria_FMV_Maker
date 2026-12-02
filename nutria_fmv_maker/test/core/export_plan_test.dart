// Export paths: never absolute; copies get unique names in `media`.
import 'package:flutter_test/flutter_test.dart';
import 'package:nutria_fmv_maker/core/document/edge.dart';
import 'package:nutria_fmv_maker/core/document/media.dart';
import 'package:nutria_fmv_maker/core/document/node.dart';
import 'package:nutria_fmv_maker/core/document/position.dart';
import 'package:nutria_fmv_maker/core/document/project_document.dart';
import 'package:nutria_fmv_maker/core/graph/graph_ops.dart';
import 'package:nutria_fmv_maker/core/graph/ports.dart';
import 'package:nutria_fmv_maker/core/protocol/export_plan.dart';
import 'package:nutria_fmv_maker/core/protocol/fmv_exporter.dart';

void main() {
  // origin → a → b; c isn't used.
  final doc = ProjectDocument.empty()
      .copyWith(
        media: const [
          MediaAsset(id: 'a', path: r'C:\films\intro.mp4'),
          MediaAsset(id: 'b', path: r'C:\films\part2\Intro.mp4'),
          MediaAsset(id: 'c', path: r'C:\films\unused.mp4'),
          MediaAsset(id: 'd', path: r'D:\other\end.mp4'),
        ],
      )
      .putNode(
        const SimpleVideoNode(id: 'na', position: Position.zero, videoId: 'a'),
      )
      .putNode(
        const SimpleVideoNode(id: 'nb', position: Position.zero, videoId: 'b'),
      )
      .putNode(
        const SimpleVideoNode(id: 'nd', position: Position.zero, videoId: 'd'),
      )
      .connect(
        const PortRef(nodeId: kOriginNodeId, port: kNextPortKey),
        PortRef.input('na'),
      )
      .connect(
        const PortRef(nodeId: 'na', port: kNextPortKey),
        PortRef.input('nb'),
      )
      .connect(
        const PortRef(nodeId: 'nb', port: kNextPortKey),
        PortRef.input('nd'),
      );

  List<String?> videos(ExportPlan plan) => [
    for (final n in exportFmv(plan.document).project.nodes.values) n.video,
  ];

  test('a folder or bundle copies the used files into media, with unique '
      'names', () {
    final plan = planExport(doc, ExportMode.folder, exportDir: r'C:\out');
    expect(videos(plan), [
      'media/intro.mp4',
      'media/Intro (2).mp4',
      'media/end.mp4',
    ]);
    expect(plan.copies.map((c) => c.from), [
      r'C:\films\intro.mp4',
      r'C:\films\part2\Intro.mp4',
      r'D:\other\end.mp4',
    ]);
  });

  test('relative: paths from the story; another drive is copied', () {
    final plan = planExport(
      doc,
      ExportMode.relative,
      exportDir: r'C:\films\export',
    );
    expect(videos(plan), [
      '../intro.mp4',
      '../part2/Intro.mp4',
      'media/end.mp4',
    ]);
    expect(plan.copies.single.from, r'D:\other\end.mp4');
  });

  test('no export writes an absolute path', () {
    for (final mode in ExportMode.values) {
      final json = exportFmv(
        planExport(doc, mode, exportDir: r'C:\out').document,
      ).project.encode();
      expect(json, isNot(contains(r'C:\')), reason: '$mode');
      expect(json, isNot(contains(r'D:\')), reason: '$mode');
    }
  });
}
