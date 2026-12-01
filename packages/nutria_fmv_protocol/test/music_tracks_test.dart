// Background tracks that nodes pick, and screen music, round-trip.
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';
import 'package:test/test.dart';

void main() {
  test('tracks, node picks and screen music round-trip', () {
    const project = FmvProject(
      nodes: {
        '001': FmvNode(video: 'a.mp4', musicTrack: 'calm', target: '002'),
        '002': FmvNode(video: 'b.mp4', musicTrack: kFmvNoMusic),
        '003': FmvNode(video: 'c.mp4'),
      },
      musicTracks: {
        'calm': FmvMusicTrack(
          track: 'calm.ogg',
          volume: 0.7,
          fadeInMs: 500,
          fadeOutMs: 2000,
        ),
      },
      menuScreen: FmvMenuScreen(
        music: FmvMusicTrack(track: 'menu.ogg', loop: false),
      ),
    );
    final read = FmvProject.decode(project.encode());
    final calm = read.musicTracks['calm']!;
    expect(calm.track, 'calm.ogg');
    expect(calm.volume, 0.7);
    expect(calm.loop, isTrue);
    expect(calm.fadeInMs, 500);
    expect(calm.fadeOutMs, 2000);
    expect(read.nodes['001']!.musicTrack, 'calm');
    expect(read.nodes['002']!.musicTrack, kFmvNoMusic);
    expect(read.nodes['003']!.musicTrack, isNull, reason: 'keeps what plays');
    expect(read.menuScreen.music!.track, 'menu.ogg');
    expect(read.menuScreen.music!.loop, isFalse);
    expect(read.toJson(), project.toJson());
  });
}
