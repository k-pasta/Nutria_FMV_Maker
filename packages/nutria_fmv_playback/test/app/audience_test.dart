// Playing with an audience: the room, and votes deciding the answers.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutria_fmv_playback/src/app/audience.dart';
import 'package:nutria_fmv_playback/src/app/playthrough.dart';
import 'package:nutria_fmv_playback/src/services/audio_engine.dart';
import 'package:nutria_fmv_playback/src/services/story_files.dart';
import 'package:nutria_fmv_playback/src/services/video_engine.dart';
import 'package:nutria_fmv_playback/src/services/voting_connection.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';

import '../fakes.dart';

/// a.mp4 asks "$name?" with three answers: Left → b.mp4, Middle → c.mp4,
/// Right → d.mp4.
FmvProject _story(FmvVoting voting, {bool pauseOnEnd = false}) => FmvProject(
  info: const FmvProjectInfo(title: '**Night**'),
  settings: FmvSettings(selectionTimeMs: 4000, pauseOnEnd: pauseOnEnd),
  variables: const {
    'name': FmvVariable(type: FmvVariableType.integer, initial: 7),
  },
  voting: voting,
  nodes: const {
    '001': FmvNode(
      video: 'a.mp4',
      question: r'$name?',
      choices: [
        FmvChoice(text: 'Left', target: '002'),
        FmvChoice(text: 'Middle', target: '003'),
        FmvChoice(text: 'Right', target: '004'),
      ],
    ),
    '002': FmvNode(video: 'b.mp4'),
    '003': FmvNode(video: 'c.mp4'),
    '004': FmvNode(video: 'd.mp4'),
  },
);

const _s = Duration(seconds: 1);

void main() {
  late FakeVideo video;
  late FakeServer server;
  late ProviderContainer c;

  Future<void> load(FmvProject story) async {
    video = FakeVideo();
    server = FakeServer();
    final files = FakeFiles()..files['story.fmv'] = story.encode();
    c = ProviderContainer.test(
      overrides: [
        videoEngineProvider.overrideWithValue(video),
        audioEngineProvider.overrideWithValue(FakeAudio()),
        storyFilesProvider.overrideWithValue(files),
        votingConnectorProvider.overrideWithValue(server.connect),
      ],
    );
    await c.read(playthroughProvider.notifier).loadStory('story.fmv');
  }

  Playthrough state() => c.read(playthroughProvider);
  PlaythroughNotifier player() => c.read(playthroughProvider.notifier);
  Audience audience() => c.read(audienceProvider);

  /// Opens the room (with [phones] in it), starts the story and plays to
  /// its answers.
  Future<int> toTheVote({int phones = 3}) async {
    await c.read(audienceProvider.notifier).open('Night');
    server
      ..reply(const RoomOpened(room: 'KXAP', key: 'secret'))
      ..reply(AudienceCount(phones));
    await pumpEventQueue();
    await player().start();
    video.at(_s * 7, _s * 10);
    return state().voteId!;
  }

  /// The server's counts for vote [id].
  Future<void> votes(int id, List<int> counts) async {
    server.reply(
      VoteCounts(
        id: id,
        counts: counts,
        voted: counts.fold(0, (a, b) => a + b),
      ),
    );
    await pumpEventQueue();
  }

  test('a room opens, and the phones are counted', () async {
    await load(_story(const FmvVoting()));
    await c.read(audienceProvider.notifier).open('Night');
    expect(audience().status, AudienceStatus.connecting);
    expect(audience().roomShown, isTrue);
    expect(server.last<HostHello>().title, 'Night');

    server
      ..reply(const RoomOpened(room: 'KXAP', key: 'secret'))
      ..reply(const AudienceCount(2));
    await pumpEventQueue();
    expect((audience().status, audience().room), (AudienceStatus.open, 'KXAP'));
    expect(audience().count, 2);
  });

  test('a lost connection takes the same room back with its key', () async {
    await load(_story(const FmvVoting()));
    await toTheVote();
    await server.drop();
    await pumpEventQueue();
    expect(audience().status, AudienceStatus.reconnecting);
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    expect(server.connections, 2);
    final hello = server.last<HostHello>();
    expect((hello.room, hello.key), ('KXAP', 'secret'));
    server.reply(const RoomOpened(room: 'KXAP', key: 'secret'));
    await pumpEventQueue();
    expect(audience().status, AudienceStatus.open);
  });

  test('the vote opens with the answers as shown, without a timer, and '
      'waits for the votes', () async {
    await load(_story(const FmvVoting()));
    await toTheVote();
    final ask = server.last<AskVote>();
    expect(ask.question, '7?', reason: 'variables filled in');
    expect(ask.answers, ['Left', 'Middle', 'Right']);
    final node = player().currentNode!;
    expect(player().settingsOf(node).showTimer, isFalse);

    video.finish();
    await pumpEventQueue();
    expect(state().waitingAtEnd, isTrue, reason: 'waits for the votes');
    expect(state().picked, isNull);
  });

  test('everyone voted: the most votes win, and the phones are told', () async {
    await load(_story(const FmvVoting()));
    final id = await toTheVote();
    await votes(id, [1, 1, 0]);
    expect(state().picked, isNull, reason: 'one phone still to vote');
    await votes(id, [1, 2, 0]);
    expect(state().picked, 1);
    expect(server.last<EndVote>().picked, 1);
  });

  test('everyone voted: the person at the computer can still pick', () async {
    await load(_story(const FmvVoting()));
    final id = await toTheVote();
    await votes(id, [2, 0, 0]);
    player().pick(2);
    expect(state().picked, 2);
    expect(server.last<EndVote>().picked, 2);
  });

  test('a tie goes to the default answer among the tied ones', () async {
    await load(_story(const FmvVoting()));
    final id = await toTheVote(phones: 2);
    await votes(id, [0, 1, 1]);
    expect(state().picked, 1, reason: 'default "first": the first tied one');
  });

  test('ties settled at the computer: only the tied answers', () async {
    await load(_story(const FmvVoting(ties: FmvVoteTies.host)));
    final id = await toTheVote(phones: 2);
    await votes(id, [0, 1, 1]);
    expect(state().tie, [1, 2]);
    expect(server.last<LockVote>().id, id);
    player().pick(0);
    expect(state().picked, isNull, reason: 'not tied');
    player().pick(2);
    expect(state().picked, 2);
  });

  test('the computer ends the vote: its own picks wait until then', () async {
    await load(
      _story(const FmvVoting(decision: FmvVoteDecision.hostEndsVoting)),
    );
    final id = await toTheVote();
    await votes(id, [0, 0, 3]);
    expect(state().picked, isNull, reason: 'not ended yet');
    player().pick(0);
    expect(state().picked, isNull, reason: 'the votes decide');
    player().continueAtEnd(); // Enter
    expect(state().picked, 2);
  });

  test('the computer picks: votes only advise', () async {
    await load(_story(const FmvVoting(decision: FmvVoteDecision.host)));
    final id = await toTheVote();
    await votes(id, [3, 0, 0]);
    expect(state().picked, isNull);
    player().pick(1);
    expect(state().picked, 1);
  });

  test(
    'without time to vote, the votes so far decide when it runs out',
    () async {
      await load(_story(const FmvVoting(waitForVotes: false)));
      final id = await toTheVote();
      expect(player().settingsOf(player().currentNode!).showTimer, isTrue);
      await votes(id, [0, 1, 0]);
      video.finish();
      await pumpEventQueue();
      expect(server.last<EndVote>().picked, 1);
      expect(video.played.last, 'c.mp4');
    },
  );

  test(
    'nobody voted when time ran out: the default answer, as alone',
    () async {
      await load(_story(const FmvVoting(waitForVotes: false)));
      await toTheVote();
      video.finish();
      await pumpEventQueue();
      expect(server.last<EndVote>().picked, 0);
      expect(video.played.last, 'b.mp4');
    },
  );

  test('without a room, the story plays as before', () async {
    await load(_story(const FmvVoting()));
    await player().start();
    video.at(_s * 7, _s * 10);
    expect(state().voting, isFalse);
    expect(server.sent, isEmpty);
    video.finish();
    await pumpEventQueue();
    expect(video.played.last, 'b.mp4', reason: 'the default answer');
  });

  test('closing the room tells the server, and voting stops', () async {
    await load(_story(const FmvVoting()));
    await toTheVote();
    await c.read(audienceProvider.notifier).close();
    expect(audience().isOn, isFalse);
    player().pick(1);
    expect(state().picked, 1);
  });
}
