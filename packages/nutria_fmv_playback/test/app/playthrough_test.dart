import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutria_fmv_playback/src/app/playthrough.dart';
import 'package:nutria_fmv_playback/src/services/audio_engine.dart';
import 'package:nutria_fmv_playback/src/services/story_files.dart';
import 'package:nutria_fmv_playback/src/services/video_engine.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';

import '../fakes.dart';

/// a.mp4 (with music) → add a coin → b.mp4 asks "Which?": Left → c.mp4,
/// Right → the end. The menu has music.
const _story = FmvProject(
  info: FmvProjectInfo(
    title: 'Story',
    menuMusic: FmvLoopMusic(track: 'menu.mp3'),
    pauseMenuMusic: FmvLoopMusic(track: 'paused.mp3'),
  ),
  settings: FmvSettings(selectionTimeMs: 4000),
  variables: {'coins': FmvVariable(type: FmvVariableType.integer, initial: 0)},
  nodes: {
    '001': FmvNode(
      video: 'a.mp4',
      target: '002',
      music: FmvMusic(track: 'song.mp3', end: FmvMusicEnd.laterNodeChanges),
    ),
    '002': FmvNode(
      type: FmvNodeType.change,
      variable: 'coins',
      operation: FmvChangeOperation.add,
      value: '1',
      target: '003',
    ),
    '003': FmvNode(
      video: 'b.mp4',
      question: 'Which?',
      choices: [
        FmvChoice(text: 'Left', target: '004'),
        FmvChoice(text: 'Right'),
      ],
      pauseMusic: FmvLoopMusic(track: 'think.mp3'),
    ),
    '004': FmvNode(video: 'c.mp4'),
  },
);

const _s = Duration(seconds: 1);

void main() {
  late FakeVideo video;
  late FakeAudio audio;
  late FakeFiles files;
  late ProviderContainer c;

  setUp(() async {
    video = FakeVideo();
    audio = FakeAudio();
    files = FakeFiles()..files['story.fmv'] = _story.encode();
    c = ProviderContainer.test(
      overrides: [
        videoEngineProvider.overrideWithValue(video),
        audioEngineProvider.overrideWithValue(audio),
        storyFilesProvider.overrideWithValue(files),
      ],
    );
    await c.read(playthroughProvider.notifier).loadStory('story.fmv');
  });

  Playthrough state() => c.read(playthroughProvider);
  PlaythroughNotifier player() => c.read(playthroughProvider.notifier);

  test('a story opens at its menu, with its music', () {
    expect(state().phase, Phase.menu);
    expect(audio.log.last, 'story play menu.mp3');
  });

  test(
    'playing through: logic between videos, answers, music, the end',
    () async {
      await player().start();
      expect(video.played, ['a.mp4']);
      expect(video.preloaded, {'b.mp4'}, reason: 'after the logic node');
      expect(audio.log.last, 'story play song.mp3');

      video.finish();
      await pumpEventQueue();
      expect(video.played.last, 'b.mp4');
      expect(state().choicesShown, isFalse);
      expect(audio.log.last, 'story play song.mp3', reason: 'goes on');

      // Answers appear 4 seconds before the end.
      video.at(_s * 5, _s * 10);
      expect(state().choicesShown, isFalse);
      video.at(_s * 6, _s * 10);
      expect(state().choicesShown, isTrue);
      expect(audio.log.last, 'pause play think.mp3');

      player().pick(0);
      expect(state().picked, 0);
      expect(audio.log.last, 'pause stop');
      video.finish();
      await pumpEventQueue();
      expect(video.played.last, 'c.mp4');

      video.finish();
      await pumpEventQueue();
      expect(state().phase, Phase.menu, reason: 'the end');
    },
  );

  test('no answer: the default one is taken; pause stops the video', () async {
    await player().start();
    video.finish();
    await pumpEventQueue();
    player().pause();
    expect(state().paused, isTrue);
    expect(video.paused, isTrue);
    expect(audio.log.last, 'pauseMenu play paused.mp3');
    player().resume();
    expect(video.paused, isFalse);
    expect(audio.log.last, 'pauseMenu stop');

    video.finish();
    await pumpEventQueue();
    expect(video.played.last, 'c.mp4', reason: 'the first answer');
  });

  test('a save plays its video again with the variables it had', () async {
    await player().start();
    video.finish();
    await pumpEventQueue();
    await player().save();
    expect(state().hasSave, isTrue);

    await player().toMenu();
    await player().loadSave();
    expect(video.played.last, 'b.mp4');
    expect(state().nodeId, '003');
  });

  test('the saved games screen opens and closes; a save says when', () async {
    expect(state().savedAt, isNull);
    await player().start();
    await player().save();
    expect(state().savedAt, isNotNull);
    await player().toMenu();
    expect(state().hasSave, isTrue, reason: 'kept on the menu');
    player().openSaves();
    expect(state().savesOpen, isTrue);
    player().closeSaves();
    expect(state().savesOpen, isFalse);
  });

  test('waiting with no time to choose: answers come in before the end, '
      'and fade out before the next video', () async {
    final waiting = FmvProject(
      settings: const FmvSettings(selectionTimeMs: 0, pauseOnEnd: true),
      choiceScreen: const FmvMenuScreen(
        fadeInMs: 1000,
        fadeOutMs: 200,
        elements: [FmvScreenElement(kind: 'choices', x: 0.5, y: 0.5, width: 1)],
      ),
      nodes: {'001': _story.nodes['003']!, '004': _story.nodes['004']!},
    );
    files.files['wait.fmv'] = waiting.encode();
    await player().loadStory('wait.fmv');
    await player().start();
    video.at(_s * 8, _s * 10);
    expect(state().choicesShown, isFalse);
    video.at(_s * 9 + const Duration(milliseconds: 100), _s * 10);
    expect(state().choicesShown, isTrue, reason: 'its fade-in before the end');

    video.finish();
    await pumpEventQueue();
    expect(state().waitingAtEnd, isTrue);
    player().pick(0);
    expect(state().leaving, isTrue);
    expect(video.played.last, 'b.mp4', reason: 'still fading out');
    await Future<void>.delayed(const Duration(milliseconds: 300));
    await pumpEventQueue();
    expect(video.played.last, 'c.mp4');
  });

  test('a file that is not a story is reported', () async {
    files.files['bad.fmv'] = 'not json';
    await player().loadStory('bad.fmv');
    expect(state().problem, 'bad.fmv');
    expect(state().phase, Phase.menu, reason: 'the old story stays');
  });

  test('credits: a screen with Back, or a video that goes back to the menu '
      'when it ends', () async {
    FmvProject withCredits({String? screen, String? video}) => FmvProject(
      nodes: const {'001': FmvNode(video: 'a.mp4')},
      menuScreen: FmvMenuScreen(
        music: const FmvMusicTrack(track: 'menu.ogg'),
        elements: [
          const FmvScreenElement(kind: 'start', x: 0.5, y: 0.5, width: 0.3),
          FmvScreenElement(
            kind: 'credits',
            x: 0.5,
            y: 0.7,
            width: 0.3,
            screen: screen,
            video: video,
          ),
        ],
      ),
      screens: const {
        'roll': FmvMenuScreen(
          elements: [
            FmvScreenElement(kind: 'back', x: 0.5, y: 0.9, width: 0.2),
          ],
        ),
      },
    );
    final notifier = c.read(playthroughProvider.notifier);
    files.files['screen.fmv'] = withCredits(screen: 'roll').encode();
    await notifier.loadStory('screen.fmv');
    expect(audio.log.last, 'story play menu.ogg');
    expect(notifier.openCredits(), isTrue);
    expect(c.read(playthroughProvider).creditsScreen, 'roll');
    notifier.closeCredits();
    expect(c.read(playthroughProvider).creditsOpen, isFalse);

    files.files['video.fmv'] = withCredits(video: 'credits.mp4').encode();
    await notifier.loadStory('video.fmv');
    expect(notifier.openCredits(), isTrue);
    expect(video.played.last, 'credits.mp4');
    expect(audio.log.last, 'story pause');
    notifier.onCompleted();
    expect(c.read(playthroughProvider).creditsOpen, isFalse);
    expect(audio.log.last, 'story resume');

    files.files['none.fmv'] = withCredits().encode();
    await notifier.loadStory('none.fmv');
    expect(notifier.openCredits(), isFalse, reason: "the Player's own");
  });

  test('conditional answers: only those whose condition holds are offered, '
      'counted among themselves; visited() knows the nodes gone through; '
      'none offered goes where the default answer leads', () async {
    // a.mp4 asks; "Rich" needs 2 coins (there is 1), "Back" needs the
    // change node to have been gone through.
    FmvProject story(String richIf) => FmvProject(
      variables: const {
        'coins': FmvVariable(type: FmvVariableType.integer, initial: 0),
      },
      nodes: {
        '001': const FmvNode(
          type: FmvNodeType.change,
          variable: 'coins',
          operation: FmvChangeOperation.add,
          value: '1',
          target: '002',
        ),
        '002': FmvNode(
          video: 'a.mp4',
          choices: [
            FmvChoice(text: 'Rich', target: '003', condition: richIf),
            const FmvChoice(
              text: 'Back',
              target: '004',
              condition: 'visited("001")',
            ),
          ],
        ),
        '003': const FmvNode(video: 'rich.mp4'),
        '004': const FmvNode(video: 'back.mp4'),
      },
    );
    files.files['c.fmv'] = story('coins >= 2').encode();
    await player().loadStory('c.fmv');
    await player().start();
    expect(player().offeredChoices.map((c) => c.text), ['Back']);
    video.at(_s * 9, _s * 10);
    player().pick(0);
    video.finish();
    await pumpEventQueue();
    expect(video.played.last, 'back.mp4', reason: 'the first offered');

    // Nothing offered: no answers; the default answer (the first of all)
    // is taken.
    files.files['d.fmv'] = const FmvProject(
      nodes: {
        '001': FmvNode(
          video: 'a.mp4',
          choices: [
            FmvChoice(text: 'Rich', target: '003', condition: 'false'),
            FmvChoice(text: 'Back', target: '004', condition: 'visited("009")'),
          ],
        ),
        '003': FmvNode(video: 'rich.mp4'),
        '004': FmvNode(video: 'back.mp4'),
      },
    ).encode();
    await player().loadStory('d.fmv');
    await player().start();
    expect(player().offeredChoices, isEmpty);
    video.at(_s * 9, _s * 10);
    expect(state().choicesShown, isFalse);
    video.finish();
    await pumpEventQueue();
    expect(video.played.last, 'rich.mp4');
  });
}
