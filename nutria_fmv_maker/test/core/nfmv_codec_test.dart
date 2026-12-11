import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:nutria_fmv_maker/core/document/node.dart';
import 'package:nutria_fmv_maker/core/document/project_document.dart';
import 'package:nutria_fmv_maker/core/document/screen.dart';
import 'package:nutria_fmv_maker/core/graph/screen_ops.dart';
import 'package:nutria_fmv_maker/core/serialization/nfmv_codec.dart';
import 'package:path/path.dart' as p;

import 'fixtures.dart';

void main() {
  test('round-trips a document', () {
    final doc = storyFixture();
    expect(NfmvCodec.decode(NfmvCodec.encode(doc)), doc);
  });

  test('stores relative video paths and prefers them when the file exists', () {
    final doc = storyFixture();
    final encoded = NfmvCodec.encode(doc, projectDir: r'C:\projects\story');
    final videos = jsonDecode(encoded)['media'] as List;
    expect(videos.first['relativePath'], '../../videos/a.mp4');

    // The project folder (with videos) was moved to another machine.
    final moved = NfmvCodec.decode(
      encoded,
      projectDir: r'D:\stories\story',
      fileExists: (path) => path.startsWith(r'D:\'),
    );
    expect(moved.media.first.path, r'D:\videos\a.mp4');

    // Relative file missing: fall back to the absolute path.
    final fallback = NfmvCodec.decode(
      encoded,
      projectDir: r'D:\stories\story',
      fileExists: (_) => false,
    );
    expect(fallback.media.first.path, r'C:\videos\a.mp4');
  }, testOn: 'windows');

  test('reads relative paths saved on Windows with backslashes anywhere', () {
    final json = jsonDecode(NfmvCodec.encode(storyFixture())) as Map;
    (json['media'] as List).first['relativePath'] = r'media\a.mp4';
    final projectDir = p.join(p.rootPrefix(p.current), 'stories', 'story');
    final expected = p.join(projectDir, 'media', 'a.mp4');
    final opened = NfmvCodec.decode(
      jsonEncode(json),
      projectDir: projectDir,
      fileExists: (path) => path == expected,
    );
    expect(opened.media.first.path, expected);
  });

  test('rejects files from before format versioning', () {
    expect(
      () => NfmvCodec.decode('{"nodes": [], "videos": []}'),
      throwsA(
        isA<NfmvFormatException>().having(
          (e) => e.reason,
          'reason',
          NfmvReason.unsupportedOldVersion,
        ),
      ),
    );
  });

  test('reads version 1, which called the imported files "videos"', () {
    final json = jsonDecode(NfmvCodec.encode(storyFixture())) as Map;
    json['formatVersion'] = 1;
    json['videos'] = json.remove('media');
    final read = NfmvCodec.decode(jsonEncode(json));
    expect(read.media, storyFixture().media);
    expect(read.formatVersion, kNfmvFormatVersion);
  });

  test('reads version 2, which linked one subtitle file per video', () {
    final json = jsonDecode(NfmvCodec.encode(storyFixture())) as Map;
    json['formatVersion'] = 2;
    final media = json['media'] as List;
    (media.first as Map)['subtitleId'] = 'srt';
    media.add({'id': 'srt', 'path': r'C:.srt'});
    final read = NfmvCodec.decode(jsonEncode(json));
    expect(read.media.first.subtitles, {'': 'srt'});
    expect(read.formatVersion, kNfmvFormatVersion);
  });

  test('reads version 3, which kept pause music on the node (dropped since '
      'version 8: answer screens have the music while choosing)', () {
    final json = jsonDecode(NfmvCodec.encode(storyFixture())) as Map;
    json['formatVersion'] = 3;
    final nodes = json['nodes'] as Map;
    final branched =
        nodes.values.firstWhere((n) => (n as Map)['type'] == 'branchedVideo')
            as Map;
    branched['pauseMusicId'] = 'tick';
    branched['pauseMusicFadeOutMs'] = 500;
    final read = NfmvCodec.decode(jsonEncode(json));
    final node = read.nodes[branched['id']]! as BranchedVideoNode;
    expect(node.overrides.musicTrackId, isNull);
    expect(read.formatVersion, kNfmvFormatVersion);
  });

  test('rejects files from a newer version', () {
    expect(
      () => NfmvCodec.decode('{"formatVersion": 999}'),
      throwsA(
        isA<NfmvFormatException>().having(
          (e) => e.reason,
          'reason',
          NfmvReason.unsupportedNewVersion,
        ),
      ),
    );
  });

  test('rejects garbage and documents without an origin', () {
    for (final source in ['not json', '[1,2]', '{"formatVersion": 1}']) {
      expect(
        () => NfmvCodec.decode(source),
        throwsA(isA<NfmvFormatException>()),
        reason: source,
      );
    }
  });

  test('version 5: pause choice screens and node music and questions move', () {
    final doc = storyFixture();
    final json = jsonDecode(NfmvCodec.encode(doc)) as Map<String, dynamic>;
    json['formatVersion'] = 5;
    (json['settings'] as Map<String, dynamic>)
      ..['pauseOnEnd'] = true
      ..['endChoiceScreenId'] = 'end';
    json['screens'] = [
      ...json['screens'] as List,
      {'id': 'end', 'kind': 'endChoice', 'elements': <Object>[]},
    ];
    final nodes = json['nodes'] as Map<String, dynamic>;
    final branched =
        nodes.values.firstWhere((n) => (n as Map)['type'] == 'branchedVideo')
            as Map<String, dynamic>;
    branched['question'] = 'Left or right?';
    branched['music'] = {'audioId': 'song', 'loop': true};

    final read = NfmvCodec.decode(jsonEncode(json));
    expect(read.screenById('end')!.kind, ScreenKind.choice);
    expect(read.screenById('end')!.name, 'Pause Choice Screen');
    expect(read.settings.choiceScreenId, 'end', reason: 'it waited');
    final node = read.nodes[branched['id']]! as BranchedVideoNode;
    expect(node.question, 'Left or right?');
    expect(node.overrides.showQuestion, isTrue);
    // Version 8: the music cue became a track the node picks.
    expect(node.overrides.musicTrackId, read.musicTracks.single.id);
    expect(read.musicTracks.single.audioId, 'song');
    expect(read.musicTracks.single.loop, isTrue);
    expect(read.formatVersion, kNfmvFormatVersion);
  });
}
