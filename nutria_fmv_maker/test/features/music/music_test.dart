// Music: background tracks that video nodes pick, screen music, the move
// from version 7's music cues, and dropping audio on nodes.
import 'dart:convert';

import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutria_fmv_maker/core/document/edge.dart';
import 'package:nutria_fmv_maker/core/document/media.dart';
import 'package:nutria_fmv_maker/core/document/music.dart';
import 'package:nutria_fmv_maker/core/document/node.dart';
import 'package:nutria_fmv_maker/core/document/position.dart';
import 'package:nutria_fmv_maker/core/document/project_document.dart';
import 'package:nutria_fmv_maker/core/document/screen.dart';
import 'package:nutria_fmv_maker/core/document/video_settings.dart';
import 'package:nutria_fmv_maker/core/graph/graph_ops.dart';
import 'package:nutria_fmv_maker/core/graph/ports.dart';
import 'package:nutria_fmv_maker/core/graph/screen_ops.dart';
import 'package:nutria_fmv_maker/core/protocol/fmv_exporter.dart';
import 'package:nutria_fmv_maker/core/serialization/nfmv_codec.dart';
import 'package:nutria_fmv_maker/features/media_library/providers/media_editor.dart';
import 'package:nutria_fmv_maker/features/media_library/widgets/media_library_panel.dart';
import 'package:nutria_fmv_maker/features/preferences/providers/preferences_provider.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_selectors.dart';
import 'package:nutria_fmv_maker/features/project/providers/graph_editor.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';

import '../app_tester.dart';

Future<void> _drag(WidgetTester tester, Offset from, Offset to) async {
  final gesture = await tester.startGesture(
    from,
    kind: PointerDeviceKind.mouse,
  );
  for (var i = 1; i <= 10; i++) {
    await gesture.moveTo(Offset.lerp(from, to, i / 10)!);
    await tester.pump();
  }
  await gesture.up();
  await tester.pumpAndSettle();
}

/// origin → a → b → c, with two tracks.
ProjectDocument _story() {
  var doc = ProjectDocument.empty().copyWith(
    media: const [
      MediaAsset(id: 'va', path: r'C:\m\a.mp4'),
      MediaAsset(id: 'vb', path: r'C:\m\b.mp4'),
      MediaAsset(id: 'vc', path: r'C:\m\c.mp4'),
      MediaAsset(id: 's', path: r'C:\m\theme.mp3'),
      MediaAsset(id: 'p', path: r'C:\m\tick.wav'),
    ],
    musicTracks: const [
      MusicTrack(id: 'theme', name: 'Theme', audioId: 's', fadeInMs: 500),
      MusicTrack(id: 'gone', name: 'Gone', audioId: 'missing'),
    ],
  );
  for (final (id, video) in [('a', 'va'), ('b', 'vb'), ('c', 'vc')]) {
    doc = doc.putNode(
      SimpleVideoNode(id: id, position: Position.zero, videoId: video),
    );
  }
  return doc
      .connect(
        const PortRef(nodeId: kOriginNodeId, port: kNextPortKey),
        PortRef.input('a'),
      )
      .connect(
        const PortRef(nodeId: 'a', port: kNextPortKey),
        PortRef.input('b'),
      )
      .connect(
        const PortRef(nodeId: 'b', port: kNextPortKey),
        PortRef.input('c'),
      )
      .setOverrides('a', const VideoSettingsOverride(musicTrackId: 'theme'))
      .setOverrides('b', const VideoSettingsOverride(musicTrackId: 'gone'))
      .setOverrides(
        'c',
        const VideoSettingsOverride(musicTrackId: kNoMusicTrack),
      );
}

void main() {
  test('fade lengths step a quarter second, onto whole quarters', () {
    expect(stepFade(1000, 1), 1250);
    expect(stepFade(1100, 1), 1250);
    expect(stepFade(1100, -1), 1000);
    expect(stepFade(0, -1), 0);
  });

  test('nodes export their pick: a track, none, or nothing (keep); only '
      'the tracks picked are written', () {
    final project = exportFmv(_story()).project;
    final nodes = project.nodes.values.toList();
    expect(nodes[0].musicTrack, 'theme');
    expect(nodes[1].musicTrack, isNull, reason: 'a track without its file');
    expect(nodes[2].musicTrack, kFmvNoMusic);
    expect(project.musicTracks.keys, ['theme']);
    expect(project.musicTracks['theme']!.track, r'C:\m\theme.mp3');
    expect(project.musicTracks['theme']!.fadeInMs, 500);
  });

  test("a color's defaults pick a track for its nodes", () {
    var doc = _story().setOverrides('a', const VideoSettingsOverride());
    doc = doc.copyWith(settings: doc.settings.copyWith(musicTrackId: 'theme'));
    expect(exportFmv(doc).project.nodes.values.first.musicTrack, 'theme');
  });

  test('deleting a track: nodes that picked it keep what plays', () {
    final doc = _story().removeMusicTrack('theme');
    expect(doc.musicTracks.map((t) => t.id), ['gone']);
    expect(doc.nodes['a']!.overridesOrNull!.musicTrackId, isNull);
  });

  test('screens export their music', () {
    final doc = _story().setScreenMusic(
      'menu',
      const ScreenMusic(audioId: 'p', loop: false, fadeOutMs: 250),
    );
    final music = exportFmv(doc).project.menuScreen.music!;
    expect(music.track, r'C:\m\tick.wav');
    expect(music.loop, isFalse);
    expect(music.fadeOutMs, 250);
  });

  test('version 7: cues become tracks, the menus and pause music go to '
      'the screens', () {
    final json = jsonDecode(NfmvCodec.encode(_story())) as Map<String, dynamic>;
    json['formatVersion'] = 7;
    json.remove('musicTracks');
    final nodes = json['nodes'] as Map<String, dynamic>;
    (nodes[kOriginNodeId] as Map<String, dynamic>)
      ..['menuMusicId'] = 's'
      ..['pauseMenuMusicId'] = 'p';
    final cue = {'audioId': 's', 'loop': true, 'fadeOutMs': 2000};
    (nodes['a'] as Map<String, dynamic>)['overrides'] = {'music': cue};
    (nodes['b'] as Map<String, dynamic>)['overrides'] = {'music': cue};
    (nodes['c'] as Map<String, dynamic>)['overrides'] = {
      'music': {'audioId': ''},
    };
    (json['settings'] as Map<String, dynamic>)
      ..['pauseMusicId'] = 'p'
      ..['pauseMusicFadeOutMs'] = 750;

    final read = NfmvCodec.decode(jsonEncode(json));
    final track = read.musicTracks.single;
    expect(track.audioId, 's');
    expect(track.name, 'theme', reason: 'named after the file');
    expect(track.fadeOutMs, 2000);
    expect(read.nodes['a']!.overridesOrNull!.musicTrackId, track.id);
    expect(read.nodes['b']!.overridesOrNull!.musicTrackId, track.id);
    expect(read.nodes['c']!.overridesOrNull!.musicTrackId, kNoMusicTrack);
    expect(read.screenOf(ScreenKind.menu).music!.audioId, 's');
    expect(read.screenOf(ScreenKind.pause).music!.audioId, 'p');
    final choosing = read.screenOf(ScreenKind.choice).music!;
    expect(choosing.audioId, 'p');
    expect(choosing.fadeOutMs, 750);
  });

  testWidgets('dropping audio: on the origin the main menu music; on a video '
      'node its track, made once', (tester) async {
    final c = await pumpApp(tester);
    c.read(preferencesProvider.notifier).setLibraryView(LibraryView.list);
    final editor = c.read(graphEditorProvider);
    final mediaEditor = c.read(mediaEditorProvider);
    mediaEditor.importFiles([r'C:\m\song.mp3']);
    final first = editor.addVideoNode(const Position(150, -100));
    await tester.pumpAndSettle();
    final librarySong = find.descendant(
      of: find.byType(MediaLibraryEntry),
      matching: find.text('song.mp3'),
    );
    ProjectDocument read(ProviderContainer c) =>
        c.read(projectDocumentProvider);

    await _drag(
      tester,
      tester.getCenter(librarySong),
      tester.getCenter(find.text('Origin Node')) + const Offset(0, 60),
    );
    expect(read(c).screenOf(ScreenKind.menu).music, isNotNull);

    await _drag(
      tester,
      tester.getCenter(librarySong),
      tester.getCenter(find.text(kNoVideo)),
    );
    final track = read(c).musicTracks.single;
    expect(track.name, 'song');
    expect(read(c).nodes[first]!.overridesOrNull!.musicTrackId, track.id);

    // The same file on another node: the same track.
    final second = editor.addVideoNode(const Position(150, 200));
    mediaEditor.setNodeMusic(second, track.audioId);
    expect(read(c).musicTracks, hasLength(1));
    expect(read(c).nodes[second]!.overridesOrNull!.musicTrackId, track.id);
  });
}
