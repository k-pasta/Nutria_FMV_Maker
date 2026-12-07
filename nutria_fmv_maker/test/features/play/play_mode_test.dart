// Play mode: playing the open project from its start or from a node, the
// keys while it plays, and stopping on the node that played.
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/features/play/providers/play_provider.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_provider.dart';
import 'package:nutria_fmv_maker/features/selection/providers/selection_provider.dart';
import 'package:nutria_fmv_maker/features/shell/providers/notifications_provider.dart';
import 'package:nutria_fmv_maker/services/project_file_service.dart';
import 'package:nutria_fmv_playback/nutria_fmv_playback.dart';

import '../../core/fixtures.dart';
import '../app_tester.dart';
import '../harness.dart';

void main() {
  late FakeVideo video;

  /// The app with [storyFixture] open: origin → A (Yes → B, No → C), B → C.
  Future<ProviderContainer> pumpStory(WidgetTester tester) async {
    video = FakeVideo();
    final files = MemoryProjectFiles()..files['story.nfmv'] = storyFixture();
    final c = await pumpApp(
      tester,
      overrides: [
        projectFileServiceProvider.overrideWithValue(files),
        playOverridesProvider.overrideWithValue([
          videoEngineProvider.overrideWithValue(video),
          audioEngineProvider.overrideWithValue(FakeAudio()),
        ]),
      ],
    );
    await c.read(documentProvider.notifier).openPath('story.nfmv');
    await tester.pumpAndSettle();
    return c;
  }

  Playthrough? playing(ProviderContainer c) =>
      c.read(playModeProvider)?.container.read(playthroughProvider);

  Future<void> key(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pump();
    await tester.pump();
  }

  testWidgets('F5 plays from the start, with the main menu; Escape stops', (
    tester,
  ) async {
    final c = await pumpStory(tester);
    await key(tester, LogicalKeyboardKey.f5);
    expect(playing(c)?.phase, Phase.menu);
    expect(find.byType(PlayerHome), findsOneWidget);

    await key(tester, LogicalKeyboardKey.escape);
    expect(c.read(playModeProvider), isNull);
    expect(find.byType(PlayerHome), findsNothing);
  });

  testWidgets('from the selected node: straight into its video; stopping '
      'selects the node that was playing', (tester) async {
    final c = await pumpStory(tester);
    c.read(selectionProvider.notifier).selectOnly('A');
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await key(tester, LogicalKeyboardKey.f5);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect(playing(c)?.phase, Phase.playing);
    expect(playing(c)?.nodeId, '001');
    expect(video.played, [r'C:\videos\a.mp4']);

    // A's video ends without a pick: its first answer, "Yes", goes to B.
    video.finish();
    await tester.pump();
    expect(video.played.last, r'C:\videos\b.mp4');

    await key(tester, LogicalKeyboardKey.escape);
    expect(c.read(selectionProvider).selected, {'B'});
  });

  testWidgets('the editor\'s keys do nothing while a story plays', (
    tester,
  ) async {
    final c = await pumpStory(tester);
    c.read(selectionProvider.notifier).selectOnly('B');
    await key(tester, LogicalKeyboardKey.f5);
    await key(tester, LogicalKeyboardKey.delete);
    expect(c.read(documentProvider).document.nodes, contains('B'));
    expect(c.read(playModeProvider), isNotNull);

    await key(tester, LogicalKeyboardKey.escape);
    await key(tester, LogicalKeyboardKey.delete);
    expect(c.read(documentProvider).document.nodes, isNot(contains('B')));
  });

  testWidgets('a project with nothing after its origin says so', (
    tester,
  ) async {
    final c = await pumpStory(tester);
    c.read(documentProvider.notifier).newProject();
    await key(tester, LogicalKeyboardKey.f5);
    expect(c.read(playModeProvider), isNull);
    expect(
      c.read(notificationHistoryProvider).last.message,
      startsWith('Nothing to play'),
    );
    await tester.pump(const Duration(seconds: 5)); // the notice fades
  });

  testWidgets('opening another project ends Play mode', (tester) async {
    final c = await pumpStory(tester);
    await key(tester, LogicalKeyboardKey.f5);
    expect(c.read(playModeProvider), isNotNull);
    c.read(documentProvider.notifier).newProject();
    await tester.pump();
    expect(c.read(playModeProvider), isNull);
  });
}

/// Plays nothing; says what it was asked to play.
class FakeVideo implements VideoEngine {
  VideoListener? _listener;
  final played = <String>[];

  @override
  set listener(VideoListener? listener) => _listener = listener;

  /// The video playing ends.
  void finish() => _listener!.onCompleted();

  @override
  Future<void> play(String path) async => played.add(path);

  @override
  Future<void> preload(Set<String> paths) async {}

  @override
  void pause() {}

  @override
  void resume() {}

  @override
  Future<void> stop() async {}

  @override
  void setVolume(double volume) {}

  @override
  Widget view(BoxFit fit) => const SizedBox();
}

/// Plays no music.
class FakeAudio implements AudioEngine {
  @override
  Future<void> play(
    MusicChannel channel,
    String path, {
    required bool loop,
    double volume = 1,
    int fadeInMs = 0,
    int replaceFadeOutMs = 0,
    void Function()? onFinished,
  }) async {}

  @override
  Future<void> stop(MusicChannel channel, {int fadeOutMs = 0}) async {}

  @override
  void pauseChannel(MusicChannel channel) {}

  @override
  void resumeChannel(MusicChannel channel) {}

  @override
  void pauseAll() {}

  @override
  void resumeAll() {}

  @override
  void setVolume(double volume) {}
}
