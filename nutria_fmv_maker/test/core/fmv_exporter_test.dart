import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nutria_fmv_maker/core/document/edge.dart';
import 'package:nutria_fmv_maker/core/document/media.dart';
import 'package:nutria_fmv_maker/core/document/node.dart';
import 'package:nutria_fmv_maker/core/document/position.dart';
import 'package:nutria_fmv_maker/core/document/project_document.dart';
import 'package:nutria_fmv_maker/core/document/voting.dart';
import 'package:nutria_fmv_maker/core/graph/graph_ops.dart';
import 'package:nutria_fmv_maker/core/graph/ports.dart';
import 'package:nutria_fmv_maker/core/protocol/fmv_exporter.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';

import 'fixtures.dart';

void main() {
  group('exportFmv', () {
    test('audience voting is exported only when allowed', () {
      expect(exportFmv(storyFixture()).project.voting, isNull);
      final voting = exportFmv(
        storyFixture().copyWith(
          voting: const VotingSettings(
            enabled: true,
            waitForVotes: false,
            decision: VoteDecision.hostEndsVoting,
            ties: VoteTies.host,
          ),
        ),
      ).project.voting!;
      expect(voting.waitForVotes, isFalse);
      expect(voting.decision, FmvVoteDecision.hostEndsVoting);
      expect(voting.ties, FmvVoteTies.host);
    });

    test('matches the golden .fmv shared with the Player', () {
      final golden = jsonDecode(
        File('test/core/golden/story_export.fmv').readAsStringSync(),
      );
      final export = exportFmv(storyFixture());
      // Round-trip through JSON so we compare exactly what gets written.
      expect(jsonDecode(jsonEncode(export.project.toJson())), golden);
    });

    test('reads back unchanged through the shared protocol package', () {
      // What the Player reads: the written text, parsed by the package.
      final written = exportFmv(storyFixture()).project.encode();
      final read = FmvProject.decode(written);
      expect(read.encode(), written);
      expect(read.startNodeId, '001');
      expect(read.nodes['001']!.choices!.map((c) => c.target), ['002', '003']);
    });

    test('reports unconnected choices with text', () {
      final export = exportFmv(storyFixture());
      expect(export.issues, [
        (type: ExportIssueType.unconnectedChoice, nodeId: 'A'),
      ]);
    });

    test('reports reachable video nodes without a video', () {
      final doc = storyFixture().copyWith(media: const []);
      final missing = exportFmv(doc).issues
          .where((i) => i.type == ExportIssueType.missingVideo)
          .map((i) => i.nodeId);
      expect(missing, unorderedEquals(['A', 'B', 'C']));
    });

    test('a question with a single answer warns unless allowed', () {
      var doc = ProjectDocument.empty()
          .putNode(
            newBranchedVideoNode(
              id: 'N',
              position: Position.zero,
              newId: sequentialIds('c'),
            ),
          )
          .putNode(const SimpleVideoNode(id: 'T', position: Position.zero));
      final only = (doc.node('N') as BranchedVideoNode).choices.first;
      doc = doc
          .connect(
            PortRef(nodeId: doc.origin.id, port: kNextPortKey),
            PortRef.input('N'),
          )
          .connect(PortRef(nodeId: 'N', port: only.id), PortRef.input('T'));
      bool warns(FmvExport e) =>
          e.issues.any((i) => i.type == ExportIssueType.singleChoice);
      expect(warns(exportFmv(doc)), isTrue);
      expect(warns(exportFmv(doc, allowSingleChoice: true)), isFalse);
    });

    test('subtitles per language: the main one, plus every track', () {
      final doc = ProjectDocument.empty()
          .copyWith(
            info: const ProjectInfo(languages: ['el', 'en']),
            media: const [
              MediaAsset(id: 'v', path: 'a.mp4'),
              MediaAsset(id: 'el', path: 'a.el.srt'),
              MediaAsset(id: 'en', path: 'a.en.srt'),
            ],
          )
          .putNode(
            const SimpleVideoNode(
              id: 'N',
              position: Position.zero,
              videoId: 'v',
            ),
          )
          .linkSubtitle('v', 'en', language: 'en')
          .linkSubtitle('v', 'el', language: 'el');
      final linked = doc.connect(
        PortRef(nodeId: doc.origin.id, port: kNextPortKey),
        PortRef.input('N'),
      );
      final project = exportFmv(linked).project;
      expect(project.info.languages, ['el', 'en']);
      final node = project.nodes['001']!;
      expect(node.subtitles, 'a.el.srt');
      expect(node.subtitleTracks, {'el': 'a.el.srt', 'en': 'a.en.srt'});
    });

    test('an empty project exports no nodes', () {
      final export = exportFmv(ProjectDocument.empty());
      expect(export.project.toJson()['Nodes'], isEmpty);
      expect(export.project.toJson()['ProjectInfo'], isEmpty);
    });
  });

  test('the question shows by its setting; music comes from the defaults', () {
    var doc = storyFixture();
    final node = doc.nodes.values.whereType<BranchedVideoNode>().first;
    doc = doc.setQuestion(node.id, 'Which way?');
    String? question() => exportFmv(
      doc,
    ).project.nodes.values.firstWhere((n) => n.isBranched).question;
    expect(question(), isNull, reason: 'Show Question is off by default');
    doc = doc.editDefaults(0, (s) => s.copyWith(showQuestion: true));
    expect(question(), 'Which way?');
  });

  test('from a node (Play mode): it is 001, with only what it reaches', () {
    final doc = storyFixture();
    final whole = exportFmv(doc);
    expect(whole.ids, containsPair('A', '001'));

    // B goes on to C only.
    final fromB = exportFmv(doc, from: 'B');
    expect(fromB.project.startNodeId, '001');
    expect(fromB.ids['B'], '001');
    expect(fromB.ids['C'], '002');
    expect(fromB.project.nodes.keys, ['001', '002']);
    expect(fromB.project.nodes['001']!.video, r'C:\videos\b.mp4');
    expect(fromB.project.nodes['001']!.target, '002');

    // The origin (or nothing playable) means from the start.
    expect(
      exportFmv(doc, from: kOriginNodeId).project.encode(),
      whole.project.encode(),
    );
  });

  test('answer conditions: written with node ids in visited(); one that '
      "can't be read is an issue", () {
    // A (Yes → B, No → C) and B → C: Yes needs C visited, No B.
    var doc = storyFixture()
        .renameNode('B', 'Bridge')
        .renameNode('C', 'Cave')
        .setChoiceCondition('A', 'yes', 'visited("Cave")')
        .setChoiceCondition('A', 'no', 'visited("Bridge") and not false');
    var export = exportFmv(doc);
    final a = export.project.nodes[export.ids['A']]!;
    expect(a.choices!.map((c) => c.condition), [
      'visited("${export.ids['C']}")',
      'visited("${export.ids['B']}") and not false',
    ]);
    expect(
      export.issues.where((i) => i.type == ExportIssueType.invalidLogic),
      isEmpty,
    );

    // Two nodes called the same can't be told apart.
    doc = doc.renameNode('B', 'Cave');
    export = exportFmv(doc);
    expect(
      export.issues.where((i) => i.type == ExportIssueType.invalidLogic),
      [(type: ExportIssueType.invalidLogic, nodeId: 'A')],
    );
  });
}
