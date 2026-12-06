// Audience voting: the "Voting" part of a .fmv, ties, and the messages.
import 'dart:math' as math;

import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';
import 'package:test/test.dart';

void main() {
  group('Voting in a .fmv', () {
    test('is written only when the story allows it, and read back', () {
      const plain = FmvProject();
      expect(plain.toJson().containsKey('Voting'), isFalse);
      expect(FmvProject.decode(plain.encode()).voting, isNull);

      const voting = FmvProject(
        voting: FmvVoting(
          waitForVotes: false,
          decision: FmvVoteDecision.hostEndsVoting,
          ties: FmvVoteTies.host,
        ),
      );
      final read = FmvProject.decode(voting.encode()).voting!;
      expect(read.waitForVotes, isFalse);
      expect(read.decision, FmvVoteDecision.hostEndsVoting);
      expect(read.ties, FmvVoteTies.host);
    });

    test('unknown values fall back to the defaults', () {
      final read = FmvVoting.fromJson({'decision': 'moon', 'ties': 3})!;
      expect(read.waitForVotes, isTrue);
      expect(read.decision, FmvVoteDecision.everyoneVoted);
      expect(read.ties, FmvVoteTies.automatic);
      expect(FmvVoting.fromJson('yes'), isNull);
    });
  });

  group('votes to an answer', () {
    test('the leaders are the answers with the most votes', () {
      expect(fmvVoteLeaders([1, 4, 2]), [1]);
      expect(fmvVoteLeaders([3, 1, 3]), [0, 2]);
      expect(fmvVoteLeaders([0, 0]), [0, 1], reason: 'nobody voted');
    });

    test('a tie is settled by the default answer, among the tied', () {
      const tied = [1, 3];
      expect(fmvBreakTie(tied, FmvDefaultSelection.first), 1);
      expect(fmvBreakTie(tied, FmvDefaultSelection.last), 3);
      expect(
        fmvBreakTie(tied, FmvDefaultSelection.lastSelected, lastPicked: 3),
        3,
      );
      expect(
        fmvBreakTie(tied, FmvDefaultSelection.lastSelected, lastPicked: 2),
        1,
        reason: 'the last picked answer is not tied: the first tied one',
      );
      final picks = {
        for (var i = 0; i < 40; i++)
          fmvBreakTie(
            tied,
            FmvDefaultSelection.random,
            random: math.Random(i),
          ),
      };
      expect(picks, {1, 3});
    });
  });

  group('rooms', () {
    test('codes are four letters without I or O', () {
      expect(fmvIsRoomCode('KX4P'), isFalse);
      expect(fmvIsRoomCode('KXAP'), isTrue);
      expect(fmvIsRoomCode('KXOP'), isFalse);
      expect(fmvIsRoomCode('kxap'), isFalse);
    });

    test('links and the socket address come from the server address', () {
      final server = Uri.parse('https://vote.example.org');
      expect('${fmvRoomLink(server, 'KXAP')}', 'https://vote.example.org/KXAP');
      expect('${fmvVotingSocket(server)}', 'wss://vote.example.org/ws');
      expect(
        '${fmvVotingSocket(Uri.parse('http://localhost:8080'))}',
        'ws://localhost:8080/ws',
      );
    });
  });

  group('messages', () {
    VoteMessage? roundTrip(VoteMessage m) => VoteMessage.decode(m.encode());

    test('each kind is read back as written', () {
      final ask = roundTrip(
        const AskVote(id: 3, question: 'Go?', answers: ['Yes', '**No**']),
      ) as AskVote;
      expect((ask.id, ask.question), (3, 'Go?'));
      expect(ask.answers, ['Yes', '**No**']);

      final host = roundTrip(
        const HostHello(title: 'Night', room: 'KXAP', key: 'k'),
      ) as HostHello;
      expect((host.title, host.room, host.key), ('Night', 'KXAP', 'k'));

      final counts = roundTrip(
        const VoteCounts(id: 3, counts: [2, 1], voted: 3),
      ) as VoteCounts;
      expect(counts.counts, [2, 1]);
      expect(counts.voted, 3);

      final welcome = roundTrip(
        const Welcome(
          title: 'Night',
          ask: AskVote(id: 1, answers: ['A', 'B']),
          vote: 1,
          locked: true,
        ),
      ) as Welcome;
      expect(welcome.ask!.answers, ['A', 'B']);
      expect(
          (welcome.vote, welcome.locked, welcome.hostAway), (1, true, false));

      expect(roundTrip(const EndVote(id: 1, picked: 0)), isA<EndVote>());
      expect(roundTrip(const LockVote(id: 1)), isA<LockVote>());
      expect(roundTrip(const NoRoom()), isA<NoRoom>());
      expect((roundTrip(const HostAway(away: true)) as HostAway).away, isTrue);
      expect((roundTrip(const AudienceCount(4)) as AudienceCount).count, 4);
      expect(
        (roundTrip(const JoinRoom(room: 'KXAP', voter: 'v')) as JoinRoom).room,
        'KXAP',
      );
      expect(
        (roundTrip(const CastVote(id: 1, answer: 2)) as CastVote).answer,
        2,
      );
    });

    test('anything else is ignored', () {
      expect(VoteMessage.decode('not json'), isNull);
      expect(VoteMessage.decode('[1]'), isNull);
      expect(VoteMessage.decode('{"t":"vote","id":"1","answer":0}'), isNull);
      expect(VoteMessage.decode('{"t":"ask","id":1,"answers":[1]}'), isNull);
      expect(VoteMessage.decode('{"t":"unknown"}'), isNull);
    });
  });
}
