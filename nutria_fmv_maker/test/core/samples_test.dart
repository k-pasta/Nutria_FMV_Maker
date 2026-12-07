// The sample projects in ../samples load, have their media, and export cleanly.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nutria_fmv_maker/core/document/node.dart';
import 'package:nutria_fmv_maker/core/graph/logic_check.dart';
import 'package:nutria_fmv_maker/core/protocol/fmv_exporter.dart';
import 'package:nutria_fmv_maker/core/serialization/nfmv_codec.dart';
import 'package:path/path.dart' as p;

void main() {
  final dir = Directory(p.normalize(p.absolute('..', 'samples')));
  final files =
      dir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.nfmv'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  // The media are generated (tool/make_samples.dart), not committed.
  final hasMedia = Directory(p.join(dir.path, 'media')).existsSync();

  test('there are sample projects', () => expect(files, isNotEmpty));

  for (final file in files) {
    test(p.basename(file.path), () {
      // Rejected here when the format changed: run tool/make_samples.dart.
      final doc = NfmvCodec.decode(
        file.readAsStringSync(),
        projectDir: dir.path,
        fileExists: (path) => File(path).existsSync(),
      );
      if (hasMedia) {
        for (final media in doc.media) {
          expect(File(media.path).existsSync(), isTrue, reason: media.path);
        }
      }
      final export = exportFmv(doc);
      expect(export.issues, isEmpty);
      expect(export.project.nodes, isNotEmpty);
      for (final node in doc.nodes.values) {
        if (node is ChangeVariableNode || node is CompareNode) {
          expect(logicProblem(doc, node), isNull, reason: node.id);
        }
      }
    });
  }
}
